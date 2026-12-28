// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_words.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppWordsEn extends AppWords {
  AppWordsEn([String locale = 'en']) : super(locale);

  @override
  String get back => 'Back';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loading => 'Loading…';

  @override
  String get slow => 'Slow connection';

  @override
  String get offlineTitle => 'You are offline';

  @override
  String get offlineBody => 'Connect to the internet and try again.';

  @override
  String get offlineSaved => 'Offline, saved copy';

  @override
  String get faultTitle => 'That did not work';

  @override
  String get faultBody => 'The fault is on our side. Please try again.';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tabHome => 'Home';

  @override
  String get tabRecords => 'Records';

  @override
  String get tabSos => 'SOS';

  @override
  String get tabDoctors => 'Doctors';

  @override
  String get tabYou => 'You';

  @override
  String get sayTabSos => 'SOS, emergency help';

  @override
  String get set => 'Set';

  @override
  String get hour => 'Hour';

  @override
  String get minute => 'Minute';

  @override
  String get halfOfDay => 'Morning or afternoon';

  @override
  String get day => 'Day';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get sessionEnded => 'You are signed out. Sign in again.';
}
