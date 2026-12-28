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
  String get helpTitle => 'Help';

  @override
  String get helpSearch => 'Search questions';

  @override
  String helpTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'Emergencies',
      'records': 'Records',
      'visits': 'Visits',
      'other': 'Account',
    });
    return '$_temp0';
  }

  @override
  String get helpEmergency => 'In an emergency, call 112. A request is not help until a service answers.';

  @override
  String get helpCall112 => 'Call 112';

  @override
  String get helpNone => 'No answers here yet';

  @override
  String get helpNoneWhy => 'Chat with us instead.';

  @override
  String get helpNotFound => 'No answer found';

  @override
  String get helpNotFoundWhy => 'Try another word, or chat with us.';

  @override
  String get helpClear => 'Clear search';

  @override
  String get helpReachUs => 'Reach us';

  @override
  String get helpAskCall => 'Ask for a call';

  @override
  String get helpSayAskCall => 'Ask for a call, on the number in your account';

  @override
  String get helpAbdm => 'ABDM helpline';

  @override
  String get helpAbdmFree => '14477, free';

  @override
  String get helpSayAbdm => 'ABDM helpline, 14477, free, for ABHA and KYC problems';

  @override
  String get helpComplaint => 'Complaint';

  @override
  String helpDays(int n) {
    return '$n days';
  }

  @override
  String helpSayComplaint(int n) {
    return 'Complaint to the Grievance Officer, answered within $n days';
  }

  @override
  String get helpChat => 'Chat with us';

  @override
  String helpCallAsked(String end) {
    return 'We will call the number ending $end';
  }

  @override
  String get helpCallAlready => 'You already asked. We will call you.';

  @override
  String get helpNoPhone => 'Add your number in Your details first';

  @override
  String get helpCare => 'EMD Care';

  @override
  String helpHello(String name) {
    return 'Hi $name. How can we help today?';
  }

  @override
  String get helpHelloAny => 'Hi. How can we help today?';

  @override
  String helpAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'This is about an SOS.',
      'records': 'This is about your records.',
      'visit': 'This is about your visit.',
      'payment': 'This is about your payment.',
      'order': 'This is about your order.',
      'recordAccess': 'This is about who opened your records.',
      'consentRequest': 'This is about a consent request.',
      'other': 'Tell us what happened.',
    });
    return '$_temp0';
  }

  @override
  String get helpTopics => 'Topics';

  @override
  String helpTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'SOS and emergencies',
      'records': 'Records and ABHA',
      'visit': 'A visit',
      'payment': 'A payment',
      'order': 'A medicine order',
      'recordAccess': 'Someone opened my records',
      'consentRequest': 'A consent request',
      'other': 'Something else',
    });
    return '$_temp0';
  }

  @override
  String helpAutomatic(String time) {
    return '$time, automatic answer';
  }

  @override
  String get helpYou => 'You';

  @override
  String get helpMessage => 'Your message';

  @override
  String get helpSend => 'Send';

  @override
  String get helpSending => 'Sending…';

  @override
  String get helpAttach => 'Attach a file';

  @override
  String get helpTooLong => 'That is too long. Send it in parts.';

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
  String get insuranceTitle => 'Insurance';

  @override
  String insuranceAmount(String unit, String n) {
    String _temp0 = intl.Intl.selectLogic(unit, {'lakh': '$n lakh', 'crore': '$n crore', 'other': '$n'});
    return '$_temp0';
  }

  @override
  String insuranceLeft(String cover) {
    return 'of $cover left';
  }

  @override
  String insuranceSayLeft(String left, String cover) {
    return '$left of $cover cover left';
  }

  @override
  String insuranceUsed(String used, String day) {
    return '$used used, renews $day';
  }

  @override
  String insuranceEnded(String day) {
    return 'This policy ended on $day';
  }

  @override
  String get insuranceEndedDo => 'Ask your insurer to renew it.';

  @override
  String get insurancePolicy => 'Policy';

  @override
  String get insuranceNone => 'No insurance here yet';

  @override
  String get insuranceNoneDo => 'Our team can help you add it.';

  @override
  String get insuranceAskUs => 'Chat with us';

  @override
  String get insuranceClaims => 'Claims';

  @override
  String insuranceNeedYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n need you', one: '1 needs you');
    return '$_temp0';
  }

  @override
  String insuranceThisYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n this year', zero: 'None this year');
    return '$_temp0';
  }

  @override
  String get insuranceMedicines => 'Medicines';

  @override
  String insuranceTiers(int from, int to) {
    return 'Covered: tiers $from to $to';
  }

  @override
  String insuranceTierList(String tiers) {
    return 'Covered: tiers $tiers';
  }

  @override
  String get insuranceNoTiers => 'Not covered';

  @override
  String get insuranceCashless => 'Cashless at';

  @override
  String insuranceAll(int n) {
    return 'All $n';
  }

  @override
  String get insuranceShowCard => 'Show my card';

  @override
  String get insuranceMember => 'Member number';

  @override
  String insuranceGroup(String number) {
    return 'Group $number';
  }

  @override
  String get insuranceDownload => 'Download card';

  @override
  String insuranceClaimed(String sum) {
    return '$sum this year';
  }

  @override
  String insuranceStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'inReview': 'In review',
      'documentsNeeded': 'Action needed',
      'approved': 'Approved, not paid yet',
      'settled': 'Paid',
      'rejected': 'Refused',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNoAmount => 'Amount not known yet';

  @override
  String insuranceAsked(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'The insurer asks for the prescription',
      'bill': 'The insurer asks for the bill',
      'dischargeSummary': 'The insurer asks for the discharge summary',
      'testReport': 'The insurer asks for the test report',
      'other': 'The insurer asks for a document',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepDone(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'preApprovalRequested': 'Approval asked for',
      'submitted': 'Claim sent',
      'documentsAsked': 'Insurer asked for a document',
      'documentsSent': 'Document sent',
      'documentsVerified': 'Documents checked',
      'payoutReviewed': 'Payment checked',
      'approved': 'Approved by the insurer',
      'rejected': 'Refused by the insurer',
      'settled': 'Paid',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepOpen(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'documentsSent': 'Waiting for your document',
      'documentsVerified': 'Insurer is checking the documents',
      'payoutReviewed': 'Insurer is checking the payment',
      'approved': 'Waiting for the insurer to approve',
      'settled': 'Waiting for the payment',
      'other': 'Waiting for the insurer',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNow => 'Now';

  @override
  String get insuranceStands => 'Where it stands';

  @override
  String get insuranceSteps => 'Steps and details';

  @override
  String get insuranceReference => 'Number';

  @override
  String get insuranceKindOf => 'Type';

  @override
  String insuranceKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'cashless': 'Cashless',
      'reimbursement': 'Pay back',
      'outpatient': 'Visit without a stay',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get insuranceStarted => 'Started';

  @override
  String get insuranceVia => 'Sent through';

  @override
  String insuranceRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'nhcx': 'NHCX, the national claims exchange',
      'other': 'The insurer',
    });
    return '$_temp0';
  }

  @override
  String get insuranceUpload => 'Upload the document';

  @override
  String get insuranceStart => 'Start a claim';

  @override
  String get insuranceNothing => 'Nothing needed from you';

  @override
  String get insuranceNoClaims => 'No claims yet';

  @override
  String get insurancePaid => 'Have you paid already?';

  @override
  String get insuranceNotPaid => 'No, ask for cashless';

  @override
  String get insuranceNotPaidSub => 'Before a planned stay';

  @override
  String get insurancePayBack => 'Yes, pay me back';

  @override
  String get insurancePayBackSub => 'Upload the bills you paid';

  @override
  String insuranceDocument(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'Send the prescription',
      'bill': 'Send the bill',
      'dischargeSummary': 'Send the discharge summary',
      'testReport': 'Send the test report',
      'other': 'Send the document',
    });
    return '$_temp0';
  }

  @override
  String insuranceOnlyThis(String insurer) {
    return '$insurer gets this one file, for this claim only.';
  }

  @override
  String insuranceOnlyBills(String insurer) {
    return '$insurer gets these bills and facts, nothing else.';
  }

  @override
  String insuranceOnlyPlan(String insurer) {
    return '$insurer and the hospital get these facts, nothing else.';
  }

  @override
  String get insuranceInsurer => 'Your insurer';

  @override
  String insuranceSendTo(String insurer) {
    return 'Send to $insurer';
  }

  @override
  String get insuranceSending => 'Sending…';

  @override
  String insuranceSent(String insurer) {
    return 'Sent to $insurer';
  }

  @override
  String get insuranceAskCashless => 'Ask for cashless';

  @override
  String get insuranceHospital => 'Hospital';

  @override
  String get insuranceChoose => 'Choose';

  @override
  String get insuranceTreatment => 'Treatment';

  @override
  String get insuranceTreatmentHint => 'As your doctor calls it';

  @override
  String get insuranceFirstDay => 'First day of the stay';

  @override
  String insuranceMissing(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'hospital': 'Choose the hospital',
      'treatment': 'Write the treatment',
      'day': 'Choose the day',
      'title': 'Write what it was for',
      'provider': 'Write who you paid',
      'amount': 'Write the total in rupees',
      'other': 'Add at least one bill',
    });
    return '$_temp0';
  }

  @override
  String get insuranceGetBack => 'Get your money back';

  @override
  String get insuranceFor => 'What it was for';

  @override
  String get insuranceForHint => 'Lab tests';

  @override
  String get insurancePaidTo => 'Who you paid';

  @override
  String get insuranceTotal => 'Total of the bills in ₹';

  @override
  String get insuranceAddBill => 'Add a bill';

  @override
  String get insuranceAddFile => 'Add the document';

  @override
  String insuranceRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'policy_not_active': 'This policy is not in force',
      'already_requested': 'You already asked for this hospital and day',
      'hospital_not_cashless': 'This hospital is not cashless any more',
      'day_passed': 'This day has passed',
      'bill_already_claimed': 'This bill is in another claim',
      'claim_closed': 'This claim is closed',
      'document_not_asked': 'The insurer already has this document',
      'other': 'Check what you filled in',
    });
    return '$_temp0';
  }

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageYours => 'Your language';

  @override
  String get profileLanguageWhat => 'For the app, consents and notices';

  @override
  String get profileLanguageSet => 'The app is in English now';

  @override
  String get profileLanguageHere => 'Changed on this phone only';

  @override
  String get startApp => 'EaseMyDisease';

  @override
  String get startWhat => 'Your health in one place';

  @override
  String get startRecords => 'Records';

  @override
  String get startDoctors => 'Doctors';

  @override
  String get startMedicines => 'Medicines';

  @override
  String get startSos => 'SOS';

  @override
  String get startCreate => 'Create your account';

  @override
  String get startHaveOne => 'I already have an account';

  @override
  String get startWelcomeBack => 'Welcome back';

  @override
  String get startAbha => 'ABHA';

  @override
  String get startAbhaWhat => 'One health ID for all your records';

  @override
  String get startWithAbha => 'Continue with ABHA';

  @override
  String get startSayAbha => 'Continue with ABHA, the Ayushman Bharat Health Account';

  @override
  String startWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'google': 'Google', 'apple': 'Apple', 'other': 'Email'});
    return '$_temp0';
  }

  @override
  String startSayWay(String way) {
    return 'Continue with $way';
  }

  @override
  String get startTerms => 'Terms of use';

  @override
  String get startNotice => 'Privacy notice';

  @override
  String get startChooseNext => 'You choose what to agree to next.';

  @override
  String get startYourEmail => 'Your email';

  @override
  String get startEmail => 'Email';

  @override
  String get startEmailHow => 'We send a link, no password needed.';

  @override
  String get startEmailWrong => 'Enter a valid email address';

  @override
  String get startEmailWait => 'Wait a little, then send it again';

  @override
  String get startSendLink => 'Send the link';

  @override
  String get startSending => 'Sending…';

  @override
  String get startOtherWays => 'Other ways to sign in';

  @override
  String get startCheckEmail => 'Check your email';

  @override
  String get startLinkSent => 'A link is on its way';

  @override
  String get startNotYet => 'Not signed in yet';

  @override
  String startWorksUntil(String time) {
    return 'Works until $time';
  }

  @override
  String get startOnlyLast => 'Only the last link works';

  @override
  String get startSendAgain => 'Send again';

  @override
  String startSendAgainIn(String time) {
    return 'Send again in $time';
  }

  @override
  String get startLinkAgain => 'A new link is on its way';

  @override
  String get startChangeEmail => 'Change email';

  @override
  String get startPreviewLink => 'No email is sent. This stands in for the link.';

  @override
  String get startOpenLink => 'Open the link';

  @override
  String get startSigningIn => 'Signing you in…';

  @override
  String get startNotIn => 'You are not signed in';

  @override
  String get startLinkEnded => 'The link ran out or was used before.';

  @override
  String startLinkEndedTo(String email) {
    return 'The link to $email ran out or was used before.';
  }

  @override
  String get startTryOther => 'Try again, or choose another way.';

  @override
  String get startAgain => 'Start again';

  @override
  String get startConfirm => 'Confirm your details';

  @override
  String startStep(int at, int all) {
    return 'Step $at of $all';
  }

  @override
  String get startNumber => 'Your mobile number';

  @override
  String get startNameNumber => 'Your name and number';

  @override
  String get startNumberWhy => 'To reach you, and for SOS';

  @override
  String get startName => 'Full name';

  @override
  String get startNameMissing => 'Enter your name';

  @override
  String get startPhone => 'Mobile number';

  @override
  String get startPhoneMissing => 'Enter your mobile number';

  @override
  String get startPhoneTen => '10 digits, like 98765 43210';

  @override
  String get startPhoneWrong => 'Check the number, digits only';

  @override
  String get startPhoneChecked => 'Already checked. A new number needs a code.';

  @override
  String get startEmailFixed => 'Checked, you can not change it here';

  @override
  String get startNameEmail => 'Your name and email';

  @override
  String get startSave => 'Save';

  @override
  String get startUseNumber => 'Use this number';

  @override
  String get startCollect => 'What we collect';

  @override
  String startCollectName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'Identity',
      'health': 'Records',
      'location': 'Location',
      'other': 'Device',
    });
    return '$_temp0';
  }

  @override
  String startCollectShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'To reach you',
      'health': 'Private until shared',
      'location': 'Only SOS, nearby search',
      'other': 'Security, 1 year',
    });
    return '$_temp0';
  }

  @override
  String startCollectTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'Identity and contact',
      'health': 'Health records',
      'location': 'Location',
      'other': 'Device and security logs',
    });
    return '$_temp0';
  }

  @override
  String startCollectWhy(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'To create your account and reach you',
      'health': 'To store them and show only who you choose',
      'location': 'Only during an SOS or a nearby search',
      'other': 'To keep your account secure. Kept 1 year.',
    });
    return '$_temp0';
  }

  @override
  String startCollectItems(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'Name, date of birth, sex, mobile, email, address',
      'health': 'Reports, prescriptions, allergies and conditions you add or link. Readings only if you share them.',
      'location': 'Your position while an SOS is active or you search nearby',
      'other': 'Device model, app version, IP address, access logs',
    });
    return '$_temp0';
  }

  @override
  String get startConsent => 'Your consent';

  @override
  String get startAdult => 'I am 18 or older';

  @override
  String get startAdultNote => 'Under 18, ask a parent or guardian';

  @override
  String get startHealthData => 'I agree to this use of my health data';

  @override
  String get startHealthDataNote => 'Withdraw any time: Privacy, Delete account';

  @override
  String get startTips => 'Health tips, optional';

  @override
  String get startTickFirst => 'Tick the first two boxes to go on.';

  @override
  String startFullNotice(String version) {
    return 'Full notice $version';
  }

  @override
  String get startTermsShort => 'Terms';

  @override
  String get startComplaint => 'Complaint';

  @override
  String get startAgreeSend => 'Agree, send code';

  @override
  String get startAgreeFinish => 'Agree and finish';

  @override
  String get startSignedIn => 'You are signed in';

  @override
  String get startEnded => 'This took too long. Please start again.';

  @override
  String get startCheckNumber => 'Check your name and number';

  @override
  String get startComplaintTo => 'Grievance Officer';

  @override
  String startComplaintDays(int n) {
    return 'Answered within $n days';
  }

  @override
  String get startOfficerName => 'Name';

  @override
  String get startOfficerNone => 'Not named yet';

  @override
  String get startOfficerAddress => 'Address';

  @override
  String get startAfterSignIn => 'Once signed in, you can send it from Help.';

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
  String country(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'india': 'India',
      'northAmerica': 'US or Canada',
      'britain': 'UK',
      'spain': 'Spain',
      'emirates': 'UAE',
      'singapore': 'Singapore',
      'australia': 'Australia',
      'other': '$country',
    });
    return '$_temp0';
  }

  @override
  String get countryOf => 'Country';

  @override
  String get codeTitle => 'Enter the 6-digit code';

  @override
  String codeSentTo(String to) {
    return 'Sent to $to';
  }

  @override
  String get codeChange => 'Change';

  @override
  String get codeBoxes => '6-digit code';

  @override
  String codeMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'The code works for $n more minutes',
      one: 'The code works for 1 more minute',
      zero: 'The code has run out',
    );
    return '$_temp0';
  }

  @override
  String codeLeft(String time, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n tries', one: '1 try');
    return 'Works for $time, $_temp0 left';
  }

  @override
  String codeWrong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n tries', one: '1 try');
    return 'That code is not right. $_temp0 left.';
  }

  @override
  String get codeLocked => 'Too many wrong codes. Ask for a new one.';

  @override
  String get codeEnded => 'This code has run out. Ask for a new one.';

  @override
  String codeNewIn(String time) {
    return 'New code in $time, it cancels this one';
  }

  @override
  String get codeNew => 'Send a new code';

  @override
  String get codeCancels => 'It cancels this one';

  @override
  String get codeNewSent => 'A new code is on its way';

  @override
  String get codeTooSoon => 'Wait a little, then ask again';

  @override
  String get codeTooMany => 'Too many codes today. Try again tomorrow.';

  @override
  String get codeCheck => 'Check the code';

  @override
  String get codeChecking => 'Checking the code…';

  @override
  String get codeAsking => 'Asking for a new code…';

  @override
  String get previewOnly => 'Preview';

  @override
  String get codePreview => 'No message is sent. The code is 123456.';

  @override
  String get call112 => 'In an emergency, call 112';

  @override
  String get fileAdd => 'Add a file';

  @override
  String get fileKinds => 'JPG, PNG, HEIC or PDF, up to 25 MB';

  @override
  String get fileTakePhoto => 'Take a photo';

  @override
  String get fileChoosePhoto => 'Choose a photo';

  @override
  String get fileChooseFile => 'Choose a file';

  @override
  String get fileNoCamera => 'The camera is off for this app';

  @override
  String get fileSettings => 'Settings';

  @override
  String fileRemove(String name) {
    return 'Remove $name';
  }

  @override
  String fileRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'file_too_large': 'The file is larger than 25 MB',
      'file_type_not_allowed': 'Only JPG, PNG, HEIC or PDF',
      'file_unreadable': 'This file can not be read',
      'other': 'Add the file again',
    });
    return '$_temp0';
  }
}
