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
  String get tabToday => 'Today';

  @override
  String get tabInbox => 'Follow-ups';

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
  String dayOver(String date, int seen, int waiting) {
    return '$date, $seen seen, $waiting waiting';
  }

  @override
  String daySayDial(String name, int seen, int left) {
    return '$name is next. $seen seen today, $left to come';
  }

  @override
  String get dayStart => 'Start the visit';

  @override
  String get dayFeeDue => 'fee due';

  @override
  String get dayNotHere => 'not here yet';

  @override
  String dayRepliesNeedYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n replies need you',
      one: '1 reply needs you',
    );
    return '$_temp0';
  }

  @override
  String get dayAfterThat => 'After that';

  @override
  String get dayNobody => 'No one is waiting';

  @override
  String get dayAddWalkIn => 'Add a walk-in';

  @override
  String get dayNextFree => 'Next free time';

  @override
  String get dayName => 'Name';

  @override
  String get dayNameNeeded => 'Enter a name';

  @override
  String get dayReason => 'Reason, if they say';

  @override
  String get dayReasonHint => 'Such as cough';

  @override
  String get dayAddToQueue => 'Add to the queue';

  @override
  String dayInQueue(String name, String time) {
    return '$name is in the queue for $time';
  }

  @override
  String get dayAgeNotRecorded => 'Age not recorded';

  @override
  String get dayHereWaiting => 'Here, waiting';

  @override
  String get dayNotHereSign => 'Not here yet';

  @override
  String dayBookedOn(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'whatsapp': 'Booked on WhatsApp',
      'app': 'Booked on the app',
      'other': 'Walked in',
    });
    return '$_temp0';
  }

  @override
  String dayFee(String state, String amount) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'due': '$amount due',
      'paid': 'Paid $amount',
      'back': '$amount refunded',
      'other': '$amount',
    });
    return '$_temp0';
  }

  @override
  String get dayTakeNext => 'Take next';

  @override
  String dayIsNext(String name) {
    return '$name is next';
  }

  @override
  String get dayFollowUps => 'Follow-ups';

  @override
  String get dayShow => 'Show';

  @override
  String get dayNeedsYou => 'Needs you';

  @override
  String get dayRoutine => 'Routine';

  @override
  String get dayRedFlag => 'Possible red flag';

  @override
  String get dayPleaseReview => 'Please review';

  @override
  String get dayAMessage => 'A message';

  @override
  String daySaySymptoms(String name, String symptoms) {
    return '$name: $symptoms';
  }

  @override
  String dayNewSince(String symptoms) {
    return 'New since the visit: $symptoms.';
  }

  @override
  String dayStillThere(int n, String symptoms) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Not gone after $n days: $symptoms.',
      one: 'Not gone after 1 day: $symptoms.',
      zero: 'Not gone: $symptoms.',
    );
    return '$_temp0';
  }

  @override
  String get dayFeelsWorse => 'Feels worse.';

  @override
  String dayStarted(String names) {
    return 'Started $names.';
  }

  @override
  String dayYouCalled(String ago) {
    return 'You opened the call $ago.';
  }

  @override
  String dayYouWrote(String ago) {
    return 'You wrote $ago.';
  }

  @override
  String dayOfferOpen(String time) {
    return 'Visit offered for $time, no answer yet.';
  }

  @override
  String dayOfferTaken(String name, String time) {
    return '$name comes at $time.';
  }

  @override
  String dayOfferOther(String name, String time) {
    return '$name cannot come at $time.';
  }

  @override
  String dayCall(String name) {
    return 'Call $name';
  }

  @override
  String get dayCallAgain => 'Call again';

  @override
  String dayWriteTo(String name) {
    return 'Write to $name';
  }

  @override
  String get dayMarkDone => 'Mark as done';

  @override
  String get dayOffer => 'Offer a visit today';

  @override
  String dayOffered(String time) {
    return 'Visit offered for $time';
  }

  @override
  String get dayNoTimeToday => 'No free time is left today';

  @override
  String get dayFollowUpOff => 'This patient stopped messages. Please call.';

  @override
  String get daySendAdvice => 'Send my advice';

  @override
  String dayIsDone(String name) {
    return '$name is done';
  }

  @override
  String dayNeedsAgain(String name) {
    return '$name needs you again';
  }

  @override
  String get dayThen => 'Then';

  @override
  String get dayAiSorts => 'AI only sorts and translates, never advises.';

  @override
  String get dayNoReply => 'No reply needs you';

  @override
  String get dayAiCanMiss => 'AI sorts these and can miss one.';

  @override
  String get daySeeRoutine => 'See routine replies';

  @override
  String get dayOnTrack => 'On track';

  @override
  String get dayAsPlanned => 'Took medicines as planned';

  @override
  String dayOnTrackMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n patients on track',
      one: '1 patient on track',
    );
    return '$_temp0';
  }

  @override
  String get dayOnTrackNote => 'Took medicines as planned. AI sorted these and can be wrong.';

  @override
  String get dayReadAll => 'Mark all as read';

  @override
  String dayMarkedRead(int n) {
    return '$n marked as read';
  }

  @override
  String get dayRefills => 'Refill requests';

  @override
  String get dayRefillsNote => 'Check the dose and the last visit first.';

  @override
  String dayRefillOf(String name, String date) {
    return '$name, seen $date';
  }

  @override
  String dayRefillNoVisit(String name) {
    return '$name, no visit recorded';
  }

  @override
  String dayApprove(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Approve $n refills',
      one: 'Approve refill',
      zero: 'Approve refill',
    );
    return '$_temp0';
  }

  @override
  String dayApproved(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n refills approved', one: 'Refill approved');
    return '$_temp0';
  }

  @override
  String dayRefillDone(String medicine) {
    return '$medicine, refill approved';
  }

  @override
  String get dayReadDone => 'Marked as read';

  @override
  String get dayNoRoutine => 'No routine replies';

  @override
  String get dayNothingDone => 'Nothing is done yet';

  @override
  String dayPutBack(String name) {
    return 'Put $name back';
  }

  @override
  String get walkIn => 'Walk-in';

  @override
  String get thePatient => 'the patient';

  @override
  String get thePatientFirst => 'The patient';

  @override
  String sex(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'female': 'female', 'male': 'male', 'other': 'other'});
    return '$_temp0';
  }

  @override
  String get agoNow => 'Just now';

  @override
  String agoMinutes(int n) {
    return '$n min ago';
  }

  @override
  String agoHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n hours ago', one: '1 hour ago');
    return '$_temp0';
  }

  @override
  String dayNumber(int n) {
    return 'Day $n';
  }

  @override
  String allergyTo(String names) {
    return '$names allergy';
  }

  @override
  String get allergyNone => 'No known allergies';

  @override
  String get allergyNotAsked => 'Allergies not recorded';

  @override
  String prescribedUnit(String unit, num n) {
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
  String prescribedFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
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
  String twoWith(String first, String last) {
    return '$first and $last';
  }

  @override
  String forDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get goesOn => 'Goes on';

  @override
  String symptom(String symptom) {
    String _temp0 = intl.Intl.selectLogic(symptom, {
      'dizzy': 'Dizzy',
      'shakyOrSweaty': 'Shaky or sweaty',
      'nausea': 'Nausea',
      'vomiting': 'Vomiting',
      'skippedDose': 'Skipped a dose',
      'fever': 'Fever',
      'other': '$symptom',
    });
    return '$_temp0';
  }

  @override
  String feeling(String feeling) {
    String _temp0 = intl.Intl.selectLogic(feeling, {
      'better': 'Better',
      'same': 'Same',
      'worse': 'Worse',
      'other': '$feeling',
    });
    return '$_temp0';
  }

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get notYet => 'Not yet';

  @override
  String sayTabInbox(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Follow-ups, $n replies need you',
      one: 'Follow-ups, 1 reply needs you',
    );
    return '$_temp0';
  }
}
