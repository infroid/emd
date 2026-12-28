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
  String get emergencyTitle => 'Emergency';

  @override
  String get emergencyPast => 'Past requests';

  @override
  String get emergencyHold => 'Hold 3 seconds';

  @override
  String get emergencyLetGo => 'Let go to cancel';

  @override
  String get emergencySaySos => 'SOS, hold 3 seconds. Ask for emergency help';

  @override
  String get emergencyNotHelp => 'No help is confirmed until a service answers.';

  @override
  String get emergencyOffline => 'You are offline, an SOS cannot be sent.';

  @override
  String get emergencyCallAndSay => 'Call 112 and say where you are.';

  @override
  String get emergencyCall112 => 'Call 112';

  @override
  String get emergencyMedicalId => 'Medical ID';

  @override
  String emergencySayMedicalId(String blood, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allergies',
      one: '1 allergy',
      zero: 'no allergies recorded',
    );
    return 'Medical ID, blood group $blood, $_temp0';
  }

  @override
  String get emergencyContacts => 'Contacts';

  @override
  String emergencySaved(int n) {
    return '$n saved';
  }

  @override
  String get emergencyLocation => 'Location';

  @override
  String emergencyPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'on': 'On',
      'notChecked': 'Not checked',
      'offInPrivacy': 'Off in Privacy',
      'refused': 'Blocked',
      'other': 'Not checked',
    });
    return '$_temp0';
  }

  @override
  String emergencyPlaceNotSent(String state) {
    return '$state, not sent';
  }

  @override
  String emergencyPlaceKey(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'on': 'On, share now',
      'notChecked': 'Not checked',
      'offInPrivacy': 'Off in Privacy',
      'refused': 'Blocked, not sent',
      'other': 'Not checked',
    });
    return '$_temp0';
  }

  @override
  String emergencySharedUntil(String time) {
    return 'Shared until $time';
  }

  @override
  String get emergencyNumbers => 'Ambulance 108, patient transport 102.';

  @override
  String get emergencyDemo => 'This demo sends nothing.';

  @override
  String emergencyOpenFrom(String time) {
    return 'Your SOS from $time is open';
  }

  @override
  String emergencyFailedFrom(String time) {
    return 'Your SOS from $time was not sent';
  }

  @override
  String get emergencyShow => 'Show';

  @override
  String get emergencyShowIt => 'Show it';

  @override
  String get emergencyAskTitle => 'Ask for emergency help?';

  @override
  String get emergencyAskSub => 'No help is confirmed until a service answers. Call 112 if you need it now.';

  @override
  String get emergencySend => 'Send request';

  @override
  String get emergencyYou => 'You';

  @override
  String get emergencyService => 'Emergency service';

  @override
  String get emergencySayNothingSent => 'From you to the emergency service. Nothing is sent yet';

  @override
  String get emergencyStillOpen => 'Your SOS is still open';

  @override
  String emergencyStillOpenSub(String time) {
    return 'It started $time. A new one does not close it.';
  }

  @override
  String get emergencyAnother => 'Send a new one';

  @override
  String get emergencyYours => 'Your SOS';

  @override
  String emergencyPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'sending': 'Sending your request',
      'waiting': 'No answer yet',
      'answered': 'A service answered',
      'notSent': 'Request not sent',
      'offline': 'Request not sent',
      'unsure': 'No reply came',
      'other': 'This request is over',
    });
    return '$_temp0';
  }

  @override
  String emergencyPhaseSub(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'sending': 'Nothing is confirmed.',
      'waiting': 'No help is confirmed.',
      'answered': 'Nobody is confirmed to have left for you.',
      'notSent': 'Nobody is on the way.',
      'offline': 'You are offline. Nobody is on the way.',
      'unsure': 'We do not know if it was sent.',
      'other': 'You find it in Past requests.',
    });
    return '$_temp0';
  }

  @override
  String emergencyDoNotWait(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'known': 'Do not wait, call 112.',
      'other': 'Do not wait, call 112 and say where you are.',
    });
    return '$_temp0';
  }

  @override
  String emergencyJustCall(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {'known': 'Call 112.', 'other': 'Call 112 and say where you are.'});
    return '$_temp0';
  }

  @override
  String get emergencyBackOnline => 'You are back online.';

  @override
  String emergencyTryOrCall(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'known': 'Try again now or call 112.',
      'other': 'Try again now, or call 112 and say where you are.',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTheirEstimate => 'Their estimate, not live. Nobody is confirmed to have left.';

  @override
  String get emergencyTheyLackIt => 'They do not have your location, so call 112 and say where you are.';

  @override
  String get emergencyWaiting => 'waiting';

  @override
  String get emergencySayWaiting => 'Sent, waiting for an answer';

  @override
  String get emergencyTheySay => 'min, they say';

  @override
  String emergencySayMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'They say $n minutes',
      one: 'They say 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get emergencyNoCrew => 'No crew yet';

  @override
  String get emergencyNotConfirmed => 'Not confirmed';

  @override
  String emergencySayTold(String who, String told) {
    return 'Your $who, $told';
  }

  @override
  String emergencyReached(int n, int all) {
    return '$n of $all reached';
  }

  @override
  String get emergencyMayBeOld => 'Offline, this may be old';

  @override
  String get emergencyCancel => 'Cancel request';

  @override
  String get emergencySendSms => 'Send SMS';

  @override
  String get emergencySaySms => 'Send an SMS to your contacts';

  @override
  String get emergencySms => 'I need help. Please call me now.';

  @override
  String emergencySmsPlace(String place) {
    return 'My location: $place';
  }

  @override
  String get emergencySayCallContacts => 'Call your contacts';

  @override
  String get emergencyNone => 'No SOS is open';

  @override
  String get emergencyDetails => 'Details';

  @override
  String get emergencyAttempt => 'Attempt';

  @override
  String get emergencyAnswered => 'Answered';

  @override
  String get emergencyCase => 'Case';

  @override
  String get emergencyCrew => 'Crew';

  @override
  String emergencyLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'firstResponder': 'first responder',
      'patientTransport': 'patient transport',
      'basicLifeSupport': 'basic life support',
      'advancedLifeSupport': 'advanced life support',
      'other': '$level',
    });
    return '$_temp0';
  }

  @override
  String emergencyConfirmedAt(String time) {
    return 'confirmed $time';
  }

  @override
  String get emergencyConnection => 'Connection';

  @override
  String emergencyConnectionIs(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'online': 'Online',
      'offline': 'Offline',
      'lost': 'Offline now, sent while online',
      'dropped': 'Dropped while sending',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String get emergencySent => 'Sent';

  @override
  String get emergencyTheyAccepted => 'They accepted';

  @override
  String get emergencyTriedToSend => 'Tried to send';

  @override
  String get emergencyGoesWithIt => 'Goes with it';

  @override
  String emergencyItem(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'location': 'Location',
      'medicalId': 'Medical ID',
      'contactList': 'Contact list',
      'abhaFacts': 'ABHA facts',
      'other': '$item',
    });
    return '$_temp0';
  }

  @override
  String get emergencyNothing => 'Nothing';

  @override
  String get emergencyTrial => 'Demo controls';

  @override
  String get emergencyTrialWhy => 'No emergency service is connected. Pick the answer to simulate.';

  @override
  String emergencyTrialAnswer(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'waiting': 'No answer',
      'answered': 'A service answers',
      'notSent': 'Sending fails',
      'offline': 'No connection',
      'other': '$answer',
    });
    return '$_temp0';
  }

  @override
  String emergencyTrialSub(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'waiting': 'The usual case here',
      'answered': 'A pretend control room accepts',
      'notSent': 'Delivery is not confirmed',
      'offline': 'Nothing leaves the phone',
      'other': '$answer',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTrialCrew => 'The answer names a crew';

  @override
  String get emergencyCancelTitle => 'Cancel this request?';

  @override
  String get emergencyCallGoesOn => 'Any 112 call stays open';

  @override
  String emergencyWhoHasIt(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'answered': 'A service has answered',
      'notSent': 'No service has it',
      'offline': 'No service has it',
      'unsure': 'A service may have it',
      'other': 'No service has answered',
    });
    return '$_temp0';
  }

  @override
  String emergencyCallsNobodyOff(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nobody': 'This does not stop a 112 call',
      'other': 'This does not stop 112 or a service',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTell112 => 'If you called 112, tell them yourself.';

  @override
  String get emergencyTellThem => 'A service may still come, so tell them.';

  @override
  String get emergencyCancelAndKeep => 'Cancel and keep a record';

  @override
  String get emergencyCancelling => 'Cancelling…';

  @override
  String get emergencyNotCancelled => 'Not cancelled';

  @override
  String get emergencyNotCancelledSub => 'The request is still open. Try again or call 112.';

  @override
  String get emergencyKeepOpen => 'Keep the request open';

  @override
  String get emergencyCancelledAnswered => 'Cancelled here. Tell the service yourself';

  @override
  String get emergencyCancelledUnanswered => 'Cancelled. No help was confirmed';

  @override
  String get emergencyShareTitle => 'Share your location';

  @override
  String get emergencyShareSub => 'No emergency service is told.';

  @override
  String get emergencyShareWith => 'Share with';

  @override
  String get emergencyHowLong => 'For how long';

  @override
  String emergencyHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String emergencyShareUntil(String time) {
    return 'Share until $time';
  }

  @override
  String get emergencySharing => 'Sharing…';

  @override
  String get emergencyNoPlace => 'We could not find where you are';

  @override
  String get emergencySharedTitle => 'Your location is shared';

  @override
  String emergencyTheySeeUntil(String time) {
    return 'They can see it until $time.';
  }

  @override
  String get emergencyStopSharing => 'Stop sharing';

  @override
  String get emergencyShareStopped => 'Sharing stopped';

  @override
  String get emergencyContactsTitle => 'Emergency contacts';

  @override
  String emergencyCalledFirst(String relation) {
    return '$relation, called first';
  }

  @override
  String emergencySayFirst(String name, String relation) {
    return '$name, $relation, called first. Change or remove';
  }

  @override
  String emergencyCallPerson(String name) {
    return 'Call $name';
  }

  @override
  String emergencySayCallPerson(String name, String phone) {
    return 'Call $name, $phone';
  }

  @override
  String get emergencyThen => 'Then';

  @override
  String get emergencyGoesWithSos => 'This list goes with every SOS.';

  @override
  String get emergencyAddContact => 'Add a contact';

  @override
  String get emergencyNoContacts => 'No contacts saved';

  @override
  String get emergencyNoContactsSub => 'Add someone who should know in an emergency.';

  @override
  String get emergencyChangeContact => 'Change a contact';

  @override
  String get emergencyName => 'Name';

  @override
  String get emergencyNameHint => 'Full name';

  @override
  String get emergencyPhone => 'Phone';

  @override
  String emergencyByText(String demo) {
    return 'They confirm by text. $demo';
  }

  @override
  String get emergencyNameWrong => 'Enter their name';

  @override
  String get emergencyPhoneShort => 'Enter the full number';

  @override
  String get emergencyPhoneDigits => 'Use digits only';

  @override
  String get emergencySaving => 'Saving…';

  @override
  String get emergencyGone => 'This contact is no longer saved';

  @override
  String get emergencyTheyAre => 'They are your';

  @override
  String get emergencyCallFirst => 'Call them first';

  @override
  String emergencyInsteadOf(String name) {
    return 'Instead of $name';
  }

  @override
  String get emergencyTheyGet => 'In an SOS they get';

  @override
  String get emergencyGetPlace => 'Your live location';

  @override
  String get emergencyGetSms => 'A message';

  @override
  String get emergencyGetUntil => 'Until the SOS ends';

  @override
  String get emergencySaveContact => 'Save contact';

  @override
  String get emergencyRemove => 'Remove';

  @override
  String emergencyRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get emergencyRemoveSub => 'They are no longer told when you send an SOS.';

  @override
  String emergencyContactAdded(String name) {
    return '$name added';
  }

  @override
  String emergencyContactSaved(String name) {
    return '$name saved';
  }

  @override
  String emergencyContactRemoved(String name) {
    return '$name removed';
  }

  @override
  String get emergencyLastContact => 'Keep at least one contact';

  @override
  String get emergencyEditMedicalId => 'Edit Medical ID';

  @override
  String emergencyAllergicTo(String list) {
    return 'Allergic to $list';
  }

  @override
  String get emergencyNoAllergies => 'No allergies recorded';

  @override
  String get emergencyNoConditions => 'No conditions recorded';

  @override
  String emergencyCountOf(String part, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allergies',
      one: '1 allergy',
      zero: 'No allergies',
    );
    String _temp1 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n conditions',
      one: '1 condition',
      zero: 'No conditions',
    );
    String _temp2 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n medicines',
      one: '1 medicine',
      zero: 'No medicines',
    );
    String _temp3 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n contacts',
      one: '1 contact',
      zero: 'No contacts',
    );
    String _temp4 = intl.Intl.selectLogic(part, {
      'allergies': '$_temp0',
      'conditions': '$_temp1',
      'medicines': '$_temp2',
      'other': '$_temp3',
    });
    return '$_temp4';
  }

  @override
  String emergencyNotLoaded(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'medicines': 'Medicines did not load',
      'other': 'Contacts did not load',
    });
    return '$_temp0';
  }

  @override
  String get emergencyHeight => 'Height';

  @override
  String get emergencyWeight => 'Weight';

  @override
  String emergencyCm(String amount) {
    return '$amount cm';
  }

  @override
  String emergencyKg(String amount) {
    return '$amount kg';
  }

  @override
  String get emergencySex => 'Sex';

  @override
  String get emergencyCallHead => 'Call';

  @override
  String emergencyAll(int n) {
    return 'All $n';
  }

  @override
  String emergencySayAllContacts(int n) {
    return 'All $n contacts';
  }

  @override
  String get emergencyShown => 'Shown in an SOS';

  @override
  String get emergencyShownSub => 'What responders can read';

  @override
  String get emergencyShownAll => 'All of it';

  @override
  String emergencyShownNot(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'allergies': 'Not your allergies',
      'conditions': 'Not your conditions',
      'medicines': 'Not your medicines',
      'other': 'Not your contacts',
    });
    return '$_temp0';
  }

  @override
  String emergencyShownHidden(int n) {
    return '$n parts hidden';
  }

  @override
  String get emergencyHidden => 'Hidden';

  @override
  String emergencySayShow(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'allergies': 'Show allergies in an SOS',
      'conditions': 'Show conditions in an SOS',
      'medicines': 'Show medicines in an SOS',
      'other': 'Show contacts in an SOS',
    });
    return '$_temp0';
  }

  @override
  String get emergencyAbhaCard => 'ABHA card';

  @override
  String emergencyAbhaEnds(String end) {
    return 'Ends in $end';
  }

  @override
  String get emergencyLinkAbha => 'Link ABHA';

  @override
  String get emergencyAbhaNone => 'Not linked';

  @override
  String get emergencyAccess => 'Emergency access';

  @override
  String get emergencyAccessSub => 'For doctors';

  @override
  String get emergencyDone => 'Done';

  @override
  String get emergencyRely => 'Shared in every SOS and emergency access. Keep it exact.';

  @override
  String get emergencyBlood => 'Blood group';

  @override
  String emergencySayBlood(String group) {
    return 'Blood group $group';
  }

  @override
  String get emergencyNoBlood => 'Blood group not recorded';

  @override
  String emergencyListTitle(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'Allergies', 'other': 'Conditions'});
    return '$_temp0';
  }

  @override
  String get emergencyAdd => 'Add';

  @override
  String emergencySayAdd(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'Add an allergy', 'other': 'Add a condition'});
    return '$_temp0';
  }

  @override
  String emergencyExample(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'For example Penicillin', 'other': 'For example Asthma'});
    return '$_temp0';
  }

  @override
  String emergencySayRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get emergencyNoneRecorded => 'None recorded';

  @override
  String get emergencyFromList => 'From your medicine list';

  @override
  String get emergencySaveMedicalId => 'Save Medical ID';

  @override
  String get emergencyMedicalSaved => 'Medical ID saved';

  @override
  String get emergencyHeightHint => 'In cm';

  @override
  String get emergencyWeightHint => 'In kg';

  @override
  String emergencyBetween(String least, String most) {
    return 'Between $least and $most';
  }

  @override
  String get emergencyLeaveTitle => 'Save your changes?';

  @override
  String get emergencyLeaveSub => 'They are not saved yet.';

  @override
  String get emergencyLeave => 'Leave without saving';

  @override
  String get emergencyTried => 'Tried in this demo';

  @override
  String get emergencySamples => 'Samples';

  @override
  String emergencyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sos': 'SOS request',
      'sosAnswered': 'SOS response',
      'test': 'Test alert',
      'other': 'Location share',
    });
    return '$_temp0';
  }

  @override
  String emergencyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'sending': 'Sending',
      'waiting': 'No answer yet',
      'answered': 'Answered, still open',
      'notSent': 'Not sent',
      'sharing': 'Sharing now',
      'cancelled': 'Cancelled',
      'other': 'Ended',
    });
    return '$_temp0';
  }

  @override
  String get emergencyMadeUp => 'These are made-up samples. None of this happened.';

  @override
  String get emergencyRunTest => 'Run a test alert';

  @override
  String get emergencyNobodyIsTold => 'Nobody is told';

  @override
  String get emergencyTestSaved => 'Test saved. Nobody was told';

  @override
  String get emergencyNoRequests => 'No past requests';

  @override
  String get emergencyNoRequestsSub => 'Every SOS and every test is kept here.';

  @override
  String get emergencyUnknown => 'This request was not found';

  @override
  String get emergencyTestDone => 'Nobody was told';

  @override
  String get emergencyTestWords => 'A test sends no message and no call.';

  @override
  String emergencySharedWith(String names) {
    return 'Shared with $names';
  }

  @override
  String emergencySharedTo(String time) {
    return 'Until $time.';
  }

  @override
  String get emergencyOutcomeNotSent => 'No service has it. Nobody is on the way.';

  @override
  String get emergencyEndAnswered => 'You cancelled after an answer';

  @override
  String get emergencyOutcomeAnswered => 'That does not call off a service that accepted.';

  @override
  String get emergencyEndWaiting => 'You cancelled before any answer';

  @override
  String get emergencyOutcomeWaiting => 'No service had answered.';

  @override
  String get emergencyOutcomeNoService => 'Not delivered, then you cancelled.';

  @override
  String get emergencyEndSending => 'You cancelled it';

  @override
  String get emergencyOutcomeSending => 'We do not know if it was sent.';

  @override
  String emergencyTakenTo(String place) {
    return 'Taken to $place';
  }

  @override
  String get emergencyEnded => 'This SOS is over';

  @override
  String get emergencyStillOpenTitle => 'Still open';

  @override
  String get emergencyOutcomeOpen => 'Open it to see what is known now.';

  @override
  String get emergencyOpenIt => 'Open your SOS';

  @override
  String get emergencySampleNote => 'A simulated sample, not a real emergency.';

  @override
  String get emergencyTriedNote => 'Tried in this demo. Nobody was reached.';

  @override
  String get emergencyStatus => 'Status';

  @override
  String get emergencyWho => 'Who answered';

  @override
  String get emergencyShared => 'Shared';

  @override
  String get emergencyNobody => 'Nobody';

  @override
  String get emergencyNoData => 'No data was actually shared.';

  @override
  String get emergencyMore => 'More';

  @override
  String get emergencyShareReport => 'Share a report';

  @override
  String get emergencyReportIssue => 'Report an issue';

  @override
  String emergencyUntil(String time) {
    return 'until $time';
  }

  @override
  String emergencyEvent(String event, String name) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'started': 'SOS started',
      'triedAgain': 'Tried again',
      'delivered': 'Delivered to the service',
      'deliveryFailed': 'Not delivered',
      'answered': '$name answered',
      'crewNamed': 'Crew named, $name',
      'contactsTold': 'Contacts told',
      'abhaAccessGranted': 'ABHA emergency access, $name',
      'crewArrived': 'Crew arrived, $name',
      'admitted': 'Admitted, $name',
      'discharged': 'Discharged',
      'closedByService': 'Closed by the service',
      'cancelled': 'Cancelled here by you',
      'sharingStarted': 'Sharing started',
      'sharingStopped': 'Sharing stopped',
      'sharingExpired': 'Sharing time was over',
      'testStarted': 'Test started',
      'testFinished': 'Nothing was sent',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String emergencyStep(String event) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'answered': 'Service answered',
      'crewNamed': 'Crew named',
      'abhaAccessGranted': 'Records opened',
      'crewArrived': 'Crew arrived',
      'admitted': 'Admitted',
      'other': '',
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
  String contactRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'spouse': 'Spouse',
      'parent': 'Parent',
      'sibling': 'Sibling',
      'child': 'Child',
      'friend': 'Friend',
      'doctor': 'Doctor',
      'neighbour': 'Neighbour',
      'other': '$relation',
    });
    return '$_temp0';
  }

  @override
  String personSex(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'male': 'Male', 'female': 'Female', 'other': 'Other'});
    return '$_temp0';
  }

  @override
  String yearsOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n years', one: '1 year');
    return '$_temp0';
  }

  @override
  String get medicalIdBlood => 'Blood group';

  @override
  String get medicalIdAllergies => 'Allergies';

  @override
  String get medicalIdConditions => 'Conditions';

  @override
  String get medicalIdMedicines => 'Medicines';

  @override
  String get medicalIdFirst => 'Call first';

  @override
  String get medicalIdHidden => 'Hidden';

  @override
  String get medicalIdNone => 'None recorded';

  @override
  String get medicalIdNotLoaded => 'Not loaded';
}
