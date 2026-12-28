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
  String get doctorsTitle => 'Find a doctor';

  @override
  String get doctorsYourVisits => 'Your appointments';

  @override
  String get doctorsSearch => 'Doctor or condition';

  @override
  String get doctorsAll => 'All';

  @override
  String get doctorsAllSpecialities => 'All specialities';

  @override
  String doctorsSayBoth(String word, String name) {
    return '$word, $name';
  }

  @override
  String get doctorsSoonest => 'Free soonest';

  @override
  String doctorsAllOf(int n) {
    return 'All $n';
  }

  @override
  String doctorsSayAllOf(int n) {
    return 'All $n doctors';
  }

  @override
  String get doctorsNoneSoon => 'No one is free this week';

  @override
  String get doctorsFromRecords => 'From your records';

  @override
  String doctorsTestDue(String what) {
    return '$what is due';
  }

  @override
  String doctorsFollowUpDue(String what) {
    return '$what follow-up due';
  }

  @override
  String doctorsSaySuggestion(String why, String speciality) {
    return '$why. See doctors: $speciality';
  }

  @override
  String doctorsSayRing(String name, String speciality, String fee, String when) {
    return '$name, $speciality, $fee, $when';
  }

  @override
  String get doctorsNoTimes => 'No free times';

  @override
  String doctorsRated(String n) {
    return 'Rated $n';
  }

  @override
  String doctorsYearsWork(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n years', one: '1 year');
    return '$_temp0';
  }

  @override
  String get doctorsAllDoctors => 'All doctors';

  @override
  String doctorsFound(int n) {
    return '$n found';
  }

  @override
  String doctorsFoundWith(int n, String filters) {
    return '$n found, $filters';
  }

  @override
  String doctorsFilterCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n filters', one: '1 filter');
    return '$_temp0';
  }

  @override
  String get doctorsFilters => 'Filters';

  @override
  String doctorsFiltersOn(int n) {
    return 'Filters, $n on';
  }

  @override
  String doctorsSort(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'bestMatch': 'Best match',
      'soonestFree': 'Free soonest',
      'nearest': 'Nearest',
      'lowestFee': 'Low fee',
      'topRated': 'Top rated',
      'mostExperience': 'Experience',
      'other': '$by',
    });
    return '$_temp0';
  }

  @override
  String get doctorsSortBy => 'Sort by';

  @override
  String get doctorsNoMatch => 'No one matches';

  @override
  String get doctorsNoMatchWhy => 'Try a higher fee or fewer filters.';

  @override
  String get doctorsClearFilters => 'Clear filters';

  @override
  String get doctorsLastResults => 'Your last results';

  @override
  String get doctorsMore => 'Show more';

  @override
  String get doctorsNoHome => 'Where do you live?';

  @override
  String get doctorsNoHomeWhy => 'Add your home address to see who is near.';

  @override
  String get doctorsOpenDetails => 'Add address';

  @override
  String doctorsWay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'any': 'Any',
      'video': 'Video',
      'voice': 'Voice',
      'inPerson': 'In person',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String doctorsSayWay(String way) {
    return '$way visit';
  }

  @override
  String get doctorsFee => 'Fee';

  @override
  String doctorsUpTo(String amount) {
    return 'Up to $amount';
  }

  @override
  String get doctorsAny => 'Any';

  @override
  String get doctorsFreeToday => 'Free today';

  @override
  String get doctorsVerifiedOnly => 'Verified only';

  @override
  String get doctorsSayVerifiedOnly => 'Verified only, found in the register of their council';

  @override
  String get doctorsMoreFilters => 'More filters';

  @override
  String doctorsMoreFiltersOn(int n) {
    return 'More filters, $n on';
  }

  @override
  String get doctorsExperience => 'Experience';

  @override
  String doctorsYearsOrMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n years or more', one: '1 year or more');
    return '$_temp0';
  }

  @override
  String get doctorsRating => 'Rating';

  @override
  String doctorsGender(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'any': 'Anyone', 'female': 'Women', 'male': 'Men', 'other': '$who'});
    return '$_temp0';
  }

  @override
  String get doctorsSayGender => 'Gender';

  @override
  String get doctorsQualification => 'Qualification';

  @override
  String get doctorsLanguage => 'Language';

  @override
  String get doctorsClear => 'Clear';

  @override
  String get doctorsShow => 'Show';

  @override
  String doctorsShowCount(int n) {
    return 'Show $n';
  }

  @override
  String get doctorsSpecialities => 'Specialities';

  @override
  String doctorsSearchSpecialities(int n) {
    return 'Search $n specialities';
  }

  @override
  String get doctorsMostBooked => 'Most booked';

  @override
  String get doctorsOthers => 'All others';

  @override
  String get doctorsNotDoctor => 'Not a doctor';

  @override
  String get doctorsEmergency => 'Emergency, SOS';

  @override
  String get doctorsNoSpeciality => 'No speciality matches';

  @override
  String get doctorsNoSpecialityWhy => 'Try a part of the body, such as skin.';

  @override
  String get doctorsSearchAll => 'Search all doctors';

  @override
  String doctorsFreeCount(int n) {
    return '$n free today';
  }

  @override
  String get doctorsNoneToday => 'No one is free today';

  @override
  String get doctorsNoneTodayWhy => 'You can still book a time later.';

  @override
  String doctorsShowAll(int n) {
    return 'Show all $n';
  }

  @override
  String get doctorsSave => 'Save this doctor';

  @override
  String get doctorsUnsave => 'Saved. Tap to remove';

  @override
  String get doctorsSaved => 'Saved';

  @override
  String get doctorsRemoved => 'Removed from saved';

  @override
  String get doctorsPatientsRated => 'Patients rated';

  @override
  String doctorsYears(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Years', one: 'Year');
    return '$_temp0';
  }

  @override
  String get doctorsInClinic => 'In clinic';

  @override
  String doctorsMinutes(int n) {
    return '$n minutes';
  }

  @override
  String doctorsRegistered(String number) {
    return 'Registered, $number';
  }

  @override
  String doctorsChecked(String day) {
    return 'Checked $day';
  }

  @override
  String get doctorsNotVerifiedWhy => 'Booking opens once their council confirms them.';

  @override
  String get doctorsAbout => 'About and training';

  @override
  String get doctorsDegree => 'Degree';

  @override
  String get doctorsCollege => 'College';

  @override
  String get doctorsCouncil => 'Council';

  @override
  String get doctorsHpr => 'HPR ID';

  @override
  String get doctorsFocus => 'Focus';

  @override
  String get doctorsSpeaks => 'Speaks';

  @override
  String get doctorsBook => 'Book a visit';

  @override
  String get doctorsNotOpen => 'Not open for booking';

  @override
  String doctorsMessage(String name) {
    return 'Message $name';
  }

  @override
  String get doctorsMain => 'Main doctor';

  @override
  String get doctorsMainWhy => 'For referrals and shared records.';

  @override
  String get doctorsMainSearch => 'Name or speciality';

  @override
  String get doctorsPickFirst => 'Pick a doctor first';

  @override
  String doctorsChoose(String name) {
    return 'Choose $name';
  }

  @override
  String doctorsChosen(String name) {
    return '$name is your main doctor. Nothing was shared';
  }

  @override
  String get doctorsShorter => 'Try a shorter name.';

  @override
  String get doctorsClearSearch => 'Clear search';

  @override
  String doctorsReplyBy(String when) {
    return 'Aims to reply by $when';
  }

  @override
  String doctorsAnswers(String days, String from, String to) {
    return 'Answers $days, $from to $to.';
  }

  @override
  String get doctorsEveryDay => 'every day';

  @override
  String doctorsDaysTo(String first, String last) {
    return '$first to $last';
  }

  @override
  String get doctorsUrgent => 'Book an urgent video';

  @override
  String get doctorsBookVideo => 'Book a video visit';

  @override
  String get doctorsBackToCall => 'Back to the call';

  @override
  String get doctorsNoMessages => 'No messages yet';

  @override
  String get doctorsYou => 'You';

  @override
  String get doctorsSending => 'sending…';

  @override
  String get doctorsSent => 'sent';

  @override
  String get doctorsRead => 'read';

  @override
  String get doctorsNotSent => 'Not sent';

  @override
  String get doctorsNotConfirmed => 'Not confirmed as sent';

  @override
  String get doctorsRemove => 'Remove';

  @override
  String get doctorsStillOffline => 'Still offline. Your message is kept here';

  @override
  String get doctorsDoNotWait => 'Chest pain, breathless, heavy bleeding? Do not wait.';

  @override
  String get doctorsOpenSos => 'Open SOS';

  @override
  String get doctorsYourMessage => 'Your message';

  @override
  String get doctorsSend => 'Send';

  @override
  String get doctorsAddFile => 'Add a photo, record or PDF';

  @override
  String get doctorsSendFile => 'Send a file';

  @override
  String doctorsSendFileWhy(String name) {
    return 'A photo or PDF goes to $name at once. Nothing else is shared.';
  }

  @override
  String get doctorsPhoto => 'Photo';

  @override
  String get doctorsRecord => 'Record';

  @override
  String get doctorsPdf => 'PDF';

  @override
  String doctorsSayPhoto(String size) {
    return 'Photo, JPG or PNG, up to $size';
  }

  @override
  String doctorsSayPdf(int pages, String size) {
    return 'PDF, up to $pages pages and $size';
  }

  @override
  String get doctorsViewOnly => 'View only';

  @override
  String doctorsTooBig(String size) {
    return 'Too big. The limit is $size.';
  }

  @override
  String doctorsTooLong(int pages) {
    return 'Too long. The limit is $pages pages.';
  }

  @override
  String get doctorsWrongType => 'Only JPG, PNG or PDF.';

  @override
  String doctorsSendRecordWhy(String name) {
    return '$name can look at it, not download it.';
  }

  @override
  String get doctorsOpenFor => 'Open for';

  @override
  String doctorsHours(int n) {
    return '$n hours';
  }

  @override
  String doctorsDaysOpen(int n) {
    return '$n days';
  }

  @override
  String doctorsOpenUntil(String when) {
    return 'Open until $when. You can\'t end it earlier.';
  }

  @override
  String doctorsSendThis(String title) {
    return 'Send $title';
  }

  @override
  String doctorsSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String doctorsSayWayTo(String title, String name) {
    return '$title goes from you to $name. Nothing is sent yet.';
  }

  @override
  String get doctorsPickRecord => 'Pick a record';

  @override
  String get doctorsNoRecords => 'No records yet';

  @override
  String get doctorsRecordOver => 'no longer open';

  @override
  String get doctorsNoChatWhy => 'You can write once their council confirms them.';

  @override
  String doctorsRecordOpen(String when) {
    return 'view only until $when';
  }

  @override
  String doctorsWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'monday': 'Mon',
      'tuesday': 'Tue',
      'wednesday': 'Wed',
      'thursday': 'Thu',
      'friday': 'Fri',
      'saturday': 'Sat',
      'sunday': 'Sun',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String doctorsLanguageName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'en': 'English',
      'hi': 'Hindi',
      'kn': 'Kannada',
      'ta': 'Tamil',
      'te': 'Telugu',
      'gu': 'Gujarati',
      'ml': 'Malayalam',
      'mr': 'Marathi',
      'bn': 'Bengali',
      'pa': 'Punjabi',
      'ur': 'Urdu',
      'or': 'Odia',
      'as': 'Assamese',
      'other': '$code',
    });
    return '$_temp0';
  }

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

  @override
  String specialityShort(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General',
      'dentistry': 'Teeth',
      'dermatology': 'Skin',
      'pediatrics': 'Children',
      'cardiology': 'Heart',
      'orthopedics': 'Bones',
      'ent': 'Ear, nose, throat',
      'ophthalmology': 'Eyes',
      'psychiatry': 'Mind',
      'gastroenterology': 'Stomach',
      'pulmonology': 'Lungs',
      'neurology': 'Brain',
      'endocrinology': 'Diabetes',
      'nutrition': 'Diet',
      'physiotherapy': 'Muscles',
      'general_surgery': 'Operations',
      'nephrology': 'Kidneys',
      'allergy': 'Allergy',
      'rheumatology': 'Arthritis',
      'hepatology': 'Liver',
      'oncology': 'Cancer',
      'hematology': 'Blood',
      'immunology': 'Immunity',
      'radiology': 'Scans',
      'pathology': 'Lab tests',
      'anaesthesiology': 'Anaesthesia',
      'vascular': 'Blood vessels',
      'neurosurgery': 'Brain surgery',
      'speech_therapy': 'Speech',
      'geriatrics': 'Older people',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityDoctor(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'General physician',
      'dentistry': 'Dentist',
      'dermatology': 'Dermatologist',
      'pediatrics': 'Pediatrician',
      'cardiology': 'Cardiologist',
      'orthopedics': 'Orthopedic doctor',
      'ent': 'ENT doctor',
      'ophthalmology': 'Ophthalmologist',
      'psychiatry': 'Psychiatrist',
      'gastroenterology': 'Gastroenterologist',
      'pulmonology': 'Pulmonologist',
      'neurology': 'Neurologist',
      'endocrinology': 'Endocrinologist',
      'nutrition': 'Nutritionist',
      'physiotherapy': 'Physiotherapist',
      'general_surgery': 'General surgeon',
      'nephrology': 'Nephrologist',
      'allergy': 'Allergy doctor',
      'rheumatology': 'Rheumatologist',
      'hepatology': 'Hepatologist',
      'oncology': 'Oncologist',
      'hematology': 'Hematologist',
      'immunology': 'Immunologist',
      'radiology': 'Radiologist',
      'pathology': 'Pathologist',
      'anaesthesiology': 'Anaesthetist',
      'vascular': 'Vascular surgeon',
      'neurosurgery': 'Neurosurgeon',
      'speech_therapy': 'Speech therapist',
      'geriatrics': 'Geriatrician',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get doctorNotVerified => 'Not verified yet';

  @override
  String doctorAway(String km) {
    return '$km km away';
  }
}
