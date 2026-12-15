# Trazo

**Traza el progreso de cada alumno.**
App Flutter para que un entrenador de tenis organice sus clases individuales y haga el seguimiento de cada alumno:
calendario de sesiones, lista y ficha de alumnos, registro de entrenamiento e historial, con la tarjeta
«La última vez» como protagonista antes de cada clase.

Proyecto final del curso IFCD0002 (CIFO) · Xueqi Huang

## Funcionalidades

| ID | Funcionalidad | Pantallas |
|----|---------------|-----------|
| F1 | Cuenta de entrenador: registro, inicio y cierre de sesión; la sesión se mantiene entre aperturas | A01, A02, A10 |
| F2 | Calendario con vista de semana y mes y agenda del día | A03 |
| F3 | Crear y editar sesiones, aviso de solapamientos, marcar como cancelada o no presentado | A04, A05 |
| F4 | Lista de alumnos con búsqueda, filtro de activos o archivados y fechas de última y próxima sesión | A07, A08 |
| F5 | Ficha del alumno: datos de juego, próxima sesión, edición y archivado | A08, A09 |
| F6 | «La última vez»: áreas, valoraciones, notas y tareas de la sesión anterior | A05, A09 |
| F7 | Registro de entrenamiento en menos de un minuto: áreas, valoraciones de 1 a 5, esfuerzo, notas | A06 |
| F8 | Historial de sesiones completadas, con carga de 10 en 10 | A09, A05 |
| F9 | Interfaz en español e inglés; sigue el idioma del teléfono o se elige en el perfil | Todas, A10 |
| F10 | Recordatorios locales antes de cada sesión (15, 30 o 60 minutos) | A10 |
| F11 | Foto del alumno con la cámara o la galería, guardada en Supabase Storage (bucket privado) | A08, A09 |
| F12 | Enviar al alumno el resumen de una sesión (WhatsApp, correo…) con texto editable | A05 |
| F13 | Fotos y vídeos en el registro: hasta 4 fotos y 1 vídeo de 30 s, máximo 20 MB por archivo | A05, A06 |

## Pantallas

| Código | Pantalla | Archivo |
|--------|----------|---------|
| A01 | Inicio de sesión | `lib/screens/auth/login_screen.dart` |
| A02 | Registro | `lib/screens/auth/register_screen.dart` |
| A03 | Calendario | `lib/screens/calendar/calendar_screen.dart` |
| A04 | Crear / editar sesión | `lib/screens/sessions/session_form_screen.dart` |
| A05 | Detalle de sesión | `lib/screens/sessions/session_detail_screen.dart` |
| A06 | Registrar entrenamiento | `lib/screens/sessions/report_form_screen.dart` |
| A07 | Lista de alumnos | `lib/screens/students/students_screen.dart` |
| A08 | Crear / editar alumno | `lib/screens/students/student_form_screen.dart` |
| A09 | Ficha del alumno | `lib/screens/students/student_detail_screen.dart` |
| A10 | Perfil del entrenador | `lib/screens/profile/profile_screen.dart` |

## Tecnología

- **Flutter / Dart**, Material 3 con tema propio (`lib/theme/`): paleta Verde profundo, Lima, Arcilla, Marfil y Grafito;
  tipografías Barlow y Barlow Condensed incluidas en `assets/google_fonts/` (funcionan sin conexión).
- **Supabase** como servidor externo: Auth (`/auth/v1`), API REST de PostgREST (`/rest/v1`) y Storage (`/storage/v1`)
  para las fotos y los vídeos, llamados con `http`.
- `provider` para el estado compartido, `table_calendar`, `flutter_secure_storage` para el token,
  `shared_preferences` para el idioma y los recordatorios, `intl` y `flutter_localizations` para los textos y las fechas,
  `flutter_local_notifications` para los recordatorios, `image_picker` para fotos y vídeos, `video_player` para reproducirlos y `share_plus` para compartir.

```
lib/
  config.dart        URL y clave de Supabase (--dart-define)
  models/            Coach, Student, Session, SessionReport y códigos neutros (codes.dart)
  services/          Cliente HTTP, autenticación y servicios E01–E19
  providers/         Sesión, idioma, calendario y lista de alumnos
  screens/           Una carpeta por grupo de pantallas (A01–A10)
  widgets/           «La última vez», selector de valoración, estados vacíos, logotipo…
  theme/             Colores y ThemeData
  l10n/              Textos: app_es.arb y app_en.arb
  utils/             Formatos de fecha, traducción de códigos, validaciones y diálogos
supabase/schema.sql  Tablas, seguridad por filas, vista student_overview, función complete_session y buckets
tool/mock_supabase.dart  Servidor local que imita a Supabase para desarrollar sin conexión
```

## Puesta en marcha con Supabase

1. Crea un proyecto gratuito en [supabase.com](https://supabase.com).
2. En **SQL Editor**, pega y ejecuta `supabase/schema.sql`. Se puede volver a ejecutar para actualizar un proyecto que ya existe.
3. En **Authentication → Sign In / Providers → Email**, desactiva *Confirm email* para entrar justo después de
   registrarse. Si la dejas activada, la app pide confirmar el correo antes de iniciar sesión.
4. En **Project Settings → API** copia la *Project URL* y la clave *anon public*.
5. Ejecuta la app:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJ...
```

También se pueden guardar en `supabase.env.json` (no se sube a git):

```json
{ "SUPABASE_URL": "https://xxxx.supabase.co", "SUPABASE_ANON_KEY": "eyJ..." }
```

```bash
dart run tool/seed_supabase.dart                              # crea demo@trazo.app / trazo1234 con datos de ejemplo
flutter run --dart-define-from-file=supabase.env.json         # app contra Supabase
flutter build apk --debug --dart-define-from-file=supabase.env.json
```

`--reset` vuelve a crear los datos de ejemplo y `--date=AAAA-MM-DD` los coloca alrededor de otro día. El script usa solo la clave pública y la API REST, así que respeta RLS.

## Desarrollo sin conexión (servidor local)

Sin `--dart-define`, la app se conecta a `tool/mock_supabase.dart`, que responde con el mismo formato que Supabase
y aplica las mismas reglas: datos por entrenador, sin solapamientos y registro atómico.

```bash
dart run tool/mock_supabase.dart --seed
flutter run
```

Con `--seed` se crea el entrenador de ejemplo **demo@trazo.app / trazo1234** con cinco alumnos activos,
uno archivado, historial y sesiones de esta semana. Los datos se pierden al cerrar el servidor.
`--token-ttl=60` hace que el token caduque al minuto para probar la renovación automática.
En el emulador de Android, la app usa `10.0.2.2` para llegar al ordenador.

También funciona en el navegador:

```bash
flutter build web
python3 -m http.server 8080 --directory build/web   # abre http://localhost:8080
```

## Pruebas

```bash
flutter test                                           # modelos, servicios y widgets
dart run tool/mock_supabase.dart --seed                # en otra terminal
flutter test integration_test/app_flow_test.dart -d <dispositivo>   # recorrido completo en inglés y español
```

## Entrega

```bash
flutter build apk --debug --dart-define-from-file=supabase.env.json
```

El APK queda en `build/app/outputs/flutter-apk/app-debug.apk` y se conecta al proyecto Supabase.
Usuario de prueba con datos: **demo@trazo.app / trazo1234**.
