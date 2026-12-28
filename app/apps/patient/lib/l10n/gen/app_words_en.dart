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
  String get medicinesTitle => 'Medicines';

  @override
  String get medicinesAdd => 'Add a medicine';

  @override
  String get medicinesNow => 'Now';

  @override
  String get medicinesPast => 'Past';

  @override
  String get medicinesPastTitle => 'Past medicines';

  @override
  String get medicinesNone => 'No medicines yet';

  @override
  String medicinesOrder(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Order $n refills', one: 'Order 1 refill');
    return '$_temp0';
  }

  @override
  String get medicinesPharmacy => 'Pharmacy';

  @override
  String medicinesWeek(int share) {
    return '$share% this week';
  }

  @override
  String medicinesSayWeek(String days) {
    return 'Doses taken each day: $days';
  }

  @override
  String get medicinesPapers => 'Papers';

  @override
  String get medicinesPapersNone => 'None yet';

  @override
  String medicinesPapersSaved(int n) {
    return '$n saved';
  }

  @override
  String medicinesSayPapers(String saved) {
    return 'Prescriptions on paper, $saved';
  }

  @override
  String medicinesLeft(String amount) {
    return '$amount left';
  }

  @override
  String get medicinesNoneLeft => 'None left';

  @override
  String get medicinesLow => 'Running low';

  @override
  String medicinesOfPack(String amount) {
    return 'of $amount left';
  }

  @override
  String medicinesUnitLeft(String unit) {
    return '$unit left';
  }

  @override
  String medicinesSayOf(String left, String amount) {
    return '$left of $amount left';
  }

  @override
  String get medicinesOne => 'Medicine';

  @override
  String get medicinesGone => 'This medicine is not in your list';

  @override
  String get medicinesAll => 'All medicines';

  @override
  String get medicinesMore => 'More';

  @override
  String get medicinesFinished => 'Finished';

  @override
  String medicinesCourseOver(String day) {
    return 'The course ended on $day';
  }

  @override
  String medicinesCourseLater(String day) {
    return 'Starts on $day';
  }

  @override
  String medicinesADay(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'tablet': 'Tablets a day',
      'capsule': 'Capsules a day',
      'lozenge': 'Lozenges a day',
      'suppository': 'Suppositories a day',
      'patch': 'Patches a day',
      'drop': 'Drops a day',
      'puff': 'Puffs a day',
      'spray': 'Sprays a day',
      'ml': 'ml a day',
      'g': 'g a day',
      'unit': 'Units a day',
      'other': 'Doses a day',
    });
    return '$_temp0';
  }

  @override
  String get medicinesNoAmount => 'Amount not recorded';

  @override
  String medicinesEachTime(String amount) {
    return '$amount each time';
  }

  @override
  String medicinesAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String get medicinesAsNeeded => 'As needed';

  @override
  String get medicinesOnceADay => 'Once a day';

  @override
  String medicinesEveryHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Every $n hours', one: 'Every hour');
    return '$_temp0';
  }

  @override
  String medicinesEveryMinutes(int n) {
    return 'Every $n minutes';
  }

  @override
  String medicinesKeepOn(String time) {
    return 'on for $time';
  }

  @override
  String medicinesHoursLong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String medicinesMinutesLong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n minutes', one: '1 minute');
    return '$_temp0';
  }

  @override
  String get medicinesNoSchedule => 'No times recorded';

  @override
  String get medicinesReminders => 'Reminders';

  @override
  String get medicinesOff => 'Off';

  @override
  String medicinesOn(int n) {
    return '$n on';
  }

  @override
  String get medicinesAlert => 'Refill alert';

  @override
  String medicinesSayAlert(String amount) {
    return 'Refill alert at $amount left';
  }

  @override
  String get medicinesTaken => 'Taken';

  @override
  String medicinesTakenOf(int taken, int all) {
    return '$taken of $all';
  }

  @override
  String medicinesSayTaken(int taken, int all) {
    return 'Taken, $taken of $all doses in the last 14 days';
  }

  @override
  String medicinesRefills(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n refills left',
      one: '1 refill left',
      zero: 'No refills left, ask for more',
    );
    return '$_temp0';
  }

  @override
  String get medicinesPrescribed => 'Prescribed it';

  @override
  String get medicinesLogDose => 'Log a dose';

  @override
  String get medicinesOrderOne => 'Order refill';

  @override
  String medicinesDoseSaved(String left) {
    return 'Dose saved, $left';
  }

  @override
  String get medicinesDoseLast => 'Dose saved. That was the last one';

  @override
  String get medicinesDoseCount => 'Dose saved. Now correct your count';

  @override
  String get medicinesCorrect => 'Correct the count';

  @override
  String get medicinesEdit => 'Edit';

  @override
  String get medicinesFinish => 'Mark as finished';

  @override
  String get medicinesAgain => 'Take it again';

  @override
  String get medicinesDelete => 'Delete';

  @override
  String medicinesMovedPast(String medicine) {
    return '$medicine moved to past medicines';
  }

  @override
  String medicinesMovedNow(String medicine) {
    return '$medicine is back in your list';
  }

  @override
  String medicinesDeleteAsk(String medicine) {
    return 'Delete $medicine?';
  }

  @override
  String get medicinesDeleteSub => 'Only stopping? Mark it as finished instead.';

  @override
  String get medicinesCountToo => 'Count goes too';

  @override
  String get medicinesDosesToo => 'Doses go too';

  @override
  String get medicinesRemindersToo => 'Reminders go too';

  @override
  String medicinesDeleted(String medicine) {
    return '$medicine deleted';
  }

  @override
  String get medicinesHowManyLeft => 'How many are left?';

  @override
  String get medicinesTellMe => 'Tell me when this many are left';

  @override
  String get medicinesLess => 'Less';

  @override
  String get medicinesMoreOf => 'More';

  @override
  String get medicinesSave => 'Save';

  @override
  String medicinesCountSet(String amount) {
    return 'Count set to $amount';
  }

  @override
  String medicinesAlertSet(String amount) {
    return 'Alert set at $amount';
  }

  @override
  String medicinesTakenTitle(int taken, int all) {
    return '$taken of $all doses taken';
  }

  @override
  String medicinesLast14(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Last 14 days, $n missed',
      zero: 'Last 14 days',
    );
    return '$_temp0';
  }

  @override
  String medicinesSpan(String from, String to) {
    return '$from to $to';
  }

  @override
  String get medicinesAllTaken => 'All taken';

  @override
  String get medicinesNotStarted => 'Not started yet';

  @override
  String medicinesMissed(String days) {
    return 'Missed on $days';
  }

  @override
  String medicinesMissedSome(String day, int n, int all) {
    return '$day ($n of $all)';
  }

  @override
  String get medicinesNoReminders => 'No reminders yet';

  @override
  String get medicinesAddTime => 'Add a time';

  @override
  String get medicinesReminder => 'Reminder';

  @override
  String medicinesSayReminder(String name) {
    return '$name reminder';
  }

  @override
  String get medicinesDone => 'Done';

  @override
  String get medicinesRemove => 'Remove';

  @override
  String get medicinesName => 'Name';

  @override
  String get medicinesTime => 'Time';

  @override
  String get medicinesDays => 'Days';

  @override
  String get medicinesPickDay => 'Pick at least one day';

  @override
  String get medicinesWeekdays => 'weekdays';

  @override
  String get medicinesWeekend => 'weekend';

  @override
  String get medicinesCantRing => 'Notifications are off, so nothing would ring';

  @override
  String get medicinesSettings => 'Settings';

  @override
  String medicinesSaveShare(String kind, int share) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biosimilar': 'Biosimilar, save $share%',
      'other': 'Generic, save $share%',
    });
    return '$_temp0';
  }

  @override
  String medicinesGenericInUse(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biosimilar': 'Biosimilar for your next refill',
      'other': 'Generic for your next refill',
    });
    return '$_temp0';
  }

  @override
  String medicinesSwitchFor(String person) {
    return 'Switch for $person';
  }

  @override
  String get medicinesSwitch => 'Switch the medicine';

  @override
  String medicinesSayFromTo(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get medicinesNeedsPrescriber => 'This needs your prescriber';

  @override
  String medicinesDiffers(String what) {
    return 'Different or not known: $what. Your prescriber has to approve this change.';
  }

  @override
  String get medicinesNoRecord =>
      'We have no approval record that these two are equivalent. It can’t be switched here.';

  @override
  String get medicinesMaker => 'Made by';

  @override
  String get medicinesPackPrice => 'Full pack';

  @override
  String medicinesPriceNow(String price, String was) {
    return '$price, now $was';
  }

  @override
  String medicinesSame(String what) {
    return 'Same $what';
  }

  @override
  String get medicinesCompare => 'Compare';

  @override
  String medicinesFact(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'strength': 'Strength',
      'form': 'Form',
      'route': 'How',
      'device': 'Device',
      'pack': 'Pack',
      'other': '$what',
    });
    return '$_temp0';
  }

  @override
  String medicinesThen(String now, String next) {
    return '$now, then $next';
  }

  @override
  String get medicinesNoDevice => 'None';

  @override
  String medicinesMatch(String match) {
    String _temp0 = intl.Intl.selectLogic(match, {'same': 'Same', 'differs': 'Different', 'other': 'Not recorded'});
    return '$_temp0';
  }

  @override
  String get medicinesNoApproval => 'No approval record found.';

  @override
  String medicinesApproval(String authority, String number, String day, String source) {
    return '$authority, $number, from $day. $source';
  }

  @override
  String get medicinesSwitchTo => 'Switch to this';

  @override
  String get medicinesSwitchBack => 'Go back to what is prescribed';

  @override
  String get medicinesSwitchedBack => 'Your next refill is what is prescribed';

  @override
  String get medicinesDetails => 'Details';

  @override
  String get medicinesIngredient => 'Ingredient';

  @override
  String get medicinesFood => 'Food';

  @override
  String get medicinesAnyFood => 'With or without food';

  @override
  String get medicinesLength => 'Length';

  @override
  String get medicinesNotes => 'Notes';

  @override
  String get medicinesBy => 'Prescribed by';

  @override
  String medicinesDaysLong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get medicinesOngoing => 'Ongoing';

  @override
  String medicinesFrom(String day) {
    return 'From $day';
  }

  @override
  String medicinesLengthFrom(String length, String day) {
    return '$length, from $day';
  }

  @override
  String medicinesStep(int at, int all) {
    return 'Step $at of $all';
  }

  @override
  String get medicinesHowStrong => 'How strong is it?';

  @override
  String get medicinesHowMuch => 'How much each time?';

  @override
  String get medicinesWhen => 'When do you take it?';

  @override
  String get medicinesRight => 'Is this right?';

  @override
  String get medicinesNext => 'Next';

  @override
  String medicinesAdded(String medicine) {
    return '$medicine added';
  }

  @override
  String medicinesAddedSilent(String medicine) {
    return '$medicine added. Its reminders are off';
  }

  @override
  String medicinesChanged(String medicine) {
    return '$medicine saved';
  }

  @override
  String medicinesClash(String allergy) {
    return 'You are allergic to $allergy';
  }

  @override
  String get medicinesClashDo => 'Ask your doctor or pharmacist first.';

  @override
  String get medicinesPackName => 'Name on the pack';

  @override
  String get medicinesPackNameEg => 'Such as Paracetamol';

  @override
  String get medicinesNameMissing => 'Enter the medicine name';

  @override
  String get medicinesWhatForm => 'What form is it?';

  @override
  String get medicinesFormMissing => 'Pick a form';

  @override
  String medicinesSayForms(int n) {
    return 'More, all $n forms';
  }

  @override
  String get medicinesAllForms => 'All forms';

  @override
  String get medicinesFindForm => 'Patch, spray, drip';

  @override
  String medicinesNoForm(String text) {
    return 'Nothing matches $text. Try tablet, spray or patch.';
  }

  @override
  String medicinesFormGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'swallowed': 'Swallowed',
      'openings': 'Nose, eyes, ears and more',
      'skin': 'On the skin',
      'breathed': 'Breathed in',
      'needle': 'By needle',
      'other': '$group',
    });
    return '$_temp0';
  }

  @override
  String get medicinesPackStrength => 'Strength on the pack';

  @override
  String medicinesSuchAs(String example) {
    return 'Such as $example';
  }

  @override
  String medicinesStrengthWrong(String example) {
    return 'Enter number and unit, such as $example';
  }

  @override
  String get medicinesIngredientIf => 'Active ingredient, if you know it';

  @override
  String get medicinesIngredientEg => 'Such as Acetaminophen';

  @override
  String get medicinesChecked => 'Names are checked against your allergies';

  @override
  String get medicinesNoAllergies => 'You have no allergies recorded';

  @override
  String get medicinesNotChecked => 'Not checked against your allergies';

  @override
  String get medicinesByIf => 'Prescribed by, if anyone';

  @override
  String get medicinesByEg => 'Doctor’s name';

  @override
  String medicinesAmount(String unit) {
    return 'Amount in $unit';
  }

  @override
  String get medicinesAmountHelp => 'As your prescriber or the pack says';

  @override
  String get medicinesAmountWrong => 'Enter a number above 0';

  @override
  String get medicinesUnit => 'Counted in';

  @override
  String get medicinesHowTaken => 'How is it taken?';

  @override
  String get medicinesHowMissing => 'Pick how it is taken';

  @override
  String medicinesWhichSide(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'otic': 'Which ear?', 'other': 'Which eye?'});
    return '$_temp0';
  }

  @override
  String medicinesForEach(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'otic': 'For each ear', 'other': 'For each eye'});
    return '$_temp0';
  }

  @override
  String get medicinesSideMissing => 'Pick one';

  @override
  String get medicinesDontKnow => 'I don’t know';

  @override
  String get medicinesDontKnowNote => 'Then you can’t log a dose yet';

  @override
  String get medicinesHowOften => 'How often';

  @override
  String get medicinesByTimes => 'Times of day';

  @override
  String get medicinesByClock => 'By the clock';

  @override
  String get medicinesTimesMissing => 'Pick at least one time of day';

  @override
  String get medicinesTimes => 'Times';

  @override
  String get medicinesDayNight => 'day and night';

  @override
  String get medicinesHours => 'Hours';

  @override
  String get medicinesMinutes => 'Minutes';

  @override
  String get medicinesMin => 'Min';

  @override
  String get medicinesNoFixed => 'No fixed times';

  @override
  String get medicinesNoFixedDo => 'Log each dose. We count what is left.';

  @override
  String get medicinesFoodAsk => 'With food?';

  @override
  String get medicinesHowLong => 'How long?';

  @override
  String get medicinesFirstDay => 'First day';

  @override
  String get medicinesNotesIf => 'Notes, if any';

  @override
  String get medicinesNotesEg => 'Such as with a full glass of water';

  @override
  String get medicinesHave => 'You have';

  @override
  String get medicinesAlertAt => 'Alert at';

  @override
  String get medicinesMealPlan => 'Meal plan';

  @override
  String get medicinesYou => 'You';

  @override
  String medicinesSayWay(String who) {
    return 'Your health details would go to $who. Nothing is shared yet';
  }

  @override
  String medicinesShareWith(String who) {
    return 'Share with $who?';
  }

  @override
  String medicinesPartner(String linked) {
    String _temp0 = intl.Intl.selectLogic(linked, {
      'true': 'Our free partner app, already linked.',
      'other': 'Our free partner app.',
    });
    return '$_temp0';
  }

  @override
  String medicinesConditions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n conditions',
      one: '1 condition',
      zero: 'No conditions',
    );
    return '$_temp0';
  }

  @override
  String medicinesMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n medicines',
      one: '1 medicine',
      zero: 'No medicines',
    );
    return '$_temp0';
  }

  @override
  String get medicinesSeeNames => 'See the names';

  @override
  String medicinesOnlyNames(String who) {
    return '$who would see these names.';
  }

  @override
  String medicinesUntil(String who, String time) {
    return '$who can collect them for $time, and keeps what it has.';
  }

  @override
  String medicinesAllergiesNot(String who) {
    return 'Allergies are not sent. Tell $who.';
  }

  @override
  String get medicinesAgree => 'Share these, for meal plans that match';

  @override
  String get medicinesEveryTime => 'We ask every time';

  @override
  String get medicinesShareOpen => 'Share and open';

  @override
  String get medicinesTickFirst => 'Tick the box first';

  @override
  String get medicinesSharing => 'Sharing…';

  @override
  String get medicinesNotNow => 'Not now';

  @override
  String medicinesShared(String who, String time) {
    return 'Shared with $who until $time';
  }

  @override
  String get medicinesNotShared => 'You are offline. Nothing was shared';

  @override
  String get medicinesNoAnswer => 'No answer yet. Press again, it shares only once';

  @override
  String get medicinesListChanged => 'Your details have changed. Check them again';

  @override
  String medicinesPartnerAway(String who) {
    return '$who can’t be reached. Nothing was shared';
  }

  @override
  String get medicinesNothingToShare => 'Nothing to share yet';

  @override
  String get medicinesNothingToShareDo => 'Add a medicine first. Then a meal plan can match it.';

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
  String get notMeasuredYet => 'Not yet';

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
}
