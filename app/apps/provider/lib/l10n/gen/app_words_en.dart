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
  String get noInternet => 'No internet';

  @override
  String noInternetSince(String at) {
    return 'No internet, updated $at';
  }

  @override
  String get mayBeOld => 'Some of this may be old';

  @override
  String mayBeOldSince(String at) {
    return 'Some of this is from $at';
  }

  @override
  String get refresh => 'Reload';

  @override
  String get needsInternet => 'This page needs the internet';

  @override
  String get needsInternetToo => 'This needs the internet';

  @override
  String get notLoaded => 'Not loaded';

  @override
  String get consultVisit => 'Visit';

  @override
  String get consultAskFirst => 'Ask before you prescribe';

  @override
  String get consultListening => 'Listening';

  @override
  String get consultWriting => 'Writing it down';

  @override
  String get consultPaused => 'Paused';

  @override
  String get consultNotRecording => 'Not recording';

  @override
  String get consultStart => 'Start';

  @override
  String get consultPause => 'Pause';

  @override
  String consultAgreedAtCheckIn(String name) {
    return '$name agreed to recording at check-in.';
  }

  @override
  String get consultAudioDeleted => 'Audio is deleted once you sign.';

  @override
  String consultAgrees(String name) {
    return '$name agrees to recording';
  }

  @override
  String get consultAskFirstAudio => 'Ask first. Audio is deleted once you sign.';

  @override
  String get consultCannotRecord => 'This app cannot record yet. Write the prescription yourself.';

  @override
  String get consultNoMicrophone => 'The microphone is not allowed. You can still write the prescription.';

  @override
  String get consultOpenSettings => 'Open settings';

  @override
  String get consultNotUsable => 'That recording could not be used. Please write it yourself.';

  @override
  String consultUnsent(String time) {
    return '$time is not written down yet. It is only on this phone.';
  }

  @override
  String get consultNotes => 'Notes';

  @override
  String get consultVitals => 'Vitals';

  @override
  String get consultVitalsAndHistory => 'Vitals and history';

  @override
  String get consultTests => 'Tests';

  @override
  String consultTestsMany(int n) {
    return 'Tests, $n';
  }

  @override
  String get consultDraft => 'Draft prescription';

  @override
  String get consultStopAndDraft => 'Stop and draft prescription';

  @override
  String get consultIsSigned => 'This visit is signed';

  @override
  String get consultSeePrescription => 'See the prescription';

  @override
  String get consultNothingHeard => 'Nothing heard yet.';

  @override
  String get consultYou => 'You';

  @override
  String get consultOwnNote => 'Your own note';

  @override
  String get consultOnlyClinic => 'Only the clinic sees this';

  @override
  String get consultDeleteRecording => 'Delete the recording';

  @override
  String get consultDeleteTitle => 'Delete the recording?';

  @override
  String get consultDeleteAudio => 'Audio and text go';

  @override
  String get consultDraftStays => 'The draft stays';

  @override
  String get consultDeleteIt => 'Delete';

  @override
  String get consultDeleted => 'Recording deleted';

  @override
  String get consultNothingRecorded => 'Nothing recorded yet.';

  @override
  String get consultHas => 'Has';

  @override
  String get consultTakes => 'Takes';

  @override
  String get consultLastVisit => 'Last visit';

  @override
  String consultWhatShared(String name) {
    return 'What $name tracked';
  }

  @override
  String get consultSharedLogged => 'The patient sees that you looked';

  @override
  String get consultTestsToOrder => 'Tests to order';

  @override
  String get consultAnotherTest => 'Another test';

  @override
  String get consultWhen => 'When';

  @override
  String get consultNow => 'Now';

  @override
  String consultInMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'In $n months', one: 'In 1 month');
    return '$_temp0';
  }

  @override
  String consultIsAllergic(String name) {
    return 'Is $name allergic to a medicine?';
  }

  @override
  String get consultMedicine => 'Medicine';

  @override
  String get consultMedicineHint => 'Such as penicillin';

  @override
  String get consultMoreThanOne => 'More than one? Put a comma between them.';

  @override
  String get consultAllergyNeeded => 'Enter a medicine, or choose None known';

  @override
  String get consultNoneKnown => 'None known';

  @override
  String consultRemoveAllergy(String names) {
    return 'Remove the allergy to $names?';
  }

  @override
  String get consultRemove => 'Remove';

  @override
  String get consultPrescription => 'Prescription';

  @override
  String get consultMedicines => 'Medicines';

  @override
  String get consultAdd => 'Add';

  @override
  String get consultReady => 'Ready for you to sign';

  @override
  String get consultNothingWritten => 'Nothing is written yet';

  @override
  String consultIncompleteMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lines are not complete',
      one: '1 line is not complete',
    );
    return '$_temp0';
  }

  @override
  String consultChangedMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n doses changed', one: '1 dose changed');
    return '$_temp0';
  }

  @override
  String consultCannotStay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n medicines cannot stay',
      one: 'One medicine cannot stay',
    );
    return '$_temp0';
  }

  @override
  String get consultAllergiesFirst => 'One question first';

  @override
  String get consultAiDraft => 'AI draft. Check each line.';

  @override
  String get consultAiAddsNothing => 'Add what you prescribe. AI adds nothing.';

  @override
  String get consultNothingUnderstood => 'Nothing was understood. Add what you prescribe.';

  @override
  String consultCheck(String medicine) {
    return 'Check $medicine';
  }

  @override
  String get consultAskAllergies => 'Ask about allergies';

  @override
  String get consultSign => 'Sign';

  @override
  String consultHit(String medicine, String allergy) {
    return '$medicine and the allergy to $allergy';
  }

  @override
  String get consultChangeOrRemove => 'Change or remove it before you sign.';

  @override
  String get consultClashesNotChecked => 'Clashes between medicines are not checked.';

  @override
  String consultNoneByName(String allergy) {
    return 'Name search: no $allergy';
  }

  @override
  String get consultBrandsNotChecked => 'Brands, clashes not checked';

  @override
  String get consultNew => 'New';

  @override
  String get consultIncomplete => 'Not complete';

  @override
  String consultPerDay(String was, String now) {
    return 'Was $was, now $now daily';
  }

  @override
  String consultWas(String dose) {
    return 'Was $dose';
  }

  @override
  String consultYouSaid(String words) {
    return 'You said “$words”';
  }

  @override
  String get consultFromVisit => 'Heard in this visit';

  @override
  String get consultYouTyped => 'You typed this';

  @override
  String get consultFromLast => 'From the last prescription';

  @override
  String get consultNotAsLast => 'Not the same as last time.';

  @override
  String get consultNotAsHeard => 'Not what the draft said.';

  @override
  String get consultNoLength => 'No end given';

  @override
  String get consultConfirmDose => 'Confirm this dose';

  @override
  String consultConfirmed(String medicine) {
    return '$medicine confirmed';
  }

  @override
  String get consultChange => 'Change';

  @override
  String consultRemoved(String medicine) {
    return '$medicine removed';
  }

  @override
  String get consultAddMedicine => 'Add a medicine';

  @override
  String get consultAddMedicineNow => 'Add medicine';

  @override
  String consultIsAllergicTo(String name, String allergy) {
    return '$name is allergic to $allergy';
  }

  @override
  String get consultNameNeeded => 'Enter the name';

  @override
  String get consultStrength => 'Strength';

  @override
  String get consultStrengthHint => 'Such as 500 mg';

  @override
  String get consultStrengthNeeded => 'Enter the strength';

  @override
  String get consultAmount => 'How much each time';

  @override
  String get consultAmountNeeded => 'Enter a number, such as 1 or 0.5';

  @override
  String get consultUnit => 'Of what';

  @override
  String get consultUnitHint => 'Tablet, ml, drops';

  @override
  String get consultUnitNeeded => 'Choose tablet, ml or another';

  @override
  String get consultTimesNeeded => 'Choose when, or write it under Anything else';

  @override
  String get consultFood => 'Food';

  @override
  String get consultGoesOn => 'Goes on without an end';

  @override
  String get consultGoesOnNote => 'Until you stop it';

  @override
  String get consultDays => 'For how many days';

  @override
  String get consultDaysNeeded => 'Enter for how long';

  @override
  String get consultAnythingElse => 'Anything else';

  @override
  String get consultAnythingHint => 'Such as only when needed';

  @override
  String get consultAlsoOnIt => 'Also on it';

  @override
  String get consultDiagnosis => 'Diagnosis';

  @override
  String get consultAddDiagnosis => 'Add a diagnosis';

  @override
  String get consultAnotherDiagnosis => 'Another diagnosis';

  @override
  String consultSuspected(String diagnosis) {
    return '$diagnosis, suspected';
  }

  @override
  String get consultOnlySuspected => 'Only suspected';

  @override
  String get consultTestsNow => 'Tests, now';

  @override
  String consultTestsInMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tests, in $n months',
      one: 'Tests, in 1 month',
    );
    return '$_temp0';
  }

  @override
  String get consultAddTest => 'Add a test';

  @override
  String get consultAdvice => 'Advice';

  @override
  String get consultAddAdvice => 'Add advice';

  @override
  String get consultWhatToDo => 'What should they do?';

  @override
  String get consultNextVisit => 'Next visit';

  @override
  String get consultAddNext => 'Add the next visit';

  @override
  String consultNextIn(int n) {
    return 'Next visit in $n days';
  }

  @override
  String get consultReminderOn => 'Reminder on';

  @override
  String get consultReminderOff => 'Reminder off';

  @override
  String get consultNone => 'None';

  @override
  String get consultRemindPatient => 'Remind the patient';

  @override
  String consultAround(String date) {
    return 'On $date';
  }

  @override
  String consultSignFor(String name) {
    return 'Sign for $name?';
  }

  @override
  String consultSignAndSend(String name) {
    return 'Sign and send to $name';
  }

  @override
  String get consultAllergies => 'Allergies';

  @override
  String get consultLookAgain => 'The draft has changed. Nothing was signed. Look again.';

  @override
  String get consultNotTheDoctor => 'Only the doctor of this visit can sign.';

  @override
  String get consultNotSigned => 'Nothing was signed or sent';

  @override
  String get consultSigned => 'Signed';

  @override
  String consultCanOpen(String name) {
    return '$name can open the prescription now.';
  }

  @override
  String get consultRecordingDeleted => 'The recording is deleted.';

  @override
  String get consultNextPatient => 'Next patient';

  @override
  String get consultBackToToday => 'Back to today';

  @override
  String consultSeeItAs(String name) {
    return 'See it as $name';
  }

  @override
  String get consultShared => 'Shared page';

  @override
  String get consultStartVisit => 'Start the visit';

  @override
  String consultSharedUntil(String time) {
    return 'Shared until $time';
  }

  @override
  String get consultNotShared => 'This page is not shared';

  @override
  String get consultNotSharedNote => 'The patient has not shared it, or has stopped.';

  @override
  String consultSince(String date) {
    return 'Since $date';
  }

  @override
  String consultSinceUnchecked(String date) {
    return 'Since $date, not checked';
  }

  @override
  String get consultAll => 'All';

  @override
  String get consultAllMeasures => 'All measures';

  @override
  String get consultPressure => 'Pressure';

  @override
  String get consultMeasuredAtHome => 'Measured at home, not checked';

  @override
  String get consultDosesTaken => 'Doses';

  @override
  String consultOfDoses(int n) {
    return 'of $n doses';
  }

  @override
  String consultReadings(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n readings', one: '1 reading');
    return '$_temp0';
  }

  @override
  String get consultNoChange => 'no change';

  @override
  String consultBefore(String value) {
    return 'was $value';
  }

  @override
  String consultBand(String name, String low, String high) {
    return '$name, target $low to $high';
  }

  @override
  String consultSayLine(String name, int n, String first, String last) {
    return '$name over $n readings, from $first to $last';
  }

  @override
  String get consultTalkAbout => 'Talk about';

  @override
  String consultLastTested(String date) {
    return 'Last $date';
  }

  @override
  String get consultTestDue => 'Never tested here';

  @override
  String consultScan(String name) {
    return '$name scans this once, within 24 hours.';
  }

  @override
  String consultCode(String name) {
    return 'Code for the visit of $name';
  }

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
  String get dayRepliesMissing => 'Replies could not be loaded';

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
      'app': 'Booked in the app',
      'website': 'Booked on the website',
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
  String dayRedFlagWith(String symptoms) {
    return 'Possible red flag: $symptoms';
  }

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
  String dayCallAgain(String name) {
    return 'Call $name again';
  }

  @override
  String dayOpenReadings(String name) {
    return 'Open the readings of $name';
  }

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
  String get dayAiSorts => 'AI only sorts and translates. It never sends advice by itself.';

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
  String get dayToCall => 'To call';

  @override
  String get dayWithoutApp => 'Check-in, no app';

  @override
  String get dayToCallNote => 'Their check-in is due, and they have no app.';

  @override
  String get dayNoNumber => 'No phone number';

  @override
  String dayVisitedOn(String date) {
    return 'Visit on $date';
  }

  @override
  String get daySeen => 'Seen, stop ringing';

  @override
  String daySeenAt(String ago) {
    return 'Seen $ago';
  }

  @override
  String get linkPagesMessage => 'Message';

  @override
  String get linkPagesSend => 'Send';

  @override
  String linkPagesCall(String name) {
    return 'Call $name';
  }

  @override
  String get linkPagesSample => 'Sample chat';

  @override
  String get linkPagesNothingSent => 'Nothing here is sent';

  @override
  String get linkPagesNobodyCalled => 'Only a sample. Nobody is called.';

  @override
  String get linkPagesAnswers => 'Answers';

  @override
  String linkPagesFromDoctor(String time) {
    return '$time, from the doctor';
  }

  @override
  String linkPagesAutomatic(String time) {
    return '$time, automatic';
  }

  @override
  String linkPagesDayAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Day $n after the visit',
      zero: 'Day of the visit',
    );
    return '$_temp0';
  }

  @override
  String get linkPagesChat => 'Chat';

  @override
  String get linkPagesNoChat => 'This chat is not here';

  @override
  String get linkPagesNoChatNote => 'It may be older than the list of follow-ups.';

  @override
  String get linkPagesMessagesOff => 'They stopped messages. Please call.';

  @override
  String get linkPagesYourVisit => 'Your visit';

  @override
  String get linkPagesNoVisit => 'This link shows no visit';

  @override
  String get linkPagesNoVisitNote => 'Ask the clinic to send it again.';

  @override
  String get linkPagesDailyTablets => 'Tablets';

  @override
  String get linkPagesMedicines => 'Medicines';

  @override
  String get linkPagesReminders => 'Reminders';

  @override
  String get linkPagesOn => 'On';

  @override
  String get linkPagesOff => 'Off';

  @override
  String linkPagesSomeOn(int n, int all) {
    return '$n of $all';
  }

  @override
  String get linkPagesAskAmount => 'The amount is not written here. Ask the clinic.';

  @override
  String get linkPagesClose => 'Close';

  @override
  String get linkPagesRemindMe => 'Remind me';

  @override
  String get linkPagesTapForTime => 'Tap a line to change its time';

  @override
  String get linkPagesRemindersGoOn => 'Reminders go on until you switch them off.';

  @override
  String get linkPagesNoNotifications => 'Your phone does not allow notifications, so nothing is on.';

  @override
  String get linkPagesOpenSettings => 'Open phone settings';

  @override
  String get linkPagesNext => 'Next visit';

  @override
  String get linkPagesBooked => 'Booked';

  @override
  String get linkPagesCallToChange => 'Call to change it';

  @override
  String get linkPagesCheckIn => 'Check-in';

  @override
  String get linkPagesSent => 'Sent';

  @override
  String linkPagesLog(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {'glucose': 'Log sugar', 'other': 'Log a reading'});
    return '$_temp0';
  }

  @override
  String get linkPagesTests => 'Tests';

  @override
  String linkPagesInMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'In $n months', one: 'In 1 month');
    return '$_temp0';
  }

  @override
  String linkPagesTestsBy(String date) {
    return 'Tests, by $date';
  }

  @override
  String get linkPagesAnyLab => 'At a lab you choose';

  @override
  String get linkPagesMyRecord => 'Your record';

  @override
  String get linkPagesWhoSees => 'Who sees it';

  @override
  String linkPagesDoctorGets(String doctor) {
    return '$doctor gets your check-in.';
  }

  @override
  String get linkPagesAdvice => 'Advice';

  @override
  String linkPagesTranslated(String original) {
    return 'Translated by a machine from: $original';
  }

  @override
  String linkPagesSignedBy(String doctor) {
    return 'Signed by $doctor';
  }

  @override
  String get linkPagesPrescription => 'Prescription';

  @override
  String get linkPagesDownload => 'Download prescription';

  @override
  String get linkPagesValue => 'Value';

  @override
  String linkPagesValueIn(String unit) {
    return 'Value in $unit';
  }

  @override
  String get linkPagesNumberNeeded => 'Enter a number';

  @override
  String linkPagesNumberBetween(String low, String high) {
    return 'Enter a number from $low to $high';
  }

  @override
  String get linkPagesOnlyHere => 'Kept on this phone only';

  @override
  String get linkPagesSavedHere => 'Saved on this phone';

  @override
  String linkPagesDayCheckIn(int n) {
    return 'Day $n check-in';
  }

  @override
  String linkPagesStep(int at, int of) {
    return 'Step $at of $of';
  }

  @override
  String get linkPagesHowAreYou => 'How are you feeling?';

  @override
  String linkPagesDaysOn(int n, String medicine) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days on $medicine',
      one: '1 day on $medicine',
    );
    return '$_temp0';
  }

  @override
  String linkPagesSinceVisit(String date) {
    return 'Since the visit on $date';
  }

  @override
  String get linkPagesAnyOfThese => 'Any of these?';

  @override
  String get linkPagesAllThatFit => 'Pick all that fit';

  @override
  String get linkPagesNoneOfThese => 'None of these';

  @override
  String linkPagesAnythingElse(String doctor) {
    return 'Anything else for $doctor?';
  }

  @override
  String get linkPagesCanBeEmpty => 'You can leave it empty';

  @override
  String get linkPagesYourWords => 'In your own words';

  @override
  String get linkPagesUnwell => 'Faint or very unwell?';

  @override
  String get linkPagesUnwellNow => 'Call 112 or go to the nearest hospital now.';

  @override
  String get linkPagesUnwellNoWait => 'Call 112 or go to the nearest hospital. Don’t wait for a reply.';

  @override
  String get linkPagesNextStep => 'Next';

  @override
  String linkPagesSendTo(String doctor) {
    return 'Send to $doctor';
  }

  @override
  String linkPagesSentTo(String doctor) {
    return 'Sent to $doctor';
  }

  @override
  String get linkPagesNotRead => 'The doctor may not have read it yet.';

  @override
  String get linkPagesWhoCanSee => 'Who can see your record';

  @override
  String linkPagesUntil(String date) {
    return 'Until $date';
  }

  @override
  String get linkPagesNeverOpened => 'Not opened yet';

  @override
  String linkPagesKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'Visits',
      'prescription': 'Prescriptions',
      'diagnosticReport': 'Lab reports',
      'wellness': 'Home readings',
      'immunization': 'Vaccines',
      'invoice': 'Bills',
      'dischargeSummary': 'Hospital stays',
      'other': 'Other papers',
    });
    return '$_temp0';
  }

  @override
  String get linkPagesNobody => 'No one can see it now';

  @override
  String get linkPagesNobodyNote => 'What was already seen or saved stays with them.';

  @override
  String get linkPagesWhoSaw => 'Who saw your records';

  @override
  String get linkPagesLastTimeOnly => 'Only the last time is kept here';

  @override
  String get linkPagesIfYouAgree => 'Only if you agree';

  @override
  String linkPagesCheckInsUntil(String date) {
    return 'Check-ins, until $date';
  }

  @override
  String get linkPagesSayFollowUp => 'Reminders and check-ins of the clinic';

  @override
  String get linkPagesImprove => 'Improve EMD';

  @override
  String get linkPagesAnonymised => 'With your anonymised data';

  @override
  String get linkPagesSayImprove => 'Improve EMD with your anonymised data';

  @override
  String linkPagesNowSees(String name, int n, int all) {
    return '$name can see $n of $all kinds';
  }

  @override
  String linkPagesStop(String name) {
    return 'Stop $name?';
  }

  @override
  String get linkPagesStopNote => 'This stops future access. What they saw or saved stays with them.';

  @override
  String get linkPagesWithdrawAccess => 'Withdraw access';

  @override
  String get linkPagesKeepSharing => 'Keep sharing';

  @override
  String linkPagesStopped(String name) {
    return '$name can no longer see your record';
  }

  @override
  String get linkPagesChange => 'Change';

  @override
  String get linkPagesWithdraw => 'Withdraw';

  @override
  String get linkPagesOrderOnly => 'The test order only';

  @override
  String get linkPagesWhy => 'Why';

  @override
  String get linkPagesEnds => 'Ends';

  @override
  String get linkPagesLastUsed => 'Last used';

  @override
  String get linkPagesTreatment => 'Your treatment at this clinic';

  @override
  String linkPagesToRun(String tests) {
    return 'To run the tests your doctor ordered: $tests';
  }

  @override
  String get linkPagesWhatCanTheySee => 'What can they see?';

  @override
  String get linkPagesNothingChosen => 'To share nothing, go back and withdraw.';

  @override
  String get linkPagesInTheApp => 'In the app';

  @override
  String get linkPagesBook => 'Book a visit';

  @override
  String get linkPagesPickTime => 'Pick a time';

  @override
  String get linkPagesFreeTimes => 'Free times';

  @override
  String get linkPagesNoTimes => 'No free times';

  @override
  String get linkPagesNoTimesNote => 'Please call the clinic.';

  @override
  String get linkPagesEmergency => 'Emergency? Call 112.';

  @override
  String get linkPagesWhoFor => 'Who is it for?';

  @override
  String get linkPagesName => 'Name';

  @override
  String get linkPagesNameNeeded => 'Write a name';

  @override
  String get linkPagesPhone => 'Phone';

  @override
  String get linkPagesPhoneWhy => 'Only for this visit';

  @override
  String get linkPagesPhoneNeeded => 'Write 10 digits';

  @override
  String get linkPagesBookIt => 'Book';

  @override
  String linkPagesBookFor(String fee) {
    return 'Book, $fee';
  }

  @override
  String get linkPagesTimeTaken => 'Somebody just took this time. Pick another.';

  @override
  String linkPagesPayThere(String fee) {
    return '$fee, pay at the clinic';
  }

  @override
  String linkPagesCallsYou(String phone) {
    return 'The clinic calls $phone';
  }

  @override
  String get linkPagesShareRecords => 'Share your records';

  @override
  String get linkPagesShareRecordsNote => 'With this clinic, for this visit. Withdraw any time.';

  @override
  String get linkPagesSignInFirst => 'Only a preview. You would sign in first.';

  @override
  String linkPagesPayNow(String fee) {
    return 'Pay $fee now';
  }

  @override
  String get linkPagesUpiSample => 'Only a preview. This would open your UPI app.';

  @override
  String get linkPagesCancel => 'Cancel the visit';

  @override
  String get linkPagesCancelAsk => 'Cancel this visit?';

  @override
  String get linkPagesKeep => 'Keep it';

  @override
  String get linkPagesCancelled => 'Cancelled. Nothing is booked.';

  @override
  String get linkPagesBirthYear => 'When were you born?';

  @override
  String get linkPagesBirthYearWhy => 'So that only you open this visit.';

  @override
  String get linkPagesYear => 'Year of birth';

  @override
  String get linkPagesWrongYear => 'That is not the year the clinic has.';

  @override
  String get linkPagesOpen => 'Open the visit';

  @override
  String get linkPagesCodeEnded => 'This code has ended';

  @override
  String get linkPagesCodeEndedNote => 'It opens once, for a day. Ask the clinic for a new one.';

  @override
  String get linkPagesToCalendar => 'Add to your calendar';

  @override
  String linkPagesVisitWith(String doctor) {
    return 'Visit, $doctor';
  }

  @override
  String get linkPagesGetApp => 'Get the app';

  @override
  String get linkPagesGetAppWhy => 'It asks how you are and reminds you';

  @override
  String get linkPagesNoStoreYet => 'The app is not in the store yet';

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
  String forDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String get goesOn => 'Ongoing';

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
