// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Trazo';

  @override
  String get tagline => 'Trace every student\'s progress';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Retry';

  @override
  String get optional => 'optional';

  @override
  String get discardTitle => 'Discard changes?';

  @override
  String get discardBody => 'Any changes you haven\'t saved will be lost.';

  @override
  String get discard => 'Discard';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get errorNetwork =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorRequired => 'Required';

  @override
  String get errorEmail => 'Enter a valid email';

  @override
  String get errorPhone => 'Enter a valid phone number';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStudents => 'Students';

  @override
  String get navProfile => 'Profile';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get createAccountLink => 'Create account';

  @override
  String get errorInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errorEmailNotConfirmed => 'Confirm your email before signing in.';

  @override
  String get registerTitle => 'Create account';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get passwordMinLabel => 'Password (min. 8 characters)';

  @override
  String get repeatPasswordLabel => 'Repeat password';

  @override
  String get errorPasswordShort => 'At least 8 characters';

  @override
  String get errorPasswordMatch => 'Passwords don\'t match';

  @override
  String get registerButton => 'Create account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get loginLink => 'Sign in';

  @override
  String get errorEmailTaken => 'An account with this email already exists.';

  @override
  String get errorWeakPassword => 'That password is too weak.';

  @override
  String get registerCheckEmail =>
      'Account created. Check your email to confirm it, then sign in.';

  @override
  String get viewMonth => 'Month';

  @override
  String get viewWeek => 'Week';

  @override
  String sessionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
      zero: 'No sessions',
    );
    return '$_temp0';
  }

  @override
  String get noSessionsDay => 'No sessions on this day';

  @override
  String get noSessionsDayHint => 'Tap + to schedule one.';

  @override
  String get newSession => 'New session';

  @override
  String get today => 'Today';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusNoShow => 'No-show';

  @override
  String get sessionNewTitle => 'New session';

  @override
  String get sessionEditTitle => 'Edit session';

  @override
  String get studentLabel => 'Student';

  @override
  String get selectStudent => 'Choose a student';

  @override
  String get searchStudent => 'Search students…';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get durationLabel => 'Duration';

  @override
  String minutes(int count) {
    return '$count min';
  }

  @override
  String get locationLabel => 'Court or venue';

  @override
  String get plannedGoalLabel => 'Planned focus';

  @override
  String get saveSession => 'Save session';

  @override
  String get overlapTitle => 'Time slot taken';

  @override
  String get overlapBody =>
      'You already have another scheduled session at this time. Change the time or the duration.';

  @override
  String get sessionCreated => 'Session created';

  @override
  String get sessionUpdated => 'Session updated';

  @override
  String get noActiveStudents => 'You don\'t have any active students yet.';

  @override
  String get sessionTitle => 'Session';

  @override
  String get markNoShow => 'No-show';

  @override
  String get cancelSession => 'Cancel session';

  @override
  String get confirmNoShowTitle => 'Mark as no-show?';

  @override
  String get confirmNoShowBody => 'The session will be recorded as a no-show.';

  @override
  String get confirmCancelTitle => 'Cancel this session?';

  @override
  String get confirmCancelBody =>
      'The session will be cancelled and the time slot freed up.';

  @override
  String get sessionCancelled => 'Session cancelled';

  @override
  String get sessionMarkedNoShow => 'Session marked as no-show';

  @override
  String get lastTime => 'Last time';

  @override
  String get lastTimeEmpty =>
      'This is the first session with this student: no training has been logged yet.';

  @override
  String get forToday => 'For today';

  @override
  String get forNextTime => 'For next time';

  @override
  String get notesLabel => 'Notes';

  @override
  String get logTraining => 'Log training';

  @override
  String get editReport => 'Edit log';

  @override
  String get editSession => 'Edit session';

  @override
  String get logAvailableLater =>
      'You can log the training once the session has started.';

  @override
  String get reportSection => 'Session log';

  @override
  String get effortLabel => 'Effort';

  @override
  String effortValue(int value) {
    return 'Effort $value/5';
  }

  @override
  String get drillsLabel => 'Drills';

  @override
  String get noGoal => 'No focus set';

  @override
  String reportTitle(String name) {
    return 'Log · $name';
  }

  @override
  String get focusAreasLabel => 'Areas worked on';

  @override
  String get errorFocusAreas => 'Choose at least one area';

  @override
  String get drillsDoneLabel => 'Drills done';

  @override
  String get ratingsLabel => 'Rating per area';

  @override
  String get ratingsHint => 'Choose the areas you worked on to rate them.';

  @override
  String get effortGeneral => 'Overall effort';

  @override
  String get coachNotesLabel => 'Coach\'s notes';

  @override
  String get nextGoalsLabel => 'For the next session';

  @override
  String get saveReport => 'Save log';

  @override
  String get reportSaved => 'Training logged';

  @override
  String get reportUpdated => 'Log updated';

  @override
  String get errorSessionNotAvailable =>
      'This session can no longer be logged.';

  @override
  String ratingOf(String area, int value) {
    return '$area: $value out of 5';
  }

  @override
  String get areaForehand => 'Forehand';

  @override
  String get areaBackhand => 'Backhand';

  @override
  String get areaServe => 'Serve';

  @override
  String get areaVolley => 'Volley';

  @override
  String get areaReturn => 'Return';

  @override
  String get areaFootwork => 'Footwork';

  @override
  String get areaTactics => 'Tactics';

  @override
  String get areaFitness => 'Fitness';

  @override
  String get studentsTitle => 'Students';

  @override
  String get searchStudents => 'Search students…';

  @override
  String get filterActive => 'Active';

  @override
  String get filterArchived => 'Archived';

  @override
  String lastSessionOn(String date) {
    return 'Last: $date';
  }

  @override
  String nextSessionOn(String date) {
    return 'Next: $date';
  }

  @override
  String get noLastSession => 'No training yet';

  @override
  String get noNextSession => 'Nothing scheduled';

  @override
  String get noStudents => 'You don\'t have any students yet';

  @override
  String get noStudentsHint => 'Tap + to add your first one.';

  @override
  String get noArchivedStudents => 'No archived students';

  @override
  String get noSearchResults => 'No students match your search';

  @override
  String get addStudent => 'Add student';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelCompetition => 'Competition';

  @override
  String get studentNewTitle => 'New student';

  @override
  String get studentEditTitle => 'Edit student';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get birthDateLabel => 'Birth date';

  @override
  String get levelLabel => 'Level';

  @override
  String get dominantHandLabel => 'Dominant hand';

  @override
  String get handRight => 'Right-handed';

  @override
  String get handLeft => 'Left-handed';

  @override
  String get backhandLabel => 'Backhand';

  @override
  String get backhandOne => 'One-handed';

  @override
  String get backhandTwo => 'Two-handed';

  @override
  String get backhandOneLong => 'One-handed backhand';

  @override
  String get backhandTwoLong => 'Two-handed backhand';

  @override
  String get goalsLabel => 'Goals';

  @override
  String get saveStudent => 'Save student';

  @override
  String get studentCreated => 'Student added';

  @override
  String get studentUpdated => 'Student updated';

  @override
  String get nextSessionLabel => 'Next session';

  @override
  String get noUpcoming => 'No sessions scheduled';

  @override
  String get historyLabel => 'History';

  @override
  String get historyEmpty => 'No completed training yet.';

  @override
  String get scheduleSession => 'Schedule session';

  @override
  String get editStudent => 'Edit student';

  @override
  String get archiveStudent => 'Archive student';

  @override
  String get reactivateStudent => 'Reactivate student';

  @override
  String confirmArchiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get confirmArchiveBody =>
      'They will no longer appear among active students. Their history is kept and you can reactivate them.';

  @override
  String confirmReactivateTitle(String name) {
    return 'Reactivate $name?';
  }

  @override
  String get studentArchived => 'Student archived';

  @override
  String get studentReactivated => 'Student reactivated';

  @override
  String get archivedBadge => 'Archived';

  @override
  String get profileTitle => 'Profile';

  @override
  String get clubLabel => 'Club or centre';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get profileSaved => 'Profile updated';

  @override
  String get logout => 'Sign out';

  @override
  String get confirmLogoutTitle => 'Sign out?';

  @override
  String get confirmLogoutBody =>
      'You\'ll need to enter your email and password again.';

  @override
  String get languageLabel => 'App language';

  @override
  String get languageAuto => 'Automatic';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get done => 'Done';

  @override
  String availabilityTitle(String day) {
    return 'Your schedule · $day';
  }

  @override
  String get dayFree => 'Free day: no other sessions.';

  @override
  String freeTimesLabel(int minutes) {
    return 'Free times for $minutes min';
  }

  @override
  String get noFreeTimes =>
      'No free times left for this duration. Try another day or a shorter session.';

  @override
  String slotConflict(String name, String range) {
    return 'Clashes with $name ($range). Pick a free time.';
  }

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersSwitch => 'Remind me before each session';

  @override
  String get remindersSwitchHint => 'With what to work on from «Last time»';

  @override
  String get remindersLead => 'How early';

  @override
  String get oneHour => '1 hour';

  @override
  String get remindersDenied =>
      'Trazo isn\'t allowed to notify you. Turn it on in your phone settings.';

  @override
  String get remindersUnavailable =>
      'Reminders work in the Android and iOS app, not in the browser.';

  @override
  String reminderTitle(String name, String time) {
    return '$name · $time';
  }

  @override
  String reminderTitlePlace(String name, String time, String place) {
    return '$name · $time at $place';
  }

  @override
  String reminderBodyGoal(String goal) {
    return 'For today: $goal';
  }

  @override
  String reminderBodyPlanned(String goal) {
    return 'Focus: $goal';
  }

  @override
  String get reminderBodyEmpty => 'Tap to get ready for the session.';

  @override
  String get reminderChannel => 'Session reminders';

  @override
  String get photoAdd => 'Add photo';

  @override
  String get photoChange => 'Change photo';

  @override
  String get photoCamera => 'Take a photo';

  @override
  String get photoGallery => 'Choose from gallery';

  @override
  String get photoRemove => 'Remove photo';

  @override
  String get photoUploadFailed =>
      'The student was saved, but the photo couldn\'t be uploaded.';

  @override
  String get photoPickFailed => 'Couldn\'t open the photo.';

  @override
  String get shareReport => 'Send summary to student';

  @override
  String shareReportTitle(String name) {
    return 'Summary for $name';
  }

  @override
  String get shareReportHint =>
      'Check the text before sending: you can remove anything that is just for you.';

  @override
  String get shareCopy => 'Copy';

  @override
  String get shareCopied => 'Message copied';

  @override
  String get shareSend => 'Share';

  @override
  String get shareReportSubject => 'Session summary';

  @override
  String reportMsgGreeting(String name, String date) {
    return 'Hi $name, here is the summary of our session on $date:';
  }

  @override
  String get reportMsgClosing => 'Great work, see you next time!';

  @override
  String get shareDoneEditing => 'Done';

  @override
  String get mediaSection => 'Photos and videos';

  @override
  String mediaLimitsHint(int photos, int videos, int seconds, int mb) {
    return 'Up to $photos photos and $videos video of $seconds s ($mb MB max).';
  }

  @override
  String get mediaAdd => 'Add';

  @override
  String get mediaTakePhoto => 'Take a photo';

  @override
  String get mediaChoosePhoto => 'Choose a photo from the gallery';

  @override
  String mediaRecordVideo(int seconds) {
    return 'Record a video ($seconds s)';
  }

  @override
  String get mediaChooseVideo => 'Choose a video from the gallery';

  @override
  String mediaTooManyPhotos(int max) {
    return 'This log already has $max photos.';
  }

  @override
  String mediaTooManyVideos(int max) {
    return 'You can only add $max video per log.';
  }

  @override
  String mediaTooBig(String size, int max) {
    return 'The file is $size MB and the limit is $max MB.';
  }

  @override
  String get mediaPickFailed => 'Couldn\'t open the file.';

  @override
  String get mediaUploadFailed =>
      'Couldn\'t upload the photos or videos. Try again.';

  @override
  String get mediaRemove => 'Remove';

  @override
  String get mediaLoadFailed => 'Couldn\'t load.';

  @override
  String get mediaVideo => 'Video';
}
