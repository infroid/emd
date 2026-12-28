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
  String get records => 'Records';

  @override
  String get recordsAdd => 'Add a record';

  @override
  String get recordsLoading => 'Opening your records…';

  @override
  String recordsSearch(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Search $n records', one: 'Search 1 record');
    return '$_temp0';
  }

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n records', one: '1 record');
    return '$_temp0';
  }

  @override
  String get recordsBody => 'Body';

  @override
  String get recordsSayBody => 'Body, records by body part';

  @override
  String get recordsFromAbha => 'From ABHA';

  @override
  String get recordsLinkAbha => 'Link ABHA';

  @override
  String get recordsSayLinkAbha => 'Link ABHA. It brings in records from other hospitals';

  @override
  String get recordsNew => 'New';

  @override
  String get recordsAll => 'All';

  @override
  String get recordsSayAll => 'All activity';

  @override
  String get recordsInRange => 'All results in range';

  @override
  String recordsSharedWith(String doctor) {
    return 'Shared with $doctor';
  }

  @override
  String recordsEnds(String day) {
    return 'Ends $day';
  }

  @override
  String get recordsMore => 'More';

  @override
  String get recordsCounter => 'Check in at a counter';

  @override
  String recordsSynced(String moment) {
    return 'ABDM, $moment';
  }

  @override
  String get recordsSyncing => 'Updating from ABDM…';

  @override
  String get recordsRefresh => 'Refresh';

  @override
  String get recordsUpToDate => 'Up to date';

  @override
  String get recordsAbdmSilent => 'ABDM does not answer. Your records are still here';

  @override
  String get recordsFacilitySilent => 'One hospital did not answer. Try again later';

  @override
  String get recordsAbhaOff => 'Your ABHA is not active. Turn it on first';

  @override
  String get recordsNone => 'Nothing here yet';

  @override
  String get recordsNoneWords => 'Take a photo of a paper and save it here.';

  @override
  String get recordsNewest => 'Newest of each';

  @override
  String get recordsSomeFromAbha => 'Some of these came from ABHA';

  @override
  String get recordsOnlyHere => 'Stored only in this app';

  @override
  String get recordsMenu => 'More';

  @override
  String get recordsSortAz => 'Sort A to Z';

  @override
  String get recordsSortNew => 'Newest first';

  @override
  String get recordsShareAll => 'Share all';

  @override
  String recordsNeeds(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'need a look', one: 'needs a look');
    return '$_temp0';
  }

  @override
  String recordsNeedsOfThese(int n, String all) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'of these $all need a look',
      one: 'of these $all needs a look',
    );
    return '$_temp0';
  }

  @override
  String recordsNeedOf(int n, String all) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of $all need a look',
      one: '1 of $all needs a look',
    );
    return '$_temp0';
  }

  @override
  String get recordsLog => 'Log a reading';

  @override
  String get recordsNoReadings => 'No readings yet';

  @override
  String get recordsNoReadingsWords => 'Write down a reading, or connect a device.';

  @override
  String get recordsThisOne => 'This one needs a look';

  @override
  String get recordsAskDoctor => 'Ask your doctor what it means.';

  @override
  String get recordsOwn => 'You added this one yourself.';

  @override
  String get recordsBlank => 'Blank';

  @override
  String get recordsCorrected => 'Corrected by you';

  @override
  String get recordsLeftBlank => 'Left blank by you';

  @override
  String get recordsNotChecked => 'Not checked';

  @override
  String recordsSayRange(String low, String high) {
    return 'Range $low to $high';
  }

  @override
  String recordsSayUpTo(String high) {
    return 'Range up to $high';
  }

  @override
  String recordsSayFrom(String low) {
    return 'Range from $low';
  }

  @override
  String recordsLabRange(String range) {
    return 'Lab range: $range';
  }

  @override
  String get recordsDetails => 'Details';

  @override
  String get recordsReviewedBy => 'Reviewed by';

  @override
  String get recordsReference => 'Lab reference';

  @override
  String get recordsAlsoOnPaper => 'Also on the paper';

  @override
  String get recordsPatient => 'Patient';

  @override
  String get recordsNote => 'Note';

  @override
  String get recordsShareDoctor => 'Share with a doctor';

  @override
  String get recordsPdf => 'Download PDF';

  @override
  String get recordsSpecialist => 'Talk to a specialist';

  @override
  String get recordsOriginal => 'Full document';

  @override
  String get recordsNoOriginal => 'No paper was saved for this one';

  @override
  String recordsAlert(String alert) {
    String _temp0 = intl.Intl.selectLogic(alert, {'alert': 'Alert', 'other': 'Caution'});
    return '$_temp0';
  }

  @override
  String recordsShareWhat(String what) {
    return 'Share $what';
  }

  @override
  String get recordsShareNothing => 'Nothing to share yet';

  @override
  String get recordsShareNoDoctor => 'No doctor to share with yet';

  @override
  String get recordsShareNoDoctorWords => 'Book a visit. Then your doctor is listed here.';

  @override
  String get recordsFindDoctor => 'Find a doctor';

  @override
  String get recordsYou => 'You';

  @override
  String recordsSayWay(String doctor, String speciality, String hospital) {
    return 'From you to $doctor, $speciality, $hospital. They can view, not download or change. Nothing is shared yet';
  }

  @override
  String recordsKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'visit note',
      'diagnosticReport': 'test report',
      'prescription': 'prescription',
      'dischargeSummary': 'hospital paper',
      'immunization': 'vaccine record',
      'invoice': 'bill',
      'wellness': 'wellness record',
      'other': 'health paper',
    });
    return '$_temp0';
  }

  @override
  String recordsAnd(String a, String b) {
    return '$a and $b';
  }

  @override
  String recordsShareDay(String kinds, String day) {
    return 'Every $kinds dated $day';
  }

  @override
  String recordsShareDays(String kinds, String from, String to) {
    return 'Every $kinds dated $from to $to';
  }

  @override
  String get recordsShareUndated => 'A record without a date counts as of today.';

  @override
  String get recordsShareMind => 'Mental health notes of these days are in it too.';

  @override
  String get recordsShareWith => 'Share with';

  @override
  String get recordsAccessEnds => 'Access ends after';

  @override
  String recordsLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {'oneDay': '24 hours', 'sevenDays': '7 days', 'other': '30 days'});
    return '$_temp0';
  }

  @override
  String get recordsViewOnly => 'View only';

  @override
  String get recordsStopAnyTime => 'Stop any time';

  @override
  String recordsShareFor(String length) {
    return 'Share for $length';
  }

  @override
  String get recordsSharing => 'Sharing…';

  @override
  String get recordsShareWarn => 'What was seen cannot be taken back';

  @override
  String recordsShared(String doctor, String length) {
    return '$doctor can see it for $length';
  }

  @override
  String get recordsView => 'View';

  @override
  String get recordsShareOffline => 'You are offline. Nothing was shared';

  @override
  String get recordsShareUnsure => 'No answer came. Press again, it is shared only once';

  @override
  String get recordsShareNotVerified => 'We could not check this doctor. Nothing was shared';

  @override
  String get recordsCamera => 'Camera';

  @override
  String get recordsSayCamera => 'Camera, photograph the paper';

  @override
  String get recordsPhotos => 'Photos';

  @override
  String get recordsFile => 'File';

  @override
  String get recordsPlace => 'Hospital or lab';

  @override
  String get recordsSayPlace => 'Hospital or lab, with your ABHA consent';

  @override
  String get recordsAppleHealth => 'Apple Health';

  @override
  String get recordsHealthConnect => 'Health Connect';

  @override
  String get recordsYouCheck => 'You check it before anything is saved.';

  @override
  String get recordsLimits => 'JPG, PNG, HEIC, PDF. Up to 20 pages, 25 MB';

  @override
  String get recordsCameraOff => 'The camera is off';

  @override
  String get recordsCameraWhy => 'It is only for photos of your papers. You check each one before it is saved.';

  @override
  String get recordsHealthOff => 'Reading your health data is off';

  @override
  String get recordsHealthWhy => 'Allow it, and vitals, steps and sleep come in by themselves.';

  @override
  String get recordsSettings => 'Open settings';

  @override
  String get recordsPhotoInstead => 'Choose a photo instead';

  @override
  String get recordsTypeInstead => 'Write readings by hand';

  @override
  String get recordsStillOff => 'Still blocked. Allow it in Settings first';

  @override
  String recordsLastSync(String day) {
    return 'Last sync: $day';
  }

  @override
  String get recordsNoSync => 'Not synced yet';

  @override
  String get recordsWithConsent => 'Only with your ABHA consent';

  @override
  String get recordsFindAnother => 'Find another';

  @override
  String get recordsNoPlace => 'No hospital is linked yet';

  @override
  String get recordsNoPlaceWords => 'With ABHA, their reports come here by themselves.';

  @override
  String get recordsUploading => 'Uploading';

  @override
  String get recordsReading => 'Reading';

  @override
  String get recordsStopped => 'Stopped';

  @override
  String recordsSayWait(String what, String percent) {
    return '$what, $percent percent';
  }

  @override
  String recordsPages(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n pages', one: '1 page');
    return '$_temp0';
  }

  @override
  String get recordsNotSaved => 'Nothing is saved yet';

  @override
  String get recordsCancelled => 'Cancelled. Nothing was saved';

  @override
  String get recordsLeft => 'Nothing was saved';

  @override
  String get recordsUploadStopped => 'The upload stopped';

  @override
  String get recordsUploadStoppedWords => 'Your file is still on this phone. Trying again never makes a second copy.';

  @override
  String get recordsFileRefused => 'We can not take this file';

  @override
  String get recordsWrongType => 'It has to be a JPG, PNG, HEIC or PDF.';

  @override
  String get recordsTooLarge => 'It is larger than 25 MB.';

  @override
  String get recordsTooManyPages => 'It has more than 20 pages.';

  @override
  String get recordsPickAnother => 'Choose another';

  @override
  String get recordsUnread => 'We could not read it';

  @override
  String get recordsUnreadWords => 'The picture may be unclear. Try again, or take the photo in better light.';

  @override
  String get recordsAsPaper => 'Save the original only';

  @override
  String recordsAsking(String name) {
    return 'Asking $name';
  }

  @override
  String recordsSayFetch(String name, String what) {
    return 'From $name to you. $what';
  }

  @override
  String recordsNoAnswer(String name) {
    return '$name did not answer';
  }

  @override
  String get recordsNoAnswerWords => 'Nothing was changed. Try again later.';

  @override
  String get recordsCheckTitle => 'Check and save';

  @override
  String recordsPleaseCheck(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Please check $n values',
      one: 'Please check 1 value',
    );
    return '$_temp0';
  }

  @override
  String get recordsIsItRight => 'Is this right?';

  @override
  String recordsOr(String a, String b) {
    return '$a or $b?';
  }

  @override
  String get recordsNotRead => 'Could not be read';

  @override
  String get recordsTwin => 'Already in your records?';

  @override
  String get recordsLook => 'Look';

  @override
  String get recordsTwinSub => 'Saving this one keeps both.';

  @override
  String get recordsOpenSaved => 'Open the saved one';

  @override
  String get recordsKeepBoth => 'Keep both';

  @override
  String get recordsReadClearly => 'Read clearly';

  @override
  String get recordsOnPaper => 'On the paper';

  @override
  String get recordsCheckedByYou => 'Checked by you';

  @override
  String get recordsSavedWith => 'Saved with it';

  @override
  String get recordsTheOriginal => 'The original';

  @override
  String get recordsUnchanged => 'Kept unchanged';

  @override
  String get recordsSuggested => 'Suggested';

  @override
  String get recordsYourChoice => 'Your choice';

  @override
  String get recordsChoose => 'Choose where it belongs';

  @override
  String get recordsSaveUnder => 'Save under';

  @override
  String get recordsSaveUnderSub => 'This never changes the document';

  @override
  String get recordsSave => 'Save to my records';

  @override
  String recordsSaveOpen(String n) {
    return 'Save, $n not checked';
  }

  @override
  String get recordsSaving => 'Saving…';

  @override
  String get recordsDraftsNote => 'Unchecked values stay drafts, not in your scores';

  @override
  String recordsFieldKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'title': 'Type',
      'issuer': 'Lab or clinic',
      'day': 'Date',
      'patient': 'Patient',
      'note': 'Doctor\'s note',
      'other': 'Value',
    });
    return '$_temp0';
  }

  @override
  String recordsSayPlease(String what) {
    return '$what. Please check';
  }

  @override
  String recordsPage(String page) {
    return 'Page $page';
  }

  @override
  String recordsWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'blurry': 'It is blurry.',
      'handwriting': 'The writing could not be read.',
      'other': 'We are not sure.',
    });
    return '$_temp0';
  }

  @override
  String recordsCouldBe(String a, String b) {
    return 'It could be $a or $b.';
  }

  @override
  String recordsWeRead(String value) {
    return 'We read $value.';
  }

  @override
  String get recordsWhichOne => 'Which one is on the paper?';

  @override
  String get recordsValue => 'Value';

  @override
  String recordsValueIn(String unit) {
    return 'Value in $unit';
  }

  @override
  String get recordsAsOnPaper => 'Exactly as on the paper. Blank if you cannot read it.';

  @override
  String get recordsCorrect => 'This is correct';

  @override
  String get recordsCorrection => 'Save correction';

  @override
  String get recordsLeaveBlank => 'Leave it blank';

  @override
  String get recordsSeeOriginal => 'See the original';

  @override
  String get recordsNotADay => 'This is not a day. Choose one';

  @override
  String get recordsAhead => 'That day is still to come';

  @override
  String get recordsDiscard => 'Discard';

  @override
  String get recordsDiscardAsk => 'Leave without saving?';

  @override
  String get recordsDiscardSub => 'What you checked is lost.';

  @override
  String get recordsStay => 'Keep checking';

  @override
  String get recordsDiscarded => 'Discarded. Nothing was saved';

  @override
  String get recordsSaved => 'Saved';

  @override
  String recordsSavedWhere(String title, String category) {
    return '$title is in $category, with the original.';
  }

  @override
  String get recordsPaperSaved => 'Original saved';

  @override
  String recordsPaperSavedWhere(String category) {
    return 'It is in $category as a document only. Your scores do not change.';
  }

  @override
  String recordsDrafts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n values are still drafts',
      one: '1 value is still a draft',
    );
    return '$_temp0';
  }

  @override
  String recordsCameIn(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new records came in from $name.',
      one: '1 new record came in from $name.',
      zero: '$name has nothing new.',
    );
    return '$_temp0';
  }

  @override
  String get recordsSeeRecord => 'See the record';

  @override
  String get recordsSeeRecords => 'See the records';

  @override
  String get recordsDone => 'Done';

  @override
  String get recordsBodyMap => 'Body map';

  @override
  String get recordsFigure => 'Body, front view. Choose a part';

  @override
  String get recordsAllParts => 'All body parts';

  @override
  String get recordsPartsHint => 'Heart, sleep, cholesterol';

  @override
  String get recordsWatch => 'Keep an eye on this';

  @override
  String get recordsWatchList => 'Keep an eye on';

  @override
  String get recordsNothingFound => 'Nothing stands out';

  @override
  String recordsAskAbout(String values) {
    return 'Ask a doctor about $values.';
  }

  @override
  String get recordsLookAt => 'Needs a look';

  @override
  String get recordsRest => 'The rest';

  @override
  String recordsAllOf(String n) {
    return 'All $n';
  }

  @override
  String recordsNoPart(String typed) {
    return 'Nothing for “$typed”';
  }

  @override
  String get recordsClearSearch => 'Clear search';

  @override
  String recordsSayPart(String part, String score, String state) {
    return '$part, $score of 100, $state';
  }

  @override
  String get recordsScoresNote =>
      'Scores come from your labs and papers. They are not a diagnosis. Talk to a doctor before you act on them.';

  @override
  String get recordsScoreNote => 'The score is not a diagnosis. Ask a doctor before you act on it.';

  @override
  String get recordsNoScores => 'No scores yet';

  @override
  String get recordsNoScoresWords => 'They come from your lab reports.';

  @override
  String get recordsOf100 => 'of 100';

  @override
  String get recordsBehind => 'Records';

  @override
  String get recordsAllTests => 'All tests';

  @override
  String get recordsTrack => 'Track this';

  @override
  String get recordsTrackStop => 'Stop tracking';

  @override
  String recordsTracked(String part) {
    return 'Tracking $part';
  }

  @override
  String recordsTrackEnded(String part) {
    return 'Stopped tracking $part';
  }

  @override
  String get recordsShareSummary => 'Share summary';

  @override
  String recordsPartSummary(String part) {
    return '$part summary';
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
  String recordGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'tests': 'Tests',
      'medicines': 'Medicines',
      'visits': 'Visits',
      'stays': 'Stays',
      'vaccines': 'Vaccines',
      'wellness': 'Wellness',
      'papers': 'Papers',
      'keptInApp': 'Kept in this app',
      'other': '$group',
    });
    return '$_temp0';
  }

  @override
  String recordCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'Lab reports',
      'imaging': 'Imaging reports',
      'biopsies': 'Biopsy results',
      'prescriptions': 'Prescriptions',
      'visitNotes': 'Doctor\'s notes',
      'dischargeSummaries': 'Discharge summaries',
      'admissions': 'Intake forms',
      'surgeries': 'Surgery notes',
      'vaccinations': 'Vaccination records',
      'vitals': 'Vitals',
      'mentalHealth': 'Mental health notes',
      'therapy': 'Therapy notes',
      'dentalAndVision': 'Dental and vision',
      'allergies': 'Allergies',
      'familyHistory': 'Family history',
      'insurance': 'Insurance and billing',
      'emergencyContacts': 'Emergency contacts',
      'directives': 'Advance directives',
      'consentForms': 'Consent forms',
      'selfTracking': 'Personal tracking',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordCategoryShort(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'Lab',
      'imaging': 'Imaging',
      'biopsies': 'Biopsy',
      'prescriptions': 'Medicines',
      'visitNotes': 'Notes',
      'dischargeSummaries': 'Discharge',
      'admissions': 'Intake',
      'surgeries': 'Surgery',
      'vaccinations': 'Vaccines',
      'vitals': 'Vitals',
      'mentalHealth': 'Mental health',
      'therapy': 'Therapy',
      'dentalAndVision': 'Dental and vision',
      'allergies': 'Allergies',
      'familyHistory': 'Family',
      'insurance': 'Insurance',
      'emergencyContacts': 'Emergency contacts',
      'directives': 'Directives',
      'consentForms': 'Consent',
      'selfTracking': 'Tracking',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'onFile': 'On file',
      'signed': 'Signed',
      'active': 'Active',
      'ended': 'Ended',
      'originalOnly': 'Original only',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String resultFlag(String flag) {
    String _temp0 = intl.Intl.selectLogic(flag, {
      'normal': 'In range',
      'negative': 'Negative',
      'benign': 'Benign',
      'borderline': 'Borderline',
      'low': 'Low',
      'high': 'High',
      'positive': 'Positive',
      'abnormal': 'Not in range',
      'critical': 'Critical',
      'pending': 'Pending',
      'notReviewed': 'Not reviewed',
      'other': '$flag',
    });
    return '$_temp0';
  }

  @override
  String recordResults(String flag, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n borderline results',
      one: '1 borderline result',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n low results', one: '1 low result');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n high results', one: '1 high result');
    String _temp3 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n positive results',
      one: '1 positive result',
    );
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n results not in range',
      one: '1 result not in range',
    );
    String _temp5 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n critical results',
      one: '1 critical result',
    );
    String _temp6 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n results pending', one: '1 result pending');
    String _temp7 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n results not reviewed',
      one: '1 result not reviewed',
    );
    String _temp8 = intl.Intl.selectLogic(flag, {
      'borderline': '$_temp0',
      'low': '$_temp1',
      'high': '$_temp2',
      'positive': '$_temp3',
      'abnormal': '$_temp4',
      'critical': '$_temp5',
      'pending': '$_temp6',
      'other': '$_temp7',
    });
    return '$_temp8';
  }

  @override
  String recordsNeedLook(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n need a look', one: '1 needs a look');
    return '$_temp0';
  }

  @override
  String recordNextDue(String date) {
    return 'Next due $date';
  }

  @override
  String recordWasDue(String date) {
    return 'Was due $date';
  }
}
