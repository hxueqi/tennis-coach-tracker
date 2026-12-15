import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appName.
  ///
  /// In es, this message translates to:
  /// **'Trazo'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In es, this message translates to:
  /// **'Traza el progreso de cada alumno'**
  String get tagline;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @back.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @optional.
  ///
  /// In es, this message translates to:
  /// **'opcional'**
  String get optional;

  /// No description provided for @discardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar los cambios?'**
  String get discardTitle;

  /// No description provided for @discardBody.
  ///
  /// In es, this message translates to:
  /// **'Los cambios que no hayas guardado se perderán.'**
  String get discardBody;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get keepEditing;

  /// No description provided for @errorNetwork.
  ///
  /// In es, this message translates to:
  /// **'No hay conexión con el servidor. Comprueba tu red e inténtalo de nuevo.'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Algo ha fallado. Inténtalo de nuevo.'**
  String get errorGeneric;

  /// No description provided for @errorSessionExpired.
  ///
  /// In es, this message translates to:
  /// **'Tu sesión ha caducado. Vuelve a iniciar sesión.'**
  String get errorSessionExpired;

  /// No description provided for @errorRequired.
  ///
  /// In es, this message translates to:
  /// **'Campo obligatorio'**
  String get errorRequired;

  /// No description provided for @errorEmail.
  ///
  /// In es, this message translates to:
  /// **'Introduce un correo válido'**
  String get errorEmail;

  /// No description provided for @errorPhone.
  ///
  /// In es, this message translates to:
  /// **'Introduce un teléfono válido'**
  String get errorPhone;

  /// No description provided for @navCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get navCalendar;

  /// No description provided for @navStudents.
  ///
  /// In es, this message translates to:
  /// **'Alumnos'**
  String get navStudents;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get hidePassword;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get loginButton;

  /// No description provided for @noAccount.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta?'**
  String get noAccount;

  /// No description provided for @createAccountLink.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccountLink;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Confirma tu correo antes de iniciar sesión.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @registerTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get registerTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get fullNameLabel;

  /// No description provided for @passwordMinLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña (mín. 8 caracteres)'**
  String get passwordMinLabel;

  /// No description provided for @repeatPasswordLabel.
  ///
  /// In es, this message translates to:
  /// **'Repetir contraseña'**
  String get repeatPasswordLabel;

  /// No description provided for @errorPasswordShort.
  ///
  /// In es, this message translates to:
  /// **'Mínimo 8 caracteres'**
  String get errorPasswordShort;

  /// No description provided for @errorPasswordMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get errorPasswordMatch;

  /// No description provided for @registerButton.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get registerButton;

  /// No description provided for @haveAccount.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta?'**
  String get haveAccount;

  /// No description provided for @loginLink.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión'**
  String get loginLink;

  /// No description provided for @errorEmailTaken.
  ///
  /// In es, this message translates to:
  /// **'Ya existe una cuenta con este correo.'**
  String get errorEmailTaken;

  /// No description provided for @errorWeakPassword.
  ///
  /// In es, this message translates to:
  /// **'La contraseña es demasiado débil.'**
  String get errorWeakPassword;

  /// No description provided for @registerCheckEmail.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada. Revisa tu correo para confirmarla y después inicia sesión.'**
  String get registerCheckEmail;

  /// No description provided for @viewMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get viewMonth;

  /// No description provided for @viewWeek.
  ///
  /// In es, this message translates to:
  /// **'Sem.'**
  String get viewWeek;

  /// No description provided for @sessionCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin sesiones} =1{1 sesión} other{{count} sesiones}}'**
  String sessionCount(int count);

  /// No description provided for @noSessionsDay.
  ///
  /// In es, this message translates to:
  /// **'No hay sesiones este día'**
  String get noSessionsDay;

  /// No description provided for @noSessionsDayHint.
  ///
  /// In es, this message translates to:
  /// **'Pulsa + para programar una.'**
  String get noSessionsDayHint;

  /// No description provided for @newSession.
  ///
  /// In es, this message translates to:
  /// **'Nueva sesión'**
  String get newSession;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @statusScheduled.
  ///
  /// In es, this message translates to:
  /// **'Prevista'**
  String get statusScheduled;

  /// No description provided for @statusCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completada'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In es, this message translates to:
  /// **'Cancelada'**
  String get statusCancelled;

  /// No description provided for @statusNoShow.
  ///
  /// In es, this message translates to:
  /// **'No presentado'**
  String get statusNoShow;

  /// No description provided for @sessionNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva sesión'**
  String get sessionNewTitle;

  /// No description provided for @sessionEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar sesión'**
  String get sessionEditTitle;

  /// No description provided for @studentLabel.
  ///
  /// In es, this message translates to:
  /// **'Alumno'**
  String get studentLabel;

  /// No description provided for @selectStudent.
  ///
  /// In es, this message translates to:
  /// **'Elige un alumno'**
  String get selectStudent;

  /// No description provided for @searchStudent.
  ///
  /// In es, this message translates to:
  /// **'Buscar alumno…'**
  String get searchStudent;

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get timeLabel;

  /// No description provided for @durationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get durationLabel;

  /// No description provided for @minutes.
  ///
  /// In es, this message translates to:
  /// **'{count} min'**
  String minutes(int count);

  /// No description provided for @locationLabel.
  ///
  /// In es, this message translates to:
  /// **'Pista o lugar'**
  String get locationLabel;

  /// No description provided for @plannedGoalLabel.
  ///
  /// In es, this message translates to:
  /// **'Objetivo previsto'**
  String get plannedGoalLabel;

  /// No description provided for @saveSession.
  ///
  /// In es, this message translates to:
  /// **'Guardar sesión'**
  String get saveSession;

  /// No description provided for @overlapTitle.
  ///
  /// In es, this message translates to:
  /// **'Horario ocupado'**
  String get overlapTitle;

  /// No description provided for @overlapBody.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes otra sesión prevista que se solapa con este horario. Cambia la hora o la duración.'**
  String get overlapBody;

  /// No description provided for @sessionCreated.
  ///
  /// In es, this message translates to:
  /// **'Sesión creada'**
  String get sessionCreated;

  /// No description provided for @sessionUpdated.
  ///
  /// In es, this message translates to:
  /// **'Sesión actualizada'**
  String get sessionUpdated;

  /// No description provided for @noActiveStudents.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes alumnos activos.'**
  String get noActiveStudents;

  /// No description provided for @sessionTitle.
  ///
  /// In es, this message translates to:
  /// **'Sesión'**
  String get sessionTitle;

  /// No description provided for @markNoShow.
  ///
  /// In es, this message translates to:
  /// **'No presentado'**
  String get markNoShow;

  /// No description provided for @cancelSession.
  ///
  /// In es, this message translates to:
  /// **'Cancelar sesión'**
  String get cancelSession;

  /// No description provided for @confirmNoShowTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Marcar como no presentado?'**
  String get confirmNoShowTitle;

  /// No description provided for @confirmNoShowBody.
  ///
  /// In es, this message translates to:
  /// **'La sesión quedará registrada como no presentado.'**
  String get confirmNoShowBody;

  /// No description provided for @confirmCancelTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta sesión?'**
  String get confirmCancelTitle;

  /// No description provided for @confirmCancelBody.
  ///
  /// In es, this message translates to:
  /// **'La sesión quedará cancelada y dejará libre el horario.'**
  String get confirmCancelBody;

  /// No description provided for @sessionCancelled.
  ///
  /// In es, this message translates to:
  /// **'Sesión cancelada'**
  String get sessionCancelled;

  /// No description provided for @sessionMarkedNoShow.
  ///
  /// In es, this message translates to:
  /// **'Sesión marcada como no presentado'**
  String get sessionMarkedNoShow;

  /// No description provided for @lastTime.
  ///
  /// In es, this message translates to:
  /// **'La última vez'**
  String get lastTime;

  /// No description provided for @lastTimeEmpty.
  ///
  /// In es, this message translates to:
  /// **'Es la primera sesión con este alumno: todavía no hay entrenamientos registrados.'**
  String get lastTimeEmpty;

  /// No description provided for @forToday.
  ///
  /// In es, this message translates to:
  /// **'Para hoy'**
  String get forToday;

  /// No description provided for @forNextTime.
  ///
  /// In es, this message translates to:
  /// **'Para la próxima'**
  String get forNextTime;

  /// No description provided for @notesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notesLabel;

  /// No description provided for @logTraining.
  ///
  /// In es, this message translates to:
  /// **'Registrar entrenamiento'**
  String get logTraining;

  /// No description provided for @editReport.
  ///
  /// In es, this message translates to:
  /// **'Editar registro'**
  String get editReport;

  /// No description provided for @editSession.
  ///
  /// In es, this message translates to:
  /// **'Editar sesión'**
  String get editSession;

  /// No description provided for @logAvailableLater.
  ///
  /// In es, this message translates to:
  /// **'Podrás registrar el entrenamiento cuando empiece la sesión.'**
  String get logAvailableLater;

  /// No description provided for @reportSection.
  ///
  /// In es, this message translates to:
  /// **'Registro de la sesión'**
  String get reportSection;

  /// No description provided for @effortLabel.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo'**
  String get effortLabel;

  /// No description provided for @effortValue.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo {value}/5'**
  String effortValue(int value);

  /// No description provided for @drillsLabel.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get drillsLabel;

  /// No description provided for @noGoal.
  ///
  /// In es, this message translates to:
  /// **'Sin objetivo definido'**
  String get noGoal;

  /// No description provided for @reportTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar · {name}'**
  String reportTitle(String name);

  /// No description provided for @focusAreasLabel.
  ///
  /// In es, this message translates to:
  /// **'Áreas trabajadas'**
  String get focusAreasLabel;

  /// No description provided for @errorFocusAreas.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un área'**
  String get errorFocusAreas;

  /// No description provided for @drillsDoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios realizados'**
  String get drillsDoneLabel;

  /// No description provided for @ratingsLabel.
  ///
  /// In es, this message translates to:
  /// **'Valoración por área'**
  String get ratingsLabel;

  /// No description provided for @ratingsHint.
  ///
  /// In es, this message translates to:
  /// **'Elige las áreas trabajadas para valorarlas.'**
  String get ratingsHint;

  /// No description provided for @effortGeneral.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo general'**
  String get effortGeneral;

  /// No description provided for @coachNotesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas del entrenador'**
  String get coachNotesLabel;

  /// No description provided for @nextGoalsLabel.
  ///
  /// In es, this message translates to:
  /// **'Para la próxima sesión'**
  String get nextGoalsLabel;

  /// No description provided for @saveReport.
  ///
  /// In es, this message translates to:
  /// **'Guardar registro'**
  String get saveReport;

  /// No description provided for @reportSaved.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento registrado'**
  String get reportSaved;

  /// No description provided for @reportUpdated.
  ///
  /// In es, this message translates to:
  /// **'Registro actualizado'**
  String get reportUpdated;

  /// No description provided for @errorSessionNotAvailable.
  ///
  /// In es, this message translates to:
  /// **'Esta sesión ya no se puede registrar.'**
  String get errorSessionNotAvailable;

  /// No description provided for @ratingOf.
  ///
  /// In es, this message translates to:
  /// **'{area}: {value} de 5'**
  String ratingOf(String area, int value);

  /// No description provided for @areaForehand.
  ///
  /// In es, this message translates to:
  /// **'Derecha'**
  String get areaForehand;

  /// No description provided for @areaBackhand.
  ///
  /// In es, this message translates to:
  /// **'Revés'**
  String get areaBackhand;

  /// No description provided for @areaServe.
  ///
  /// In es, this message translates to:
  /// **'Saque'**
  String get areaServe;

  /// No description provided for @areaVolley.
  ///
  /// In es, this message translates to:
  /// **'Volea'**
  String get areaVolley;

  /// No description provided for @areaReturn.
  ///
  /// In es, this message translates to:
  /// **'Resto'**
  String get areaReturn;

  /// No description provided for @areaFootwork.
  ///
  /// In es, this message translates to:
  /// **'Juego de pies'**
  String get areaFootwork;

  /// No description provided for @areaTactics.
  ///
  /// In es, this message translates to:
  /// **'Táctica'**
  String get areaTactics;

  /// No description provided for @areaFitness.
  ///
  /// In es, this message translates to:
  /// **'Físico'**
  String get areaFitness;

  /// No description provided for @studentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Alumnos'**
  String get studentsTitle;

  /// No description provided for @searchStudents.
  ///
  /// In es, this message translates to:
  /// **'Buscar alumno…'**
  String get searchStudents;

  /// No description provided for @filterActive.
  ///
  /// In es, this message translates to:
  /// **'Activos'**
  String get filterActive;

  /// No description provided for @filterArchived.
  ///
  /// In es, this message translates to:
  /// **'Archivados'**
  String get filterArchived;

  /// No description provided for @lastSessionOn.
  ///
  /// In es, this message translates to:
  /// **'Última: {date}'**
  String lastSessionOn(String date);

  /// No description provided for @nextSessionOn.
  ///
  /// In es, this message translates to:
  /// **'Próxima: {date}'**
  String nextSessionOn(String date);

  /// No description provided for @noLastSession.
  ///
  /// In es, this message translates to:
  /// **'Sin entrenamientos'**
  String get noLastSession;

  /// No description provided for @noNextSession.
  ///
  /// In es, this message translates to:
  /// **'Sin próxima'**
  String get noNextSession;

  /// No description provided for @noStudents.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes alumnos'**
  String get noStudents;

  /// No description provided for @noStudentsHint.
  ///
  /// In es, this message translates to:
  /// **'Pulsa + para añadir el primero.'**
  String get noStudentsHint;

  /// No description provided for @noArchivedStudents.
  ///
  /// In es, this message translates to:
  /// **'No hay alumnos archivados'**
  String get noArchivedStudents;

  /// No description provided for @noSearchResults.
  ///
  /// In es, this message translates to:
  /// **'Ningún alumno coincide con la búsqueda'**
  String get noSearchResults;

  /// No description provided for @addStudent.
  ///
  /// In es, this message translates to:
  /// **'Añadir alumno'**
  String get addStudent;

  /// No description provided for @levelBeginner.
  ///
  /// In es, this message translates to:
  /// **'Iniciación'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get levelAdvanced;

  /// No description provided for @levelCompetition.
  ///
  /// In es, this message translates to:
  /// **'Competición'**
  String get levelCompetition;

  /// No description provided for @studentNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo alumno'**
  String get studentNewTitle;

  /// No description provided for @studentEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar alumno'**
  String get studentEditTitle;

  /// No description provided for @firstNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Apellidos'**
  String get lastNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get phoneLabel;

  /// No description provided for @birthDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Nacimiento'**
  String get birthDateLabel;

  /// No description provided for @levelLabel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get levelLabel;

  /// No description provided for @dominantHandLabel.
  ///
  /// In es, this message translates to:
  /// **'Mano dominante'**
  String get dominantHandLabel;

  /// No description provided for @handRight.
  ///
  /// In es, this message translates to:
  /// **'Diestro'**
  String get handRight;

  /// No description provided for @handLeft.
  ///
  /// In es, this message translates to:
  /// **'Zurdo'**
  String get handLeft;

  /// No description provided for @backhandLabel.
  ///
  /// In es, this message translates to:
  /// **'Revés'**
  String get backhandLabel;

  /// No description provided for @backhandOne.
  ///
  /// In es, this message translates to:
  /// **'Una mano'**
  String get backhandOne;

  /// No description provided for @backhandTwo.
  ///
  /// In es, this message translates to:
  /// **'Dos manos'**
  String get backhandTwo;

  /// No description provided for @backhandOneLong.
  ///
  /// In es, this message translates to:
  /// **'Revés a una mano'**
  String get backhandOneLong;

  /// No description provided for @backhandTwoLong.
  ///
  /// In es, this message translates to:
  /// **'Revés a dos manos'**
  String get backhandTwoLong;

  /// No description provided for @goalsLabel.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get goalsLabel;

  /// No description provided for @saveStudent.
  ///
  /// In es, this message translates to:
  /// **'Guardar alumno'**
  String get saveStudent;

  /// No description provided for @studentCreated.
  ///
  /// In es, this message translates to:
  /// **'Alumno añadido'**
  String get studentCreated;

  /// No description provided for @studentUpdated.
  ///
  /// In es, this message translates to:
  /// **'Alumno actualizado'**
  String get studentUpdated;

  /// No description provided for @nextSessionLabel.
  ///
  /// In es, this message translates to:
  /// **'Próxima sesión'**
  String get nextSessionLabel;

  /// No description provided for @noUpcoming.
  ///
  /// In es, this message translates to:
  /// **'Sin sesiones previstas'**
  String get noUpcoming;

  /// No description provided for @historyLabel.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get historyLabel;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay entrenamientos completados.'**
  String get historyEmpty;

  /// No description provided for @scheduleSession.
  ///
  /// In es, this message translates to:
  /// **'Programar sesión'**
  String get scheduleSession;

  /// No description provided for @editStudent.
  ///
  /// In es, this message translates to:
  /// **'Editar alumno'**
  String get editStudent;

  /// No description provided for @archiveStudent.
  ///
  /// In es, this message translates to:
  /// **'Archivar alumno'**
  String get archiveStudent;

  /// No description provided for @reactivateStudent.
  ///
  /// In es, this message translates to:
  /// **'Reactivar alumno'**
  String get reactivateStudent;

  /// No description provided for @confirmArchiveTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Archivar a {name}?'**
  String confirmArchiveTitle(String name);

  /// No description provided for @confirmArchiveBody.
  ///
  /// In es, this message translates to:
  /// **'Dejará de aparecer en la lista de activos. Su historial se conserva y podrás reactivarlo.'**
  String get confirmArchiveBody;

  /// No description provided for @confirmReactivateTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Reactivar a {name}?'**
  String confirmReactivateTitle(String name);

  /// No description provided for @studentArchived.
  ///
  /// In es, this message translates to:
  /// **'Alumno archivado'**
  String get studentArchived;

  /// No description provided for @studentReactivated.
  ///
  /// In es, this message translates to:
  /// **'Alumno reactivado'**
  String get studentReactivated;

  /// No description provided for @archivedBadge.
  ///
  /// In es, this message translates to:
  /// **'Archivado'**
  String get archivedBadge;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @clubLabel.
  ///
  /// In es, this message translates to:
  /// **'Club o centro'**
  String get clubLabel;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In es, this message translates to:
  /// **'Perfil actualizado'**
  String get profileSaved;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @confirmLogoutTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cerrar sesión?'**
  String get confirmLogoutTitle;

  /// No description provided for @confirmLogoutBody.
  ///
  /// In es, this message translates to:
  /// **'Tendrás que volver a introducir tu correo y contraseña.'**
  String get confirmLogoutBody;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la app'**
  String get languageLabel;

  /// No description provided for @languageAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get languageAuto;

  /// No description provided for @languageEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get done;

  /// No description provided for @availabilityTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu agenda · {day}'**
  String availabilityTitle(String day);

  /// No description provided for @dayFree.
  ///
  /// In es, this message translates to:
  /// **'Día libre: no tienes otras sesiones.'**
  String get dayFree;

  /// No description provided for @freeTimesLabel.
  ///
  /// In es, this message translates to:
  /// **'Horas libres para {minutes} min'**
  String freeTimesLabel(int minutes);

  /// No description provided for @noFreeTimes.
  ///
  /// In es, this message translates to:
  /// **'No quedan horas libres para esta duración. Prueba otro día o una duración más corta.'**
  String get noFreeTimes;

  /// No description provided for @slotConflict.
  ///
  /// In es, this message translates to:
  /// **'Coincide con {name} ({range}). Elige una hora libre.'**
  String slotConflict(String name, String range);

  /// No description provided for @remindersTitle.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get remindersTitle;

  /// No description provided for @remindersSwitch.
  ///
  /// In es, this message translates to:
  /// **'Avisar antes de cada sesión'**
  String get remindersSwitch;

  /// No description provided for @remindersSwitchHint.
  ///
  /// In es, this message translates to:
  /// **'Con lo que toca trabajar según «La última vez»'**
  String get remindersSwitchHint;

  /// No description provided for @remindersLead.
  ///
  /// In es, this message translates to:
  /// **'Cuánto antes'**
  String get remindersLead;

  /// No description provided for @oneHour.
  ///
  /// In es, this message translates to:
  /// **'1 hora'**
  String get oneHour;

  /// No description provided for @remindersDenied.
  ///
  /// In es, this message translates to:
  /// **'Trazo no tiene permiso para avisarte. Actívalo en los ajustes del teléfono.'**
  String get remindersDenied;

  /// No description provided for @remindersUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Los recordatorios funcionan en la app de Android e iOS, no en el navegador.'**
  String get remindersUnavailable;

  /// No description provided for @reminderTitle.
  ///
  /// In es, this message translates to:
  /// **'{name} · {time}'**
  String reminderTitle(String name, String time);

  /// No description provided for @reminderTitlePlace.
  ///
  /// In es, this message translates to:
  /// **'{name} · {time} en {place}'**
  String reminderTitlePlace(String name, String time, String place);

  /// No description provided for @reminderBodyGoal.
  ///
  /// In es, this message translates to:
  /// **'Para hoy: {goal}'**
  String reminderBodyGoal(String goal);

  /// No description provided for @reminderBodyPlanned.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {goal}'**
  String reminderBodyPlanned(String goal);

  /// No description provided for @reminderBodyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Toca para preparar la sesión.'**
  String get reminderBodyEmpty;

  /// No description provided for @reminderChannel.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios de sesiones'**
  String get reminderChannel;

  /// No description provided for @photoAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir foto'**
  String get photoAdd;

  /// No description provided for @photoChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto'**
  String get photoChange;

  /// No description provided for @photoCamera.
  ///
  /// In es, this message translates to:
  /// **'Hacer una foto'**
  String get photoCamera;

  /// No description provided for @photoGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get photoGallery;

  /// No description provided for @photoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get photoRemove;

  /// No description provided for @photoUploadFailed.
  ///
  /// In es, this message translates to:
  /// **'El alumno se ha guardado, pero no se pudo subir la foto.'**
  String get photoUploadFailed;

  /// No description provided for @photoPickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la foto.'**
  String get photoPickFailed;

  /// No description provided for @shareReport.
  ///
  /// In es, this message translates to:
  /// **'Enviar resumen al alumno'**
  String get shareReport;

  /// No description provided for @shareReportTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen para {name}'**
  String shareReportTitle(String name);

  /// No description provided for @shareReportHint.
  ///
  /// In es, this message translates to:
  /// **'Revisa el texto antes de enviarlo: puedes quitar lo que sea solo para ti.'**
  String get shareReportHint;

  /// No description provided for @shareCopy.
  ///
  /// In es, this message translates to:
  /// **'Copiar'**
  String get shareCopy;

  /// No description provided for @shareCopied.
  ///
  /// In es, this message translates to:
  /// **'Mensaje copiado'**
  String get shareCopied;

  /// No description provided for @shareSend.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get shareSend;

  /// No description provided for @shareReportSubject.
  ///
  /// In es, this message translates to:
  /// **'Resumen de la clase'**
  String get shareReportSubject;

  /// No description provided for @reportMsgGreeting.
  ///
  /// In es, this message translates to:
  /// **'Hola {name}, este es el resumen de la clase del {date}:'**
  String reportMsgGreeting(String name, String date);

  /// No description provided for @reportMsgClosing.
  ///
  /// In es, this message translates to:
  /// **'¡Buen trabajo y hasta la próxima!'**
  String get reportMsgClosing;

  /// No description provided for @shareDoneEditing.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get shareDoneEditing;

  /// No description provided for @mediaSection.
  ///
  /// In es, this message translates to:
  /// **'Fotos y vídeos'**
  String get mediaSection;

  /// No description provided for @mediaLimitsHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta {photos} fotos y {videos} vídeo de {seconds} s ({mb} MB como máximo).'**
  String mediaLimitsHint(int photos, int videos, int seconds, int mb);

  /// No description provided for @mediaAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get mediaAdd;

  /// No description provided for @mediaTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Hacer una foto'**
  String get mediaTakePhoto;

  /// No description provided for @mediaChoosePhoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir una foto de la galería'**
  String get mediaChoosePhoto;

  /// No description provided for @mediaRecordVideo.
  ///
  /// In es, this message translates to:
  /// **'Grabar un vídeo ({seconds} s)'**
  String mediaRecordVideo(int seconds);

  /// No description provided for @mediaChooseVideo.
  ///
  /// In es, this message translates to:
  /// **'Elegir un vídeo de la galería'**
  String get mediaChooseVideo;

  /// No description provided for @mediaTooManyPhotos.
  ///
  /// In es, this message translates to:
  /// **'Ya hay {max} fotos en este registro.'**
  String mediaTooManyPhotos(int max);

  /// No description provided for @mediaTooManyVideos.
  ///
  /// In es, this message translates to:
  /// **'Solo se puede añadir {max} vídeo por registro.'**
  String mediaTooManyVideos(int max);

  /// No description provided for @mediaTooBig.
  ///
  /// In es, this message translates to:
  /// **'El archivo pesa {size} MB y el máximo es {max} MB.'**
  String mediaTooBig(String size, int max);

  /// No description provided for @mediaPickFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el archivo.'**
  String get mediaPickFailed;

  /// No description provided for @mediaUploadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron subir las fotos o los vídeos. Inténtalo de nuevo.'**
  String get mediaUploadFailed;

  /// No description provided for @mediaRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get mediaRemove;

  /// No description provided for @mediaLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar.'**
  String get mediaLoadFailed;

  /// No description provided for @mediaVideo.
  ///
  /// In es, this message translates to:
  /// **'Vídeo'**
  String get mediaVideo;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
