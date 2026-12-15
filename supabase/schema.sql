-- =============================================================================
-- Trazo · esquema de base de datos para Supabase
-- Ejecutar una sola vez en: Supabase → SQL Editor → New query → Run
-- =============================================================================

create extension if not exists btree_gist;

-- -----------------------------------------------------------------------------
-- Tablas
-- -----------------------------------------------------------------------------

create table if not exists public.coaches (
  id          uuid primary key references auth.users (id) on delete cascade,
  full_name   text not null default '',
  phone       text,
  club        text,
  created_at  timestamptz not null default now()
);

create table if not exists public.students (
  id             uuid primary key default gen_random_uuid(),
  coach_id       uuid not null default auth.uid() references public.coaches (id) on delete cascade,
  first_name     text not null check (length(trim(first_name)) > 0),
  last_name      text not null check (length(trim(last_name)) > 0),
  phone          text,
  email          text,
  birth_date     date,
  level          text not null default 'intermediate'
                 check (level in ('beginner', 'intermediate', 'advanced', 'competition')),
  dominant_hand  text not null default 'right' check (dominant_hand in ('right', 'left')),
  backhand_type  text not null default 'two_handed' check (backhand_type in ('one_handed', 'two_handed')),
  goals          text,
  status         text not null default 'active' check (status in ('active', 'archived')),
  photo_path     text,
  created_at     timestamptz not null default now()
);

-- Proyectos creados antes de añadir la foto del alumno.
alter table public.students add column if not exists photo_path text;

create table if not exists public.sessions (
  id            uuid primary key default gen_random_uuid(),
  coach_id      uuid not null default auth.uid() references public.coaches (id) on delete cascade,
  student_id    uuid not null references public.students (id) on delete cascade,
  start_at      timestamptz not null,
  end_at        timestamptz not null,
  location      text,
  planned_goal  text,
  status        text not null default 'scheduled'
                check (status in ('scheduled', 'completed', 'cancelled', 'no_show')),
  created_at    timestamptz not null default now(),
  check (end_at > start_at),
  -- Regla: dos sesiones previstas del mismo entrenador no se pueden solapar.
  constraint sessions_no_overlap exclude using gist (
    coach_id with =,
    tstzrange(start_at, end_at) with &&
  ) where (status = 'scheduled')
);

create table if not exists public.session_reports (
  id           uuid primary key default gen_random_uuid(),
  session_id   uuid not null unique references public.sessions (id) on delete cascade,
  coach_id     uuid not null default auth.uid() references public.coaches (id) on delete cascade,
  focus_areas  text[] not null check (cardinality(focus_areas) >= 1),
  drills       text,
  ratings      jsonb not null default '{}'::jsonb,
  effort       smallint check (effort between 1 and 5),
  notes        text,
  next_goals   text,
  media        jsonb not null default '[]'::jsonb,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

-- Fotos y vídeos del registro: [{"path", "type": "image" | "video", "size"}].
-- Como máximo 4 fotos y 1 vídeo (5 archivos); la app también lo comprueba.
alter table public.session_reports add column if not exists media jsonb not null default '[]'::jsonb;
alter table public.session_reports drop constraint if exists session_reports_media_check;
alter table public.session_reports add constraint session_reports_media_check
  check (jsonb_typeof(media) = 'array' and jsonb_array_length(media) <= 5);

create index if not exists students_coach_idx on public.students (coach_id, status);
create index if not exists sessions_coach_start_idx on public.sessions (coach_id, start_at);
create index if not exists sessions_student_idx on public.sessions (student_id, status, start_at);

-- -----------------------------------------------------------------------------
-- Perfil automático al registrarse
-- -----------------------------------------------------------------------------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.coaches (id, full_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'full_name', ''));
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

create or replace function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists session_reports_touch on public.session_reports;
create trigger session_reports_touch
  before update on public.session_reports
  for each row execute function public.touch_updated_at();

-- -----------------------------------------------------------------------------
-- Seguridad: cada entrenador solo ve y modifica sus propios datos
-- -----------------------------------------------------------------------------

alter table public.coaches         enable row level security;
alter table public.students        enable row level security;
alter table public.sessions        enable row level security;
alter table public.session_reports enable row level security;

drop policy if exists coaches_own on public.coaches;
create policy coaches_own on public.coaches
  for all to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

drop policy if exists students_own on public.students;
create policy students_own on public.students
  for all to authenticated
  using (coach_id = (select auth.uid()))
  with check (coach_id = (select auth.uid()));

drop policy if exists sessions_own on public.sessions;
create policy sessions_own on public.sessions
  for all to authenticated
  using (coach_id = (select auth.uid()))
  with check (
    coach_id = (select auth.uid())
    and exists (
      select 1 from public.students s
      where s.id = student_id and s.coach_id = (select auth.uid())
    )
  );

drop policy if exists reports_own on public.session_reports;
create policy reports_own on public.session_reports
  for all to authenticated
  using (coach_id = (select auth.uid()))
  with check (coach_id = (select auth.uid()));

-- -----------------------------------------------------------------------------
-- Vista: alumnos con la fecha de su última y próxima sesión (E07)
-- -----------------------------------------------------------------------------

-- Se vuelve a crear para que s.* incluya las columnas nuevas (photo_path).
drop view if exists public.student_overview;
create view public.student_overview
with (security_invoker = true) as
select
  s.*,
  (select max(x.start_at) from public.sessions x
    where x.student_id = s.id and x.status = 'completed') as last_session_at,
  (select min(x.start_at) from public.sessions x
    where x.student_id = s.id and x.status = 'scheduled' and x.start_at >= now()) as next_session_at
from public.students s;

-- -----------------------------------------------------------------------------
-- RPC (E18): guarda el registro y completa la sesión en una sola transacción
-- -----------------------------------------------------------------------------

-- La versión anterior no recibía media: se borra para no tener dos funciones con el mismo nombre.
drop function if exists public.complete_session(uuid, text[], text, jsonb, int, text, text);

create or replace function public.complete_session(
  session_id  uuid,
  focus_areas text[],
  drills      text default null,
  ratings     jsonb default '{}'::jsonb,
  effort      int default null,
  notes       text default null,
  next_goals  text default null,
  media       jsonb default '[]'::jsonb
)
returns public.session_reports
language plpgsql
security invoker
set search_path = ''
as $$
declare
  result public.session_reports;
begin
  update public.sessions s
     set status = 'completed'
   where s.id = complete_session.session_id
     and s.coach_id = auth.uid()
     and s.status = 'scheduled'
     and s.start_at <= now();

  if not found then
    raise exception 'session_not_available'
      using errcode = 'P0001',
            hint = 'La sesión no existe, no ha empezado o ya no está prevista.';
  end if;

  insert into public.session_reports
    (session_id, focus_areas, drills, ratings, effort, notes, next_goals, media)
  values
    (complete_session.session_id, complete_session.focus_areas, complete_session.drills,
     coalesce(complete_session.ratings, '{}'::jsonb), complete_session.effort,
     complete_session.notes, complete_session.next_goals,
     coalesce(complete_session.media, '[]'::jsonb))
  returning * into result;

  return result;
end;
$$;

revoke all on function public.complete_session(uuid, text[], text, jsonb, int, text, text, jsonb) from public, anon;
grant execute on function public.complete_session(uuid, text[], text, jsonb, int, text, text, jsonb) to authenticated;

-- -----------------------------------------------------------------------------
-- Fotos de alumnos (Supabase Storage)
-- Bucket privado. Cada foto se guarda en {coach_id}/{student_id}-{marca}.jpg y
-- cada entrenador solo puede leer y escribir en su propia carpeta.
-- -----------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('student-photos', 'student-photos', false, 2097152, array['image/jpeg', 'image/png'])
on conflict (id) do nothing;

drop policy if exists student_photos_own on storage.objects;
create policy student_photos_own on storage.objects
  for all to authenticated
  using (bucket_id = 'student-photos' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'student-photos' and (storage.foldername(name))[1] = (select auth.uid())::text);

-- -----------------------------------------------------------------------------
-- Fotos y vídeos de los registros (Supabase Storage)
-- Bucket privado con un límite de 20 MB por archivo, para que el espacio no crezca
-- sin control. Rutas: {coach_id}/{session_id}/{marca}.jpg | .mp4 | .mov
-- -----------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('session-media', 'session-media', false, 20971520,
        array['image/jpeg', 'image/png', 'video/mp4', 'video/quicktime'])
on conflict (id) do update
  set file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists session_media_own on storage.objects;
create policy session_media_own on storage.objects
  for all to authenticated
  using (bucket_id = 'session-media' and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'session-media' and (storage.foldername(name))[1] = (select auth.uid())::text);
