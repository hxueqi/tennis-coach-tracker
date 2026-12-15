// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Trazo';

  @override
  String get tagline => 'Traza el progreso de cada alumno';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get back => 'Volver';

  @override
  String get retry => 'Reintentar';

  @override
  String get optional => 'opcional';

  @override
  String get discardTitle => '¿Descartar los cambios?';

  @override
  String get discardBody => 'Los cambios que no hayas guardado se perderán.';

  @override
  String get discard => 'Descartar';

  @override
  String get keepEditing => 'Seguir editando';

  @override
  String get errorNetwork =>
      'No hay conexión con el servidor. Comprueba tu red e inténtalo de nuevo.';

  @override
  String get errorGeneric => 'Algo ha fallado. Inténtalo de nuevo.';

  @override
  String get errorSessionExpired =>
      'Tu sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get errorRequired => 'Campo obligatorio';

  @override
  String get errorEmail => 'Introduce un correo válido';

  @override
  String get errorPhone => 'Introduce un teléfono válido';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navStudents => 'Alumnos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get loginButton => 'Entrar';

  @override
  String get noAccount => '¿No tienes cuenta?';

  @override
  String get createAccountLink => 'Crear cuenta';

  @override
  String get errorInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirma tu correo antes de iniciar sesión.';

  @override
  String get registerTitle => 'Crear cuenta';

  @override
  String get fullNameLabel => 'Nombre completo';

  @override
  String get passwordMinLabel => 'Contraseña (mín. 8 caracteres)';

  @override
  String get repeatPasswordLabel => 'Repetir contraseña';

  @override
  String get errorPasswordShort => 'Mínimo 8 caracteres';

  @override
  String get errorPasswordMatch => 'Las contraseñas no coinciden';

  @override
  String get registerButton => 'Crear cuenta';

  @override
  String get haveAccount => '¿Ya tienes cuenta?';

  @override
  String get loginLink => 'Inicia sesión';

  @override
  String get errorEmailTaken => 'Ya existe una cuenta con este correo.';

  @override
  String get errorWeakPassword => 'La contraseña es demasiado débil.';

  @override
  String get registerCheckEmail =>
      'Cuenta creada. Revisa tu correo para confirmarla y después inicia sesión.';

  @override
  String get viewMonth => 'Mes';

  @override
  String get viewWeek => 'Sem.';

  @override
  String sessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
      zero: 'Sin sesiones',
    );
    return '$_temp0';
  }

  @override
  String get noSessionsDay => 'No hay sesiones este día';

  @override
  String get noSessionsDayHint => 'Pulsa + para programar una.';

  @override
  String get newSession => 'Nueva sesión';

  @override
  String get today => 'Hoy';

  @override
  String get statusScheduled => 'Prevista';

  @override
  String get statusCompleted => 'Completada';

  @override
  String get statusCancelled => 'Cancelada';

  @override
  String get statusNoShow => 'No presentado';

  @override
  String get sessionNewTitle => 'Nueva sesión';

  @override
  String get sessionEditTitle => 'Editar sesión';

  @override
  String get studentLabel => 'Alumno';

  @override
  String get selectStudent => 'Elige un alumno';

  @override
  String get searchStudent => 'Buscar alumno…';

  @override
  String get dateLabel => 'Fecha';

  @override
  String get timeLabel => 'Hora';

  @override
  String get durationLabel => 'Duración';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get locationLabel => 'Pista o lugar';

  @override
  String get plannedGoalLabel => 'Objetivo previsto';

  @override
  String get saveSession => 'Guardar sesión';

  @override
  String get overlapTitle => 'Horario ocupado';

  @override
  String get overlapBody =>
      'Ya tienes otra sesión prevista que se solapa con este horario. Cambia la hora o la duración.';

  @override
  String get sessionCreated => 'Sesión creada';

  @override
  String get sessionUpdated => 'Sesión actualizada';

  @override
  String get noActiveStudents => 'Todavía no tienes alumnos activos.';

  @override
  String get sessionTitle => 'Sesión';

  @override
  String get markNoShow => 'No presentado';

  @override
  String get cancelSession => 'Cancelar sesión';

  @override
  String get confirmNoShowTitle => '¿Marcar como no presentado?';

  @override
  String get confirmNoShowBody =>
      'La sesión quedará registrada como no presentado.';

  @override
  String get confirmCancelTitle => '¿Cancelar esta sesión?';

  @override
  String get confirmCancelBody =>
      'La sesión quedará cancelada y dejará libre el horario.';

  @override
  String get sessionCancelled => 'Sesión cancelada';

  @override
  String get sessionMarkedNoShow => 'Sesión marcada como no presentado';

  @override
  String get lastTime => 'La última vez';

  @override
  String get lastTimeEmpty =>
      'Es la primera sesión con este alumno: todavía no hay entrenamientos registrados.';

  @override
  String get forToday => 'Para hoy';

  @override
  String get forNextTime => 'Para la próxima';

  @override
  String get notesLabel => 'Notas';

  @override
  String get logTraining => 'Registrar entrenamiento';

  @override
  String get editReport => 'Editar registro';

  @override
  String get editSession => 'Editar sesión';

  @override
  String get logAvailableLater =>
      'Podrás registrar el entrenamiento cuando empiece la sesión.';

  @override
  String get reportSection => 'Registro de la sesión';

  @override
  String get effortLabel => 'Esfuerzo';

  @override
  String effortValue(int value) {
    return 'Esfuerzo $value/5';
  }

  @override
  String get drillsLabel => 'Ejercicios';

  @override
  String get noGoal => 'Sin objetivo definido';

  @override
  String reportTitle(String name) {
    return 'Registrar · $name';
  }

  @override
  String get focusAreasLabel => 'Áreas trabajadas';

  @override
  String get errorFocusAreas => 'Elige al menos un área';

  @override
  String get drillsDoneLabel => 'Ejercicios realizados';

  @override
  String get ratingsLabel => 'Valoración por área';

  @override
  String get ratingsHint => 'Elige las áreas trabajadas para valorarlas.';

  @override
  String get effortGeneral => 'Esfuerzo general';

  @override
  String get coachNotesLabel => 'Notas del entrenador';

  @override
  String get nextGoalsLabel => 'Para la próxima sesión';

  @override
  String get saveReport => 'Guardar registro';

  @override
  String get reportSaved => 'Entrenamiento registrado';

  @override
  String get reportUpdated => 'Registro actualizado';

  @override
  String get errorSessionNotAvailable =>
      'Esta sesión ya no se puede registrar.';

  @override
  String ratingOf(String area, int value) {
    return '$area: $value de 5';
  }

  @override
  String get areaForehand => 'Derecha';

  @override
  String get areaBackhand => 'Revés';

  @override
  String get areaServe => 'Saque';

  @override
  String get areaVolley => 'Volea';

  @override
  String get areaReturn => 'Resto';

  @override
  String get areaFootwork => 'Juego de pies';

  @override
  String get areaTactics => 'Táctica';

  @override
  String get areaFitness => 'Físico';

  @override
  String get studentsTitle => 'Alumnos';

  @override
  String get searchStudents => 'Buscar alumno…';

  @override
  String get filterActive => 'Activos';

  @override
  String get filterArchived => 'Archivados';

  @override
  String lastSessionOn(String date) {
    return 'Última: $date';
  }

  @override
  String nextSessionOn(String date) {
    return 'Próxima: $date';
  }

  @override
  String get noLastSession => 'Sin entrenamientos';

  @override
  String get noNextSession => 'Sin próxima';

  @override
  String get noStudents => 'Todavía no tienes alumnos';

  @override
  String get noStudentsHint => 'Pulsa + para añadir el primero.';

  @override
  String get noArchivedStudents => 'No hay alumnos archivados';

  @override
  String get noSearchResults => 'Ningún alumno coincide con la búsqueda';

  @override
  String get addStudent => 'Añadir alumno';

  @override
  String get levelBeginner => 'Iniciación';

  @override
  String get levelIntermediate => 'Intermedio';

  @override
  String get levelAdvanced => 'Avanzado';

  @override
  String get levelCompetition => 'Competición';

  @override
  String get studentNewTitle => 'Nuevo alumno';

  @override
  String get studentEditTitle => 'Editar alumno';

  @override
  String get firstNameLabel => 'Nombre';

  @override
  String get lastNameLabel => 'Apellidos';

  @override
  String get phoneLabel => 'Teléfono';

  @override
  String get birthDateLabel => 'Nacimiento';

  @override
  String get levelLabel => 'Nivel';

  @override
  String get dominantHandLabel => 'Mano dominante';

  @override
  String get handRight => 'Diestro';

  @override
  String get handLeft => 'Zurdo';

  @override
  String get backhandLabel => 'Revés';

  @override
  String get backhandOne => 'Una mano';

  @override
  String get backhandTwo => 'Dos manos';

  @override
  String get backhandOneLong => 'Revés a una mano';

  @override
  String get backhandTwoLong => 'Revés a dos manos';

  @override
  String get goalsLabel => 'Objetivos';

  @override
  String get saveStudent => 'Guardar alumno';

  @override
  String get studentCreated => 'Alumno añadido';

  @override
  String get studentUpdated => 'Alumno actualizado';

  @override
  String get nextSessionLabel => 'Próxima sesión';

  @override
  String get noUpcoming => 'Sin sesiones previstas';

  @override
  String get historyLabel => 'Historial';

  @override
  String get historyEmpty => 'Aún no hay entrenamientos completados.';

  @override
  String get scheduleSession => 'Programar sesión';

  @override
  String get editStudent => 'Editar alumno';

  @override
  String get archiveStudent => 'Archivar alumno';

  @override
  String get reactivateStudent => 'Reactivar alumno';

  @override
  String confirmArchiveTitle(String name) {
    return '¿Archivar a $name?';
  }

  @override
  String get confirmArchiveBody =>
      'Dejará de aparecer en la lista de activos. Su historial se conserva y podrás reactivarlo.';

  @override
  String confirmReactivateTitle(String name) {
    return '¿Reactivar a $name?';
  }

  @override
  String get studentArchived => 'Alumno archivado';

  @override
  String get studentReactivated => 'Alumno reactivado';

  @override
  String get archivedBadge => 'Archivado';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get clubLabel => 'Club o centro';

  @override
  String get saveChanges => 'Guardar cambios';

  @override
  String get profileSaved => 'Perfil actualizado';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get confirmLogoutTitle => '¿Cerrar sesión?';

  @override
  String get confirmLogoutBody =>
      'Tendrás que volver a introducir tu correo y contraseña.';

  @override
  String get languageLabel => 'Idioma de la app';

  @override
  String get languageAuto => 'Automático';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get done => 'Aceptar';

  @override
  String availabilityTitle(String day) {
    return 'Tu agenda · $day';
  }

  @override
  String get dayFree => 'Día libre: no tienes otras sesiones.';

  @override
  String freeTimesLabel(int minutes) {
    return 'Horas libres para $minutes min';
  }

  @override
  String get noFreeTimes =>
      'No quedan horas libres para esta duración. Prueba otro día o una duración más corta.';

  @override
  String slotConflict(String name, String range) {
    return 'Coincide con $name ($range). Elige una hora libre.';
  }

  @override
  String get remindersTitle => 'Recordatorios';

  @override
  String get remindersSwitch => 'Avisar antes de cada sesión';

  @override
  String get remindersSwitchHint =>
      'Con lo que toca trabajar según «La última vez»';

  @override
  String get remindersLead => 'Cuánto antes';

  @override
  String get oneHour => '1 hora';

  @override
  String get remindersDenied =>
      'Trazo no tiene permiso para avisarte. Actívalo en los ajustes del teléfono.';

  @override
  String get remindersUnavailable =>
      'Los recordatorios funcionan en la app de Android e iOS, no en el navegador.';

  @override
  String reminderTitle(String name, String time) {
    return '$name · $time';
  }

  @override
  String reminderTitlePlace(String name, String time, String place) {
    return '$name · $time en $place';
  }

  @override
  String reminderBodyGoal(String goal) {
    return 'Para hoy: $goal';
  }

  @override
  String reminderBodyPlanned(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String get reminderBodyEmpty => 'Toca para preparar la sesión.';

  @override
  String get reminderChannel => 'Recordatorios de sesiones';

  @override
  String get photoAdd => 'Añadir foto';

  @override
  String get photoChange => 'Cambiar foto';

  @override
  String get photoCamera => 'Hacer una foto';

  @override
  String get photoGallery => 'Elegir de la galería';

  @override
  String get photoRemove => 'Quitar foto';

  @override
  String get photoUploadFailed =>
      'El alumno se ha guardado, pero no se pudo subir la foto.';

  @override
  String get photoPickFailed => 'No se pudo abrir la foto.';

  @override
  String get shareReport => 'Enviar resumen al alumno';

  @override
  String shareReportTitle(String name) {
    return 'Resumen para $name';
  }

  @override
  String get shareReportHint =>
      'Revisa el texto antes de enviarlo: puedes quitar lo que sea solo para ti.';

  @override
  String get shareCopy => 'Copiar';

  @override
  String get shareCopied => 'Mensaje copiado';

  @override
  String get shareSend => 'Compartir';

  @override
  String get shareReportSubject => 'Resumen de la clase';

  @override
  String reportMsgGreeting(String name, String date) {
    return 'Hola $name, este es el resumen de la clase del $date:';
  }

  @override
  String get reportMsgClosing => '¡Buen trabajo y hasta la próxima!';

  @override
  String get shareDoneEditing => 'Listo';

  @override
  String get mediaSection => 'Fotos y vídeos';

  @override
  String mediaLimitsHint(int photos, int videos, int seconds, int mb) {
    return 'Hasta $photos fotos y $videos vídeo de $seconds s ($mb MB como máximo).';
  }

  @override
  String get mediaAdd => 'Añadir';

  @override
  String get mediaTakePhoto => 'Hacer una foto';

  @override
  String get mediaChoosePhoto => 'Elegir una foto de la galería';

  @override
  String mediaRecordVideo(int seconds) {
    return 'Grabar un vídeo ($seconds s)';
  }

  @override
  String get mediaChooseVideo => 'Elegir un vídeo de la galería';

  @override
  String mediaTooManyPhotos(int max) {
    return 'Ya hay $max fotos en este registro.';
  }

  @override
  String mediaTooManyVideos(int max) {
    return 'Solo se puede añadir $max vídeo por registro.';
  }

  @override
  String mediaTooBig(String size, int max) {
    return 'El archivo pesa $size MB y el máximo es $max MB.';
  }

  @override
  String get mediaPickFailed => 'No se pudo abrir el archivo.';

  @override
  String get mediaUploadFailed =>
      'No se pudieron subir las fotos o los vídeos. Inténtalo de nuevo.';

  @override
  String get mediaRemove => 'Quitar';

  @override
  String get mediaLoadFailed => 'No se pudo cargar.';

  @override
  String get mediaVideo => 'Vídeo';
}
