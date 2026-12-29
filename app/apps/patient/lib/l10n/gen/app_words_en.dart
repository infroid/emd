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
  String get loadFault => 'This did not load';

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
  String get abhaTitle => 'ABHA';

  @override
  String get abhaCreateOrLink => 'Create or link ABHA';

  @override
  String get abhaNone => 'No ABHA yet';

  @override
  String get abhaNoneDo => 'Create one or link yours first.';

  @override
  String get abhaOneId => 'Your one health ID';

  @override
  String get abhaMeans => 'Ayushman Bharat Health Account';

  @override
  String get abhaWhyTogether => 'Records together';

  @override
  String get abhaWhyScan => 'Check in by scan';

  @override
  String get abhaWhyAsked => 'Shared with consent';

  @override
  String get abhaWhat => 'What it does';

  @override
  String get abhaWhatRecords => 'Brings in records from ABDM hospitals and labs';

  @override
  String get abhaWhatScan => 'Checks you in at the counter with a scan';

  @override
  String get abhaWhatShared => 'Shares only what you agree to';

  @override
  String get abhaFree => 'Free, from the National Health Authority';

  @override
  String abhaCardOf(String name, String last, String address) {
    return 'ABHA card of $name, number ending in $last, address $address';
  }

  @override
  String get abhaCheckIn => 'Check in';

  @override
  String get abhaCheckInSay => 'Check in at a counter with a scan';

  @override
  String get abhaLinkedRecords => 'Records';

  @override
  String abhaLinkedRecordsSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Records, $count linked',
      one: 'Records, 1 linked',
      zero: 'Records, none linked yet',
    );
    return '$_temp0';
  }

  @override
  String get abhaAsks => 'Consent';

  @override
  String abhaAsksWaiting(int count) {
    return '$count waiting';
  }

  @override
  String abhaAsksSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Consent, $count requests wait for your answer',
      one: 'Consent, 1 request waits for your answer',
      zero: 'Consent, who can see your records',
    );
    return '$_temp0';
  }

  @override
  String get abhaPlaces => 'Hospitals';

  @override
  String abhaPlacesSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hospitals and labs, $count linked',
      zero: 'Hospitals and labs, none linked yet',
    );
    return '$_temp0';
  }

  @override
  String get abhaChildren => 'Children';

  @override
  String get abhaUrgentAccess => 'Emergency access';

  @override
  String get abhaProfile => 'ABHA profile';

  @override
  String get abhaHelpline => 'ABDM helpline';

  @override
  String get abhaPaused => 'Your ABHA is paused on ABDM. Nothing new links or is shared.';

  @override
  String get abhaWake => 'Make it active';

  @override
  String get abhaCardTitle => 'ABHA card';

  @override
  String get abhaCode => 'QR code of your ABHA card';

  @override
  String abhaShowNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Show numbers', one: 'Show number');
    return '$_temp0';
  }

  @override
  String abhaHideNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'Hide numbers', one: 'Hide number');
    return '$_temp0';
  }

  @override
  String abhaNumberSay(String number) {
    return 'ABHA number $number';
  }

  @override
  String abhaNumberEnds(String last) {
    return 'ABHA number ending in $last';
  }

  @override
  String abhaBornOn(String day) {
    return 'Born $day';
  }

  @override
  String abhaGender(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'female': 'Female', 'male': 'Male', 'other': 'Other'});
    return '$_temp0';
  }

  @override
  String abhaChecked(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'aadhaar': 'Checked with Aadhaar',
      'drivingLicence': 'Checked with licence',
      'pan': 'Checked with PAN',
      'none': 'Identity not checked',
      'other': 'Identity checked',
    });
    return '$_temp0';
  }

  @override
  String get abhaDetails => 'Details';

  @override
  String get abhaCreated => 'Created';

  @override
  String get abhaCreatedWith => 'Created with';

  @override
  String abhaProof(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'aadhaar': 'Aadhaar',
      'mobile': 'Mobile number',
      'drivingLicence': 'Driving licence',
      'pan': 'PAN card',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get abhaBrighten => 'Brighten the screen';

  @override
  String get abhaDim => 'Brightness as before';

  @override
  String get abhaDownload => 'Download the card';

  @override
  String get abhaCardUse => 'Counters scan it to register you or link records';

  @override
  String get abhaCreate => 'Create ABHA';

  @override
  String get abhaLink => 'Link ABHA';

  @override
  String abhaStep(int at, int all) {
    return 'Step $at of $all';
  }

  @override
  String get abhaHow => 'How should we check it is you?';

  @override
  String get abhaIsFree => 'Your ABHA is free.';

  @override
  String abhaWaySay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'Aadhaar, a code goes to its mobile',
      'mobile': 'Mobile number, a code goes to it',
      'drivingLicence': 'Driving licence, a code goes to its mobile',
      'pan': 'PAN card, a code goes to its mobile',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get abhaHaveOne => 'I already have an ABHA';

  @override
  String abhaAsk(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'Enter your Aadhaar number',
      'mobile': 'Enter your mobile number',
      'drivingLicence': 'Enter your licence number',
      'pan': 'Enter your PAN',
      'other': 'Link the ABHA you have',
    });
    return '$_temp0';
  }

  @override
  String abhaAskWhy(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'mobile': 'We send a code to it. Your identity is not checked.',
      'abhaNumber': 'We send a code to its registered mobile.',
      'abhaAddress': 'We send a code to its registered mobile.',
      'other': 'We send a code to its linked mobile.',
    });
    return '$_temp0';
  }

  @override
  String abhaFieldName(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'Aadhaar number, 12 digits',
      'mobile': 'Mobile number',
      'drivingLicence': 'Licence number',
      'pan': 'PAN',
      'abhaNumber': 'ABHA number, 14 digits',
      'other': 'ABHA address',
    });
    return '$_temp0';
  }

  @override
  String abhaIdWrong(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'Aadhaar has 12 digits.',
      'mobile': 'Enter the full mobile number, 10 digits.',
      'drivingLicence': 'Enter the full number, like KA01 2019 0000000.',
      'pan': 'A PAN looks like ABCDE1234F.',
      'abhaNumber': 'An ABHA number has 14 digits.',
      'other': 'An ABHA address looks like name@abdm.',
    });
    return '$_temp0';
  }

  @override
  String get abhaLinkBy => 'Link with';

  @override
  String get abhaNumber => 'Number';

  @override
  String get abhaAddress => 'Address';

  @override
  String get abhaAgree => 'I consent to ABDM verification';

  @override
  String abhaAgreeNote(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'link': 'The National Health Authority may verify my identity to link my ABHA',
      'mobile': 'The National Health Authority may verify my identity to change my mobile',
      'other': 'The National Health Authority may verify my identity to create my ABHA',
    });
    return '$_temp0';
  }

  @override
  String get abhaTickFirst => 'Tick the consent first';

  @override
  String get abhaSendCode => 'Send code';

  @override
  String get abhaSending => 'Sending the code';

  @override
  String get abhaNotFound => 'ABDM does not know this one';

  @override
  String get abhaNoMobile => 'No mobile is linked to it. Try another way';

  @override
  String get abhaLinkedAlready => 'Your ABHA is linked already';

  @override
  String get abhaCheckOver => 'This check is over. Start again';

  @override
  String get abhaNotSignedIn => 'You are not signed in until the code is right';

  @override
  String get abhaNothingLinked => 'Nothing is linked until the code is right';

  @override
  String get abhaChooseAddress => 'Choose your ABHA address';

  @override
  String get abhaChooseAddressWhy => 'Like an email address for your records.';

  @override
  String get abhaAddressField => 'ABHA address, the part before @abdm';

  @override
  String get abhaAddressOffers => 'Suggestions';

  @override
  String get abhaAddressFree => 'Available';

  @override
  String get abhaAddressLooking => 'Checking if it is free';

  @override
  String get abhaAddressUnknown => 'We could not check if it is free';

  @override
  String get abhaAddressTaken => 'Someone has this one. Try another.';

  @override
  String get abhaAddressShort => 'Use at least 3 letters or numbers.';

  @override
  String get abhaAddressWrong => 'Use only letters, numbers and dots';

  @override
  String get abhaSaving => 'Saving';

  @override
  String get abhaIsLinked => 'ABHA linked';

  @override
  String get abhaIsCreated => 'ABHA created';

  @override
  String get abhaFoundYours => 'You had one already. This is it.';

  @override
  String get abhaNowLinks => 'New records can now link to it.';

  @override
  String get abhaConfirmDetails => 'Confirm your details';

  @override
  String get abhaSeeCard => 'View ABHA card';

  @override
  String get abhaGoToHub => 'Go to ABHA';

  @override
  String get abhaMore => 'More';

  @override
  String get abhaMobile => 'Mobile';

  @override
  String abhaMobileSay(String number) {
    return 'Mobile $number, change it';
  }

  @override
  String abhaMobileEnds(String last) {
    return 'Mobile ending in $last, change it';
  }

  @override
  String get abhaLinkNew => 'Link new records';

  @override
  String get abhaLinkNewSub => 'Sharing needs consent';

  @override
  String get abhaLinkNewSay => 'Link new records automatically, from linked hospitals and labs only';

  @override
  String get abhaLinkNewWhy =>
      'New records link by themselves from linked hospitals and labs only. Sharing one still needs your consent.';

  @override
  String get abhaBorn => 'Born';

  @override
  String get abhaGenderName => 'Gender';

  @override
  String get abhaState => 'State';

  @override
  String get abhaChangeMobile => 'Change your mobile';

  @override
  String get abhaChangeMobileWhy => 'A code goes to the new number.';

  @override
  String get abhaNewMobile => 'New mobile number';

  @override
  String get abhaMobileChanged => 'Mobile changed';

  @override
  String get abhaSwitchAddress => 'Switch ABHA address';

  @override
  String get abhaSwitch => 'Switch';

  @override
  String get abhaSwitched => 'ABHA address switched';

  @override
  String get abhaLeave => 'Unlink or delete';

  @override
  String get abhaLeaveTitle => 'Unlink or delete ABHA';

  @override
  String get abhaUnlinkHere => 'Unlink from this app';

  @override
  String get abhaUnlinkHereSub => 'You keep your ABHA';

  @override
  String get abhaDeactivate => 'Deactivate ABHA';

  @override
  String get abhaDeactivateSub => 'Hidden for a time. On the ABDM site';

  @override
  String get abhaDelete => 'Delete ABHA';

  @override
  String get abhaDeleteSub => 'Permanent. On the ABDM site';

  @override
  String get abhaKeep => 'Keep it as it is';

  @override
  String get abhaUnlinkSure => 'Unlink your ABHA from this app?';

  @override
  String get abhaUnlinkKeep => 'You keep your ABHA';

  @override
  String get abhaUnlinkStops => 'No new records come in';

  @override
  String get abhaUnlinkGoesOn => 'Consents you gave go on';

  @override
  String get abhaUnlink => 'Unlink';

  @override
  String get abhaUnlinked => 'ABHA unlinked';

  @override
  String abhaStateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'AN': 'Andaman and Nicobar Islands',
      'AP': 'Andhra Pradesh',
      'AR': 'Arunachal Pradesh',
      'AS': 'Assam',
      'BR': 'Bihar',
      'CH': 'Chandigarh',
      'CG': 'Chhattisgarh',
      'DH': 'Dadra, Nagar Haveli, Daman and Diu',
      'DL': 'Delhi',
      'GA': 'Goa',
      'GJ': 'Gujarat',
      'HR': 'Haryana',
      'HP': 'Himachal Pradesh',
      'JK': 'Jammu and Kashmir',
      'JH': 'Jharkhand',
      'KA': 'Karnataka',
      'KL': 'Kerala',
      'LA': 'Ladakh',
      'LD': 'Lakshadweep',
      'MP': 'Madhya Pradesh',
      'MH': 'Maharashtra',
      'MN': 'Manipur',
      'ML': 'Meghalaya',
      'MZ': 'Mizoram',
      'NL': 'Nagaland',
      'OD': 'Odisha',
      'PY': 'Puducherry',
      'PB': 'Punjab',
      'RJ': 'Rajasthan',
      'SK': 'Sikkim',
      'TN': 'Tamil Nadu',
      'TS': 'Telangana',
      'TR': 'Tripura',
      'UP': 'Uttar Pradesh',
      'UK': 'Uttarakhand',
      'WB': 'West Bengal',
      'CT': 'Chhattisgarh',
      'OR': 'Odisha',
      'TG': 'Telangana',
      'UT': 'Uttarakhand',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get abhaConsentShow => 'Show';

  @override
  String abhaConsentRequests(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Requests $n', zero: 'Requests');
    return '$_temp0';
  }

  @override
  String get abhaConsentActive => 'Active';

  @override
  String get abhaConsentHistory => 'History';

  @override
  String get abhaConsentUntilYes => 'They see nothing until you approve';

  @override
  String get abhaConsentTheySee => 'They can see some records';

  @override
  String get abhaConsentNoRequests => 'No requests waiting';

  @override
  String get abhaConsentSeeActive => 'See who has access';

  @override
  String get abhaConsentNoOne => 'No one has access';

  @override
  String get abhaConsentSeeRequests => 'See requests';

  @override
  String get abhaConsentNoHistory => 'Nothing here yet';

  @override
  String abhaConsentHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n h ago', zero: 'Just now');
    return '$_temp0';
  }

  @override
  String abhaConsentEndsIn(String time) {
    return 'Ends in $time';
  }

  @override
  String abhaConsentOver(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {'denied': 'Denied', 'stopped': 'Stopped', 'other': 'Ended'});
    return '$_temp0';
  }

  @override
  String get abhaConsentPurpose => 'Purpose';

  @override
  String get abhaConsentWho => 'Who';

  @override
  String get abhaConsentRecords => 'Records';

  @override
  String get abhaConsentLinkFirst => 'Link your ABHA first';

  @override
  String get abhaConsentLink => 'Open ABHA';

  @override
  String get abhaConsentRequest => 'Consent request';

  @override
  String abhaConsentShare(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'Share for your ongoing care?',
      'breakTheGlass': 'Share for emergency treatment?',
      'publicHealth': 'Share for public health reporting?',
      'healthcarePayment': 'Share for your insurance claim?',
      'diseaseResearch': 'Share for medical research?',
      'other': 'Share at your own request?',
    });
    return '$_temp0';
  }

  @override
  String get abhaConsentOnlyTicked => 'Only what you tick is shared';

  @override
  String get abhaConsentViewOnly => 'View only';

  @override
  String abhaConsentSayDates(String dates) {
    return 'Records dated $dates. Change the dates';
  }

  @override
  String abhaConsentSayDays(String time) {
    return 'View only for $time, then it ends by itself. Change how long';
  }

  @override
  String get abhaConsentReportThis => 'Report this';

  @override
  String get abhaConsentLater => 'Decide later';

  @override
  String get abhaConsentDetails => 'Details';

  @override
  String get abhaConsentAccess => 'Access';

  @override
  String get abhaConsentNoDownload => 'View only, no download';

  @override
  String get abhaConsentCheck => 'Check';

  @override
  String abhaConsentInRegister(String day) {
    return 'National Medical Register, last checked $day';
  }

  @override
  String abhaConsentInFacilities(String day) {
    return 'ABDM Health Facility Registry, last checked $day';
  }

  @override
  String get abhaConsentYourAddress => 'Your ABHA address';

  @override
  String get abhaConsentRegistration => 'Medical registration';

  @override
  String get abhaConsentFacilityId => 'HFR facility ID';

  @override
  String get abhaConsentClaim => 'Claim number';

  @override
  String get abhaConsentType => 'Requester type';

  @override
  String get abhaConsentInformationUser => 'Health Information User';

  @override
  String get abhaConsentManager => 'Managed by';

  @override
  String get abhaConsentSeeRawRequest => 'See the raw request';

  @override
  String get abhaConsentSeeRaw => 'See the raw consent';

  @override
  String get abhaConsentDeny => 'Deny';

  @override
  String abhaConsentApproveFor(String time) {
    return 'Approve for $time';
  }

  @override
  String get abhaConsentSending => 'Sending…';

  @override
  String get abhaConsentRecallLater => 'If you stop later, what was seen or saved can’t be taken back.';

  @override
  String get abhaConsentRecall => 'What was seen or saved can’t be taken back.';

  @override
  String get abhaConsentPickOne => 'To approve, pick at least one';

  @override
  String get abhaConsentGiven => 'Consent given';

  @override
  String get abhaConsentReceipt => 'Receipt';

  @override
  String get abhaConsentDenied => 'Denied. Nothing was shared';

  @override
  String get abhaConsentOffline => 'You are offline. Nothing was changed';

  @override
  String get abhaConsentUnsure => 'No answer came. It may have gone through';

  @override
  String get abhaConsentNotDone => 'That did not work. Nothing was changed';

  @override
  String get abhaConsentRequestGone => 'This request is no longer available';

  @override
  String get abhaConsentSeeAll => 'See your consents';

  @override
  String get abhaConsentWhichDates => 'Records from when?';

  @override
  String abhaConsentAsked(String what) {
    return 'They asked for $what.';
  }

  @override
  String abhaConsentAskedTime(String time) {
    return 'They asked for $time. It ends by itself.';
  }

  @override
  String get abhaConsentFrom => 'From';

  @override
  String get abhaConsentTo => 'To';

  @override
  String get abhaConsentDone => 'Done';

  @override
  String get abhaConsentHowLong => 'Access for how long?';

  @override
  String abhaConsentUntil(String day) {
    return 'Until $day';
  }

  @override
  String abhaConsentOpened(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Opened $n times, last $day',
      one: 'Opened once, $day',
    );
    return '$_temp0';
  }

  @override
  String get abhaConsentNotOpened => 'Not opened yet';

  @override
  String get abhaConsentOpenedSome => 'Records opened';

  @override
  String get abhaConsentYouGave => 'You gave consent';

  @override
  String get abhaConsentId => 'Consent ID';

  @override
  String get abhaConsentEnds => 'Ends';

  @override
  String get abhaConsentSignature => 'Signature';

  @override
  String get abhaConsentSigned => 'Signed, HIE-CM';

  @override
  String get abhaConsentUnsigned => 'Not signed yet';

  @override
  String get abhaConsentStop => 'Stop sharing';

  @override
  String get abhaConsentStopping => 'Stopping…';

  @override
  String get abhaConsentStopSure => 'Stop sharing?';

  @override
  String get abhaConsentStopsNow => 'This consent ends at once.';

  @override
  String get abhaConsentKeep => 'Keep sharing';

  @override
  String get abhaConsentStopYes => 'Stop';

  @override
  String abhaConsentSayCloses(String who) {
    return 'The way to $who closes';
  }

  @override
  String get abhaConsentStopped => 'Sharing stopped';

  @override
  String get abhaConsentStopOffline => 'You are offline. Sharing was not stopped';

  @override
  String get abhaConsentStopUnsure => 'No answer came. Sharing may still be on';

  @override
  String get abhaConsentStopFailed => 'That did not work. Sharing goes on';

  @override
  String get abhaConsentInactive => 'This consent is no longer active';

  @override
  String get abhaConsentReportRequest => 'Report this request';

  @override
  String get abhaConsentReportMisuse => 'Report misuse';

  @override
  String get abhaConsentReportOpen => 'We look into it. Nothing is shared until you approve.';

  @override
  String get abhaConsentReportRuns => 'We look into it. Sharing goes on until you stop it.';

  @override
  String get abhaConsentReportWhat => 'What looks wrong?';

  @override
  String get abhaConsentReportHelp => 'You can leave this empty';

  @override
  String get abhaConsentReportSend => 'Send report';

  @override
  String abhaConsentReported(String reference) {
    return 'Reported. Your number is $reference';
  }

  @override
  String get abhaConsentReportChat => 'Chat with us';

  @override
  String get abhaConsentReportOffline => 'You are offline. The report was not sent';

  @override
  String get abhaConsentReportUnsure => 'No answer came. The report may have been sent';

  @override
  String get abhaConsentReportFailed => 'That did not work. The report was not sent';

  @override
  String get abhaEmergencyTitle => 'Emergency access';

  @override
  String get abhaEmergencyClosed => 'Closed';

  @override
  String get abhaEmergencyClosedSub => 'No doctor or hospital can ask for your records in an emergency.';

  @override
  String get abhaEmergencyOpen => 'Open on request';

  @override
  String get abhaEmergencyOpenSub => 'Nothing is shared until a verified doctor or hospital asks.';

  @override
  String get abhaEmergencyAllow => 'Allow emergency requests';

  @override
  String abhaEmergencyLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {
      'oneDay': '24 hours',
      'sevenDays': '7 days',
      'other': 'Pick a date',
    });
    return '$_temp0';
  }

  @override
  String abhaEmergencyLasts(String time) {
    return 'Each lasts $time';
  }

  @override
  String abhaEmergencyUntil(String when) {
    return 'Until $when';
  }

  @override
  String get abhaEmergencyCanRead => 'They can read only';

  @override
  String get abhaEmergencyIfAllowed => 'If allowed, they can read only';

  @override
  String get abhaEmergencyNotThese => 'No reports or prescriptions';

  @override
  String get abhaEmergencyTold => 'You are always told, and it is logged.';

  @override
  String get abhaEmergencyAlwaysTold => 'You are always told.';

  @override
  String get abhaEmergencyChanges => 'Changes';

  @override
  String get abhaEmergencyNoChanges => 'No changes yet';

  @override
  String abhaEmergencyChange(String change) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'turnedOn': 'Turned on',
      'turnedOff': 'Turned off',
      'other': 'Ended by itself',
    });
    return '$_temp0';
  }

  @override
  String get abhaEmergencySayHistory => 'Consent history';

  @override
  String get abhaEmergencyAsk => 'Turn on emergency access?';

  @override
  String get abhaEmergencyEach => 'Each request lasts';

  @override
  String get abhaEmergencyEnds => 'Ends';

  @override
  String get abhaEmergencyPick => 'Pick a date and a time';

  @override
  String get abhaEmergencyWhichDay => 'Which day?';

  @override
  String get abhaEmergencyWhichTime => 'What time?';

  @override
  String get abhaEmergencyFuture => 'Choose a time in the future.';

  @override
  String get abhaEmergencyUnlock => 'Unlock phone and turn on';

  @override
  String get abhaEmergencyTurningOn => 'Turning on…';

  @override
  String get abhaEmergencyLeave => 'Leave it off';

  @override
  String get abhaEmergencyLocked => 'Your phone was not unlocked. Emergency access stays off.';

  @override
  String get abhaEmergencyOffline => 'You are offline. Emergency access stays off.';

  @override
  String get abhaEmergencyUnsure => 'No answer came. It may be on, so check the switch.';

  @override
  String get abhaEmergencyFailed => 'That did not work. Emergency access stays off.';

  @override
  String get abhaEmergencyIsOn => 'Emergency access is on';

  @override
  String get abhaEmergencyIsOff => 'Emergency access is off';

  @override
  String get abhaEmergencyStillOnOffline => 'You are offline. Emergency access is still on';

  @override
  String get abhaEmergencyMaybeOn => 'No answer came. Emergency access may still be on';

  @override
  String get abhaEmergencyStillOn => 'That did not work. Emergency access is still on';

  @override
  String get abhaLinkedRecordsRefresh => 'Refresh records';

  @override
  String get abhaLinkedRecordsFetching => 'Fetching from ABDM…';

  @override
  String get abhaLinkedRecordsNew => 'New this week';

  @override
  String get abhaLinkedRecordsEarlier => 'Earlier';

  @override
  String get abhaLinkedRecordsAll => 'All records';

  @override
  String get abhaLinkedRecordsVisit => 'Visit';

  @override
  String get abhaLinkedRecordsFrom => 'Where these come from';

  @override
  String get abhaLinkedRecordsFromSub => 'Fetched over ABDM. The hospital or lab keeps the original.';

  @override
  String get abhaLinkedRecordsLink => 'Link a hospital or lab';

  @override
  String get abhaLinkedRecordsNone => 'No records yet';

  @override
  String get abhaLinkedRecordsNoneSub => 'Link a hospital or lab to bring them here.';

  @override
  String get abhaLinkedRecordsDone => 'Your records are up to date';

  @override
  String get abhaLinkedRecordsOffline => 'You are offline. Your saved records are here';

  @override
  String get abhaLinkedRecordsAbdm => 'ABDM did not answer. Try again later';

  @override
  String get abhaLinkedRecordsFacility => 'A hospital or lab did not answer. Try again later';

  @override
  String get abhaLinkedRecordsNotLinked => 'Link a hospital or lab first';

  @override
  String get abhaLinkedRecordsTitle => 'Linked records';

  @override
  String get abhaFacilitiesTitle => 'Hospitals and labs';

  @override
  String get abhaFacilitiesNone => 'Nothing is linked';

  @override
  String get abhaFacilitiesNoneSub => 'Link one to bring its records here.';

  @override
  String abhaFacilitiesSay(int records, int places) {
    String _temp0 = intl.Intl.pluralLogic(records, locale: localeName, other: '$records records', one: '1 record');
    String _temp1 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places hospitals and labs',
      one: '1 hospital or lab',
    );
    return '$_temp0 from $_temp1';
  }

  @override
  String abhaFacilitiesRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'records', one: 'record');
    return '$_temp0';
  }

  @override
  String get abhaFacilitiesWaiting => 'Waiting for their answer';

  @override
  String get abhaFacilitiesUpdated => 'Updated';

  @override
  String get abhaFacilitiesNever => 'Nothing sent yet';

  @override
  String get abhaFacilitiesSee => 'See records';

  @override
  String abhaFacilitiesUnlinkSure(String name) {
    return 'Unlink $name?';
  }

  @override
  String get abhaFacilitiesStay => 'Records already here stay';

  @override
  String get abhaFacilitiesKeep => 'Keep it linked';

  @override
  String abhaFacilitiesUnlinked(String name) {
    return '$name unlinked';
  }

  @override
  String abhaFacilitiesAsked(String name) {
    return 'Link request sent to $name';
  }

  @override
  String get abhaFacilitiesAlready => 'It is linked already';

  @override
  String get abhaFacilitiesAddAll => 'Add every place you visit.';

  @override
  String get abhaFacilitiesScan => 'Scan their QR code';

  @override
  String get abhaFacilitiesNoneNear => 'We found none near you.';

  @override
  String get abhaFacilitiesLink => 'Link';

  @override
  String abhaFacilityKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'hospital': 'Hospital',
      'clinic': 'Clinic',
      'diagnosticLab': 'Lab',
      'pharmacy': 'Pharmacy',
      'other': 'Government health centre',
    });
    return '$_temp0';
  }

  @override
  String get abhaScanTitle => 'Check in';

  @override
  String get abhaScanSub => 'Scan and share';

  @override
  String get abhaScanLight => 'Light';

  @override
  String get abhaScanView => 'Camera view';

  @override
  String get abhaScanPoint => 'Point at the ABHA QR code';

  @override
  String get abhaScanWhere => 'At a registration desk, pharmacy or lab';

  @override
  String get abhaScanNeedsCamera => 'It reads the QR code at the counter.';

  @override
  String get abhaScanShowCard => 'Show your card instead';

  @override
  String abhaScanSaySharing(String name) {
    return 'Sharing your ABHA profile with $name';
  }

  @override
  String get abhaScanGetting => 'Getting your token';

  @override
  String get abhaScanOffline => 'You are offline';

  @override
  String get abhaScanNothing => 'Nothing was shared.';

  @override
  String get abhaScanUnsure => 'No answer came';

  @override
  String get abhaScanUnsureSub => 'Your profile may have been shared. You never get two tokens.';

  @override
  String get abhaScanNotCounter => 'This is not an ABHA counter code';

  @override
  String get abhaScanClosed => 'This counter is closed';

  @override
  String get abhaScanFailed => 'That did not work';

  @override
  String get abhaScanAgain => 'Scan again';

  @override
  String get abhaScanShare => 'Share your ABHA profile?';

  @override
  String abhaScanWhy(String what) {
    return 'To register you for $what. No medical records.';
  }

  @override
  String get abhaScanYes => 'Share and get a token';

  @override
  String abhaScanSayBefore(String name) {
    return 'Your ABHA profile goes to $name. Nothing is shared yet';
  }

  @override
  String abhaScanPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'abhaNumber': 'ABHA number',
      'abhaAddress': 'ABHA address',
      'gender': 'Gender',
      'birthDate': 'Born',
      'mobile': 'Mobile',
      'other': 'Name',
    });
    return '$_temp0';
  }

  @override
  String get abhaScanDone => 'Done';

  @override
  String get abhaScanSeeRecords => 'See linked records';

  @override
  String abhaScanSayToken(String token, int ahead) {
    String _temp0 = intl.Intl.pluralLogic(
      ahead,
      locale: localeName,
      other: '$ahead people are before you',
      one: '1 person is before you',
      zero: 'you are next',
    );
    return 'Your token is $token, $_temp0';
  }

  @override
  String get abhaScanToken => 'Your token';

  @override
  String abhaScanGo(String counter) {
    return 'Go to counter $counter when it shows';
  }

  @override
  String abhaScanGoNow(String counter) {
    return 'You are next at counter $counter';
  }

  @override
  String get abhaScanAhead => 'Before you';

  @override
  String abhaScanMinutes(int n) {
    return 'About $n min';
  }

  @override
  String get abhaScanWait => 'Wait';

  @override
  String get abhaScanLinks => 'Today’s prescription and lab reports will link to your ABHA.';

  @override
  String get abhaChildUnder => 'Under 18';

  @override
  String get abhaChildNone => 'No child added yet';

  @override
  String get abhaChildNoneSub => 'Add one with a birth certificate.';

  @override
  String get abhaChildAdd => 'Add a child';

  @override
  String abhaChildCreate(String name) {
    return 'Create ABHA for $name';
  }

  @override
  String get abhaChildTheirs => 'At 18 the ABHA becomes theirs.';

  @override
  String abhaChildTheirsIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'At 18 the ABHA becomes theirs, in $n years.',
      one: 'At 18 the ABHA becomes theirs, in 1 year.',
    );
    return '$_temp0';
  }

  @override
  String get abhaChildOnly => 'Only for their verified parent or legal guardian.';

  @override
  String abhaChildRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {'daughter': 'Daughter', 'son': 'Son', 'other': 'Ward'});
    return '$_temp0';
  }

  @override
  String abhaChildWho(String relation, int age) {
    String _temp0 = intl.Intl.selectLogic(relation, {'daughter': 'Daughter', 'son': 'Son', 'other': 'Ward'});
    String _temp1 = intl.Intl.pluralLogic(age, locale: localeName, other: '$age', zero: 'under 1');
    return '$_temp0, $_temp1';
  }

  @override
  String abhaChildState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'checkingPaper': 'Checking the paper',
      'paperRefused': 'Paper not accepted',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String abhaChildLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n years until 18', one: '1 year until 18');
    return '$_temp0';
  }

  @override
  String get abhaChildSent => 'Sent. ABDM checks the paper first';

  @override
  String get abhaChildGrown => 'Only for children under 18';

  @override
  String get abhaChildCheckYou => 'Your own ABHA needs an identity check first';

  @override
  String get abhaChildWrongPaper => 'For a newborn only a birth certificate counts';

  @override
  String get abhaChildHasOne => 'This child has an ABHA already';

  @override
  String get abhaChildPapers => 'You need one of these papers';

  @override
  String get abhaChildCertificate => 'Birth certificate';

  @override
  String get abhaChildCertificateSub => 'It has to name you';

  @override
  String get abhaChildCourt => 'Court order';

  @override
  String get abhaChildCourtSub => 'Not for a newborn';

  @override
  String get abhaChildAdults => 'Adults create their own ABHA and can share records with you.';

  @override
  String get abhaChildNext => 'Next, the paper';

  @override
  String get abhaChildName => 'Name on the birth certificate';

  @override
  String get abhaChildNameMissing => 'Enter the name';

  @override
  String get abhaChildYour => 'This child is your';

  @override
  String get abhaChildMissing => 'Fill in the birth date and both choices.';

  @override
  String get briefTitle => 'Morning brief';

  @override
  String get briefGoodMorning => 'Good morning';

  @override
  String get briefSlept => 'slept';

  @override
  String briefSaySlept(String time) {
    return 'You slept $time. No goal set';
  }

  @override
  String briefSaySleptOf(String time, String goal) {
    return 'You slept $time, your goal is $goal';
  }

  @override
  String briefMore(int n) {
    return '$n more';
  }

  @override
  String briefMedicines(int n) {
    return '$n medicines';
  }

  @override
  String get briefNotMarked => 'Not marked';

  @override
  String briefMessages(int n) {
    return '$n new messages';
  }

  @override
  String briefDaysLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days late', one: '1 day late');
    return '$_temp0';
  }

  @override
  String briefMonthsLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n months late', one: '1 month late');
    return '$_temp0';
  }

  @override
  String get briefStudy => '1 new study';

  @override
  String get briefNothing => 'Nothing due this morning';

  @override
  String get briefCut => 'Medicines and messages missing';

  @override
  String briefQuestions(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n quick questions', one: '1 quick question');
    return '$_temp0';
  }

  @override
  String get briefChange => 'Change your answers';

  @override
  String get briefAskTitle => 'Quick questions';

  @override
  String briefQuestionOf(int n, int all) {
    return 'Question $n of $all';
  }

  @override
  String briefAsk(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'sleepSaid': 'How did you sleep?',
      'energy': 'How is your energy?',
      'mood': 'How is your mood?',
      'stress': 'Do you feel stressed?',
      'appetite': 'How is your appetite?',
      'pain': 'Any pain?',
      'dizzy': 'Any dizziness?',
      'headache': 'Any headache?',
      'other': 'How are you?',
    });
    return '$_temp0';
  }

  @override
  String get briefNext => 'Next';

  @override
  String get briefSave => 'Save';

  @override
  String get briefSkip => 'Skip';

  @override
  String get briefSaved => 'Answers saved on this phone';

  @override
  String get briefNoneSaved => 'No answer saved';

  @override
  String get briefNoQuestions => 'No questions chosen';

  @override
  String get briefPlan => 'What to track';

  @override
  String briefToMeasure(int n) {
    return '$n to measure';
  }

  @override
  String get briefNoMessages => 'Messages missing';

  @override
  String get clinicCodeTitle => 'Code from your clinic';

  @override
  String get clinicFromClinic => 'Bring your prescription here';

  @override
  String get clinicWhere => 'The code is on your paper, or on the screen at the clinic.';

  @override
  String get clinicScan => 'Scan the code';

  @override
  String get clinicTypeIt => 'Or type it';

  @override
  String get clinicGoOn => 'Go on';

  @override
  String get clinicNoCamera => 'No camera. You can type the code.';

  @override
  String get clinicOtherCode => 'This is not the code of a clinic.';

  @override
  String clinicVisitOf(Object day) {
    return 'Your visit of $day';
  }

  @override
  String get clinicFor => 'For';

  @override
  String get clinicPrescription => 'Prescription';

  @override
  String get clinicTests => 'Tests';

  @override
  String get clinicNextVisit => 'Next visit';

  @override
  String get clinicSees => 'The clinic sees that you have it.';

  @override
  String get clinicTake => 'Put it into my records';

  @override
  String get clinicTaking => 'One moment…';

  @override
  String get clinicTaken => 'It is in your records now';

  @override
  String get clinicNotYours => 'This code is for somebody else';

  @override
  String get clinicNotYoursWhy => 'Name or year of birth differ from yours. Ask the clinic to check.';

  @override
  String get clinicCodeOver => 'This code does not work';

  @override
  String get clinicCodeOverWhy => 'It was used, is too old, or has a typing mistake. The clinic can make a new one.';

  @override
  String get clinicTryOther => 'Try another code';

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
  String get doctorsSoonest => 'Available soonest';

  @override
  String doctorsAllOf(int n) {
    return 'All $n';
  }

  @override
  String doctorsSayAllOf(int n) {
    return 'All $n doctors';
  }

  @override
  String get doctorsNoneSoon => 'No one is available this week';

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
  String get doctorsNoTimes => 'No open times';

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
      'soonestFree': 'Available soonest',
      'nearest': 'Nearest',
      'lowestFee': 'Low fee',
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
  String get doctorsLastResults => 'Not loaded. Your last results, without the new filters';

  @override
  String get doctorsFinding => 'Finding doctors…';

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
  String get doctorsAvailableToday => 'Available today';

  @override
  String get doctorsToday => 'Today';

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
  String get doctorsSearchMore => 'doctor specialist problem disease';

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
  String doctorsAvailableCount(int n) {
    return '$n available today';
  }

  @override
  String get doctorsNoneToday => 'No one is available today';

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
  String get doctorsMain => 'My doctor';

  @override
  String get doctorsMainNow => 'Your doctor now';

  @override
  String get doctorsMainWhy => 'First when you book or share records.';

  @override
  String get doctorsMainSearch => 'Name or speciality';

  @override
  String get doctorsPickFirst => 'Pick a doctor first';

  @override
  String doctorsChoose(String name) {
    return 'Choose $name';
  }

  @override
  String doctorsChosen(Object name) {
    return '$name is your doctor now. Nothing was shared';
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
  String doctorsReplyTomorrow(String time) {
    return 'Aims to reply tomorrow, $time';
  }

  @override
  String doctorsAnswers(String days, String from, String to) {
    return 'Replies $days, $from to $to.';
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
  String get doctorsRecordOver => 'No longer open';

  @override
  String get doctorsNoChatWhy => 'You can write once their council confirms them.';

  @override
  String doctorsRecordOpen(String when) {
    return 'View only until $when';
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
  String doctorsYearsWorking(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Years of work', one: 'Year of work');
    return '$_temp0';
  }

  @override
  String get doctorsFromHome => 'From home';

  @override
  String get doctorsCity => 'City';

  @override
  String get doctorsAllCities => 'All';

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
  String emergencyByText(Object demo) {
    return 'Tell them that you chose them. $demo';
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
  String get emergencyKeepsTrying => 'Keeps trying';

  @override
  String get familyTitle => 'Family';

  @override
  String get familySharedWithYou => 'Shared with you';

  @override
  String get familyNoRequest => 'No active request';

  @override
  String get familyConsentOver => 'Consent ended';

  @override
  String familyLeft(String number, String unit) {
    return '$number $unit left';
  }

  @override
  String familyUnitLeft(String unit) {
    return '$unit left';
  }

  @override
  String familyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'days', one: 'day');
    return '$_temp0';
  }

  @override
  String familyHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'hours', one: 'hour');
    return '$_temp0';
  }

  @override
  String familyMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'minutes', one: 'minute');
    return '$_temp0';
  }

  @override
  String familyNamedYou(String name) {
    return '$name named you as nominee';
  }

  @override
  String familySayWouldGo(String name) {
    return '$name’s records would go to a verified hospital, never to you';
  }

  @override
  String familyOnlyIf(String name) {
    return 'Only if $name can’t answer in a serious emergency';
  }

  @override
  String get familyYouApprove => 'You approve the hospital that treats them';

  @override
  String get familyNeverSee => 'You never get or see the records';

  @override
  String get familyYou => 'You';

  @override
  String familySayShares(String name) {
    return '$name lets you look at their records, nothing more';
  }

  @override
  String get familyLookOnly => 'View only';

  @override
  String familyCanEnd(String name) {
    return '$name can end this any time';
  }

  @override
  String familyUntil(String day) {
    return 'Until $day';
  }

  @override
  String familySayLeft(String number, String unit, String when) {
    return '$number $unit left. Ends $when';
  }

  @override
  String get familyRecords => 'Health records';

  @override
  String get familyMedicineList => 'Medicine list';

  @override
  String get familyMedicines => 'Medicines';

  @override
  String get familyDetails => 'Details';

  @override
  String get familySharedBy => 'Shared by';

  @override
  String get familyIncludes => 'Includes';

  @override
  String get familyStarted => 'Started';

  @override
  String get familyEnds => 'Ends';

  @override
  String get familyEnded => 'Ended';

  @override
  String familyView(String name) {
    return 'View $name’s records';
  }

  @override
  String get familyBack => 'Back to your profile';

  @override
  String get familyShareEnded => 'Sharing has ended';

  @override
  String get familyShareEndedWhy => 'You can’t see these records any more.';

  @override
  String familyRecordsOf(String name) {
    return '$name’s records';
  }

  @override
  String familyCopyUntil(String day) {
    return 'A copy, view only, until $day';
  }

  @override
  String get familyNothingYet => 'Nothing in it yet';

  @override
  String familyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'doctor’s notes',
      'diagnosticReport': 'test reports',
      'prescription': 'prescriptions and medicines',
      'dischargeSummary': 'discharge summaries',
      'immunization': 'vaccines',
      'invoice': 'bills',
      'wellness': 'readings',
      'healthDocument': 'other papers',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get familyConsent => 'Emergency consent';

  @override
  String familyEndsItself(String when) {
    return 'Ends by itself $when';
  }

  @override
  String familySayGoesTo(String name, String hospital) {
    return '$name’s records go to $hospital, not to you';
  }

  @override
  String get familyNotYou => 'The hospital sees them, not you';

  @override
  String familyAsNominee(String name) {
    return 'You approved it as $name’s nominee';
  }

  @override
  String get familyConsentEnded => 'Emergency consent has ended';

  @override
  String familyConsentEndedWhy(String when) {
    return 'Ended $when. Only the hospital had access, never you.';
  }

  @override
  String get familyChecked => 'Verified hospital';

  @override
  String get familyNotChecked => 'Hospital not verified';

  @override
  String familyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {'emergencyCare': 'Emergency care', 'other': '$purpose'});
    return '$_temp0';
  }

  @override
  String familyOpened(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Opened $n times',
      one: 'Opened once',
      zero: 'Not opened yet',
    );
    return '$_temp0';
  }

  @override
  String get familyApproved => 'What you approved';

  @override
  String get familyPatient => 'Patient';

  @override
  String get familyApprovedBy => 'Approved by';

  @override
  String get familyYouNominee => 'You, as nominee';

  @override
  String get familyGoesTo => 'Goes to';

  @override
  String get familyAskedBy => 'Asked by';

  @override
  String get familyFor => 'For';

  @override
  String familyFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'bloodGroup': 'blood group',
      'allergies': 'allergies',
      'currentMedicines': 'current medicines',
      'activeConditions': 'conditions',
      'emergencySummary': 'emergency summary',
      'other': '$fact',
    });
    return '$_temp0';
  }

  @override
  String get familyRecordsFrom => 'Records from';

  @override
  String familyDates(String from, String to) {
    return '$from to $to';
  }

  @override
  String get familyOpenedName => 'Opened';

  @override
  String familyOpenedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n times', one: 'Once', zero: 'Not yet');
    return '$_temp0, counted by the hospital';
  }

  @override
  String get familyLookAfterYou => 'They look after you';

  @override
  String get familyInvited => 'Invited';

  @override
  String get familyAskSomeone => 'Ask someone to look after you';

  @override
  String get familyAskNobody => 'Nobody yet';

  @override
  String get familyAskWhy => 'A relative can see how your day goes.';

  @override
  String familyCall(String name) {
    return 'Call $name';
  }

  @override
  String get familyAskFirst => 'Ask first. It may be taken.';

  @override
  String familyNewsSince(String time) {
    return 'No news since $time';
  }

  @override
  String familyAsOf(String time) {
    return 'As of $time';
  }

  @override
  String familyMarkedAt(String time) {
    return 'Taken $time';
  }

  @override
  String get familyMarkMissing => 'Not marked';

  @override
  String get familyADose => 'A dose';

  @override
  String familyLeftOver(String amount) {
    return '$amount left';
  }

  @override
  String get familyVideo => 'Video visit';

  @override
  String get familyYouSee => 'You see';

  @override
  String get familyTheySeeYou => 'They see when you look.';

  @override
  String familyLeave(String name) {
    return 'Stop looking after $name';
  }

  @override
  String familyLeaveWhy(String name) {
    return '$name is told, so they do not count on you.';
  }

  @override
  String familyGone(String name) {
    return 'You no longer look after $name';
  }

  @override
  String get familyCareEnded => 'This has ended';

  @override
  String get familyCareEndedWhy => 'They stopped it, or its time is over.';

  @override
  String get familyNothingSent => 'Their phone has sent nothing yet.';

  @override
  String get familyWho => 'Who';

  @override
  String get familySomeoneElse => 'Someone else';

  @override
  String get familyWhatSee => 'What they see';

  @override
  String get familyHowLong => 'How long';

  @override
  String familyLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {
      'thirtyDays': '30 days',
      'sixMonths': '6 months',
      'oneYear': '1 year',
      'other': '$length',
    });
    return '$_temp0';
  }

  @override
  String get familyName => 'Name';

  @override
  String get familyPhone => 'Mobile number';

  @override
  String get familyTheyAre => 'They are your';

  @override
  String get familyNameWrong => 'Enter their name';

  @override
  String get familyPhoneWrong => 'Check this number';

  @override
  String familyWillSee(String name, String items, String day) {
    return '$name will see $items, until $day.';
  }

  @override
  String familyPickItems(String name) {
    return 'Choose what $name may see.';
  }

  @override
  String get familyPickThem => 'Choose what they may see.';

  @override
  String familyAsk(String name) {
    return 'Ask $name';
  }

  @override
  String get familyAskThem => 'Ask them';

  @override
  String get familyAsking => 'Asking…';

  @override
  String familyAlready(String name) {
    return '$name already looks after you or was asked.';
  }

  @override
  String get familyOwnNumber => 'This is your own number';

  @override
  String familySendLink(String name) {
    return 'Send $name the link';
  }

  @override
  String get familySend => 'Send the link';

  @override
  String get familyOnlyTheirs => 'It only works with their phone number.';

  @override
  String familyLinkUntil(String day) {
    return 'Works until $day.';
  }

  @override
  String familyLinkText(String link) {
    return 'Please look after me in EaseMyDisease: $link';
  }

  @override
  String get familyTakeBack => 'Take it back';

  @override
  String familyLooksAfterYou(String name) {
    return '$name looks after you';
  }

  @override
  String familyLastLooked(String when) {
    return 'Last looked $when';
  }

  @override
  String get familyNeverLooked => 'Has not looked yet';

  @override
  String familySeesNow(String name) {
    return '$name sees';
  }

  @override
  String familyAsTheySee(String name) {
    return 'See what $name sees';
  }

  @override
  String familyTheirPage(String name) {
    return 'What $name sees now';
  }

  @override
  String get familyLastOne => 'To show nothing, stop it below.';

  @override
  String get familyStop => 'Stop';

  @override
  String familyStopAsk(String name) {
    return 'Stop $name now?';
  }

  @override
  String get familyStopWhy => 'What they saw before stays known to them.';

  @override
  String familyStopped(String name) {
    return '$name sees nothing any more';
  }

  @override
  String get familyLonger => 'Change how long';

  @override
  String familyInvite(String name) {
    return '$name asks you to look after them';
  }

  @override
  String get familyYouWouldSee => 'You will see';

  @override
  String get familyNotInName => 'You cannot book, order or pay for them.';

  @override
  String familyAccept(String name) {
    return 'Look after $name';
  }

  @override
  String get familyDecline => 'No, thank you';

  @override
  String familyDeclined(String name) {
    return '$name is told that you said no';
  }

  @override
  String get familyInviteOver => 'This invitation is over';

  @override
  String get familyInviteOverWhy => 'It was used, taken back or is too old. Ask for a new one.';

  @override
  String get familyInviteOther => 'This is for another number';

  @override
  String get familyInviteOtherWhy => 'Sign in with the number it was sent for.';

  @override
  String familySayAsk(String name) {
    return 'You ask $name to look after you';
  }

  @override
  String familySayAsks(String name) {
    return '$name lets you see their day';
  }

  @override
  String get familyAskTitle => 'Look after me';

  @override
  String familyCovers(String what) {
    return '$what Nothing is shown before they accept.';
  }

  @override
  String get familyYouHelp => 'People you help';

  @override
  String familyRecordsUntil(String day) {
    return 'Records, until $day';
  }

  @override
  String familyEmergencyLeft(String number, String unit) {
    return 'Emergency, $number $unit left';
  }

  @override
  String familyNomineeOf(String name) {
    return 'Nominee for $name';
  }

  @override
  String get familyChildAbha => 'ABHA for your children';

  @override
  String familyDayOf(String name) {
    return '$name’s day';
  }

  @override
  String familyNowYours(String name) {
    return 'You look after $name now';
  }

  @override
  String get helpTitle => 'Help';

  @override
  String get helpSearch => 'Search all answers';

  @override
  String helpTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'medicines': 'Medicines',
      'records': 'Records and ABHA',
      'visits': 'Visits and payments',
      'sos': 'How SOS works',
      'other': 'Account and privacy',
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
  String get helpReachUs => 'Or talk to us';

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
  String get helpComplaint => 'Make a complaint';

  @override
  String helpDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days', one: '1 day');
    return '$_temp0';
  }

  @override
  String helpSayComplaint(int n) {
    return 'Make a complaint to the Grievance Officer, answered within $n days';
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
    return 'Hi $name.';
  }

  @override
  String get helpHelloAny => 'Hi.';

  @override
  String helpAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'Is this about an SOS?',
      'records': 'Is this about your records?',
      'visit': 'Is this about your visit?',
      'payment': 'Is this about your payment?',
      'order': 'Is this about your order?',
      'recordAccess': 'Is this about who opened your records?',
      'consentRequest': 'Is this about a consent request?',
      'other': 'What happened?',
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
      'recordAccess': 'Someone opened your records',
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
  String get helpAsk => 'What do you need help with?';

  @override
  String helpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n answers', one: '1 answer');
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
  String get homeNoAmount => 'No dose recorded, ask your prescriber';

  @override
  String get homeAddMedicine => 'Add a medicine';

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
  String homeNewsLow(String medicine) {
    return '$medicine running low';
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
  String get homeWhoSaw => 'Who saw your records';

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
  String get homeHealth => 'Your health';

  @override
  String homeDoseLateAt(String strength, String time) {
    return '$strength, late, $time';
  }

  @override
  String homeLeft(String amount) {
    return '$amount left';
  }

  @override
  String get homeBrief => 'Morning brief';

  @override
  String homeEventVisitOn(String day) {
    return 'Visit on $day confirmed';
  }

  @override
  String get homePhotoOfRx => 'Photo of a prescription';

  @override
  String get homeNoDosesToday => 'No doses today';

  @override
  String get homeTodaysRx => 'Today’s prescription';

  @override
  String get homeOpen => 'Open';

  @override
  String get homeNext => 'Next';

  @override
  String get homeNotNow => 'Not now';

  @override
  String get homeStepContact => 'Add an emergency contact';

  @override
  String get homeStepContactWhy => 'Told when you press SOS';

  @override
  String get homeStepMedicalId => 'Fill in your Medical ID';

  @override
  String get homeStepMedicalIdWhy => 'For whoever helps you';

  @override
  String homeRxMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return '$_temp0';
  }

  @override
  String get homeClinicCode => 'I have a code from my clinic';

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
  String get insuranceMedicines => 'Medicines without a hospital stay';

  @override
  String get insuranceCashless => 'Cashless at';

  @override
  String insuranceAll(int n) {
    return 'All $n';
  }

  @override
  String get insuranceShowCard => 'Show your card';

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
  String get insuranceMedicinesPaid => 'Paid for';

  @override
  String get insuranceMedicinesNot => 'Not paid for';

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
    return '7 days, $share% taken';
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
      'ml': 'mL a day',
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
  String medicinesAt(String amount) {
    return 'At $amount';
  }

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
  String get medicinesUndo => 'Undo';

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
  String medicinesMovedNow(String medicine, String silent) {
    String _temp0 = intl.Intl.selectLogic(silent, {
      'true': '$medicine is back. Its reminders are off',
      'other': '$medicine is back in your list',
    });
    return '$_temp0';
  }

  @override
  String medicinesDeleteAsk(String medicine) {
    return 'Delete $medicine?';
  }

  @override
  String get medicinesDeleteSub => 'Only stopping? Mark it as finished instead.';

  @override
  String get medicinesCountToo => 'Count and doses are deleted';

  @override
  String get medicinesRemindersToo => 'Reminders stop';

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
  String get medicinesAllReminders => 'All reminders';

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
  String get medicinesIngredientEg => 'Such as Paracetamol';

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
  String get medicinesYou => 'You';

  @override
  String medicinesSayWay(String who, String partner) {
    return 'Your health details would go to $who. $partner. Nothing is shared yet';
  }

  @override
  String medicinesShareWith(String who) {
    return 'Share with $who?';
  }

  @override
  String medicinesPartner(String linked) {
    String _temp0 = intl.Intl.selectLogic(linked, {'true': 'Free partner app, linked', 'other': 'Free partner app'});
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
  String get medicinesTickFirst => 'Tick this box first';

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
  String get medicinesOnWay => 'On its way';

  @override
  String get medicinesTakenToday => 'taken today';

  @override
  String get pharmacyTitle => 'Pharmacy';

  @override
  String get pharmacyOrders => 'Your orders';

  @override
  String get pharmacyNoMedicines => 'No medicines yet';

  @override
  String get pharmacyAddMedicine => 'Add a medicine';

  @override
  String get pharmacyNoneLeft => 'None left';

  @override
  String pharmacyLeft(String amount) {
    return '$amount left';
  }

  @override
  String pharmacyDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days left', one: '1 day left');
    return '$_temp0';
  }

  @override
  String pharmacyRunsOutFirst(String medicine, String left) {
    return '$medicine runs out first, $left';
  }

  @override
  String get pharmacyNext => 'Next to run out';

  @override
  String get pharmacyAll => 'All';

  @override
  String get pharmacySayAll => 'All medicines';

  @override
  String pharmacySayRefill(String medicine, String left) {
    return '$medicine, $left. Order a refill';
  }

  @override
  String pharmacyOrderDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Order $n refills', one: 'Order 1 refill');
    return '$_temp0';
  }

  @override
  String get pharmacyChoose => 'Choose refills';

  @override
  String get pharmacyUpload => 'Prescription';

  @override
  String get pharmacySayUpload => 'Prescription, upload it';

  @override
  String get pharmacySearch => 'Medicines';

  @override
  String get pharmacySaySearch => 'Medicines, search all';

  @override
  String get pharmacyNear => 'Near you';

  @override
  String get pharmacySayNear => 'Near you, pharmacies';

  @override
  String get pharmacyChecked => 'Checked by a pharmacist';

  @override
  String get pharmacyCheckedWhy =>
      'Your prescriptions go with the order. A registered pharmacist checks them before dispatch. Sold by licensed pharmacies.';

  @override
  String get pharmacyFromHome => 'Distance from your home';

  @override
  String get pharmacyFromHere => 'Distance from where you are';

  @override
  String get pharmacyUseHere => 'Use your location';

  @override
  String get pharmacyLocationOff => 'Location is off for this app';

  @override
  String get pharmacyOpenMap => 'Open the map';

  @override
  String get pharmacyOnMap => 'Pharmacy';

  @override
  String get pharmacyNoPlace => 'Where should we look?';

  @override
  String get pharmacyNoPlaceWhy => 'We don\'t have your home address yet.';

  @override
  String get pharmacyNoneNear => 'No pharmacy near you';

  @override
  String pharmacyKm(String km) {
    return '$km km';
  }

  @override
  String pharmacyUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'min': 'min', 'h': 'h', 'km': 'km', 'other': '$unit'});
    return '$_temp0';
  }

  @override
  String get pharmacyRefills => 'Your refills';

  @override
  String pharmacyStep(int n) {
    return 'Step $n of 3';
  }

  @override
  String pharmacyPackOf(int n) {
    return 'pack of $n';
  }

  @override
  String get pharmacySayNeedsRx => 'needs a prescription';

  @override
  String get pharmacyAlreadyComing => 'Already on its way';

  @override
  String get pharmacySignRx => 'Prescription goes along';

  @override
  String get pharmacySignPack => 'One pack each';

  @override
  String get pharmacySignCheck => 'Pharmacist checks';

  @override
  String get pharmacyMore => 'Order more medicines';

  @override
  String get pharmacyNotDue => 'Not due yet';

  @override
  String get pharmacyDone => 'Done';

  @override
  String get pharmacyWhichRx => 'Which need a prescription';

  @override
  String pharmacyOnFile(String names) {
    return '$names. The one on file goes with the order.';
  }

  @override
  String pharmacyChooseShop(String amount) {
    return 'Choose a pharmacy, $amount';
  }

  @override
  String get pharmacyPickFirst => 'Pick a medicine first';

  @override
  String get pharmacyNothingToOrder => 'Nothing to refill';

  @override
  String get pharmacyNothingToOrderWhy => 'Medicines you take now show here.';

  @override
  String get pharmacyPaper => 'Add the prescription';

  @override
  String pharmacyPaperFor(String names) {
    return 'For $names';
  }

  @override
  String get pharmacyPaperAdded => 'Prescription added';

  @override
  String get pharmacyPaperFirst => 'Add the prescription first';

  @override
  String get pharmacyPaperWho => 'Only the pharmacy you order from gets it.';

  @override
  String get pharmacyTakePhoto => 'Take a photo';

  @override
  String get pharmacyPicture => 'Picture';

  @override
  String get pharmacyFile => 'File';

  @override
  String get pharmacyCameraOff => 'The camera is off for this app';

  @override
  String get pharmacyUploading => 'Sending your prescription';

  @override
  String get pharmacyFileBig => 'That file is over 10 MB';

  @override
  String get pharmacyFileKind => 'Use a photo or a PDF';

  @override
  String get pharmacyGenerics => 'Cheaper generics';

  @override
  String get pharmacyGenericsNote => 'None replaces yours without an approval record.';

  @override
  String pharmacyGenericFor(String medicine, String amount) {
    return 'For $medicine, $amount';
  }

  @override
  String pharmacyBiosimilarFor(String medicine, String amount) {
    return 'Biosimilar for $medicine, $amount';
  }

  @override
  String pharmacyBackTo(String medicine) {
    return 'Back to $medicine';
  }

  @override
  String get pharmacyAsPrescribed => 'As prescribed';

  @override
  String pharmacySwitched(String medicine) {
    return 'Next time you get $medicine';
  }

  @override
  String get pharmacyNoGenerics => 'No cheaper version found';

  @override
  String get pharmacyHowSwitch => 'How switching works';

  @override
  String get pharmacyHowSame => 'A generic should have the same ingredient, strength and form, at a lower price.';

  @override
  String get pharmacyHowRecord => 'We switch only with an approval record: who, number, date and source.';

  @override
  String get pharmacyHowCheck => 'A pharmacist checks every switch before dispatch.';

  @override
  String get pharmacyHowDoctor => 'Your doctor is told, and your prescription history shows it.';

  @override
  String get pharmacyWhich => 'Which pharmacy?';

  @override
  String get pharmacyHowGet => 'How you get it';

  @override
  String get pharmacyBring => 'Bring it';

  @override
  String get pharmacyCollect => 'I collect it';

  @override
  String get pharmacyFastest => 'Fastest';

  @override
  String get pharmacyNearest => 'Nearest';

  @override
  String get pharmacyLowest => 'lowest';

  @override
  String get pharmacySoldOut => 'Not all in stock';

  @override
  String get pharmacyAway => 'away';

  @override
  String get pharmacyReadyIn => 'ready in about';

  @override
  String get pharmacyRated => 'rated';

  @override
  String get pharmacyInStock => 'In stock';

  @override
  String pharmacyAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min ago',
      one: 'a minute ago',
      zero: 'just now',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyOnline => 'Online';

  @override
  String get pharmacyDeliveryOnly => 'delivery only';

  @override
  String get pharmacyAlwaysOpen => 'open day and night';

  @override
  String pharmacyToPayment(String amount) {
    return 'Go to payment, $amount';
  }

  @override
  String get pharmacyNoShop => 'No pharmacy has these now';

  @override
  String get pharmacyNoShopWhy => 'Choose fewer medicines, or try again later.';

  @override
  String get pharmacyNoCollect => 'Nobody has these to collect';

  @override
  String get pharmacyNotForSale => 'One of these can\'t be ordered';

  @override
  String get pharmacyChangeList => 'Change the list';

  @override
  String get pharmacyChooseAnother => 'Choose a pharmacy';

  @override
  String get pharmacyPayment => 'Payment';

  @override
  String pharmacyToShop(String pharmacy) {
    return 'To $pharmacy';
  }

  @override
  String pharmacyFee(String amount) {
    return '$amount delivery';
  }

  @override
  String get pharmacyFreeDelivery => 'Free delivery';

  @override
  String pharmacyInsuranceOff(String amount) {
    return 'less $amount insurance';
  }

  @override
  String get pharmacyCollectCode => 'Collect with your code';

  @override
  String pharmacyPlace(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'home': 'Home', 'office': 'Office', 'other': 'Other place'});
    return '$_temp0';
  }

  @override
  String get pharmacyNoAddress => 'No address yet';

  @override
  String get pharmacyNoAddressWhy => 'Add it in your account';

  @override
  String pharmacySoon(String day, String time) {
    return '$day, in about $time';
  }

  @override
  String pharmacyWindow(String day, String from, String to) {
    return '$day, $from to $to';
  }

  @override
  String pharmacyMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return '$_temp0';
  }

  @override
  String pharmacySayPayWay(String way) {
    return '$way. Change how you pay';
  }

  @override
  String get pharmacyBill => 'The bill';

  @override
  String get pharmacyBillMedicines => 'Medicines';

  @override
  String get pharmacyBillDelivery => 'Delivery';

  @override
  String get pharmacyFree => 'Free';

  @override
  String pharmacyBillBenefit(String insurer, int share) {
    return '$insurer benefit, $share%';
  }

  @override
  String get pharmacyBillTotal => 'Total';

  @override
  String get pharmacyMrp => 'No price is above MRP. All taxes are in it.';

  @override
  String pharmacyGenericsSave(String amount) {
    return 'Generics save you $amount. The pharmacist checks each switch before dispatch.';
  }

  @override
  String get pharmacySeller => 'Who sells this';

  @override
  String get pharmacySoldBy => 'Sold and sent by';

  @override
  String get pharmacyLicence => 'Drug licence';

  @override
  String get pharmacyLicenceMissing => 'Number to come from the pharmacy';

  @override
  String get pharmacyPharmacist => 'Pharmacist';

  @override
  String get pharmacyPharmacistMissing => 'Name and registration to come';

  @override
  String get pharmacySellerNote => 'A pharmacist checks the order before dispatch. No Schedule X or NDPS medicines.';

  @override
  String pharmacySees(String pharmacy, String day) {
    return '$pharmacy can see your prescription until $day.';
  }

  @override
  String pharmacyPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String pharmacyPayCash(String amount) {
    return 'Order, pay $amount on delivery';
  }

  @override
  String pharmacyTryAgain(String amount) {
    return 'Try again, $amount';
  }

  @override
  String get pharmacyDeliverTo => 'Deliver to';

  @override
  String get pharmacyWhen => 'When should it come?';

  @override
  String get pharmacyChange => 'Change';

  @override
  String get pharmacyGeneric => 'generic';

  @override
  String get pharmacyPlacing => 'Placing your order';

  @override
  String get pharmacyOneMoment => 'One moment';

  @override
  String get pharmacyNotOrdered => 'Nothing was ordered';

  @override
  String pharmacyRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'quote_expired': 'Our prices were too old. Check the new total, then pay.',
      'slot_gone': 'That time is gone. Choose another one.',
      'out_of_stock': 'A medicine just ran out there. Choose another pharmacy.',
      'address_not_served': 'They don\'t deliver there. Choose another address.',
      'prescription_needed': 'A prescription is missing. Add it to your refills.',
      'method_not_offered': 'You can\'t pay that way here. Choose another way.',
      'order_expired': 'It took too long. Check the new total, then pay.',
      'other': 'Check your order, then try again.',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyNoAnswer => 'No answer yet';

  @override
  String get pharmacyNoAnswerWhy => 'We can\'t say yet if your order arrived. Check again, it is only sent once.';

  @override
  String get pharmacyOfflineWhy => 'Try again when you are back. The same order is only sent once.';

  @override
  String get pharmacyCheckAgain => 'Check again';

  @override
  String get pharmacyPlaced => 'Order placed';

  @override
  String pharmacyIsChecking(String pharmacy) {
    return '$pharmacy is checking your prescription.';
  }

  @override
  String pharmacyIsPacking(String pharmacy) {
    return '$pharmacy is packing it.';
  }

  @override
  String pharmacyComesTo(String when, String place) {
    return '$when, to $place.';
  }

  @override
  String get pharmacyWeTell => 'We tell you when it is ready.';

  @override
  String get pharmacyPaid => 'paid';

  @override
  String get pharmacyDueAtDoor => 'due on delivery';

  @override
  String pharmacyCountMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'medicines', one: 'medicine');
    return '$_temp0';
  }

  @override
  String get pharmacyNumberIs => 'order';

  @override
  String get pharmacyTrack => 'Track the order';

  @override
  String get pharmacyGoHome => 'Go home';

  @override
  String pharmacyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'awaitingPayment': 'Not paid yet',
      'checkingPrescription': 'Checking your prescription',
      'packing': 'Packing your order',
      'outForDelivery': 'On its way',
      'readyToCollect': 'Ready to collect',
      'delivered': 'Delivered',
      'collected': 'Collected',
      'cancelled': 'Cancelled',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String pharmacyExpected(String time) {
    return 'Expected around $time';
  }

  @override
  String pharmacyReadyAround(String time) {
    return 'Ready around $time';
  }

  @override
  String pharmacyPlannedFor(String when) {
    return 'Planned for $when';
  }

  @override
  String get pharmacyAtCounter => 'Waiting for you at the counter';

  @override
  String get pharmacyNotPaid => 'The pharmacy gets it once it is paid.';

  @override
  String pharmacyCancelReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'notPaid': 'It was not paid in time. Nothing was ordered.',
      'prescriptionRefused': 'The pharmacist could not accept your prescription.',
      'outOfStock': 'The pharmacy ran out of a medicine.',
      'byPerson': 'You cancelled it.',
      'other': 'The pharmacy could not send it.',
    });
    return '$_temp0';
  }

  @override
  String pharmacySentBack(String amount) {
    return '$amount was sent back to you.';
  }

  @override
  String get pharmacyEstimatedTime => 'Estimated time';

  @override
  String get pharmacyLater => 'Later than expected';

  @override
  String get pharmacyEstimate => 'This is an estimate';

  @override
  String get pharmacySayPath => 'Where your order stands';

  @override
  String pharmacyStation(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'Order placed',
      'prescriptionChecked': 'Prescription checked',
      'packed': 'Packed',
      'outForDelivery': 'Out for delivery',
      'delivered': 'Delivered',
      'readyToCollect': 'Ready to collect',
      'collected': 'Collected',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyStationNow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'Not paid yet',
      'prescriptionChecked': 'Checking the prescription',
      'packed': 'Packing',
      'outForDelivery': 'On its way',
      'readyToCollect': 'Ready to collect',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyAbout(String time) {
    return 'About $time';
  }

  @override
  String get pharmacyYou => 'You';

  @override
  String pharmacyVehicle(String vehicle) {
    String _temp0 = intl.Intl.selectLogic(vehicle, {
      'motorbike': 'Motorbike',
      'bicycle': 'Bicycle',
      'car': 'Car',
      'other': '$vehicle',
    });
    return '$_temp0';
  }

  @override
  String pharmacyCall(String name) {
    return 'Call $name';
  }

  @override
  String get pharmacyCode => 'Your code';

  @override
  String get pharmacyCodeDoor => 'Give it at the door';

  @override
  String get pharmacyCodeCounter => 'Show it at the counter';

  @override
  String get pharmacyEveryStep => 'Every step';

  @override
  String get pharmacyHelp => 'Get help';

  @override
  String get pharmacyInvoice => 'Get the invoice';

  @override
  String get pharmacyInvoiceLater => 'The invoice comes once it is packed';

  @override
  String pharmacyOrderNumber(String number) {
    return 'Order $number';
  }

  @override
  String get pharmacyAgain => 'Order again';

  @override
  String get pharmacyNotFound => 'We can\'t find this order';

  @override
  String get pharmacyEarlier => 'Earlier';

  @override
  String get pharmacyNoOrders => 'No orders yet';

  @override
  String get pharmacyNoOrdersWhy => 'Your refills will show up here.';

  @override
  String get pharmacyOrderMore => 'Order refills';

  @override
  String get pharmacyCancel => 'Cancel this order';

  @override
  String get pharmacyCancelAsk => 'Cancel this order?';

  @override
  String get pharmacyCancelSub => 'It is free. What you paid comes back.';

  @override
  String get pharmacyCancelLate => 'It has left the pharmacy. You can refuse it at the door.';

  @override
  String get pharmacyCancelKeep => 'Keep it';

  @override
  String get privacyArtefactBack => 'Go back';

  @override
  String get privacyArtefactLogged => 'Every view logged';

  @override
  String get privacyArtefactStop => 'Stop any time';

  @override
  String get privacyArtefactSigned => 'Signed';

  @override
  String get privacyArtefactUnsigned => 'Not signed yet';

  @override
  String get privacyArtefactDevelopers => 'For developers';

  @override
  String get privacyArtefactRaw => 'Raw record';

  @override
  String get privacyArtefactFrom => 'FHIR R4, from the ABDM consent manager';

  @override
  String get privacyArtefactCopy => 'Copy';

  @override
  String get privacyArtefactDownload => 'Download';

  @override
  String get privacyArtefactCopied => 'Raw record copied';

  @override
  String get privacyArtefactNotCopied => 'Could not copy. Select the text instead';

  @override
  String get privacyArtefactVerify => 'Verify it with the HIE-CM public key.';

  @override
  String get privacyArtefactNoSignature => 'Unsigned. The signature is added when you approve.';

  @override
  String privacyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'Visits',
      'diagnosticReport': 'Tests',
      'prescription': 'Medicines',
      'dischargeSummary': 'Hospital stays',
      'immunization': 'Vaccines',
      'invoice': 'Bills',
      'wellness': 'Wellness',
      'healthDocument': 'Papers',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String privacyLeft(String unit, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours left',
      one: '1 hour left',
      zero: 'Ends soon',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days left', one: '1 day left');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n months left', one: '1 month left');
    String _temp3 = intl.Intl.selectLogic(unit, {'hour': '$_temp0', 'day': '$_temp1', 'other': '$_temp2'});
    return '$_temp3';
  }

  @override
  String privacyEnds(String day) {
    return 'Ends $day';
  }

  @override
  String get privacyWhoSaw => 'Who looked';

  @override
  String get privacyRights => 'Your data rights';

  @override
  String get privacyComplain => 'Make a complaint';

  @override
  String get privacyNotNow => 'Not now';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyCanSee => 'Can see your records';

  @override
  String privacySayViewer(String name, String left) {
    return '$name can see some of your records, $left';
  }

  @override
  String get privacyNobody => 'Nobody can open your records';

  @override
  String get privacyYourData => 'Your data';

  @override
  String get privacyYourRights => 'Your rights';

  @override
  String get privacySayYourRights => 'Your rights: see, correct, erase, complain';

  @override
  String get privacyExport => 'Export';

  @override
  String get privacySayExport => 'Export all data, as PDF and FHIR';

  @override
  String get privacyStopAll => 'Stop all sharing';

  @override
  String get privacyStopAllAsk => 'Stop all sharing?';

  @override
  String get privacyStopAllStays => 'Emergency access stays as you set it.';

  @override
  String get privacyStopAllEnds => 'Every share, consent and AI access ends now';

  @override
  String get privacyStopAllSeen => 'What was seen or saved stays';

  @override
  String get privacyStopAllNext => 'Next visits may ask again';

  @override
  String get privacyStopAllDo => 'Stop all';

  @override
  String get privacyStopAllDone => 'All shares and consents ended';

  @override
  String get privacyStopAllNone => 'Nothing was shared';

  @override
  String get privacyReceipt => 'Receipt';

  @override
  String get privacyUnsure => 'No answer came. Check it, then try again';

  @override
  String privacyStopShareAsk(String name) {
    return 'Stop sharing with $name?';
  }

  @override
  String privacyStopShareWhat(String kinds, String day) {
    return '$kinds. Ends $day.';
  }

  @override
  String get privacyStopShare => 'Stop sharing';

  @override
  String privacyStopShareDone(String name) {
    return '$name can no longer open them';
  }

  @override
  String get privacySettings => 'Settings';

  @override
  String get privacyAssistants => 'AI assistants';

  @override
  String privacyAssistantsOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n on', zero: 'None');
    return '$_temp0';
  }

  @override
  String privacySwitch(String which) {
    String _temp0 = intl.Intl.selectLogic(which, {
      'lock': 'Face or fingerprint lock',
      'location': 'Location in SOS',
      'usage': 'Usage data',
      'other': 'Anonymous research',
    });
    return '$_temp0';
  }

  @override
  String privacySwitchMeans(String which) {
    String _temp0 = intl.Intl.selectLogic(which, {
      'lock': 'Needed to open the app.',
      'location': 'Sent only during an active SOS. Without it, say where you are.',
      'usage': 'Counts how the app is used. Never holds health data.',
      'other': 'Trends without your identity. Kept up to 24 months, deleted within 30 days of leaving.',
    });
    return '$_temp0';
  }

  @override
  String get privacyDetails => 'Details';

  @override
  String get privacyServers => 'This phone reads your reports. Sharing, export and a backup use our servers.';

  @override
  String get privacyResearchAsk => 'Join anonymous research?';

  @override
  String get privacyResearchSub => 'Only trends, with your identity removed.';

  @override
  String get privacyResearchNames => 'No name, contacts or documents';

  @override
  String get privacyResearchKept => 'Kept up to 24 months';

  @override
  String get privacyResearchGone => 'Deleted within 30 days of leaving';

  @override
  String get privacyResearchJoin => 'Join';

  @override
  String get privacySignOutOthers => 'Sign out other devices';

  @override
  String get privacySignOutAsk => 'Sign out other devices?';

  @override
  String get privacySignOutStays => 'This phone stays signed in.';

  @override
  String privacySignOutLast(String day) {
    return 'Last used $day';
  }

  @override
  String get privacySignOutNone => 'No other device is signed in';

  @override
  String get privacySignOutDo => 'Sign out';

  @override
  String get privacySignOutDone => 'Signed out of all other devices';

  @override
  String get privacyDelete => 'Delete account';

  @override
  String get privacyDeleteAlso => 'Also ends the use of your health data';

  @override
  String get privacyLogNone => 'Nobody has opened your records';

  @override
  String get privacyLogYou => 'You';

  @override
  String get privacyLogExported => 'Exported a copy';

  @override
  String get privacyLogEmergency => 'Emergency access';

  @override
  String privacyLogReported(String what) {
    return '$what, reported';
  }

  @override
  String get privacyLogUnknown => 'Someone you don’t know? Tap to report.';

  @override
  String get privacyLogManage => 'Manage consents';

  @override
  String get privacyLogAllowedBy => 'Allowed by';

  @override
  String privacyLogBasis(String basis) {
    String _temp0 = intl.Intl.selectLogic(basis, {
      'consent': 'Your consent',
      'emergency': 'Emergency access',
      'other': 'You',
    });
    return '$_temp0';
  }

  @override
  String get privacyLogAccessNow => 'Access';

  @override
  String privacyLogEndedOn(String day) {
    return 'Ended $day';
  }

  @override
  String get privacyLogEndedEarly => 'Ended early';

  @override
  String get privacyLogGlass => 'Also called Break the Glass.';

  @override
  String get privacyLogReportWhy => 'Don’t know them? Report it, we look into it.';

  @override
  String privacyLogReportedOn(String day) {
    return 'You reported this $day. We look into it.';
  }

  @override
  String get privacyLogStillOpen => 'Reporting does not end their access.';

  @override
  String get privacyLogNotYou => 'Was this not you? Tell us.';

  @override
  String get privacyLogReport => 'Report this';

  @override
  String get privacyLogReportDone => 'Reported. We look into it';

  @override
  String get privacyLogAccess => 'See their access';

  @override
  String get privacyLogWrite => 'Write to us';

  @override
  String get privacyRules => 'Laws and rules';

  @override
  String get privacyRulesNot => 'The list we work to, not a certificate';

  @override
  String privacyRuleTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'privacy': 'Privacy',
      'records': 'Records',
      'care': 'Care',
      'other': 'Security',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleName(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'DPDP Act 2023',
      'abdm': 'ABDM',
      'fhir': 'HL7 FHIR R4',
      'telemedicine': 'Telemedicine',
      'pharmacy': 'Pharmacy rules',
      'consumer': 'Consumer rules',
      'nhcx': 'NHCX',
      'cert': 'IT Act and CERT-In',
      'other': 'WCAG 2.1 AA',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleFull(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'Digital Personal Data Protection Act',
      'abdm': 'Ayushman Bharat Digital Mission',
      'fhir': 'Fast Healthcare Interoperability Resources',
      'telemedicine': 'Telemedicine Practice Guidelines, India',
      'pharmacy': 'Drugs and Cosmetics Act, Schedules H and H1',
      'consumer': 'Consumer Protection (E-Commerce) Rules, 2020',
      'nhcx': 'National Health Claims Exchange',
      'cert': 'Information Technology Act, 2000, and CERT-In Directions, 2022',
      'other': 'Web Content Accessibility Guidelines, and India’s IS 17802',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleSay(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'India',
      'abdm': 'India’s record network',
      'fhir': 'Shared file format',
      'telemedicine': 'Online visits',
      'pharmacy': 'Selling medicines',
      'consumer': 'Prices and refunds',
      'nhcx': 'Insurance claims',
      'cert': 'Cyber attacks',
      'other': 'Usable by everyone',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleWhat(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'India’s data protection law.',
      'abdm': 'It links your records to one ABHA number. They are shared only with your consent.',
      'fhir': 'The common format for health records. ABDM uses it too.',
      'telemedicine': 'India’s rules for seeing a doctor online.',
      'pharmacy': 'Who may sell medicines, and which need a prescription.',
      'consumer': 'India’s rules for anyone who sells online.',
      'nhcx': 'India’s shared system for sending claims to insurers.',
      'cert': 'India’s law on keeping digital data safe.',
      'other': 'Apps that people with disabilities can use.',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleAsks(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'A plain notice first\nWithdrawing as easy as agreeing\nWays to see, correct and erase\nSomeone you name to act for you\nLeaks told to you and the Data Protection Board\nA parent’s verified consent under 18',
      'abdm': 'ABHA created, linked and checked\nEach record linked to its visit\nRecords fetched only with consent',
      'fhir': 'Records other systems can read\nA copy you can take elsewhere',
      'telemedicine': 'A registered doctor, with name, degree and number\nYour age and identity checked first\nYour consent before any recording\nNo Schedule X or narcotic drugs\nAdvice from a doctor, never from AI',
      'pharmacy': 'Sale only by licensed pharmacies\nA pharmacist’s check on every order\nA prescription for Schedule H and H1\nGenerics only from licensed makers',
      'consumer': 'Full price with taxes before you pay\nThe seller’s name and refund terms\nComplaints confirmed in 48 hours\nComplaints settled within a month',
      'nhcx': 'Claims sent in one standard form\nCashless approval without paper\nClaim status from the insurer',
      'cert': 'Attacks reported within 6 hours\nLogs kept in India for 180 days\nA yearly security audit from outside',
      'other':
          'Enough contrast to read every word\nNames for screen readers to speak\nText that can grow and still fit',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleDo(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'Use your data rights',
      'abdm': 'Open ABHA',
      'fhir': 'Export your data',
      'telemedicine': 'Find a doctor',
      'pharmacy': 'Open pharmacy',
      'consumer': 'Make a complaint',
      'other': 'See your claims',
    });
    return '$_temp0';
  }

  @override
  String get privacyRuleAsksFor => 'It asks for';

  @override
  String get privacyRuleNoProof => 'Not a certificate.';

  @override
  String get privacyRuleConsent => 'See a consent record';

  @override
  String get privacyYouCan => 'What you can do';

  @override
  String get privacyNoticeTitle => 'Privacy and terms';

  @override
  String get privacyNoticeWhich => 'Which text';

  @override
  String get privacyNoticeTerms => 'Terms';

  @override
  String get privacyNoticeNever => 'Never sold. No ads.';

  @override
  String privacyNoticePart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'what': 'What we collect',
      'who': 'Who receives it',
      'other': 'How long we keep it',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeWord(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'Identity',
      'health': 'Health',
      'abha': 'ABHA',
      'visits': 'Visits',
      'orders': 'Orders',
      'payments': 'Payments',
      'location': 'Location',
      'other': 'Device',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeName(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'Identity and contact',
      'health': 'Health records',
      'abha': 'ABHA details',
      'visits': 'Consultations',
      'orders': 'Medicine orders',
      'payments': 'Payments and insurance',
      'location': 'Location',
      'other': 'Device and security logs',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeWhy(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'Create your account and reach you',
      'health': 'Store them and show only who you choose',
      'abha': 'Fetch records over ABDM, with consent',
      'visits': 'Run online visits. Recording needs a separate consent.',
      'orders': 'Shared with the pharmacy you pick',
      'payments': 'Take payment and file claims',
      'location': 'Only during SOS or a nearby search',
      'other': 'Keep your account secure. Kept 1 year.',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeItems(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'Name, date of birth, sex, mobile, email, address',
      'health': 'Reports, prescriptions, allergies and conditions you add or link. Readings only if you share them.',
      'abha': 'ABHA number and address, linked hospitals and labs, consent records',
      'visits': 'Bookings, chat, consultation notes, e-prescriptions',
      'orders': 'Prescriptions, items, delivery address',
      'payments': 'Payment references, never card or UPI PINs. Policy details, claims.',
      'location': 'Your position while an SOS is active or you search nearby',
      'other': 'Device model, app version, IP address, access logs',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeTo(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'care': 'Doctors, pharmacies, insurer',
      'abdm': 'Hospitals and labs',
      'contacts': 'Emergency contacts',
      'assistants': 'AI assistants',
      'other': 'Processors',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeToWhen(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'care': 'Only what the task needs',
      'abdm': 'Only under your ABDM consent',
      'contacts': 'During an SOS you start',
      'assistants': 'Only what you pick, for 7 days',
      'other': 'Cloud, email and payments, for us',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeKept(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'vault': 'Your records',
      'visits': 'Consultations',
      'invoices': 'Invoices',
      'other': 'Security logs',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeKeptFor(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'vault': 'Until you delete them',
      'visits': '3 years',
      'invoices': 'As tax law requires',
      'other': '1 year',
    });
    return '$_temp0';
  }

  @override
  String get privacyNoticeChoices => 'Your choices';

  @override
  String get privacyNoticeWithdraw => 'Withdraw a consent';

  @override
  String get privacyNoticeAgain => 'We ask again before any new use.';

  @override
  String privacyNoticeVersion(String version) {
    return 'Notice $version, DPDP Act, 2023';
  }

  @override
  String privacyNoticeSayVersion(String version) {
    return 'Read the full notice, version $version, DPDP Act, 2023';
  }

  @override
  String get privacyTermsNoSos => 'Not an emergency service';

  @override
  String privacyTermsName(String term) {
    String _temp0 = intl.Intl.selectLogic(term, {
      'doctors': 'Doctors are independent',
      'pharmacies': 'Sold by licensed pharmacies',
      'diagnosis': 'The app makes no diagnosis',
      'fees': 'Fees show before you pay',
      'other': '18 or older',
    });
    return '$_temp0';
  }

  @override
  String privacyTermsSay(String term) {
    String _temp0 = intl.Intl.selectLogic(term, {
      'doctors': 'Registered. An online visit can’t replace a physical exam.',
      'pharmacies': 'Some medicines need a prescription.',
      'diagnosis': 'Ask a doctor before you act on a value.',
      'fees': 'Fees and refunds are both shown before you pay.',
      'other': 'A parent or guardian manages a child’s account.',
    });
    return '$_temp0';
  }

  @override
  String get privacyTermsLaw => 'Governed by the laws of India';

  @override
  String get privacyTermsFull => 'Read the full terms';

  @override
  String get privacyRightsFree => 'Free. It never affects your care.';

  @override
  String get privacyRightsComing => 'On its way by';

  @override
  String get privacyRightsReady => 'Ready';

  @override
  String privacyRequestKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'summary': 'Data summary',
      'download': 'Data export',
      'other': 'Correction',
    });
    return '$_temp0';
  }

  @override
  String privacyRequestRef(String reference) {
    return 'Ref $reference';
  }

  @override
  String privacyRequestSay(String kind, String day, String reference) {
    return '$kind, due by $day, reference $reference';
  }

  @override
  String get privacyRequestFiles => 'Tap a file to open it.';

  @override
  String get privacyRequestAnswered => 'Answered';

  @override
  String get privacySee => 'See';

  @override
  String get privacySeeWhat => 'Your data';

  @override
  String get privacySaySee => 'See your data: what we hold and who receives it';

  @override
  String get privacyDownload => 'Download';

  @override
  String get privacyDownloadIn => 'In 2 days';

  @override
  String get privacySayDownload => 'Download your data, in 2 days, as PDF and FHIR R4';

  @override
  String get privacyCorrect => 'Correct';

  @override
  String get privacyCorrectWhat => 'Your details';

  @override
  String get privacyWithdraw => 'Withdraw';

  @override
  String get privacyWithdrawWhat => 'A consent';

  @override
  String get privacyNominee => 'Nominee';

  @override
  String get privacyNomineeNone => 'Not chosen';

  @override
  String privacySayNominee(String name) {
    return 'Nominee: $name. Acts only if you die or can’t';
  }

  @override
  String get privacyErase => 'Erase';

  @override
  String get privacyEraseWhat => 'For good';

  @override
  String get privacySayErase => 'Erase your data, for good. Closes your account';

  @override
  String get privacyNotice => 'Privacy notice';

  @override
  String privacyAnswerIn(int n) {
    return 'Answer within $n days';
  }

  @override
  String get privacyHeldTitle => 'What we hold about you';

  @override
  String get privacyHeldRecords => 'records';

  @override
  String get privacyHeldMedicines => 'medicines';

  @override
  String get privacyHeldConsents => 'ABHA consents';

  @override
  String get privacyHeldProfile => 'Profile';

  @override
  String privacyHeldFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'name': 'Name',
      'birthDate': 'Date of birth',
      'sex': 'Sex',
      'mobile': 'Mobile',
      'email': 'Email',
      'other': 'Address',
    });
    return '$_temp0';
  }

  @override
  String privacyHeldAbha(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hospitals and labs linked',
      one: '1 hospital or lab linked',
    );
    return '$_temp0';
  }

  @override
  String get privacyHeldNoAbha => 'Not linked';

  @override
  String get privacyHeldShared => 'Shared with';

  @override
  String get privacyHeldNobody => 'Nobody now';

  @override
  String get privacyHeldProcessors => 'Processors';

  @override
  String get privacyHeldPhone => 'Readings and doses stay on this phone, unless you share them.';

  @override
  String get privacyHeldCopy => 'Send me the full copy';

  @override
  String get privacyNomineeTitle => 'Choose a nominee';

  @override
  String get privacyNomineeWhat => 'Uses your data rights if you die or can’t act. Change it any time.';

  @override
  String get privacyNomineeNever => 'Never sees your records now.';

  @override
  String privacyNomineeChoose(String name) {
    return 'Choose $name';
  }

  @override
  String get privacyNomineePick => 'Pick one of your contacts';

  @override
  String privacyNomineeIs(String name) {
    return '$name is your nominee';
  }

  @override
  String privacyNomineeSet(String name) {
    return '$name is now your nominee';
  }

  @override
  String get privacyNomineeRemove => 'Remove nominee';

  @override
  String get privacyNomineeRemoved => 'Nominee removed';

  @override
  String get privacyNomineeNoContacts => 'Add an emergency contact first';

  @override
  String get privacyNomineeAdd => 'Add a contact';

  @override
  String privacyRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'spouse': 'Husband or wife',
      'parent': 'Parent',
      'sibling': 'Brother or sister',
      'child': 'Child',
      'friend': 'Friend',
      'doctor': 'Doctor',
      'other': 'Neighbour',
    });
    return '$_temp0';
  }

  @override
  String get privacyCorrectTitle => 'Correct your data';

  @override
  String get privacyCorrectNow => 'Name, phone, address';

  @override
  String get privacyCorrectAtOnce => 'Change it yourself';

  @override
  String get privacyCorrectElse => 'Something else, such as a record';

  @override
  String get privacyCorrectHint => 'What is wrong, and what is right?';

  @override
  String get privacyCorrectMissing => 'Write what is wrong';

  @override
  String get privacyTooLong => 'Up to 2,000 letters';

  @override
  String get privacyCorrectSend => 'Ask to correct it';

  @override
  String privacyCorrectSent(String day) {
    return 'Asked. Answer by $day';
  }

  @override
  String get privacySending => 'Sending…';

  @override
  String get privacyComplainYou => 'You';

  @override
  String get privacyOfficer => 'Grievance Officer';

  @override
  String get privacyOfficerNone => 'To be added';

  @override
  String privacySayOfficer(String name) {
    return 'You write to our Grievance Officer in India: $name';
  }

  @override
  String get privacyComplainFirst => 'Write to us first';

  @override
  String get privacyComplainCare => 'It never affects your care.';

  @override
  String get privacyLatest => 'At the latest';

  @override
  String get privacyLatestHours => 'hours';

  @override
  String get privacyLatestDays => 'days';

  @override
  String privacyLatestWhat(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'confirmed': 'Confirmed',
      'resolved': 'Resolved',
      'other': 'Data requests',
    });
    return '$_temp0';
  }

  @override
  String privacySayLatest(String what, int n, String unit) {
    return '$what within $n $unit';
  }

  @override
  String get privacyComplaints => 'Your complaints';

  @override
  String privacyComplaintState(String state, String day) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'sent': 'Sent, not confirmed yet',
      'confirmed': 'Confirmed, answer by $day',
      'other': 'Answered',
    });
    return '$_temp0';
  }

  @override
  String get privacyNotResolved => 'Not resolved?';

  @override
  String privacyBody(String body) {
    String _temp0 = intl.Intl.selectLogic(body, {
      'board': 'Data Protection Board',
      'abdm': 'ABDM grievance portal',
      'council': 'State Medical Council or NMC',
      'drugs': 'State Drugs Control',
      'insurance': 'IRDAI Bima Bharosa',
      'other': 'National Consumer Helpline',
    });
    return '$_temp0';
  }

  @override
  String privacyBodyFor(String body) {
    String _temp0 = intl.Intl.selectLogic(body, {
      'board': 'Use of your data',
      'abdm': 'ABHA and consents',
      'council': 'A doctor',
      'drugs': 'A pharmacy or medicine',
      'insurance': 'An insurance claim',
      'other': 'Orders and refunds',
    });
    return '$_temp0';
  }

  @override
  String privacyCallNumber(String number) {
    return 'Call $number';
  }

  @override
  String get privacyOfficerAlso => 'The Grievance Officer also answers for data protection.';

  @override
  String get privacyComplainWrite => 'Write your complaint';

  @override
  String get privacyComplainSignIn => 'Sign in to write';

  @override
  String get privacyOfficerReach => 'How to reach the Grievance Officer';

  @override
  String get privacyOfficerName => 'Name';

  @override
  String get privacyOfficerEmail => 'Email';

  @override
  String get privacyOfficerPhone => 'Phone';

  @override
  String get privacyOfficerAddress => 'Address';

  @override
  String get privacyOfficerWrite => 'Write an email';

  @override
  String get privacyOfficerCall => 'Call';

  @override
  String get privacyOfficerMissing => 'Nobody is named yet. Your complaint in the app still counts.';

  @override
  String get privacyComplainAbout => 'What is it about?';

  @override
  String privacyComplainTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'dataUse': 'Your data',
      'abha': 'ABHA',
      'doctor': 'A doctor',
      'pharmacy': 'Pharmacy',
      'insuranceClaim': 'Insurance',
      'payment': 'Payment',
      'other': 'Something else',
    });
    return '$_temp0';
  }

  @override
  String get privacyComplainTopicMissing => 'Pick what it is about';

  @override
  String get privacyComplainText => 'What happened?';

  @override
  String get privacyComplainTextMissing => 'Write what happened';

  @override
  String get privacyComplainAddFile => 'Add a file';

  @override
  String get privacyComplainSend => 'Send complaint';

  @override
  String privacyComplainSent(String reference) {
    return 'Sent. Reference $reference';
  }

  @override
  String privacyComplaintSent(String reference, String day) {
    return '$reference, sent $day';
  }

  @override
  String privacyComplaintConfirmBy(String day) {
    return 'Confirmed by $day';
  }

  @override
  String get privacyComplaintAnswer => 'Our answer';

  @override
  String get privacyComplaintNext => 'If we do not solve it';

  @override
  String privacyAiFrom(String kinds) {
    return '$kinds';
  }

  @override
  String get privacyAiYours => 'Your assistant';

  @override
  String privacyAiMany(int n) {
    return '$n assistants';
  }

  @override
  String get privacyAiNobody => 'Nobody';

  @override
  String get privacyAiRecord => 'Your records';

  @override
  String privacyAiCanRead(String who, String kinds) {
    return '$who can read: $kinds';
  }

  @override
  String get privacyAiNone => 'No assistant can read';

  @override
  String privacyAiManyRead(int n) {
    return '$n can read';
  }

  @override
  String get privacyAiOnlyReads => 'Only reads';

  @override
  String get privacyAiEndsItself => 'Ends by itself';

  @override
  String get privacyAiSevenDays => 'Ends after 7 days';

  @override
  String privacyAiLastRead(String when) {
    return 'Read $when';
  }

  @override
  String get privacyAiNotRead => 'Has read nothing yet';

  @override
  String get privacyAiNotBack => 'What it has read cannot be taken back';

  @override
  String get privacyAiConnect => 'Connect an assistant';

  @override
  String get privacyAiWaiting => 'Waiting for you to sign in to it';

  @override
  String get privacyAiWaitingNothing => 'It can read nothing yet.';

  @override
  String get privacyAiOpenAgain => 'Open the page again';

  @override
  String get privacyAiRead => 'Can read';

  @override
  String get privacyAiCannot => 'Cannot';

  @override
  String get privacyAiCannotWhat => 'Sign, pay, share or delete';

  @override
  String get privacyAiLast => 'Last read';

  @override
  String get privacyAiNothing => 'Nothing yet';

  @override
  String get privacyAiEnds => 'Ends';

  @override
  String get privacyAiReads => 'What it read';

  @override
  String get privacyAiAllReads => 'Who saw your records';

  @override
  String get privacyAiNotChecked => 'Not checked by us. It is not a doctor.';

  @override
  String get privacyAiStop => 'Stop access';

  @override
  String get privacyAiStopped => 'Stopped. It can no longer read';

  @override
  String get privacyAiGone => 'It had already ended';

  @override
  String get privacyAiPick => 'What may it read?';

  @override
  String get privacyAiPickPapers => 'Papers include allergies and mental health notes.';

  @override
  String get privacyAiPickFirst => 'Pick at least one';

  @override
  String get privacyAiGoOn => 'Agree, pick the assistant';

  @override
  String get privacyAiOpens => 'A page opens. There you sign in to it.';

  @override
  String get privacyAiAdults => 'Only for adults';

  @override
  String get privacyAiAdultsWhy => 'Under 18, no assistant can be connected.';

  @override
  String get privacyAiBorn => 'Add your date of birth first';

  @override
  String get privacyAiBornWhy => 'Assistants are only for adults.';

  @override
  String get privacyAiBornAdd => 'Your details';

  @override
  String get privacyManage => 'Manage';

  @override
  String get privacySayManage => 'Manage who can see your records';

  @override
  String get privacyAiEvery => 'Every read';

  @override
  String privacyAiReadToday(String time) {
    return 'Read today, $time';
  }

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileLanguageBoth => 'English or हिन्दी';

  @override
  String get profileLanguageSet => 'The app is in English now';

  @override
  String get profileLanguageHere => 'Changed on this phone only';

  @override
  String get profileTitle => 'You';

  @override
  String profileSayEdit(String name, String end) {
    return '$name, number ending $end. Edit your details';
  }

  @override
  String get profileMedicalId => 'Medical ID';

  @override
  String get profileIncomplete => 'Incomplete';

  @override
  String get profileAbha => 'ABHA';

  @override
  String get profileNotLinked => 'Not linked';

  @override
  String profileSayAbha(String end) {
    return 'ABHA, number ending $end';
  }

  @override
  String get profileContacts => 'Contacts';

  @override
  String profileContactsOf(int n) {
    return 'Contacts, $n';
  }

  @override
  String profileSayContacts(int n) {
    return 'Emergency contacts, $n saved';
  }

  @override
  String get profileNoneYet => 'None yet';

  @override
  String get profileInsurance => 'Insurance';

  @override
  String profileSayInsurance(String insurer) {
    return 'Insurance, $insurer';
  }

  @override
  String get profileMainDoctor => 'My doctor';

  @override
  String profileSayMainDoctor(Object name) {
    return 'My doctor, $name';
  }

  @override
  String get profileNotChosen => 'Not chosen';

  @override
  String get profileFamily => 'Family';

  @override
  String get profileSayFamily => 'Family and sharing';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileReminders => 'Reminders';

  @override
  String get profileDevices => 'Devices';

  @override
  String get profileSayDevices => 'Devices, where your readings come from';

  @override
  String get profileThisPhone => 'This phone';

  @override
  String get profileSayThisPhone => 'This phone, what works on it';

  @override
  String get profileLanguageName => 'English';

  @override
  String get profileHelp => 'Help';

  @override
  String get profileLaws => 'Laws';

  @override
  String get profileSayLaws => 'Laws and rules we design for';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignOutAsk => 'Sign out?';

  @override
  String get profileSignOutSub => 'This deletes what is only on this phone:';

  @override
  String get profileSignOutReadings => 'Readings';

  @override
  String get profileSignOutDoses => 'Doses taken';

  @override
  String get profileStay => 'Stay signed in';

  @override
  String get profileSignedOut => 'You are signed out';

  @override
  String get profileDetails => 'Your details';

  @override
  String get profileName => 'Full name';

  @override
  String get profilePhone => 'Phone number';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileBirthDate => 'Date of birth';

  @override
  String get profileSex => 'Sex';

  @override
  String profileSexIs(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'male': 'Male', 'female': 'Female', 'other': 'Other'});
    return '$_temp0';
  }

  @override
  String get profileNotGiven => 'Not given';

  @override
  String get profileAddress => 'Address';

  @override
  String get profileUnchecked => 'Not checked, so not for signing in yet';

  @override
  String profileFault(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'name': 'Enter your name',
      'phone': 'Enter a full phone number',
      'email': 'Enter a full email address',
      'birthDate': 'This day is still to come',
      'other': 'Check this',
    });
    return '$_temp0';
  }

  @override
  String get profileSave => 'Save';

  @override
  String get profileSaved => 'Your details are saved';

  @override
  String get profileSavedPhone => 'Saved. The new number is not checked.';

  @override
  String get profileSavedEmail => 'Saved. The new email is not checked.';

  @override
  String get profileSavedBoth => 'Saved. The new number and email are not checked.';

  @override
  String get profileLeaveAsk => 'Leave without saving?';

  @override
  String get profileLeave => 'Leave';

  @override
  String get profileKeepEditing => 'Keep editing';

  @override
  String get profileCare => 'Your care';

  @override
  String get profileSos => 'SOS';

  @override
  String get profileAlwaysOn => 'Always on';

  @override
  String get profileTestResults => 'Test results';

  @override
  String get profileMedicines => 'Medicines';

  @override
  String get profileSayDoses => 'Medicines, dose reminders';

  @override
  String get profileVisits => 'Visits';

  @override
  String get profileSharedRecords => 'Shared records';

  @override
  String get profileNews => 'News';

  @override
  String get profileHealthTips => 'Health tips';

  @override
  String get profileProductNews => 'Product news';

  @override
  String get profileNoneSet => 'None set';

  @override
  String get profileNoDoseRings => 'No dose rings';

  @override
  String profileSilenceAsk(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Silence $n dose reminders?',
      one: 'Silence your dose reminder?',
    );
    return '$_temp0';
  }

  @override
  String get profileSilenceSub => 'This phone will not ring for any dose.';

  @override
  String get profileSilence => 'Switch off';

  @override
  String get profileKeepRinging => 'Keep them on';

  @override
  String get profileOnlyHere => 'Only on this phone';

  @override
  String get profileOnlyHereWhy => 'If you lose it, your readings are gone.';

  @override
  String profileSkill(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'trends': 'Trends and alerts',
      'readReports': 'Read lab reports',
      'speech': 'Hindi and English speech',
      'plainWords': 'Plain words',
      'other': '$skill',
    });
    return '$_temp0';
  }

  @override
  String get profileOn => 'On';

  @override
  String get profileOff => 'Off';

  @override
  String get profileGet => 'Get';

  @override
  String profileSayGet(String what) {
    return 'Get $what';
  }

  @override
  String get profileGetting => 'On its way';

  @override
  String get profileWifiOnly => 'Downloads on Wi-Fi only';

  @override
  String profileRemoveAsk(String what) {
    return 'Remove $what?';
  }

  @override
  String get profileRemoveSub => 'You can get it again any time.';

  @override
  String get profileRemove => 'Remove';

  @override
  String get profileIfYes => 'Only if you say yes';

  @override
  String get profileBackup => 'Locked backup';

  @override
  String get profileNoCopy => 'No copy made yet';

  @override
  String get profileBackupAsk => 'Keep a locked backup?';

  @override
  String get profileBackupSub => 'You can switch it off any time.';

  @override
  String get profileBackupWhat => 'Readings, doses, reminders';

  @override
  String get profileBackupLeaves => 'A copy leaves this phone';

  @override
  String get profileBackupNoShare => 'Not shared with anyone';

  @override
  String get profileBackupDo => 'Switch on backup';

  @override
  String get profileNotNow => 'Not now';

  @override
  String get profileBackupOffAsk => 'Switch off backup?';

  @override
  String get profileBackupOffSub => 'Your readings stay on this phone only.';

  @override
  String get profileBackupOff => 'Switch off';

  @override
  String get profileBackupIsOff => 'Backup is off';

  @override
  String get profileLook => 'Look';

  @override
  String get profileSayLook => 'Look, light or dark, and clear edges';

  @override
  String get profileLookPhone => 'As phone';

  @override
  String get profileLookLight => 'Light';

  @override
  String get profileLookDark => 'Dark';

  @override
  String get profileClearEdges => 'Clear edges';

  @override
  String get profileClearEdgesWhy => 'For bright sun';

  @override
  String get profileNoInternet => 'Without internet';

  @override
  String get profileCopies => 'Keep copies';

  @override
  String get profileCopiesOf => 'Medicines, visits, records, cards';

  @override
  String get profileCopiesOff => 'Off, for a shared phone';

  @override
  String profileToCheck(int n) {
    return '$n to check';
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
  String get recordsAskDoctor => 'Ask your doctor what it means';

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
  String get recordsSave => 'Save to your records';

  @override
  String recordsSaveOpen(String n) {
    return 'Save, $n not checked';
  }

  @override
  String get recordsSaving => 'Saving…';

  @override
  String get recordsDraftsNote => 'Unchecked values stay drafts';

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
    return 'It is in $category as a document only.';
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
  String recordsResults(int n, String all) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of $all need a look',
      one: '1 of $all needs a look',
    );
    return '$_temp0';
  }

  @override
  String get recordsCompare => 'Compare it with the paper';

  @override
  String get recordsAlsoWatch => 'Also keep an eye on';

  @override
  String get recordsNothingElse => 'Nothing else stands out';

  @override
  String recordsMoreToCompare(int n) {
    return '$n more to compare with the paper';
  }

  @override
  String recordsMax(String value) {
    return 'max $value';
  }

  @override
  String recordsMin(String value) {
    return 'min $value';
  }

  @override
  String get recordsNoParts => 'Nothing here yet';

  @override
  String get recordsNoPartsWords => 'It fills from your lab reports.';

  @override
  String get recordsValuesNote => 'From your labs and papers. Not a diagnosis.';

  @override
  String get recordsAskList => 'Ask a doctor about';

  @override
  String get recordsAlsoAsk => 'Also ask about';

  @override
  String recordsValues(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n values',
      one: '1 value',
      zero: 'No values yet',
    );
    return '$_temp0';
  }

  @override
  String get recordsClinicCode => 'Code from a clinic';

  @override
  String get recordsToDo => 'What to do';

  @override
  String get recordsDoctorWrote => 'What the doctor wrote';

  @override
  String get recordsGoToHospital => 'Go to a hospital';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersAdd => 'Add a reminder';

  @override
  String get remindersEveryDay => 'Every day';

  @override
  String remindersEach(String day) {
    return '${day}s';
  }

  @override
  String get remindersBrief => 'Morning brief';

  @override
  String get remindersWeek => 'Your week';

  @override
  String get remindersMedicines => 'Medicines';

  @override
  String get remindersOwn => 'Reminder';

  @override
  String remindersSay(String name, String time) {
    return '$name, $time, reminder';
  }

  @override
  String get remindersQuiet => 'Quiet hours';

  @override
  String get remindersQuietOn => 'Keep it quiet';

  @override
  String get remindersStillRing => 'Your own reminders and SOS still ring';

  @override
  String remindersFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String get remindersFrom => 'From';

  @override
  String get remindersTo => 'Until';

  @override
  String get remindersTime => 'Time';

  @override
  String get remindersDone => 'Done';

  @override
  String get remindersOpenBrief => 'Open the brief';

  @override
  String get remindersOpenWeek => 'Open your week';

  @override
  String get remindersOpenMeasure => 'See your readings';

  @override
  String get remindersTest => 'Test on this phone';

  @override
  String get remindersOffline => 'Works without internet';

  @override
  String get remindersTestSoon => 'A test rings in 10 seconds';

  @override
  String get remindersTestRings => 'Test: your reminders ring';

  @override
  String get remindersOff => 'Off';

  @override
  String remindersTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n times a day', one: 'Once a day');
    return '$_temp0';
  }

  @override
  String get researchTitle => 'New research';

  @override
  String get researchTopics => 'Choose topics';

  @override
  String get researchTopicsStay => 'Your choice stays on this phone.';

  @override
  String researchCondition(String condition) {
    String _temp0 = intl.Intl.selectLogic(condition, {
      'diabetes': 'Diabetes',
      'bloodPressure': 'Blood pressure',
      'other': 'Asthma',
    });
    return '$_temp0';
  }

  @override
  String get researchDone => 'Done';

  @override
  String get researchOnPhone => 'Matched on this phone. We do not see what you read';

  @override
  String researchNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n new for you');
    return '$_temp0';
  }

  @override
  String get researchAllRead => 'All read';

  @override
  String get researchNone => 'No study for you yet';

  @override
  String researchSample(String title) {
    return 'Sample: $title';
  }

  @override
  String researchSure(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'early': 'Early signs',
      'moderate': 'Some evidence',
      'strong': 'Strong evidence',
      'other': 'Very strong evidence',
    });
    return '$_temp0';
  }

  @override
  String researchSaySure(String sure, int level, int levels) {
    return 'How sure is this? $sure, $level of $levels';
  }

  @override
  String get researchSafety => 'Safety notices';

  @override
  String get researchNoNotice => 'None for your medicines';

  @override
  String get researchCheckedNow => 'Checked today';

  @override
  String get researchOpenNotice => 'Open the notice';

  @override
  String get researchNeverAlone => 'Never change a medicine alone';

  @override
  String get researchStudy => 'Study';

  @override
  String get researchOpen => 'Open the study';

  @override
  String get researchGone => 'This study is no longer here';

  @override
  String researchAsk(String doctor) {
    return 'Ask $doctor';
  }

  @override
  String get researchFindDoctor => 'Find a doctor to ask';

  @override
  String researchStudies(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Studies', one: 'Study');
    return '$_temp0';
  }

  @override
  String get researchPeople => 'People';

  @override
  String get researchIndia => 'From India';

  @override
  String researchOf(int n, int all) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n of $all', zero: 'None');
    return '$_temp0';
  }

  @override
  String get researchNotKnown => 'Not known';

  @override
  String get researchCheckedBy => 'Checked by';

  @override
  String get researchCheckedNobody => 'Nobody yet';

  @override
  String get researchInIndia => 'In India';

  @override
  String get researchNotSold => 'Not sold yet';

  @override
  String get researchMore => 'Details';

  @override
  String get researchWho => 'Who took part';

  @override
  String get researchKind => 'Kind';

  @override
  String researchDesign(String design) {
    String _temp0 = intl.Intl.selectLogic(design, {
      'review': 'Many studies together',
      'trial': 'A trial',
      'other': 'People were watched',
    });
    return '$_temp0';
  }

  @override
  String get researchPublished => 'Published';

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
  String get startEmailFixed => 'Checked, cannot be changed here';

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
      'location': 'SOS or nearby search',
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
  String get startAdultNote => 'Under 18? A parent or guardian signs up.';

  @override
  String get startHealthData => 'I agree to this use of my health data';

  @override
  String get startHealthDataNote => 'Withdraw any time under Privacy, Delete account.';

  @override
  String get startTips => 'Health tips, optional';

  @override
  String get startTickFirst => 'Tick the first two boxes.';

  @override
  String get startFullNotice => 'Full notice';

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
  String get startLanguage => 'Language';

  @override
  String get trackTitle => 'Your health';

  @override
  String get trackLog => 'Log a reading';

  @override
  String get trackEmpty => 'Nothing measured yet';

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
  String get trackWeek => 'Your week';

  @override
  String get trackDoctor => 'For your doctor';

  @override
  String get trackSources => 'Data sources';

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
      'move': 'Moving',
      'body': 'Body',
      'food': 'Food',
      'mind': 'Mind',
      'breath': 'Breathing',
      'medicines': 'Medicines',
      'labs': 'Tests',
      'symptoms': 'Symptoms',
      'cycle': 'Cycle',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get trackAddReport => 'Add a lab report';

  @override
  String get trackNever => 'Not measured yet';

  @override
  String get trackNotThere => 'This page is not there';

  @override
  String get trackNoDoses => 'No doses planned';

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
      'person': 'Typed by you',
      'other': '$source',
    });
    return '$_temp0';
  }

  @override
  String get trackAskDoctor => 'Ask what to do';

  @override
  String get trackAskTest => 'Ask about a new test';

  @override
  String trackInARow(int n, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {'above': 'above target', 'other': 'below target'});
    return '$n readings in a row $_temp0';
  }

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
  String trackReadings(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {
      'event': 'All days',
      'choice': 'All answers',
      'other': 'All readings',
    });
    return '$_temp0';
  }

  @override
  String get trackBodyMap => 'Body map';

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
  String trackLogIt(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {
      'event': 'Add the day',
      'choice': 'Add an answer',
      'other': 'Log a reading',
    });
    return '$_temp0';
  }

  @override
  String get trackEveryDay => 'Every day';

  @override
  String trackEveryOne(String day) {
    return '${day}s';
  }

  @override
  String trackEveryMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Every $n months', one: 'Every month');
    return '$_temp0';
  }

  @override
  String trackTellDoctor(String name) {
    return 'Off. Please tell $name.';
  }

  @override
  String get trackFind => 'Find any measure';

  @override
  String get trackNotFound => 'No such measure';

  @override
  String trackAskedFor(String name) {
    return '$name asked for';
  }

  @override
  String get trackOwn => 'You chose';

  @override
  String get trackAlone => 'By itself';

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
    return '$n added';
  }

  @override
  String get trackTwice => 'If two count the same';

  @override
  String trackFirst(String first, String second) {
    return '$first first, then $second';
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
  String trackLate(int n) {
    return '$n late';
  }

  @override
  String get trackDone => 'Done';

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
  String get trackDoses => 'Doses';

  @override
  String get trackAtHome => 'Measured at home, not checked';

  @override
  String get trackTalk => 'Talk about';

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
  String trackLooks(int n, int all) {
    return '$n of $all topics need a look';
  }

  @override
  String get trackToLookAt => 'to look at';

  @override
  String get trackNoLook => 'Nothing to look at';

  @override
  String get trackDoctorPage => 'One page for your doctor';

  @override
  String get trackRecords => 'Records';

  @override
  String trackLateCheck(String name) {
    return '$name late';
  }

  @override
  String get trackLastNight => 'last night';

  @override
  String trackFrom(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'watch': 'From your watch',
      'phone': 'From this phone',
      'meter': 'From your meter',
      'scale': 'From your scale',
      'cuff': 'From your cuff',
      'lab': 'From a lab report',
      'clinic': 'From a visit',
      'person': 'Typed by you',
      'other': '$source',
    });
    return '$_temp0';
  }

  @override
  String get trackInWords => 'In words';

  @override
  String trackInside(int n, int all) {
    return '$n of $all inside the target';
  }

  @override
  String get trackWrong => 'Press a wrong one to correct it';

  @override
  String trackRemoveAsk(String value) {
    return 'Remove $value?';
  }

  @override
  String get trackYourGoal => 'Your goal';

  @override
  String get trackSetGoal => 'Set a goal';

  @override
  String get trackChangeGoal => 'Change your goal';

  @override
  String get trackRemoveGoal => 'Remove the goal';

  @override
  String get trackGoalRemoved => 'Goal removed';

  @override
  String trackDaysAWeek(int n) {
    return '$n days a week';
  }

  @override
  String get trackEveryMorning => 'Every morning';

  @override
  String trackAdded(String name) {
    return '$name added';
  }

  @override
  String get trackRemind => 'Remind me';

  @override
  String trackRemindAt(String time) {
    return 'Reminder set for $time';
  }

  @override
  String get trackBookTest => 'Book the blood test';

  @override
  String trackMonthsLate(int n) {
    return '$n months late';
  }

  @override
  String get trackSame => 'Same';

  @override
  String get trackADay => 'a day';

  @override
  String get trackAllReadings => 'All your readings';

  @override
  String get trackQuestions => '3 quick questions';

  @override
  String get trackMedicines => 'Your medicines';

  @override
  String get visitsBook => 'Book a visit';

  @override
  String get visitsMove => 'Move your visit';

  @override
  String visitsKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'Video',
      'voice': 'Voice',
      'inPerson': 'In person',
      'chat': 'Chat',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get visitsType => 'Visit type';

  @override
  String get visitsDays => 'Day';

  @override
  String get visitsTimes => 'Time';

  @override
  String visitsDayFull(String day) {
    return '$day, full';
  }

  @override
  String visitsLength(String kind, Object n, Object place) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': '$n minutes by video',
      'voice': '$n minutes by phone',
      'inPerson': '$n minutes at $place',
      'other': '$n minutes',
    });
    return '$_temp0';
  }

  @override
  String visitsContinue(String amount) {
    return 'Continue, $amount';
  }

  @override
  String visitsSayContinue(Object amount, Object when) {
    return 'Continue, $amount, $when';
  }

  @override
  String get visitsHolding => 'Keeping your time…';

  @override
  String get visitsPickTime => 'Pick a time';

  @override
  String visitsClash(String name) {
    return 'You see $name then.';
  }

  @override
  String get visitsClashOpen => 'Open that visit';

  @override
  String visitsMoveTo(String when) {
    return 'Move to $when';
  }

  @override
  String get visitsMoving => 'Moving your visit…';

  @override
  String get visitsSameTime => 'This is your time now';

  @override
  String visitsMoved(String when) {
    return 'Moved to $when';
  }

  @override
  String get visitsNoTimes => 'No free times this week';

  @override
  String get visitsNoTimesWhy => 'Try another visit type or another doctor.';

  @override
  String get visitsOtherDoctors => 'See other doctors';

  @override
  String get visitsWritten => 'Written reply';

  @override
  String visitsReplyAim(int n) {
    return 'Aims for $n hours';
  }

  @override
  String visitsDaysTo(String first, String last) {
    return '$first to $last';
  }

  @override
  String get visitsNotUrgent => 'Not for urgent problems.';

  @override
  String visitsWhyNot(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'slot_taken': 'That time was just taken. Pick another.',
      'visit_clash': 'You have another visit at that time.',
      'kind_not_offered': 'This doctor does not offer that now.',
      'doctor_not_verified': 'This doctor can not be booked now.',
      'too_late': 'It is too late to change this visit.',
      'not_upcoming': 'This visit is over.',
      'other': 'Not possible now.',
    });
    return '$_temp0';
  }

  @override
  String get visitsPayment => 'Payment';

  @override
  String get visitsNoFixedTime => 'No fixed time';

  @override
  String visitsAimsToReply(int n) {
    return 'Aims to reply within $n hours';
  }

  @override
  String get visitsFees => 'Fees and refunds';

  @override
  String visitsInsuranceOff(String amount) {
    return '$amount insurance';
  }

  @override
  String get visitsFeeDoctor => 'Doctor';

  @override
  String get visitsFeeInsurance => 'Insurance pays';

  @override
  String get visitsFeeTotal => 'You pay';

  @override
  String visitsFreeUntil(int n) {
    return 'Free to cancel until $n hours before';
  }

  @override
  String get visitsFreeUntilAnswer => 'Free to cancel until the doctor answers';

  @override
  String visitsRefundDays(int from, int to) {
    return 'Refund in $from to $to days';
  }

  @override
  String get visitsRefundMissed => 'Full refund if the doctor misses it or the call fails';

  @override
  String visitsOrder(String number) {
    return 'Order $number';
  }

  @override
  String get visitsInvoiceAfter => 'You can save the invoice after paying';

  @override
  String visitsAgree(String kind, String number) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'video visit',
      'voice': 'phone visit',
      'chat': 'chat visit',
      'other': 'remote visit',
    });
    return 'I agree to a $_temp0 with this registered doctor, $number. It cannot replace an exam in person.';
  }

  @override
  String visitsAgreePlain(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'video visit',
      'voice': 'phone visit',
      'chat': 'chat visit',
      'other': 'remote visit',
    });
    return 'I agree to a $_temp0 with this registered doctor. It cannot replace an exam in person.';
  }

  @override
  String get visitsAgreeFirst => 'Tick this first';

  @override
  String visitsPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String visitsTryAgain(String amount) {
    return 'Try again, $amount';
  }

  @override
  String get visitsBookAtClinic => 'Book, pay at the clinic';

  @override
  String visitsPaying(String amount) {
    return 'Paying $amount';
  }

  @override
  String get visitsBooking => 'Booking your visit';

  @override
  String get visitsOneMoment => 'One moment…';

  @override
  String get visitsChecking => 'Checking…';

  @override
  String get visitsBankSlow => 'The bank is slow, please wait';

  @override
  String visitsBankUntil(String time) {
    return 'The bank has until $time';
  }

  @override
  String visitsMoneyBack(int from, int to) {
    return 'Not booked? Money back in $from to $to days';
  }

  @override
  String get visitsStopPaying => 'Cancel this payment';

  @override
  String get visitsStopped => 'You cancelled the payment.';

  @override
  String get visitsNoneArrived => 'No payment arrived.';

  @override
  String get visitsGetHelp => 'Get help';

  @override
  String get visitsHoldOver => 'This time is no longer kept';

  @override
  String get visitsHoldOverWhy => 'Nothing is booked. Pick a time again.';

  @override
  String get visitsNoOrder => 'This booking was not found';

  @override
  String get visitsBooked => 'You are booked';

  @override
  String get visitsChatOpen => 'Your chat is open';

  @override
  String get visitsWriteAny => 'Write whenever you like.';

  @override
  String visitsPaid(String kind, String amount) {
    return '$kind, paid $amount';
  }

  @override
  String visitsPayThere(String kind, String amount) {
    return '$kind, pay $amount there';
  }

  @override
  String get visitsView => 'View appointment';

  @override
  String get visitsGoHome => 'Go home';

  @override
  String get visitsAppointments => 'Appointments';

  @override
  String get visitsShow => 'Show';

  @override
  String get visitsUpcoming => 'Upcoming';

  @override
  String get visitsPast => 'Past';

  @override
  String get visitsNoneComing => 'No visits coming up';

  @override
  String get visitsNoneComingWhy => 'A visit you book shows up here.';

  @override
  String get visitsFindDoctor => 'Find a doctor';

  @override
  String get visitsNoPast => 'No past visits';

  @override
  String get visitsNoPastWhy => 'A visit moves here once it is over.';

  @override
  String get visitsJoin => 'Join the call';

  @override
  String visitsOpenFrom(String from, String until) {
    return 'Open from $from to $until';
  }

  @override
  String get visitsDirections => 'Directions';

  @override
  String get visitsMessageDoctor => 'Message the doctor';

  @override
  String visitsMessage(String name) {
    return 'Message $name';
  }

  @override
  String get visitsFollowUp => 'Book a follow-up';

  @override
  String get visitsBookAgain => 'Book again';

  @override
  String get visitsNotFound => 'This visit was not found';

  @override
  String visitsAboutAt(String about, String place) {
    return '$about, at $place';
  }

  @override
  String get visitsChatAny => 'No fixed time. Write whenever you like.';

  @override
  String get visitsTest => 'Test the call';

  @override
  String get visitsCheckIn => 'Check in';

  @override
  String get visitsSayCheckIn => 'Check in with ABHA. Skips the forms at the desk';

  @override
  String get visitsShare => 'Share records';

  @override
  String visitsSharedUntil(String day) {
    return 'Shared until $day';
  }

  @override
  String visitsSayShared(String day) {
    return 'Share records. This doctor sees what you shared until $day';
  }

  @override
  String get visitsChangeKey => 'Move or cancel';

  @override
  String get visitsCancel => 'Cancel';

  @override
  String get visitsQuiet => 'Quiet place';

  @override
  String get visitsInternet => 'Good internet';

  @override
  String get visitsDoctorCalls => 'The doctor calls you';

  @override
  String get visitsMedicines => 'Medicines at hand';

  @override
  String get visitsSummary => 'Visit summary';

  @override
  String get visitsPrescription => 'Prescription';

  @override
  String get visitsNoNotes => 'Notes come once your doctor writes them.';

  @override
  String get visitsYouCancelled => 'You cancelled this visit';

  @override
  String get visitsDidNotHappen => 'This visit did not happen';

  @override
  String get visitsNothingCharged => 'Nothing was charged.';

  @override
  String visitsRefundBy(String amount, String date) {
    return '$amount comes back by $date.';
  }

  @override
  String visitsRefundOnWay(String amount) {
    return '$amount goes back to you.';
  }

  @override
  String get visitsMore => 'More';

  @override
  String get visitsCalendar => 'Add to calendar';

  @override
  String visitsWith(String name) {
    return 'Visit with $name';
  }

  @override
  String get visitsInvoice => 'Save invoice';

  @override
  String get visitsInvoiceLater => 'No invoice yet. It comes after you pay.';

  @override
  String get visitsChange => 'Move or cancel?';

  @override
  String get visitsCancelChat => 'Cancel this chat?';

  @override
  String get visitsPickAnother => 'Pick another time';

  @override
  String visitsCancelIt(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'chat': 'Cancel the chat', 'other': 'Cancel this visit'});
    return '$_temp0';
  }

  @override
  String get visitsCancelling => 'Cancelling…';

  @override
  String get visitsKeep => 'Keep it';

  @override
  String visitsFreeBoth(int n) {
    return 'Both free until $n hours before';
  }

  @override
  String get visitsFreeAnswer => 'Free until the doctor answers';

  @override
  String visitsFullRefund(int from, int to) {
    return 'If you cancel, full refund in $from to $to days';
  }

  @override
  String get visitsTooLate => 'Too late to change';

  @override
  String visitsTooLateWhy(String time) {
    return 'It was free to move or cancel until $time.';
  }

  @override
  String get visitsTestTitle => 'Test camera and microphone';

  @override
  String get visitsTestSub => 'Turn each one on. Nothing is sent.';

  @override
  String get visitsNotYet => 'Not time yet';

  @override
  String get visitsNotYetSub => 'Try your camera and microphone now. Nothing is sent.';

  @override
  String get visitsCallOpens => 'Call opens';

  @override
  String get visitsReady => 'Ready to join?';

  @override
  String get visitsAllOff => 'All is off until you turn it on.';

  @override
  String visitsOnlyYou(String name) {
    return 'Only you see this until you join $name.';
  }

  @override
  String get visitsOver => 'This visit is over';

  @override
  String visitsHeldUntil(String time) {
    return 'It was held until $time. Ask for a new time.';
  }

  @override
  String get visitsOwnPicture => 'Your camera picture. Only you see it';

  @override
  String get visitsCamera => 'Camera';

  @override
  String get visitsMicrophone => 'Microphone';

  @override
  String get visitsAskingPhone => 'Asking permission…';

  @override
  String get visitsBlocked => 'Blocked for this app';

  @override
  String get visitsBlockedWhy => 'Allow it in the settings of your phone. You can also join without it.';

  @override
  String visitsMissing(String what) {
    return '$what not found. Connect one';
  }

  @override
  String get visitsRecordConsent => 'I agree to a recording';

  @override
  String get visitsSayRecordConsent => 'I agree to a recording. Optional, the visit goes ahead either way';

  @override
  String get visitsOptional => 'Optional';

  @override
  String visitsRecordWho(String name) {
    return 'You start and stop it. Only you and $name can open it.';
  }

  @override
  String get visitsYou => 'You';

  @override
  String visitsSayTwo(String name, String when) {
    return 'You and $name, $when';
  }

  @override
  String get visitsOffline => 'You are offline';

  @override
  String get visitsWaitingNet => 'Waiting for connection';

  @override
  String visitsJoinWith(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {
      'camera_mic': 'Join with camera and mic',
      'camera': 'Join muted',
      'mic': 'Join without camera',
      'other': 'Join without camera or mic',
    });
    return '$_temp0';
  }

  @override
  String get visitsNotNow => 'Not now';

  @override
  String get visitsDone => 'Done';

  @override
  String get visitsVideo => 'Video visit';

  @override
  String get visitsConnecting => 'Connecting…';

  @override
  String get visitsWaiting => 'You are in. Your doctor comes soon';

  @override
  String visitsTimeSound(String time) {
    return '$time, sound only';
  }

  @override
  String get visitsCameraOn => 'Your camera is on';

  @override
  String get visitsCameraOff => 'Your camera is off';

  @override
  String get visitsRecording => 'Recording';

  @override
  String get visitsNotRecording => 'Not recording';

  @override
  String get visitsStart => 'Start';

  @override
  String get visitsStop => 'Stop';

  @override
  String get visitsStartRecording => 'Start recording';

  @override
  String get visitsStopRecording => 'Stop recording';

  @override
  String get visitsVideoAgain => 'Try video again';

  @override
  String get visitsCaptions => 'Captions';

  @override
  String get visitsTranslate => 'Translate';

  @override
  String get visitsHindiEnglish => 'Hindi and English';

  @override
  String get visitsChat => 'Chat';

  @override
  String get visitsCaptionsSoon => 'Captions start once you are connected.';

  @override
  String get visitsAutoCaptions => 'Automatic captions, may contain errors';

  @override
  String get visitsAutoTranslation => 'Automatic translation, may contain errors';

  @override
  String get visitsWeak => 'Weak connection';

  @override
  String get visitsWeakSub => 'Video may freeze. Go on with sound only?';

  @override
  String get visitsKeepVideo => 'Keep video';

  @override
  String get visitsSoundOnly => 'Sound only';

  @override
  String get visitsOnceBack => 'Once the call is back';

  @override
  String get visitsCallMore => 'More, captions and chat';

  @override
  String get visitsEndCall => 'End the call';

  @override
  String get visitsCallEnded => 'Call ended. Notes come once your doctor writes them';

  @override
  String get visitsLeftBefore => 'You left before connecting';

  @override
  String get visitsReconnecting => 'Reconnecting…';

  @override
  String visitsHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'We hold your time for $n minutes.',
      zero: 'We keep trying.',
    );
    return '$_temp0';
  }

  @override
  String get visitsPaused => 'Recording has stopped. Nothing is captured.';

  @override
  String get visitsLeaveCall => 'Leave the call';

  @override
  String visitsRejoin(int n) {
    return 'You can rejoin within $n minutes';
  }

  @override
  String get visitsNotConnected => 'Could not connect';

  @override
  String get visitsNothingCaptured => 'Camera and microphone are off. Nothing was captured.';

  @override
  String get visitsLeave => 'Leave';

  @override
  String get visitsCallAgain => 'Try again';

  @override
  String visitsKeptUntil(String time) {
    return 'Your time is kept until $time.';
  }

  @override
  String get visitsNothingBooked => 'Nothing is booked.';

  @override
  String visitsBackBy(String date) {
    return 'By $date. Nothing is booked.';
  }

  @override
  String get visitsNotDone => 'The payment did not go through.';

  @override
  String visitsComeAt(Object time) {
    return 'come at $time';
  }

  @override
  String get visitsStarts => 'starts';

  @override
  String visitsMinutes(Object n) {
    return '$n minutes';
  }

  @override
  String get visitsYourNumber => 'your number';

  @override
  String visitsTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'followUp': 'Follow-up',
      'newProblem': 'New problem',
      'report': 'Show a report',
      'medicine': 'Medicine',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get visitsWhy => 'What is it about?';

  @override
  String get visitsWhySub => 'Your doctor reads it before the visit.';

  @override
  String get visitsMayBeEmpty => 'May stay empty';

  @override
  String get visitsOwnWords => 'In your words';

  @override
  String get visitsOwnWordsHint => 'Dizzy in the morning';

  @override
  String get visitsCallClinic => 'Call the clinic';

  @override
  String get visitsOldReports => 'Old reports';

  @override
  String get visitsYourMedicines => 'Your medicines';

  @override
  String get visitsAbhaCard => 'ABHA card';

  @override
  String visitsPayThereRow(Object amount) {
    return '$amount at the clinic';
  }

  @override
  String get visitsQueue => 'My place in the queue';

  @override
  String get visitsYouAre => 'You are';

  @override
  String get visitsInside => 'inside now';

  @override
  String get visitsAhead => 'before you';

  @override
  String get visitsAboutThen => 'about then';

  @override
  String visitsAboutMinutes(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'About $n minutes', zero: 'Any moment now');
    return '$_temp0';
  }

  @override
  String visitsLate(Object n) {
    return 'The doctor is $n minutes late. The time above counts it in.';
  }

  @override
  String visitsOpensAt(Object when) {
    return 'Opens $when';
  }

  @override
  String get visitsYourTurn => 'Your turn. Please go in';

  @override
  String get visitsCannotCome => 'I cannot come';

  @override
  String get visitsNoQueue => 'This visit has no queue';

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
      'ml': 'mL',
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
      'sublingual': 'Under the tongue',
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
      'ophthalmiceach': 'In each eye',
      'ophthalmicboth': 'Both eyes',
      'ophthalmicleft': 'Left eye',
      'ophthalmicright': 'Right eye',
      'otic': 'In the ear',
      'oticeach': 'In each ear',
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
  String doseAlready(String day, String time) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'You took this at $time today.',
      'other': 'You took this at $time yesterday.',
    });
    return '$_temp0';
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
  String get noTarget => 'No target set';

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
      'pediatrics': 'Paediatrics',
      'cardiology': 'Cardiology',
      'orthopedics': 'Orthopaedics',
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
      'pediatrics': 'Paediatrician',
      'cardiology': 'Cardiologist',
      'orthopedics': 'Orthopaedic doctor',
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

  @override
  String payWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI',
      'card': 'Card',
      'netbanking': 'Netbanking',
      'cash': 'Cash',
      'atClinic': 'At the clinic',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String payWayHow(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'Any UPI app',
      'card': 'Credit or debit',
      'netbanking': 'Your bank\'s page',
      'cash': 'Pay the rider',
      'atClinic': 'When you are there',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String get payWith => 'Pay with';

  @override
  String get payOpenUpi => 'Open your UPI app';

  @override
  String get payAskingBank => 'Asking your bank';

  @override
  String payApprove(String amount, String who) {
    return 'Approve $amount to $who, then come back here.';
  }

  @override
  String payStay(String amount, String who) {
    return '$amount to $who. Stay here until it is done.';
  }

  @override
  String get payWaiting => 'Waiting for the answer';

  @override
  String payNumber(String number) {
    return 'Order $number, never charged twice';
  }

  @override
  String get payOpenAgain => 'Open it again';

  @override
  String get payNoAnswer => 'No answer yet';

  @override
  String get payNoAnswerWhy => 'We can\'t say yet if you paid. Check again before you pay another time.';

  @override
  String get payCheckAgain => 'Check again';

  @override
  String get payNotDone => 'Payment not completed';

  @override
  String get payTimedOut => 'It was not approved in time.';

  @override
  String get payDeclined => 'Your bank said no.';

  @override
  String get switchTitle => 'Switch this medicine';

  @override
  String switchFromTo(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get switchNeeds => 'This needs your prescriber';

  @override
  String switchDiffers(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $what are different.',
      one: 'The $what is different.',
    );
    return '$_temp0 Your prescriber has to approve this change.';
  }

  @override
  String get switchNoRecord => 'We have no approval record that these two are equivalent. It can\'t be switched here.';

  @override
  String get switchMadeBy => 'Made by';

  @override
  String get switchPack => 'Pack';

  @override
  String get switchPrice => 'Price';

  @override
  String switchPriceNot(String now, String before) {
    return '$now, not $before';
  }

  @override
  String switchSame(String what) {
    return 'Same $what.';
  }

  @override
  String get switchCompare => 'Compare';

  @override
  String switchField(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'strength',
      'form': 'form',
      'route': 'way to take it',
      'device': 'device',
      'pack': 'pack',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchFieldName(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'Strength',
      'form': 'Form',
      'route': 'How',
      'device': 'With',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchThen(String now, String next) {
    return '$now, then $next';
  }

  @override
  String get switchNoDevice => 'Nothing else';

  @override
  String switchRecord(String authority, String number, String day, String source) {
    return '$authority, $number, from $day. $source';
  }

  @override
  String get switchRecordMissing => 'No approval record found.';

  @override
  String get switchDo => 'Switch to this';

  @override
  String get notMeasured => 'Not measured';

  @override
  String get notTested => 'Never done';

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

  @override
  String get doseOften => 'How often';

  @override
  String get doseNever => 'I did not take it';

  @override
  String get doseRemoved => 'That dose is removed';

  @override
  String switchKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'biosimilar': 'Biosimilar', 'other': 'Generic'});
    return '$_temp0';
  }

  @override
  String switchUnknown(String what) {
    return 'Not known: $what. Your prescriber has to approve this change.';
  }

  @override
  String get switchBack => 'Go back to what is prescribed';

  @override
  String targetOfDoctor(String name, String aim) {
    return '$name\'s target, $aim';
  }

  @override
  String targetGoal(String aim) {
    return 'Your goal is $aim';
  }

  @override
  String targetOfLab(String aim) {
    return 'The lab\'s range, $aim';
  }

  @override
  String targetOwn(String aim) {
    return 'Your target, $aim';
  }

  @override
  String get adultsTitle => 'Your health';

  @override
  String get adultsWhen => 'When were you born?';

  @override
  String get adultsBorn => 'Date of birth';

  @override
  String get adultsChoose => 'Choose a date';

  @override
  String get adultsOnPhone => 'Your readings are only on this phone. If you lose it, they are gone.';

  @override
  String get adultsOnly => 'Tracking is for adults';

  @override
  String get adultsStay => 'Your records and medicines stay.';

  @override
  String get adultsRecords => 'Records';

  @override
  String get adultsMedicines => 'Medicines';

  @override
  String get visitCancelled => 'Cancelled';

  @override
  String get visitMissed => 'Did not happen';

  @override
  String get visitNoTime => 'chat, no fixed time';

  @override
  String get consentYou => 'You';

  @override
  String get consentNothingYet => 'Nothing shared yet';

  @override
  String get consentNotVerified => 'Not verified';

  @override
  String consentKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'Clinic visit',
      'diagnosticReport': 'Test report',
      'prescription': 'Prescription',
      'dischargeSummary': 'Discharge summary',
      'immunization': 'Vaccination',
      'invoice': 'Bill',
      'wellness': 'Wellness record',
      'other': 'Health document',
    });
    return '$_temp0';
  }

  @override
  String consentParty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'doctor': 'Doctor',
      'hospital': 'Hospital or lab',
      'insurer': 'Insurer',
      'other': 'App',
    });
    return '$_temp0';
  }

  @override
  String consentPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'Care Management',
      'breakTheGlass': 'Break the Glass',
      'publicHealth': 'Public Health',
      'healthcarePayment': 'Healthcare Payment',
      'diseaseResearch': 'Disease Research',
      'other': 'Self Requested',
    });
    return '$_temp0';
  }

  @override
  String consentWhy(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'For your ongoing care',
      'breakTheGlass': 'For emergency treatment',
      'publicHealth': 'For public health reporting',
      'healthcarePayment': 'For your insurance claim',
      'diseaseResearch': 'For medical research',
      'other': 'At your own request',
    });
    return '$_temp0';
  }

  @override
  String consentAsksFor(String who, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n kinds', one: '1 kind');
    return '$who asks to see $_temp0 of record';
  }

  @override
  String consentCanSee(String who, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n kinds', one: '1 kind');
    return '$who can see $_temp0 of record';
  }

  @override
  String consentCanSeeFacts(String who) {
    return '$who can see your emergency facts';
  }

  @override
  String consentViewDated(String dates) {
    return 'View only, dated $dates';
  }

  @override
  String consentDates(String from, String to) {
    return '$from to $to';
  }

  @override
  String consentUnit(String unit, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'hours', one: 'hour');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'months', one: 'month');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: 'years', one: 'year');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: 'days', one: 'day');
    String _temp4 = intl.Intl.selectLogic(unit, {
      'hour': '$_temp0',
      'month': '$_temp1',
      'year': '$_temp2',
      'other': '$_temp3',
    });
    return '$_temp4';
  }

  @override
  String get consentLeft => 'left';

  @override
  String get consentIfYes => 'if you approve';

  @override
  String consentSayLeft(String time) {
    return '$time left, then access ends by itself';
  }

  @override
  String consentSayIfYes(String time) {
    return '$time if you approve, then access ends by itself';
  }

  @override
  String consentSayAsks(String who) {
    return '$who asks to see your records. Nothing is shared yet.';
  }

  @override
  String consentSaySees(String who) {
    return 'Your records are open to $who';
  }

  @override
  String consentDoctorChecked(String day) {
    return 'Verified with NMC, $day';
  }

  @override
  String get consentPlaceChecked => 'Verified in the ABDM facility registry';

  @override
  String get consentNotChecked => 'No official register confirms who this is.';

  @override
  String get consentGone => 'This consent is no longer available';

  @override
  String emergencyFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'bloodGroup': 'Blood group',
      'allergies': 'Allergies',
      'currentMedicines': 'Current medicines',
      'activeConditions': 'Active conditions',
      'other': 'Emergency summary',
    });
    return '$_temp0';
  }

  @override
  String get deleteTitle => 'Delete your account?';

  @override
  String get deleteSub => 'Your records, medicines and contacts go.';

  @override
  String get deleteAfter => 'Erased after 14 days';

  @override
  String get deleteLaw => 'Law keeps some records';

  @override
  String get deleteAbha => 'Your ABHA stays';

  @override
  String get deleteTick => 'I understand: after 14 days it can’t be undone';

  @override
  String get deleteTickFirst => 'Tick the box first';

  @override
  String get deleteDo => 'Delete your account';

  @override
  String get deleteBusy => 'Closing your account…';

  @override
  String get deleteKeep => 'Keep your account';

  @override
  String get deleteCopyFirst => 'Download your data first';

  @override
  String deleteCopyWait(String day) {
    return 'Your copy comes by $day. Wait for it before you delete.';
  }

  @override
  String get deleteCopyReady => 'Your copy is ready in Your data rights.';

  @override
  String get deleteMeans => 'What this means';

  @override
  String get deleteMeansClose => 'It closes now and is erased after 14 days. Sign in before then to keep it.';

  @override
  String get deleteMeansLaw => 'Kept by law, locked and unused: consultations 3 years, invoices, logs 1 year.';

  @override
  String get deleteMeansAbha => 'Your ABHA stays with the NHA. We only unlink it.';

  @override
  String get deleteMeansShares => 'All shares, consents and use of your health data end. They stay ended.';

  @override
  String get deleteMeansPhone => 'Readings and doses on this phone go now, also if you come back.';

  @override
  String deleteDone(String day, String reference) {
    return 'Account closed. Erased on $day, reference $reference';
  }

  @override
  String get deleteUnsure => 'No answer came. Check your connection and try again';

  @override
  String copyComing(String day) {
    return 'Your data comes by $day';
  }

  @override
  String get copyAlready => 'It is already on its way';

  @override
  String newsResult(String name) {
    return '$name is in';
  }

  @override
  String get newsVisit => 'Visit confirmed';

  @override
  String newsAsked(String who) {
    return '$who asks for records';
  }

  @override
  String newsSeen(String who) {
    return 'Seen by $who';
  }

  @override
  String get newsSynced => 'Records up to date';

  @override
  String get newsEmergency => 'Emergency access used';

  @override
  String newsBody(String part) {
    return '$part changed';
  }

  @override
  String get newsCopy => 'Your data copy is ready';

  @override
  String get notifyBlocked => 'This phone blocks our notifications';

  @override
  String get notifySettings => 'Settings';

  @override
  String dosesTakenOf(int taken, int all) {
    return '$taken of $all doses taken';
  }

  @override
  String get worksOffline => 'These still work';

  @override
  String get worksOfflineMedicines => 'Medicines';

  @override
  String get worksOfflineMedicalId => 'Medical ID';

  @override
  String get worksOfflineCall => 'Call 112';

  @override
  String get moneyYou => 'You';

  @override
  String get moneyNotCharged => 'Nothing was charged';

  @override
  String get moneyNotSent => 'Nothing was sent';

  @override
  String moneyGoingBack(String amount) {
    return '$amount is coming back';
  }

  @override
  String get moneyUnknown => 'We do not know yet if you paid';

  @override
  String get moneyCheckFirst => 'Check before you pay again.';

  @override
  String get moneyBankShows => 'My bank took it';

  @override
  String get moneyHelp => 'Get help';

  @override
  String moneyBankTook(String amount) {
    return 'If your bank took $amount';
  }

  @override
  String get moneyComesBack => 'It comes back by itself.';

  @override
  String get moneyBackBy => 'Back by';

  @override
  String get moneyAfter => 'After that, from your bank';

  @override
  String moneyPerDay(String amount) {
    return '$amount a day';
  }

  @override
  String get moneyAskBank => 'Ask your bank';

  @override
  String get moneyRule => 'A rule of the Reserve Bank for UPI and cards';

  @override
  String get moneyRuleNone => 'Your bank decides how long it takes.';

  @override
  String get moneyAskAgain => 'Check the payment again';

  @override
  String logMessage(String name) {
    return 'Message $name';
  }

  @override
  String get logFindDoctor => 'Find a doctor';

  @override
  String get logRemove => 'Remove';

  @override
  String get logUndo => 'Undo';

  @override
  String logRemoved(String name) {
    return '$name removed';
  }

  @override
  String get logIsRight => 'Is this right?';

  @override
  String get logYesSave => 'Yes, save it';

  @override
  String get logChangeIt => 'Change it';

  @override
  String get logAgain => 'Measure again';

  @override
  String careItem(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'doses': 'Today’s medicines',
      'missedDose': 'Missed dose',
      'visits': 'Next visit',
      'lowStock': 'Running low',
      'readings': 'Readings',
      'sos': 'SOS',
      'other': '$item',
    });
    return '$_temp0';
  }

  @override
  String careTaken(int n, int all) {
    return '$n of $all taken';
  }

  @override
  String careNotMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n doses not marked',
      one: '1 dose not marked',
    );
    return '$_temp0';
  }

  @override
  String get careNoNews => 'No news yet';

  @override
  String careSos(String time) {
    return 'SOS sent, $time';
  }

  @override
  String careSayPerson(String name, String state) {
    return '$name, $state';
  }

  @override
  String newsCarerJoined(String who) {
    return '$who looks after you now';
  }

  @override
  String newsCarerLeft(String who) {
    return '$who no longer looks after you';
  }

  @override
  String newsCareEnded(String who) {
    return 'You no longer look after $who';
  }

  @override
  String careSosOf(String who) {
    return '$who sent an SOS';
  }

  @override
  String get careCallNow => 'Call now';

  @override
  String doctorKm(Object km) {
    return '$km km';
  }
}
