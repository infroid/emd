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

  @override
  String get homeMorning => 'Good morning';

  @override
  String get homeAfternoon => 'Good afternoon';

  @override
  String get homeEvening => 'Good evening';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String homeNewNotifications(int n) {
    return 'Notifications, $n new';
  }

  @override
  String get homeDosesToday => 'Doses today';

  @override
  String get homeTake => 'Take';

  @override
  String homeDoseDue(String strength, String time) {
    return '$strength, due $time';
  }

  @override
  String homeSayTake(String medicine, String strength, String time) {
    return 'Take $medicine $strength, due $time';
  }

  @override
  String homeSayTakeLate(String medicine, String strength, String time) {
    return 'Take $medicine $strength, overdue since $time';
  }

  @override
  String get homeUpToDate => 'Up to date';

  @override
  String get homeAllDone => 'All done today';

  @override
  String homeNextDose(String medicine, String time) {
    return '$medicine at $time';
  }

  @override
  String homeTakenOf(int taken, int all) {
    return '$taken of $all taken';
  }

  @override
  String get homeNoAmount => 'No dose recorded, ask your prescriber';

  @override
  String get homeNoDoses => 'Your medicines will show here';

  @override
  String get homeAddMedicine => 'Add a medicine';

  @override
  String get homeMyHealth => 'My health';

  @override
  String get homeAllMedicines => 'All medicines';

  @override
  String homeDoseTaken(String time) {
    return 'Taken $time';
  }

  @override
  String homeDoseLate(String time) {
    return 'Late, $time';
  }

  @override
  String homeDoseLater(String time) {
    return 'Due $time';
  }

  @override
  String get homeReadAll => 'Mark all as read';

  @override
  String get homeAllRead => 'All marked as read';

  @override
  String get homeNoNews => 'Nothing new';

  @override
  String get homeNew => 'New';

  @override
  String get homeEarlier => 'Earlier';

  @override
  String homeNewsResult(String name) {
    return '$name is in';
  }

  @override
  String get homeNewsVisit => 'Visit confirmed';

  @override
  String homeNewsAsked(String who) {
    return '$who asks for records';
  }

  @override
  String homeNewsSeen(String who) {
    return 'Seen by $who';
  }

  @override
  String get homeNewsSynced => 'Records are up to date';

  @override
  String get homeNewsEmergency => 'Emergency access used';

  @override
  String homeNewsBody(String part) {
    return '$part changed';
  }

  @override
  String get homeNewsCopy => 'Your data copy is ready';

  @override
  String homeNewsLow(String medicine, String amount) {
    return '$medicine, $amount left';
  }

  @override
  String homeConsentEnds(String day) {
    return 'Consent ends $day';
  }

  @override
  String get homeActivity => 'Activity';

  @override
  String get homeNoActivity => 'Nothing happened yet';

  @override
  String get homeWhoSaw => 'Who saw my records';

  @override
  String homeEventAdded(String name) {
    return '$name added';
  }

  @override
  String homeEventFetched(String name) {
    return '$name fetched';
  }

  @override
  String homeEventShared(String who) {
    return 'Shared with $who';
  }

  @override
  String homeEventRefill(String medicine) {
    return '$medicine refill';
  }

  @override
  String get homeEventVisit => 'Visit confirmed';

  @override
  String get homeEventTest => 'SOS test';

  @override
  String get homeEventSynced => 'Records updated';

  @override
  String get homeSearch => 'Search';

  @override
  String get homeSearchAll => 'Records, doctors, medicines';

  @override
  String get homeSearchRecords => 'Search your records';

  @override
  String get homeSearchDoctors => 'Doctor or speciality';

  @override
  String get homeSearchMedicines => 'Name of a medicine';

  @override
  String get homeRecent => 'Recent';

  @override
  String get homeForget => 'Clear';

  @override
  String homeNothingFor(String text) {
    return 'Nothing for “$text”';
  }

  @override
  String get homeCheckSpelling => 'Check the spelling, or try another name.';

  @override
  String get homeSearchEverywhere => 'Search everywhere';

  @override
  String homeAllOf(int n) {
    return 'All $n';
  }

  @override
  String homeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'record': 'Records',
      'doctor': 'Doctors',
      'medicine': 'Medicines',
      'speciality': 'Specialities',
      'bodyPart': 'Body map',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get homeInApp => 'In the app';

  @override
  String get homeBodyMap => 'Body map';

  @override
  String get homeAddRecord => 'Add';

  @override
  String get homeSayAddRecord => 'Add a record';

  @override
  String get homeCheckIn => 'Check in';

  @override
  String get homeSayCheckIn => 'Check in at a counter';

  @override
  String get homeDoctors => 'Doctors';

  @override
  String get homeMedicines => 'Medicines';

  @override
  String get homeMealPlan => 'Meal plan';

  @override
  String get homeNotTaking => 'Not taking now';

  @override
  String homeEventReadings(int n) {
    return '$n readings added';
  }

  @override
  String get trackTitle => 'My health';

  @override
  String get trackLog => 'Log a reading';

  @override
  String get trackEmpty => 'Nothing measured yet';

  @override
  String trackNeedLook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n topics need a look',
      one: '1 topic needs a look',
      zero: 'No alerts now',
    );
    return '$_temp0';
  }

  @override
  String trackTarget(String aim) {
    return 'Target $aim';
  }

  @override
  String trackGoal(String aim) {
    return 'Goal $aim';
  }

  @override
  String trackDue(String day) {
    return 'Due $day';
  }

  @override
  String trackWasDue(String day) {
    return 'Was due $day';
  }

  @override
  String get trackTodo => 'To do';

  @override
  String trackLeft(int n) {
    return '$n left';
  }

  @override
  String get trackWeek => 'My week';

  @override
  String get trackDoctor => 'For my doctor';

  @override
  String get trackSources => 'Sources';

  @override
  String get trackTopics => 'Topics';

  @override
  String get trackPlan => 'What to track';

  @override
  String get trackNotChecked => 'Not checked';

  @override
  String trackDosesLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n doses late', one: '1 dose late');
    return '$_temp0';
  }

  @override
  String trackTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'glucose': 'Glucose',
      'checks': 'Check-ups',
      'heart': 'Heart',
      'sleep': 'Sleep',
      'move': 'Movement',
      'body': 'Body',
      'food': 'Food and water',
      'mind': 'Mind',
      'breath': 'Breathing',
      'medicines': 'Medicines',
      'labs': 'Lab tests',
      'symptoms': 'Symptoms',
      'cycle': 'Cycle',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get trackAddReport => 'Add a lab report';

  @override
  String get trackBook => 'Book a check-up';

  @override
  String get trackNever => 'Not measured yet';

  @override
  String get trackNotThere => 'This page is not there';

  @override
  String get trackNoDoses => 'No doses planned';

  @override
  String get trackAllMedicines => 'All medicines';

  @override
  String trackDosesTaken(int taken, int all) {
    return '$taken of $all doses taken';
  }

  @override
  String get trackDays14 => 'Last 14 days';

  @override
  String trackShare(int n) {
    return '$n%';
  }

  @override
  String trackTested(String day) {
    return 'Tested $day';
  }

  @override
  String trackSource(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'watch': 'Watch',
      'phone': 'This phone',
      'meter': 'Sugar meter',
      'scale': 'Weighing scale',
      'cuff': 'Blood pressure cuff',
      'lab': 'Lab report',
      'clinic': 'From a visit',
      'person': 'Typed in by you',
      'other': '$source',
    });
    return '$_temp0';
  }

  @override
  String get trackAskDoctor => 'Ask your doctor what to do.';

  @override
  String get trackAskTest => 'Ask your doctor about a new test.';

  @override
  String get trackTimeForNext => 'It is time for the next one.';

  @override
  String trackInARow(int n, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {'above': 'above target', 'other': 'below target'});
    return '$n readings in a row $_temp0';
  }

  @override
  String trackMessage(String name) {
    return 'Message $name';
  }

  @override
  String get trackFindDoctor => 'Find a doctor';

  @override
  String trackLast(String kind, int n) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'days': 'Last $n days',
      'nights': 'Last $n nights',
      'other': 'Last $n readings',
    });
    return '$_temp0';
  }

  @override
  String trackSpan(String low, String high) {
    return 'from $low to $high';
  }

  @override
  String get trackAverage => 'Average';

  @override
  String get trackLowest => 'Lowest';

  @override
  String get trackHighest => 'Highest';

  @override
  String get trackGoalMet => 'Goal met';

  @override
  String trackOf(int n, int all) {
    return '$n of $all';
  }

  @override
  String get trackBmi => 'BMI';

  @override
  String get trackSameWeek => 'Same as the week before';

  @override
  String trackThanWeek(String amount, String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'more': 'more', 'less': 'less', 'higher': 'higher', 'other': 'lower'});
    return '$amount $_temp0 than the week before';
  }

  @override
  String get trackReadings => 'Readings';

  @override
  String get trackBodyMap => 'Body map';

  @override
  String get trackMyGoal => 'My goal';

  @override
  String get trackGoalBy => 'Reach it by';

  @override
  String get trackNoDay => 'No day set';

  @override
  String trackLess(String name) {
    return 'Less $name';
  }

  @override
  String trackMore(String name) {
    return 'More $name';
  }

  @override
  String get trackGoalSet => 'Goal saved';

  @override
  String get trackMealPlan => 'Meal plan';

  @override
  String get trackNone => 'None';

  @override
  String get trackThis => 'Track this';

  @override
  String trackLogIt(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {
      'event': 'Add the day',
      'choice': 'Add an answer',
      'other': 'Log a reading',
    });
    return '$_temp0';
  }

  @override
  String get trackAbout => 'About this';

  @override
  String trackSetBy(String name) {
    return 'Target set by $name';
  }

  @override
  String get trackEveryDay => 'Every day';

  @override
  String trackEveryOne(String day) {
    return 'Every $day';
  }

  @override
  String trackEveryMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Every $n months', one: 'Every month');
    return '$_temp0';
  }

  @override
  String get trackOff => 'Off';

  @override
  String get trackByItselfSub => 'No reminder needed';

  @override
  String get trackInBrief => 'In the morning brief';

  @override
  String get trackNoReminder => 'No reminder';

  @override
  String trackTellDoctor(String name) {
    return 'Off. Please tell $name.';
  }

  @override
  String get trackFind => 'Find more';

  @override
  String get trackNotFound => 'No such measure';

  @override
  String trackAskedFor(String name) {
    return '$name asked for';
  }

  @override
  String get trackOwn => 'I chose';

  @override
  String get trackAlone => 'Counted for you';

  @override
  String get trackReminders => 'Reminders';

  @override
  String trackSilent(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Not seen for $n days',
      one: 'Not seen for 1 day',
    );
    return '$_temp0';
  }

  @override
  String trackMinutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n min ago', zero: 'Just now');
    return '$_temp0';
  }

  @override
  String get trackPhoneSettings => 'Phone settings';

  @override
  String get trackWakeIt => 'Use it once with this app open.';

  @override
  String get trackAddSource => 'Add a device or a file';

  @override
  String get trackAddDevice => 'A watch or fitness app';

  @override
  String get trackAddTyped => 'Type it in';

  @override
  String get trackAllowed => 'Allowed';

  @override
  String get trackRefused => 'Health data is not allowed';

  @override
  String get trackRefusedWhy => 'You can change this in the phone settings.';

  @override
  String get trackNoSource => 'Nothing connected yet';

  @override
  String get trackLabReports => 'Lab reports';

  @override
  String trackReports(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reports with values',
      one: '1 report with values',
    );
    return '$_temp0';
  }

  @override
  String get trackTwice => 'When two count the same';

  @override
  String trackFirst(String name) {
    return '$name first. Never added up.';
  }

  @override
  String trackWhoFirst(String name) {
    return '$name: who counts first?';
  }

  @override
  String get trackYearly => 'Once a year';

  @override
  String trackBookThe(String name) {
    return 'Book the $name';
  }

  @override
  String get trackNoSteps => 'Nothing to do';

  @override
  String get trackAllDone => 'All done';

  @override
  String get trackLeftWord => 'left';

  @override
  String trackLate(int n) {
    return '$n late';
  }

  @override
  String trackDone(String day) {
    return 'Done $day';
  }

  @override
  String trackDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days late', one: '1 day late');
    return '$_temp0';
  }

  @override
  String trackBy(String day) {
    return 'by $day';
  }

  @override
  String trackChange(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'walk': 'Walk after dinner',
      'bed': 'In bed by 11',
      'other': 'Busy week',
    });
    return '$_temp0';
  }

  @override
  String get trackNothingSet => 'Nothing added this time';

  @override
  String get trackChangeSet => 'Added to your to-do list';

  @override
  String get trackSetIt => 'Set it';

  @override
  String get trackOneChange => 'One change for next week';

  @override
  String get trackBetter => 'Better';

  @override
  String get trackSlipped => 'Slipped';

  @override
  String get trackDoneToday => 'Done today';

  @override
  String get trackDoses => 'Doses';

  @override
  String get trackAtHome => 'Measured at home, not checked';

  @override
  String get trackTalk => 'Talk about';

  @override
  String trackWas(String value) {
    return 'was $value';
  }

  @override
  String trackLastOn(String day) {
    return 'Last $day';
  }

  @override
  String get trackChoose => 'What to show';

  @override
  String get trackChooseIt => 'Choose';

  @override
  String get trackChosen => 'Done';

  @override
  String get trackShareTitle => 'Share this page';

  @override
  String get trackShareIt => 'Share';

  @override
  String trackShareWith(String name) {
    return 'Share with $name';
  }

  @override
  String get trackCannotShareWith => 'You cannot share with this doctor';

  @override
  String get trackPageEmpty => 'Nothing to show yet';

  @override
  String get trackWith => 'Doctor';

  @override
  String get trackNoDoctor => 'No doctor yet';

  @override
  String get trackHowLong => 'For how long';

  @override
  String trackDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '24 hours');
    return '$_temp0';
  }

  @override
  String get trackAs => 'As';

  @override
  String get trackLink => 'Link';

  @override
  String get trackPdf => 'PDF';

  @override
  String trackEnds(String when) {
    return 'Ends $when';
  }

  @override
  String get trackAlsoShows => 'Also shows your name, age, sex and allergies';

  @override
  String get trackPdfStays => 'A saved PDF cannot be taken back';

  @override
  String get trackSharedNow => 'Shared now';

  @override
  String trackUntil(String when) {
    return 'Until $when';
  }

  @override
  String get trackSendLink => 'Send the link';

  @override
  String get trackSendPdf => 'Send the PDF';

  @override
  String get trackStop => 'Stop sharing';

  @override
  String get trackMe => 'Me';

  @override
  String trackCanOpen(String name) {
    return '$name can open this page';
  }

  @override
  String get trackWhoHasLink => 'Anyone with the link can read it';

  @override
  String trackStopAsk(String name) {
    return 'Stop sharing with $name?';
  }

  @override
  String get trackStopped => 'Sharing stopped';

  @override
  String get trackOnlyThis => 'This page only';

  @override
  String trackAim(String aim) {
    return 'target $aim';
  }

  @override
  String medicineUnit(String unit, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'tablets', one: 'tablet');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'capsules', one: 'capsule');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: 'lozenges', one: 'lozenge');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: 'suppositories', one: 'suppository');
    String _temp4 = intl.Intl.pluralLogic(n, locale: localeName, other: 'patches', one: 'patch');
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: 'drops', one: 'drop');
    String _temp6 = intl.Intl.pluralLogic(n, locale: localeName, other: 'puffs', one: 'puff');
    String _temp7 = intl.Intl.pluralLogic(n, locale: localeName, other: 'sprays', one: 'spray');
    String _temp8 = intl.Intl.pluralLogic(n, locale: localeName, other: 'units', one: 'unit');
    String _temp9 = intl.Intl.pluralLogic(n, locale: localeName, other: 'doses', one: 'dose');
    String _temp10 = intl.Intl.selectLogic(unit, {
      'tablet': '$_temp0',
      'capsule': '$_temp1',
      'lozenge': '$_temp2',
      'suppository': '$_temp3',
      'patch': '$_temp4',
      'drop': '$_temp5',
      'puff': '$_temp6',
      'spray': '$_temp7',
      'ml': 'ml',
      'g': 'g',
      'unit': '$_temp8',
      'dose': '$_temp9',
      'other': '$unit',
    });
    return '$_temp10';
  }

  @override
  String medicineForm(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'Tablet',
      'capsule': 'Capsule',
      'syrup': 'Syrup',
      'suspension': 'Suspension',
      'lozenge': 'Lozenge',
      'sublingual': 'Tablet under the tongue',
      'nasalSpray': 'Nasal spray',
      'eyeDrops': 'Eye drops',
      'earDrops': 'Ear drops',
      'suppository': 'Suppository',
      'cream': 'Cream',
      'ointment': 'Ointment',
      'gel': 'Gel',
      'patch': 'Patch',
      'inhaler': 'Inhaler',
      'nebulizer': 'Nebuliser',
      'injection': 'Injection',
      'ivDrip': 'Drip',
      'other': '$form',
    });
    return '$_temp0';
  }

  @override
  String medicineRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'oral': 'By mouth',
      'sublingual': 'Under the tongue',
      'nasal': 'In the nose',
      'ophthalmic': 'In the eye',
      'ophthalmicboth': 'Both eyes',
      'ophthalmicleft': 'Left eye',
      'ophthalmicright': 'Right eye',
      'otic': 'In the ear',
      'oticboth': 'Both ears',
      'oticleft': 'Left ear',
      'oticright': 'Right ear',
      'rectal': 'In the rectum',
      'vaginal': 'In the vagina',
      'topical': 'On the skin',
      'transdermal': 'On the skin',
      'inhaled': 'Breathe in',
      'subcutaneous': 'Under the skin',
      'intramuscular': 'Into a muscle',
      'intravenous': 'Into a vein',
      'other': '$route',
    });
    return '$_temp0';
  }

  @override
  String medicineDevice(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'dropperBottle': 'Dropper bottle',
      'meteredDoseInhaler': 'Inhaler',
      'meteredDoseInhalerWithSpacer': 'Inhaler and spacer',
      'dryPowderInhaler': 'Dry powder inhaler',
      'prefilledPen': 'Pen',
      'vialAndSyringe': 'Vial and syringe',
      'other': '$device',
    });
    return '$_temp0';
  }

  @override
  String medicineFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'anyTime': 'Any time',
      'beforeFood': 'Before food',
      'withFood': 'With food',
      'afterFood': 'After food',
      'other': '$food',
    });
    return '$_temp0';
  }

  @override
  String dayPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'Morning',
      'midday': 'Midday',
      'evening': 'Evening',
      'night': 'Night',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String get notRecorded => 'Not recorded';

  @override
  String doseTitle(String medicine, String person) {
    return '$medicine, for $person';
  }

  @override
  String get doseAmount => 'Amount';

  @override
  String get doseStrength => 'Strength';

  @override
  String get doseHow => 'How';

  @override
  String get doseDue => 'Due';

  @override
  String get doseTook => 'I took it';

  @override
  String get doseTakenAt => 'Taken at';

  @override
  String get doseAhead => 'That time is still to come';

  @override
  String doseAlready(String time) {
    return 'You took this at $time today.';
  }

  @override
  String get doseStop => 'This dose can\'t be logged yet';

  @override
  String get doseStopWhy => 'Ask your prescriber to add what is missing. We never assume a dose.';

  @override
  String get doseTaken => 'Taken';

  @override
  String get aboveTarget => 'Above target';

  @override
  String get belowTarget => 'Below target';

  @override
  String daysOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days ago', one: '1 day ago');
    return '$_temp0';
  }

  @override
  String visitHow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'video',
      'voice': 'by phone',
      'inPerson': 'in clinic',
      'chat': 'chat',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get older => 'Older';

  @override
  String get visit => 'Visit';

  @override
  String get emergencyRequest => 'SOS';

  @override
  String get order => 'Order';

  @override
  String get consent => 'Consent';

  @override
  String speciality(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General medicine',
      'dentistry': 'Dentistry',
      'dermatology': 'Dermatology',
      'pediatrics': 'Pediatrics',
      'cardiology': 'Cardiology',
      'orthopedics': 'Orthopedics',
      'ent': 'ENT',
      'ophthalmology': 'Ophthalmology',
      'psychiatry': 'Psychiatry',
      'gastroenterology': 'Gastroenterology',
      'pulmonology': 'Pulmonology',
      'neurology': 'Neurology',
      'endocrinology': 'Endocrinology',
      'nutrition': 'Nutrition',
      'physiotherapy': 'Physiotherapy',
      'general_surgery': 'General surgery',
      'nephrology': 'Nephrology',
      'allergy': 'Allergy',
      'rheumatology': 'Rheumatology',
      'hepatology': 'Hepatology',
      'oncology': 'Oncology',
      'hematology': 'Hematology',
      'immunology': 'Immunology',
      'radiology': 'Radiology',
      'pathology': 'Pathology',
      'anaesthesiology': 'Anaesthesiology',
      'vascular': 'Vascular',
      'neurosurgery': 'Neurosurgery',
      'speech_therapy': 'Speech therapy',
      'geriatrics': 'Geriatrics',
      'emergency': 'Emergency',
      'pharmacy': 'Pharmacy',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityPlain(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General health',
      'dentistry': 'Teeth and gums',
      'dermatology': 'Skin, hair and nails',
      'pediatrics': 'Children',
      'cardiology': 'Heart',
      'orthopedics': 'Bones and joints',
      'ent': 'Ear, nose and throat',
      'ophthalmology': 'Eyes',
      'psychiatry': 'Mind and mood',
      'gastroenterology': 'Stomach and gut',
      'pulmonology': 'Lungs',
      'neurology': 'Brain and nerves',
      'endocrinology': 'Diabetes and hormones',
      'nutrition': 'Food and diet',
      'physiotherapy': 'Movement and muscles',
      'general_surgery': 'Operations',
      'nephrology': 'Kidneys',
      'allergy': 'Allergy',
      'rheumatology': 'Arthritis',
      'hepatology': 'Liver',
      'oncology': 'Cancer',
      'hematology': 'Blood',
      'immunology': 'Immune system',
      'radiology': 'Scans and X-rays',
      'pathology': 'Lab tests',
      'anaesthesiology': 'Anaesthesia',
      'vascular': 'Blood vessels',
      'neurosurgery': 'Brain and spine surgery',
      'speech_therapy': 'Speech and voice',
      'geriatrics': 'Older people',
      'emergency': 'Emergency',
      'pharmacy': 'Pharmacy',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String bodyPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'brain': 'Brain',
      'heart': 'Heart',
      'lungs': 'Lungs',
      'liver': 'Liver',
      'digestion': 'Digestion',
      'kidneys': 'Kidneys',
      'vision': 'Vision',
      'nerves': 'Nerves',
      'circulation': 'Circulation',
      'skeleton': 'Skeleton',
      'immuneSystem': 'Immune',
      'hearing': 'Hearing',
      'stomach': 'Stomach',
      'gallbladder': 'Gallbladder',
      'hormones': 'Hormones',
      'smell': 'Smell',
      'taste': 'Taste',
      'metabolism': 'Metabolism',
      'muscles': 'Muscles',
      'arteries': 'Arteries',
      'joints': 'Joints',
      'larynx': 'Larynx',
      'mouth': 'Jaw and mouth',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String get notMeasured => 'Not measured';

  @override
  String get notTested => 'Not tested';

  @override
  String get notAnswered => 'Not answered';

  @override
  String monthsOld(int n) {
    return '$n months ago';
  }

  @override
  String get hourShort => 'h';

  @override
  String get minuteShort => 'min';

  @override
  String get hours => 'hours';

  @override
  String targetBelow(String n) {
    return 'below $n';
  }

  @override
  String targetBetween(String low, String high) {
    return '$low to $high';
  }

  @override
  String targetFrom(String n) {
    return '$n or more';
  }

  @override
  String targetUpTo(String n) {
    return 'up to $n';
  }

  @override
  String targetBy(String goal, String day) {
    return '$goal by $day';
  }

  @override
  String get targetFasting => 'fasting';

  @override
  String get targetAtRest => 'at rest';

  @override
  String get logWhich => 'What did you measure?';

  @override
  String get logOther => 'Something else';

  @override
  String get logSave => 'Save';

  @override
  String logSaved(String name) {
    return '$name saved';
  }

  @override
  String logLast(String value) {
    return 'Last $value';
  }

  @override
  String logReading(String unit) {
    return 'Reading in $unit';
  }

  @override
  String logAtRest(String unit) {
    return 'Reading at rest in $unit';
  }

  @override
  String logToday(String unit) {
    return 'Total today in $unit';
  }

  @override
  String get logTop => 'Top number';

  @override
  String get logBottom => 'Bottom number';

  @override
  String get logHours => 'Hours';

  @override
  String get logMinutes => 'Minutes';

  @override
  String get logAt => 'Measured at';

  @override
  String logWhen(String name) {
    return '$name, when?';
  }

  @override
  String logReplaces(String value) {
    return 'Replaces today\'s $value';
  }

  @override
  String logFault(String fault) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'missing': 'Enter a number',
      'unlikely': 'Check this number',
      'notLower': 'Must be the lower one',
      'other': '$fault',
    });
    return '$_temp0';
  }

  @override
  String measureUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'steps': 'steps', 'glasses': 'glasses', 'other': '$unit'});
    return '$_temp0';
  }
}
