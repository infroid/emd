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
  String tab(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'owToday': 'Today',
      'owHouse': 'Hospital',
      'fdMore': 'More',
      'hvToday': 'Visits',
      'hvAsk': 'Requests',
      'hvPeople': 'Patients',
      'hvMoney': 'Earned',
      'dxToday': 'Today',
      'dxInbox': 'Follow-ups',
      'dxPatients': 'Patients',
      'dxRound': 'Round',
      'owDay': 'Clinic',
      'owApprove': 'Yes or no',
      'owStaff': 'People',
      'owClinic': 'Clinic',
      'fdToday': 'Queue',
      'fdWeek': 'Bookings',
      'fdCalls': 'Calls',
      'fdClose': 'Day end',
      'nuWard': 'Ward',
      'nuRound': 'Medicines',
      'nuTheatre': 'Theatre',
      'nuHandover': 'Handover',
      'nuQueue': 'Queue',
      'nuAsk': 'Supplies',
      'lbSamples': 'Samples',
      'lbRound': 'Collect',
      'lbMachines': 'Machines',
      'lbVerify': 'To sign',
      'lbScans': 'Scans',
      'lbFormF': 'Register',
      'pmQueue': 'Counter',
      'pmRefills': 'Refills',
      'pmStock': 'Stock',
      'pmRegister': 'Registers',
      'blBills': 'Bills',
      'blStays': 'Stays',
      'blClaims': 'Claims',
      'blDay': 'Day end',
      'skStock': 'Stock',
      'skOrders': 'Orders',
      'skAsks': 'Requests',
      'mgHome': 'Today',
      'mgBeds': 'Beds',
      'mgDuty': 'Duty',
      'mgMachines': 'Machines',
      'chBoard': 'Branches',
      'chRules': 'Rules',
      'chItems': 'Items',
      'emHome': 'Inbox',
      'emClinics': 'Clinics',
      'stMe': 'Me',
      'other': '',
    });
    return '$_temp0';
  }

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
  String tableRange(int from, int to, int of) {
    return '$from to $to of $of';
  }

  @override
  String tableAll(int n) {
    return 'All $n shown';
  }

  @override
  String get tableBefore => 'Page before';

  @override
  String get tableNext => 'Next page';

  @override
  String tableSort(String column) {
    return 'Sort by $column';
  }

  @override
  String tableUp(String column) {
    return '$column, sorted up';
  }

  @override
  String tableDown(String column) {
    return '$column, sorted down';
  }

  @override
  String get billingBills => 'Bills';

  @override
  String billingBill(Object no) {
    return 'Bill $no';
  }

  @override
  String get billingIn => 'taken today';

  @override
  String get billingDue => 'still due';

  @override
  String get billingNone => 'No bills yet';

  @override
  String get billingAllPaid => 'Everybody has paid';

  @override
  String get billingPaid => 'Paid';

  @override
  String get billingStillDue => 'still due';

  @override
  String get billingTotal => 'Total';

  @override
  String get billingReceipt => 'Print the receipt';

  @override
  String billingTake(Object sum) {
    return 'Take $sum';
  }

  @override
  String billingTaken(Object name) {
    return '$name has paid';
  }

  @override
  String get billingStays => 'On the ward';

  @override
  String billingStay(Object bed) {
    return 'Bed $bed';
  }

  @override
  String get billingNoStays => 'No one is on a ward';

  @override
  String get billingBed => 'Bed';

  @override
  String get billingWho => 'Patient';

  @override
  String get billingPayer => 'Who pays';

  @override
  String get billingFamily => 'Family';

  @override
  String get billingSoFar => 'So far';

  @override
  String get billingUsed => 'Used';

  @override
  String billingUsedSay(Object n) {
    return '$n% used';
  }

  @override
  String billingPaidAhead(Object sum) {
    return '$sum paid ahead';
  }

  @override
  String billingApproved(Object payer, Object sum) {
    return '$payer approved $sum';
  }

  @override
  String billingPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'room': 'Room',
      'theatre': 'Theatre',
      'implant': 'Implant',
      'medicines': 'Medicines',
      'tests': 'Tests',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get billingAsked => 'Asked, waiting';

  @override
  String get billingAskMore => 'Ask the insurer for more';

  @override
  String get billingAskAhead => 'Ask the family for an advance';

  @override
  String get billingClaims => 'Claims';

  @override
  String get billingClaim => 'Claim';

  @override
  String get billingNoClaims => 'No claims here';

  @override
  String get billingShow => 'Show';

  @override
  String billingMine(Object n) {
    return 'We act $n';
  }

  @override
  String billingTheirs(Object n) {
    return 'They act $n';
  }

  @override
  String get billingSum => 'Sum';

  @override
  String get billingSteps => 'Way';

  @override
  String get billingNext => 'Next';

  @override
  String billingStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'Approval asked',
      'approved': 'Approved, on the ward',
      'papers': 'Papers',
      'sent': 'Sent, money due',
      'paid': 'Paid',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String billingAnswerIn(Object n) {
    return 'Answer within $n min';
  }

  @override
  String get billingPaperMissing => '1 paper is missing';

  @override
  String billingCut(Object sum) {
    return 'They took off $sum';
  }

  @override
  String billingUntil(Object when) {
    return 'Reply due $when';
  }

  @override
  String get billingTheyAsk => 'The insurer asks';

  @override
  String billingWith(Object name) {
    return '$name has it';
  }

  @override
  String billingPaper(String paper) {
    String _temp0 = intl.Intl.selectLogic(paper, {
      'summary': 'Discharge summary',
      'finalBill': 'Final bill',
      'reports': 'Lab reports',
      'theatre': 'Theatre notes',
      'letter': 'Approval letter',
      'consent': 'Patient consent',
      'sticker': 'Implant sticker',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get billingAskDoctor => 'Ask the doctor';

  @override
  String billingAskPerson(Object name) {
    return 'Ask $name';
  }

  @override
  String get billingSendClaim => 'Send the claim';

  @override
  String get billingArgue => 'Ask for it back';

  @override
  String get billingNew => 'New bill';

  @override
  String get billingNo => 'No.';

  @override
  String get billingAt => 'Time';

  @override
  String get billingWhatFor => 'What for?';

  @override
  String get billingAddLine => 'Add from the price list';

  @override
  String get billingTakeOutLine => 'Take a line out';

  @override
  String billingTakeOut(Object name) {
    return 'Take out $name?';
  }

  @override
  String get billingEstimate => 'Print an estimate';

  @override
  String get billingEstimateOut => 'Printed. No one owes anything yet.';

  @override
  String get billingMake => 'Make the bill';

  @override
  String get billingAhead => 'Take an advance';

  @override
  String get billingPartOnly => 'Only a part';

  @override
  String get billingNoAhead => 'Nothing paid ahead yet';

  @override
  String billingNotApproved(Object payer) {
    return '$payer has not answered yet';
  }

  @override
  String get billingNothingYet => 'Nothing on the bill yet';

  @override
  String get billingFinal => 'Final bill';

  @override
  String get billingMakeFinal => 'Make the final bill';

  @override
  String billingFinalSure(Object sum) {
    return 'Final bill, $sum?';
  }

  @override
  String billingFinalTo(Object payer) {
    return 'It goes to $payer. Nothing is added after this.';
  }

  @override
  String get billingFinalDone => 'The ward knows that the bill is ready';

  @override
  String get billingPrintFinal => 'Print the final bill';

  @override
  String get billingPrintSoFar => 'Print the bill so far';

  @override
  String get billingMoveBed => 'Another bed';

  @override
  String get billingMoveTo => 'Which bed?';

  @override
  String billingMoved(Object name, Object bed) {
    return '$name lies in bed $bed now';
  }

  @override
  String get billingDropPaper => 'Drop the missing paper here';

  @override
  String get billingAddPaper => 'Add the missing paper';

  @override
  String get chainNew => 'New branch';

  @override
  String get chainMoves => 'Between branches';

  @override
  String get chainNone => 'No branches yet';

  @override
  String get chainVisits => 'visits yesterday';

  @override
  String get chainBranches => 'branches';

  @override
  String get chainNeeds => 'needs a call';

  @override
  String get chainBranch => 'Branch';

  @override
  String get chainVisitsHead => 'Visits';

  @override
  String get chainBeds => 'Beds';

  @override
  String get chainCollected => 'Collected';

  @override
  String get chainFortnight => 'Last 14 days';

  @override
  String get chainAsked => 'The manager was asked';

  @override
  String chainCollects(Object n) {
    return 'Collects only $n%';
  }

  @override
  String chainVisitsOf(Object n) {
    return '$n visits';
  }

  @override
  String chainLimit(Object n) {
    return 'The group wants $n%';
  }

  @override
  String get chainOut => 'Must-haves at zero';

  @override
  String get chainOwnRules => 'Own rules';

  @override
  String get chainAsk => 'Ask the manager';

  @override
  String get chainRules => 'Rules';

  @override
  String get chainNoRules => 'No rules yet';

  @override
  String get chainRuleHead => 'Rule';

  @override
  String chainRule(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'discount': 'Discount at the desk',
      'refund': 'Refund needs',
      'fee': 'Consultation fee',
      'revisit': 'Fee stays valid',
      'advance': 'Advance for a bed',
      'dues': 'Reminder for dues',
      'drawer': 'Cash in a drawer',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainMode => 'Kind';

  @override
  String chainModeName(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {'locked': 'Locked', 'usual': 'Usual', 'open': 'Open', 'other': ''});
    return '$_temp0';
  }

  @override
  String chainModeWhat(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'locked': 'Every branch copies it',
      'usual': 'A branch may change it',
      'open': 'Each branch sets its own',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainGroup => 'Group';

  @override
  String get chainSecond => 'Needs a yes';

  @override
  String chainOther(Object branch) {
    return '$branch has its own';
  }

  @override
  String chainDays(Object n) {
    return '$n days';
  }

  @override
  String chainPeople(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people', one: '1 person');
    return '$_temp0';
  }

  @override
  String get chainChange => 'Change it';

  @override
  String get chainItems => 'One list';

  @override
  String get chainJoined => 'Joined';

  @override
  String get chainKept => 'Kept apart';

  @override
  String get chainAllJoined => 'Every thing has one name';

  @override
  String get chainSame => 'Is this the same?';

  @override
  String get chainOurs => 'In our list';

  @override
  String get chainYesSame => 'Yes, the same';

  @override
  String get chainNotSame => 'No, keep both';

  @override
  String chainThen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n more', zero: 'Done');
    return '$_temp0';
  }

  @override
  String get chainNoNew => 'No branch opens soon';

  @override
  String chainOf(Object n) {
    return 'of $n';
  }

  @override
  String chainDone(Object n, Object all) {
    return '$n of $all steps done';
  }

  @override
  String chainOpensIn(Object n) {
    return 'Opens in $n days';
  }

  @override
  String chainCopied(Object n, Object branch) {
    return '$n copied from $branch';
  }

  @override
  String get chainCanOpen => 'It can open';

  @override
  String chainStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'gst': 'GST number',
      'agreement': 'Data agreement',
      'licence': 'Clinic registration',
      'doctors': 'Doctors checked',
      'page': 'Web page',
      'practice': 'Practice run',
      'stock': 'Opening stock',
      'printer': 'Label printer',
      'tv': 'Waiting-room screen',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainReminded => 'Reminded';

  @override
  String get chainMust => 'Must';

  @override
  String chainRemind(Object n) {
    return 'Remind $n people';
  }

  @override
  String get chainNoMoves => 'Nobody moves today';

  @override
  String chainMoveStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'A bed is asked',
      'bed': 'The bed is kept',
      'way': 'On the way',
      'there': 'Arrived',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String chainWay(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String chainMoveNeeds(String needs) {
    String _temp0 = intl.Intl.selectLogic(needs, {
      'icu': 'ICU bed',
      'theatre': 'operation',
      'near': 'nearer to home',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chainTimeLeft => 'Time left';

  @override
  String chainKeepBed(Object branch) {
    return '$branch keeps a bed';
  }

  @override
  String get chainAlso => 'Also';

  @override
  String get chainMoney => 'Came in';

  @override
  String get chainTook => 'came in';

  @override
  String chainTookOf(Object sum, Object all) {
    return '$sum of $all';
  }

  @override
  String chainFullOf(Object n, Object all) {
    return '$n% of $all';
  }

  @override
  String get chainStaff => 'People at work';

  @override
  String get chainStart => 'Start a branch';

  @override
  String get chainStartIt => 'Start it';

  @override
  String get chainCity => 'City';

  @override
  String get chainLike => 'Like which branch?';

  @override
  String get chainLikeWhat => 'Prices, rules and lists are copied';

  @override
  String get chainWho => 'Who opens it?';

  @override
  String get chainOpensOn => 'Opens on';

  @override
  String get chainChooseDay => 'Choose a day';

  @override
  String get chainStepDone => 'It is done';

  @override
  String chainWants(Object who, Object value) {
    return '$who wants $value';
  }

  @override
  String chainYouWant(Object value) {
    return 'You want $value';
  }

  @override
  String get chainSomebodyElse => 'Somebody else at head office says yes';

  @override
  String get chainTakeBack => 'Take it back';

  @override
  String chainCounts(Object value) {
    return '$value counts from now';
  }

  @override
  String chainStays(Object value) {
    return '$value stays';
  }

  @override
  String get chainWanted => 'Wanted';

  @override
  String get consoleChecks => 'Doctors to check';

  @override
  String get consoleNoChecks => 'No doctor is waiting';

  @override
  String get consoleHealth => 'How we run';

  @override
  String get consoleFailed => 'Messages failed';

  @override
  String consoleOf(Object n) {
    return 'of $n';
  }

  @override
  String get consoleOpenNow => 'Records open now';

  @override
  String consoleSays(String says) {
    String _temp0 = intl.Intl.selectLogic(says, {
      'same': 'Same name in the register',
      'initials': 'Only initials fit',
      'missing': 'Not in the register',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'allowed': 'May sign now',
      'asked': 'Asked again',
      'called': 'To be called',
      'open': '',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleMin(Object n) {
    return '$n min';
  }

  @override
  String get consoleCheck => 'Check a doctor';

  @override
  String get consoleTyped => 'Typed by the doctor';

  @override
  String get consoleRegister => 'In the register';

  @override
  String get consoleOpenRegister => 'Open the register';

  @override
  String get consoleOpensInBrowser => 'It opens in the browser';

  @override
  String get consoleAllow => 'Allow signing';

  @override
  String get consoleCall => 'Call';

  @override
  String get consoleAskAgain => 'Ask for the number again';

  @override
  String get consoleClinics => 'Clinics';

  @override
  String get consoleClinic => 'Clinic';

  @override
  String get consoleNoClinics => 'No clinics yet';

  @override
  String get consoleFind => 'Clinic or ticket';

  @override
  String get consoleCity => 'City';

  @override
  String get consoleDoctors => 'Doctors';

  @override
  String get consoleStateHead => 'State';

  @override
  String get consoleTicket => 'They asked';

  @override
  String consoleClinicState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'active': 'Active',
      'trial': 'Trial',
      'late': 'Payment late',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String consoleTrial(Object n) {
    return 'Trial, $n days left';
  }

  @override
  String get consoleDoctorsWord => 'doctors';

  @override
  String get consoleVisits => 'visits a week';

  @override
  String get consoleSetUp => 'set up';

  @override
  String consoleTicketNo(Object no) {
    return 'Ticket $no';
  }

  @override
  String get consoleLook => 'Ask to see one record';

  @override
  String get consoleWrite => 'Write to the clinic';

  @override
  String get consoleWritten => 'The chat opens here';

  @override
  String get consoleOneRecord => 'One record';

  @override
  String get consoleWhy => 'Why?';

  @override
  String consoleReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pdf': 'A wrong PDF',
      'missing': 'Something is missing',
      'wrong': 'It is the wrong person',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get consoleChoose => 'Choose';

  @override
  String get consoleOnlyOne => 'One prescription, to read only';

  @override
  String get consoleHalfHour => 'Shuts after 30 minutes';

  @override
  String get consoleInLog => 'The patient sees it in the log';

  @override
  String consoleGlass(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'reason': 'Ask the owner first',
      'waiting': 'Waiting for the owner',
      'open': 'Open, to read only',
      'shut': 'It is shut',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get consoleShutsIn => 'Shuts in';

  @override
  String get consoleAskOwner => 'Ask the owner';

  @override
  String get consolePretendYes => 'Pretend they said yes';

  @override
  String get consoleShut => 'Shut it now';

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
  String get consultNow => 'Now';

  @override
  String consultInMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'In $n months', one: 'In 1 month');
    return '$_temp0';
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
  String get consultNextPatient => 'Next patient';

  @override
  String get consultBackToToday => 'Back to today';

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
  String get consultTwice => 'One medicine is on it twice';

  @override
  String consultTogether(Object total) {
    return 'Together $total a day';
  }

  @override
  String consultAlsoThere(Object line) {
    return 'Also on it: $line';
  }

  @override
  String get consultKeepBoth => 'Keep both, on purpose';

  @override
  String consultUncheckedMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allergies were not checked',
      one: 'One allergy was not checked',
    );
    return '$_temp0';
  }

  @override
  String get consultLookUnchecked => 'Look at what was not checked';

  @override
  String get consultWhatChecked => 'What was checked';

  @override
  String get consultInSpite => 'Given in spite of the allergy';

  @override
  String consultNoClash(Object names) {
    return 'Nothing found for $names';
  }

  @override
  String get consultNoClashShort => 'Nothing found';

  @override
  String get consultClashes => 'Clashes between medicines';

  @override
  String get consultSameTwice => 'Same medicine twice';

  @override
  String get consultNo => 'No';

  @override
  String get consultOnPurpose => 'On purpose';

  @override
  String get consultNotOnList => 'Not on the list';

  @override
  String get consultFamilyAndBrands => 'Family and brands';

  @override
  String consultMedicinesMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return '$_temp0';
  }

  @override
  String get consultLooked => 'I looked at what was not checked';

  @override
  String get consultGiveAllTheSame => 'Give it all the same';

  @override
  String consultWhyGive(Object medicine) {
    return 'Why $medicine all the same?';
  }

  @override
  String get consultTookBefore => 'Took it before without harm';

  @override
  String get consultNoOther => 'No other choice';

  @override
  String get consultDoubtful => 'The allergy is doubtful';

  @override
  String get consultToday => 'Today';

  @override
  String get consultInGrey => 'In grey: the last time';

  @override
  String get consultChildRanges => 'No ranges are shown for a child';

  @override
  String get consultComplaint => 'Complaint';

  @override
  String get consultFound => 'What I found';

  @override
  String get consultFoundHint => 'Such as chest, belly, feet';

  @override
  String consultMeasuredBy(Object name, Object time) {
    return '$name, $time';
  }

  @override
  String get consultWriteToday => 'Write today’s values';

  @override
  String get consultChangeToday => 'Change today’s values';

  @override
  String get consultBeforeToday => 'Before today';

  @override
  String get consultWhoIsWith => 'Who is with the child?';

  @override
  String get consultParentAgrees => 'A parent agrees to recording';

  @override
  String consultAgreesFor(Object parent, Object child) {
    return '$parent agrees for $child';
  }

  @override
  String get consultWeightFirst => 'Weigh first';

  @override
  String get consultNoWeight => 'Not weighed today';

  @override
  String consultDoseByWeight(Object weight) {
    return 'Weighs $weight today';
  }

  @override
  String consultWeighs(Object weight) {
    return '$weight, today';
  }

  @override
  String consultWith(Object name, Object relation) {
    return 'With $name, $relation';
  }

  @override
  String get consultPlan => 'Follow-up plan';

  @override
  String get consultTargets => 'Targets';

  @override
  String get consultSet => 'Set';

  @override
  String consultUnder(Object n) {
    return 'under $n';
  }

  @override
  String consultUnderUnit(Object unit) {
    return 'Under, $unit';
  }

  @override
  String get consultNoTarget => 'Without a target no value gets a colour.';

  @override
  String consultWeAsk(Object name) {
    return 'The app asks $name';
  }

  @override
  String get consultHowAreYou => 'How are you?';

  @override
  String get consultNotAsked => 'Not asked';

  @override
  String get consultDaily => 'Readings every morning';

  @override
  String get consultWhichDay => 'On which day';

  @override
  String get consultMoreValues => 'Oxygen, temperature, sugar, height';

  @override
  String get consultUsual => 'My usual ones';

  @override
  String get consultUsualNone => 'No usual prescription yet';

  @override
  String get consultUsualKeep => 'Keep this one as usual';

  @override
  String get consultUsualName => 'Name';

  @override
  String get consultUsualHint => 'Such as \"Fever, adult\"';

  @override
  String consultUsualKept(Object name) {
    return '$name is kept';
  }

  @override
  String consultUsualAdd(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Add $n medicines',
      one: 'Add 1 medicine',
      zero: 'Pick a medicine',
    );
    return '$_temp0';
  }

  @override
  String consultUsualAdded(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines added', one: '1 medicine added');
    return '$_temp0';
  }

  @override
  String get consultUsualDrop => 'Take off the list';

  @override
  String get consultUsualChild => 'For adults only. For a child, type each dose by weight.';

  @override
  String get consultStops => 'Stops';

  @override
  String get consultGoesOn => 'Goes on as before';

  @override
  String consultNotKnownMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n names are not known',
      one: 'One name is not known',
    );
    return '$_temp0';
  }

  @override
  String consultTooMuchMany(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n doses are too high',
      one: 'One dose is too high',
    );
    return '$_temp0';
  }

  @override
  String get consultWithin => 'Within the limit';

  @override
  String get consultNotKnown => 'Name not known';

  @override
  String get consultWho => 'Who is it?';

  @override
  String get consultNamelessHead => 'Name and age first';

  @override
  String get consultEmergency => 'Emergency, nobody knows';

  @override
  String get consultNameKnown => 'The name is known';

  @override
  String consultUnknown(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {
      'male': 'Unknown man',
      'female': 'Unknown woman',
      'other': 'Unknown person',
    });
    return '$_temp0';
  }

  @override
  String get consultAboutAge => 'About how old?';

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
  String get dayReason => 'Reason, if they say';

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
  String get dayAiSorts => 'Sorted by AI. It can be wrong.';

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
  String get dayAway => 'Late or away';

  @override
  String dayAwayKind(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'late': 'I am late',
      'hours': 'Some hours',
      'days': 'Days',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dayHowLong => 'How long';

  @override
  String get dayFrom => 'From';

  @override
  String get dayUntil => 'Until';

  @override
  String dayUntilDay(Object day) {
    return 'until $day';
  }

  @override
  String dayFromTo(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String dayPeopleThen(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n people have a visit then',
      one: '1 person has a visit then',
      zero: 'No one has a visit then',
    );
    return '$_temp0';
  }

  @override
  String get dayTheyRead => 'In the app, or by a call from the desk.';

  @override
  String get dayTheyPick => 'They pick a new time, or the desk calls.';

  @override
  String dayTellPeople(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Tell $n people', one: 'Tell 1 person');
    return '$_temp0';
  }

  @override
  String dayToldPeople(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people are told', one: '1 person is told');
    return '$_temp0';
  }

  @override
  String dayTextLate(Object doctor, Object n) {
    return '$doctor is running $n min late. Please come later.';
  }

  @override
  String dayTextHours(Object doctor, Object day, Object from, Object to) {
    return '$doctor is away on $day, $from to $to. Please pick another time.';
  }

  @override
  String dayTextDay(Object doctor, Object day) {
    return '$doctor is away on $day. Please pick another day.';
  }

  @override
  String dayTextDays(Object doctor, Object day, Object last) {
    return '$doctor is away from $day to $last. Please pick another day.';
  }

  @override
  String get dayOpenAgain => 'Open again';

  @override
  String dayLabCalled(Object name, Object time) {
    return '$name, lab called $time';
  }

  @override
  String get dayOutpatients => 'Outpatients';

  @override
  String dayWith(Object name) {
    return 'With $name';
  }

  @override
  String dayNotInFile(Object name) {
    return 'Not in the file of $name';
  }

  @override
  String dayNotInFileAsk(Object medicine) {
    return 'Give $medicine all the same?';
  }

  @override
  String get dayRefillAnyway => 'Yes, give it';

  @override
  String get deskWaiting => 'waiting';

  @override
  String get deskSeen => 'seen';

  @override
  String get deskDue => 'due';

  @override
  String get deskAddWalkIn => 'Add a walk-in';

  @override
  String get deskAdmit => 'Admit to a bed';

  @override
  String get deskScreen => 'Waiting-room screen';

  @override
  String get deskDoctor => 'Doctor';

  @override
  String deskRoom(Object n) {
    return 'Room $n';
  }

  @override
  String deskOnTime(Object subject) {
    return '$subject, on time';
  }

  @override
  String deskLateBy(Object n) {
    return '$n min late';
  }

  @override
  String deskBarSay(Object seen, Object waiting, Object free) {
    return '$seen seen, $waiting waiting, $free free';
  }

  @override
  String get deskInside => 'Inside now';

  @override
  String get deskNobody => 'No one is waiting';

  @override
  String get deskWalkIn => 'Walk-in';

  @override
  String get deskPrivate => 'Private visit';

  @override
  String get deskCalledTwice => 'Called twice, not there';

  @override
  String get deskNotHere => 'Not here yet';

  @override
  String get deskPaid => 'Paid';

  @override
  String get deskNobodyNext => 'No one to call';

  @override
  String deskCall(Object token) {
    return 'Call $token';
  }

  @override
  String deskCalled(Object token, Object room) {
    return '$token, please go to room $room';
  }

  @override
  String get deskWhyUp => 'Why move up?';

  @override
  String deskReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'unwell': 'Feels unwell',
      'old': 'Very old',
      'pregnant': 'Pregnant',
      'baby': 'Small baby',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String deskMovedUp(Object token) {
    return '$token is next. Saved in the log.';
  }

  @override
  String get deskUnwell => 'Unwell now';

  @override
  String get deskUnwellSure => 'Call the doctor now?';

  @override
  String get deskUnwellWhat => 'Doctor and nurse are alerted at once';

  @override
  String get deskUnwellSos => 'In danger? Call 112';

  @override
  String get deskUnwellTell => 'Alert them';

  @override
  String get deskUnwellTold => 'Doctor alerted';

  @override
  String deskCancelSure(Object token) {
    return 'Cancel $token?';
  }

  @override
  String get deskCancelWhat => 'The patient is told. A paid fee goes back.';

  @override
  String get deskCancelVisit => 'Cancel visit';

  @override
  String get deskCancelled => 'Visit cancelled';

  @override
  String deskBookedFor(Object time) {
    return 'Booked for $time';
  }

  @override
  String deskTakeFee(Object fee) {
    return 'Take $fee';
  }

  @override
  String get deskArrived => 'They are here';

  @override
  String get deskHere => 'Here';

  @override
  String deskIsHere(Object token) {
    return '$token is in the queue';
  }

  @override
  String get deskMoveUp => 'Move up';

  @override
  String get deskAway => 'Not there';

  @override
  String deskMarkedAway(Object token) {
    return '$token goes behind the others';
  }

  @override
  String get deskToken => 'Token';

  @override
  String get deskCallPretend => 'This sample makes no calls';

  @override
  String get deskWhyHere => 'Why are they here?';

  @override
  String deskWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'fever': 'Fever',
      'sugar': 'BP, sugar',
      'report': 'Report',
      'followUp': 'Follow-up',
      'private': 'Private',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get deskWhichDoctor => 'Which doctor?';

  @override
  String get deskGiveToken => 'Give a token';

  @override
  String deskGiveTokenWait(Object n) {
    return 'Give a token, $n min';
  }

  @override
  String get deskChildrenOnly => 'Children only';

  @override
  String deskWaitAbout(Object n) {
    return 'About $n min';
  }

  @override
  String get deskTokenGone => 'This token is not in use';

  @override
  String deskAboutMinutes(Object n) {
    return 'About $n minutes';
  }

  @override
  String deskTokenQr(Object token) {
    return 'Code with the live wait of $token';
  }

  @override
  String get deskTokenScan => 'Scan to follow the queue';

  @override
  String get deskNewNumber => 'New number';

  @override
  String get deskNumberChanged => 'Number changed';

  @override
  String get deskCopy => 'Record copy';

  @override
  String get deskCopyWhat => 'The owner sends it, not the desk.';

  @override
  String get deskCopyAsk => 'Ask for the copy';

  @override
  String get deskCopyTime => 'Within 72 hours';

  @override
  String get deskCopyOwner => 'Owner checks it';

  @override
  String get deskCopyAsked => 'The owner has the request';

  @override
  String get deskBookVisit => 'Book a visit';

  @override
  String get deskSamePhone => 'On the same phone';

  @override
  String get deskVisits => 'Visits';

  @override
  String get deskFee => 'Fee';

  @override
  String deskFeeFor(Object doctor) {
    return 'Visit with $doctor';
  }

  @override
  String deskGot(Object fee) {
    return '$fee received';
  }

  @override
  String get deskRunningLate => 'Running late';

  @override
  String get deskHowLate => 'How late?';

  @override
  String get deskOnTimeShort => 'On time';

  @override
  String get deskOnTimeAgain => 'On time again';

  @override
  String deskMinutes(Object n) {
    return '$n min';
  }

  @override
  String get deskTellWhom => 'Who hears it?';

  @override
  String get deskWaitingHere => 'Waiting here';

  @override
  String get deskComing => 'Still to come';

  @override
  String deskPeople(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people', one: '1 person');
    return '$_temp0';
  }

  @override
  String get deskTheyRead => 'They read';

  @override
  String deskLateText(Object doctor, Object n, Object time) {
    return '$doctor is running about $n min late. Your new time is near $time.';
  }

  @override
  String deskTell(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people', one: '1 person');
    return 'Tell $_temp0';
  }

  @override
  String deskTold(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people were', one: '1 person was');
    return '$_temp0 told';
  }

  @override
  String get deskWeek => 'Bookings';

  @override
  String get deskFreeTimes => 'Free times';

  @override
  String get deskNoneFree => 'Nothing free this day';

  @override
  String deskFreeCount(Object n) {
    return '$n free';
  }

  @override
  String deskBooked(Object n) {
    return 'Booked, $n';
  }

  @override
  String get deskNoneBooked => 'No bookings yet';

  @override
  String get deskBook => 'Book it';

  @override
  String get deskMoveTo => 'Move to';

  @override
  String get deskMoveHere => 'Move it here';

  @override
  String deskMovedTo(Object name, Object time) {
    return '$name moved to $time';
  }

  @override
  String get deskCalls => 'Calls';

  @override
  String get deskNoCalls => 'No one to call';

  @override
  String get deskNoCallsWhat => 'People without the app show up here.';

  @override
  String get deskThenCall => 'Then';

  @override
  String deskCallWhy(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'worse': 'Feels worse, day $about',
      'late': 'Doctor is late, booked $about',
      'tomorrow': 'Visit tomorrow, $about',
      'followUp': 'Question on day $about',
      'missed': 'Missed today, $about',
      'due': 'Still owes $about',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String deskCallSay(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'worse': '“The doctor knows and calls you back. How are you now?”',
      'late': '“The doctor is 25 minutes late. Come a little later?”',
      'tomorrow': '“Are you coming tomorrow at $about?”',
      'followUp': '“How are you feeling since the visit?”',
      'missed': '“Shall we find a new time?”',
      'due': '“$about is still open. You can pay by UPI.”',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskNoAnswer => 'No answer';

  @override
  String deskNoAnswerTimes(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'No answer $n times', one: 'No answer once');
    return '$_temp0';
  }

  @override
  String deskTryLater(Object name) {
    return '$name comes up again later';
  }

  @override
  String deskReachedToday(Object n) {
    return '$n reached today';
  }

  @override
  String deskAskedBy(Object doctor) {
    return 'Asked by $doctor';
  }

  @override
  String get deskBed => 'Bed';

  @override
  String get deskWhoPays => 'Who pays?';

  @override
  String get deskConsent => 'The patient agrees';

  @override
  String get deskConsentWhat => 'Read out in their language, then signed.';

  @override
  String get deskAdmitNow => 'Give the bed';

  @override
  String deskAdmitted(Object bed) {
    return 'Bed $bed is theirs';
  }

  @override
  String deskTvLate(Object n) {
    return 'About $n min late';
  }

  @override
  String get deskTvAsk => 'टोकन दिखाएँ. Please show your token.';

  @override
  String get deskTvFree => 'Free';

  @override
  String deskTvNext(Object token) {
    return 'Next $token';
  }

  @override
  String get deskMore => 'More';

  @override
  String get deskBookings => 'Bookings';

  @override
  String get deskCallList => 'Calls to make';

  @override
  String get deskHomeVisits => 'Home visits';

  @override
  String get deskClaims => 'Claims';

  @override
  String get deskReceipt => 'Receipt';

  @override
  String get deskPartOnly => 'Take a part';

  @override
  String get deskVisitToday => 'Visit today';

  @override
  String deskCancelPaid(Object sum) {
    return '$sum was paid. The owner is asked to give it back.';
  }

  @override
  String get deskNewTime => 'New time';

  @override
  String get deskFind => 'Find a patient';

  @override
  String get deskFindHint => 'Name, phone or token';

  @override
  String get deskFoundNobody => 'No one found';

  @override
  String get deskHereNow => 'Here now';

  @override
  String deskFound(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people', one: '1 person');
    return '$_temp0';
  }

  @override
  String deskInQueue(Object token) {
    return 'In the queue, $token';
  }

  @override
  String get deskOnWard => 'On a ward';

  @override
  String deskWardBed(Object ward, Object bed) {
    return '$ward, bed $bed';
  }

  @override
  String get deskPassPrint => 'Print a pass';

  @override
  String deskPassPrinted(Object name) {
    return 'Pass for $name printed';
  }

  @override
  String get deskPassAsk => 'Ask who they are first';

  @override
  String get deskPassWho => 'Name of the visitor';

  @override
  String get deskPassHours => 'Visiting time';

  @override
  String deskPassFromTo(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String get deskPassPeople => 'People at a time';

  @override
  String get deskPatient => 'Patient';

  @override
  String get deskOpenBooking => 'Booked';

  @override
  String deskFileNo(Object no) {
    return 'File $no';
  }

  @override
  String get deskComesWith => 'Comes with them';

  @override
  String deskCopyFor(Object name) {
    return 'Record copy for $name';
  }

  @override
  String get deskCopyAtDesk => 'Asked at the desk';

  @override
  String get deskOneBooking => 'Booked already';

  @override
  String deskBookedAlready(Object day, Object time) {
    return '$day, $time. It moves to the new time.';
  }

  @override
  String get deskMoveVisit => 'Move the visit';

  @override
  String deskCancelOf(Object name) {
    return 'Cancel the visit of $name?';
  }

  @override
  String get deskWhichDay => 'Which day?';

  @override
  String get deskBookedTitle => 'Booked';

  @override
  String get deskSlotFree => 'This time is free again';

  @override
  String get deskSlipQr => 'Code with the booking';

  @override
  String get deskMoveOrCancel => 'Move or cancel';

  @override
  String get deskOtherDay => 'Another day';

  @override
  String get deskBookingFor => 'Choose a time for them';

  @override
  String get deskBookingForOther => 'Book for somebody else';

  @override
  String get deskClosedThen => 'Closed this day';

  @override
  String deskCallEnd(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'reached': 'Talked',
      'coming': 'They come',
      'notComing': 'Not coming',
      'newTime': 'New time',
      'better': 'Better',
      'same': 'Same',
      'worse': 'Worse',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskCallSaved => 'Written down';

  @override
  String deskFreed(Object time) {
    return '$time tomorrow is free again';
  }

  @override
  String deskByPhone(Object phone) {
    return 'By phone, +91 $phone';
  }

  @override
  String get deskDoctorKnows => 'The doctor calls them back';

  @override
  String deskWorseTitle(Object name) {
    return '$name feels worse';
  }

  @override
  String get deskWorseTell => 'Tell the doctor';

  @override
  String get deskWorseDanger => 'Cannot breathe or wake? 112';

  @override
  String get deskWorseNoAdvice => 'Give no advice yourself';

  @override
  String get deskWorseWords => 'In their words';

  @override
  String get deskNobodyToAdmit => 'No one waits for a bed';

  @override
  String get deskNobodyToAdmitWhat => 'Doctors ask for a bed from their app.';

  @override
  String get deskPapersMissing => 'Papers missing';

  @override
  String get deskPapersWhat => 'Family and payment are open';

  @override
  String get deskEmergency => 'Emergency without a request';

  @override
  String get deskEmergencyRoom => 'the emergency room';

  @override
  String get deskEmergencyName => 'Name, as far as known';

  @override
  String get deskEmergencyNameHint => 'Or: unknown man';

  @override
  String get deskEmergencyAge => 'Age, about';

  @override
  String get deskEmergencyWhy => 'Write what happened';

  @override
  String deskStep(Object n, Object all) {
    return 'Step $n of $all';
  }

  @override
  String deskWardFull(Object ward) {
    return 'No bed is free in $ward. Choose another ward.';
  }

  @override
  String deskBedNo(Object no) {
    return 'Bed $no';
  }

  @override
  String get deskADay => 'a day';

  @override
  String get deskPapersLater => 'Papers later';

  @override
  String get deskAdmitDone => 'Admit them';

  @override
  String get deskRelative => 'Who is with them';

  @override
  String get deskRelativePhone => 'Their phone number';

  @override
  String get deskCardSeen => 'I saw an ID card';

  @override
  String get deskCardSeenWhat => 'The number is not kept.';

  @override
  String get deskPolice => 'A case for the police';

  @override
  String get deskPoliceWhat => 'Accident, poison, burn or violence.';

  @override
  String get deskPoliceNext => 'The doctor writes the police note. Treatment goes on.';

  @override
  String deskPayer(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'family': 'Family',
      'insurer': 'Insurer',
      'government': 'PM-JAY',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get deskAdvance => 'Advance, in rupees';

  @override
  String get deskAdvanceWhat => 'Treatment does not wait for it.';

  @override
  String get deskWhichInsurer => 'Which insurer';

  @override
  String get deskPolicy => 'Policy number';

  @override
  String get deskPolicyNeeded => 'Choose the insurer and write the number';

  @override
  String get deskSchemeWhat => 'Check the scheme card.';

  @override
  String deskCopySent(Object when) {
    return 'Sent $when';
  }

  @override
  String get deskCopyNo => 'The owner said no';

  @override
  String deskOpenToken(Object token) {
    return 'Open $token';
  }

  @override
  String deskDueToday(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people owe', one: '1 person owes');
    return '$_temp0';
  }

  @override
  String get deskDueNone => 'Nobody owes anything';

  @override
  String deskCallAloud(Object token, Object room) {
    return 'Call it yourself: $token, room $room';
  }

  @override
  String get deskTellYourself => 'No internet. Go and tell the doctor now.';

  @override
  String get entryApp => 'EMD Clinic';

  @override
  String get entryWelcome => 'Welcome to work';

  @override
  String get entryPasskey => 'Passkey';

  @override
  String get entryEmail => 'Email';

  @override
  String get entryNewClinic => 'Start a clinic or hospital';

  @override
  String get entryHaveInvite => 'I have an invite';

  @override
  String get entrySamples => 'All sample apps';

  @override
  String get entryYourEmail => 'Your email';

  @override
  String get entryEmailWrong => 'Enter a valid email address';

  @override
  String get entrySendCode => 'Send the code';

  @override
  String get entryCheckEmail => 'Check your email';

  @override
  String get entryCodeSent => 'Enter the 6 digits';

  @override
  String entryCodeTo(Object email) {
    return 'Sent to $email';
  }

  @override
  String get entryCodeLabel => '6 digit code';

  @override
  String get entryCodeRules => 'EMD never calls to ask for it.';

  @override
  String entryCodeWrong(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n tries', one: '1 try');
    return 'That code is not right. $_temp0 left.';
  }

  @override
  String get entryLocked => 'Too many tries. Send a new code.';

  @override
  String get entrySendAgain => 'Send a new code';

  @override
  String get entryNewCode => 'A new code is on its way';

  @override
  String entrySampleCode(Object code) {
    return 'Sample code: $code';
  }

  @override
  String get entryWhich => 'Where do you work?';

  @override
  String get entryShared => 'Shared computer';

  @override
  String get entryLockedScreen => 'Screen locked';

  @override
  String get entryWhoAreYou => 'Who are you?';

  @override
  String get entryPin => 'Your PIN';

  @override
  String get entryPinWrong => 'That PIN is not right. Try again.';

  @override
  String entrySamplePin(Object pin) {
    return 'Sample PIN: $pin';
  }

  @override
  String get entryInvite => 'You are invited';

  @override
  String entryInvitedAs(Object role) {
    return 'wants you to join as: $role';
  }

  @override
  String get entryAccept => 'Join';

  @override
  String get entryNotMe => 'This is not for me';

  @override
  String get entryTold => 'We told them';

  @override
  String get entryLogged => 'What you do is saved under your name.';

  @override
  String get entryMe => 'Me';

  @override
  String get entrySwitch => 'Where I work';

  @override
  String get entryLock => 'Lock this screen';

  @override
  String get entryLanguage => 'Language';

  @override
  String get entryLook => 'Look';

  @override
  String get entryAuto => 'Auto';

  @override
  String get entryLight => 'Light';

  @override
  String get entryDark => 'Dark';

  @override
  String get entrySignOut => 'Sign out';

  @override
  String get entrySignOutSure => 'Sign out?';

  @override
  String get entrySignedOut => 'You are signed out';

  @override
  String get entryOnDuty => 'On duty';

  @override
  String entryUntil(Object time) {
    return 'Until $time';
  }

  @override
  String get entryOffDuty => 'Checked out';

  @override
  String get entryCheckedIn => 'You are on duty';

  @override
  String entryCheckedOut(Object time) {
    return 'Checked out at $time';
  }

  @override
  String get entryEdges => 'Clear edges';

  @override
  String get entryWhichApp => 'Pick your app';

  @override
  String get entryOtherJobs => 'Other jobs';

  @override
  String get entryBeside => 'Beside the apps';

  @override
  String entrySettings(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {'doctor': 'Clinic settings', 'other': 'My visits and hours'});
    return '$_temp0';
  }

  @override
  String entryMay(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'Beds and duty',
      'desk': 'Sees the queue',
      'clinicDoctor': 'Sees the queue',
      'consultant': 'Sees the ward',
      'nurse': 'Sees the ward',
      'clinicNurse': 'Sees the queue',
      'billing': 'Makes bills',
      'pharmacy': 'Gives medicines',
      'lab': 'Tests samples',
      'scan': 'Sees scans',
      'store': 'Orders supplies',
      'other': 'Sees their work',
    });
    return '$_temp0';
  }

  @override
  String entryMayToo(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'Gives beds',
      'desk': 'Takes the fee',
      'clinicDoctor': 'Signs prescriptions',
      'consultant': 'Signs prescriptions',
      'nurse': 'Gives medicines',
      'clinicNurse': 'Writes vitals',
      'billing': 'Takes payments',
      'pharmacy': 'Counts the stock',
      'lab': 'Writes results',
      'scan': 'Writes reports',
      'store': 'Counts the stock',
      'other': 'Writes their part',
    });
    return '$_temp0';
  }

  @override
  String entryNever(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'hospital': 'No prescriptions',
      'desk': 'No prescriptions',
      'clinicDoctor': 'No money pages',
      'consultant': 'No money pages',
      'nurse': 'No bills',
      'clinicNurse': 'No bills',
      'billing': 'No prescriptions',
      'pharmacy': 'Never signs',
      'store': 'No patients',
      'other': 'No bills',
    });
    return '$_temp0';
  }

  @override
  String get entryOwn => 'My details';

  @override
  String get entryHelp => 'Help';

  @override
  String get entryName => 'Name';

  @override
  String get entryNameNeeded => 'Write your name';

  @override
  String get entryPhone => 'Phone number';

  @override
  String get entryPhoneWho => 'Only the people you work with see it';

  @override
  String get entryPhoneNeeded => '10 digits are needed';

  @override
  String get entryEmailName => 'Email';

  @override
  String get entryEmailNeeded => 'This email is not complete';

  @override
  String get entryRegistration => 'Registration number';

  @override
  String get entryRegistrationHow => 'Checked. To change it, call us.';

  @override
  String get entryHelpSearch => 'Ask how something works';

  @override
  String get entryNoAnswer => 'No answer for that';

  @override
  String get entryNoAnswerWhat => 'Call or write, a person answers.';

  @override
  String get entryPerson => 'Talk to a person';

  @override
  String get entryCallEmd => 'Call EaseMyDisease';

  @override
  String get entryWriteEmd => 'Write to us';

  @override
  String get entryNoNames => 'Please write no patient names.';

  @override
  String get entrySentEmd => 'We have it. We answer by email.';

  @override
  String get entryWhatHappened => 'What happened?';

  @override
  String entryAsk(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'correct': 'Correct a prescription',
      'print': 'Print on my letterhead',
      'away': 'I am late, or away',
      'team': 'Add somebody to the team',
      'find': 'Find a patient',
      'late': 'A doctor is late',
      'share': 'Give a copy of the record',
      'price': 'Change a price',
      'who': 'Who can see what',
      'doctor': 'Call the doctor',
      'wrong': 'I typed a wrong value',
      'place': 'Work in another place',
      'noNet': 'No internet',
      'offline': 'No internet',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String entryAnswer(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'correct':
          'Open the patient, then the visit, then Correct. The old version stays, and the patient sees the new one.',
      'print': 'Sign, then Print. The letterhead can be switched off for your own paper.',
      'away': 'Press Late or away under today. Everybody with a visit then is told.',
      'team': 'Open Staff, then Invite. They come in with a code.',
      'find': 'Type a name, a phone number or a token on top of the queue.',
      'late': 'Press the doctor on top of the queue, then Late.',
      'share': 'Open the patient, then Copy of the record. The patient has to say yes.',
      'price': 'Open Prices and press the line. Old bills stay as they are.',
      'who': 'Open Staff, then a person. Every look at a record is in the log.',
      'doctor': 'Open the patient and press Call the doctor. You see when they are coming.',
      'wrong': 'Open the vitals again and save the right value. Tell the doctor if they saw the wrong one.',
      'place': 'Open Me, then Change place. Each place has its own list.',
      'noNet': 'Go on with calls, tokens and cash. They are kept here and sent later. UPI, bookings and alarms need the internet.',
      'offline': 'Nothing is saved without internet. Keep the page open and try again when the line is back.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get entryWeek => 'My week';

  @override
  String get entryLeave => 'Ask for leave';

  @override
  String entryCanYou(Object day) {
    return 'Can you come on $day?';
  }

  @override
  String get entryOnLeave => 'Leave';

  @override
  String get entryDayOff => 'Free';

  @override
  String entryAskedFor(Object day, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'open': 'asked, no answer yet',
      'yes': 'agreed',
      'no': 'not possible',
      'other': '',
    });
    return '$day: $_temp0';
  }

  @override
  String get entrySaidYes => 'It is in your week now';

  @override
  String get entrySaidNo => 'The manager knows';

  @override
  String get entryLastDay => 'Last day';

  @override
  String get entryFirstDay => 'First day';

  @override
  String get entryLeaveAsked => 'The manager has it';

  @override
  String get entrySwap => 'Somebody else takes it';

  @override
  String get entryWhoTakes => 'Who takes it';

  @override
  String get entryWrongSent => 'Thank you, it is written down';

  @override
  String get entryWrongReads => 'The hospital reads it to make things safer. Nobody is blamed.';

  @override
  String get entryWrongWhat => 'What was it';

  @override
  String get entryWrongHurt => 'Who was hurt?';

  @override
  String get entryWrongDoctor => 'Call a doctor first.';

  @override
  String get entryWrongWhere => 'Where';

  @override
  String get entryWrongWhereHint => 'Such as Ward 3';

  @override
  String get entryWrongHow => 'What happened';

  @override
  String get entryAskManager => 'Ask the manager';

  @override
  String get entryInviteCode => 'Your invite code';

  @override
  String get entryInviteUnknown => 'This code does not open anything. Ask for a new one.';

  @override
  String entryInviteOther(Object app) {
    return 'This seat is in the $app app.';
  }

  @override
  String entrySampleInvite(Object code) {
    return 'Sample code: $code';
  }

  @override
  String get entryStartWhat => 'What do you start?';

  @override
  String entryPinWait(Object n) {
    return 'Five wrong tries. Wait $n seconds.';
  }

  @override
  String get hospitalLeaving => 'Leaving today';

  @override
  String get hospitalTheatre => 'Theatre';

  @override
  String get hospitalWaste => 'Waste round';

  @override
  String get hospitalNoWards => 'No wards yet';

  @override
  String get hospitalFull => 'Full';

  @override
  String get hospitalFree => 'free now';

  @override
  String get hospitalLeave => 'leave today';

  @override
  String get hospitalBedsWord => 'beds';

  @override
  String get hospitalWard => 'Ward';

  @override
  String get hospitalBeds => 'Beds';

  @override
  String get hospitalFreeHead => 'Free';

  @override
  String hospitalWardSay(Object ward, Object taken, Object free) {
    return '$ward, $taken taken, $free free';
  }

  @override
  String get hospitalNeeds => 'Needs a person';

  @override
  String get hospitalNoNeeds => 'Nothing waits';

  @override
  String hospitalNeed(String kind, Object about) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'bed': '$about needs a bed',
      'clean': 'Bed $about is not clean',
      'insurer': '$about waits for the insurer',
      'nurse': '$about, 1 nurse short tonight',
      'machine': '$about is overdue',
      'order': 'Order of $about',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalMin(Object n) {
    return '$n min';
  }

  @override
  String get hospitalCleanerCalled => 'Cleaning is on its way';

  @override
  String hospitalOrderOf(Object sum) {
    return 'Order for $sum?';
  }

  @override
  String get hospitalYes => 'Yes, order it';

  @override
  String get hospitalNo => 'No';

  @override
  String get hospitalOrderYes => 'The store can order';

  @override
  String get hospitalOrderNo => 'The store knows';

  @override
  String hospitalBed(Object no) {
    return 'Bed $no';
  }

  @override
  String hospitalBedGiven(Object name, Object no) {
    return '$name gets bed $no';
  }

  @override
  String hospitalIsClean(Object no) {
    return 'Bed $no is free';
  }

  @override
  String hospitalGiveBed(Object name) {
    return 'Give it to $name';
  }

  @override
  String get hospitalItIsClean => 'It is clean';

  @override
  String hospitalBedFree(Object no) {
    return 'Bed $no can be cleaned';
  }

  @override
  String get hospitalNoLeavers => 'Nobody leaves today';

  @override
  String hospitalToldFor(Object span) {
    return 'Told \"home today\", $span ago';
  }

  @override
  String hospitalHold(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'summary': 'Summary',
      'bill': 'Bill',
      'medicines': 'Medicines',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get hospitalReminded => 'Reminded';

  @override
  String get hospitalGone => 'They have left';

  @override
  String hospitalHoldsLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things', one: '1 thing');
    return '$_temp0 left';
  }

  @override
  String get hospitalAlso => 'Also leaving';

  @override
  String get hospitalReady => 'Ready to leave';

  @override
  String get hospitalNoTheatre => 'No operations today';

  @override
  String hospitalRoom(Object n) {
    return 'Room $n';
  }

  @override
  String hospitalStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'ward': 'On the ward',
      'theatre': 'In theatre',
      'recovery': 'Waking up',
      'back': 'Back on the ward',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalOps(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n operations', one: '1 operation');
    return '$_temp0';
  }

  @override
  String get hospitalDuty => 'On duty';

  @override
  String get hospitalShift => 'Shift';

  @override
  String hospitalShiftName(String shift) {
    String _temp0 = intl.Intl.selectLogic(shift, {
      'morning': 'Morning',
      'evening': 'Evening',
      'night': 'Night',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get hospitalAllHere => 'Everybody is here';

  @override
  String hospitalShort(Object ward) {
    return '$ward tonight, 1 short';
  }

  @override
  String get hospitalAsked => 'Asked';

  @override
  String get hospitalFirstYes => 'The first yes gets it';

  @override
  String hospitalAskAll(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Ask all $n', one: 'Ask them');
    return '$_temp0';
  }

  @override
  String hospitalHere(Object here, Object need) {
    return '$here of $need here';
  }

  @override
  String get hospitalMachines => 'Machines';

  @override
  String get hospitalMachine => 'Machine';

  @override
  String get hospitalNoMachines => 'No machines yet';

  @override
  String get hospitalDays => 'days';

  @override
  String hospitalMachineWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pressure': 'Pressure test',
      'calibration': 'Calibration',
      'contract': 'Yearly contract',
      'broken': 'Repair',
      'daily': 'Yearly check',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalMachineState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'stopped': 'Do not use',
      'repair': 'In repair',
      'ready': 'Ready',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String hospitalLate(Object n) {
    return '$n days late';
  }

  @override
  String hospitalIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'in $n days', zero: 'Today');
    return '$_temp0';
  }

  @override
  String get hospitalEngineer => 'Engineer';

  @override
  String get hospitalNotBooked => 'Not booked';

  @override
  String get hospitalOutOfUse => 'Do not use';

  @override
  String get hospitalBookEngineer => 'Book an engineer';

  @override
  String get hospitalWasteDone => 'The round is saved';

  @override
  String hospitalKilos(Object n) {
    return '$n kg went out';
  }

  @override
  String get hospitalKiloWord => 'Kilograms';

  @override
  String get hospitalSlip => 'Slip of the van';

  @override
  String get hospitalTakePhoto => 'Take a picture';

  @override
  String get hospitalSaveRound => 'Save the round';

  @override
  String hospitalBag(String bag) {
    String _temp0 = intl.Intl.selectLogic(bag, {
      'yellow': 'Yellow',
      'red': 'Red',
      'white': 'White',
      'blue': 'Blue',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get hospitalAPatient => 'A patient';

  @override
  String hospitalWardFree(Object ward, Object free) {
    return '$ward, $free free';
  }

  @override
  String get hospitalOxygen => 'oxygen';

  @override
  String get hospitalMove => 'Move to another bed';

  @override
  String hospitalMoveTo(Object name) {
    return 'Where does $name go?';
  }

  @override
  String hospitalMoved(Object name, Object no) {
    return '$name is now in bed $no';
  }

  @override
  String get hospitalWeek => 'The week';

  @override
  String get hospitalDay => 'Day';

  @override
  String get hospitalPerson => 'Person';

  @override
  String get hospitalOff => 'Free';

  @override
  String get hospitalOnLeave => 'Leave';

  @override
  String hospitalLeaveAsks(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Leave, $n ask', zero: 'Leave');
    return '$_temp0';
  }

  @override
  String get hospitalLeaveTitle => 'Who asks for leave?';

  @override
  String get hospitalNoLeave => 'Nobody asks for leave';

  @override
  String hospitalTakes(Object name) {
    return '$name takes the shift';
  }

  @override
  String hospitalRest(Object n) {
    return 'Only $n hours of rest';
  }

  @override
  String get hospitalRestWhat => 'Eleven hours between two shifts are usual.';

  @override
  String get hospitalPlanAnyway => 'Plan it anyway';

  @override
  String get hospitalQuality => 'Quality';

  @override
  String get hospitalLicences => 'Licences';

  @override
  String get hospitalNothingWrong => 'Nothing was reported';

  @override
  String hospitalCount(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fall': 'falls',
      'medicine': 'medicines',
      'needle': 'needles',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get hospitalThisMonth => 'This month';

  @override
  String get hospitalNeedsAnswer => 'What changes?';

  @override
  String get hospitalAllAnswered => 'All have an answer';

  @override
  String get hospitalChanged => 'Changed';

  @override
  String get hospitalHurt => 'Hurt';

  @override
  String get hospitalWhatChanges => 'What changes from now on';

  @override
  String get hospitalNewPaper => 'The new one is here';

  @override
  String get hospitalPaperAsked => 'New one asked for';

  @override
  String get hospitalEnds => 'Valid until';

  @override
  String get hospitalAddPaper => 'Add a licence';

  @override
  String get hospitalNoPapers => 'No licences yet';

  @override
  String get hospitalPaperName => 'What is it for?';

  @override
  String get hospitalPaperNo => 'Number';

  @override
  String get hospitalChooseDay => 'Choose a day';

  @override
  String get hospitalAddMachine => 'Add a machine';

  @override
  String get hospitalMachineName => 'Name of the machine';

  @override
  String get hospitalPlace => 'Where it stands';

  @override
  String get hospitalNextCheck => 'Next check';

  @override
  String get hospitalServiced => 'The engineer was here';

  @override
  String get hospitalServicedBy => 'Who did it?';

  @override
  String get hospitalPast => 'Done before';

  @override
  String get hospitalRounds => 'Earlier rounds';

  @override
  String get hospitalDropPaper => 'Drop the paper here';

  @override
  String hospitalWithPaper(String day) {
    return '$day, with paper';
  }

  @override
  String get hospitalAddScan => 'Add the paper';

  @override
  String get hospitalStaysOut => 'Out of use until an engineer has passed it';

  @override
  String get hospitalBackInUse => 'Use it again?';

  @override
  String get hospitalBackInUseYes => 'It can be used';

  @override
  String hospitalCheckResult(String passed) {
    String _temp0 = intl.Intl.selectLogic(passed, {'yes': 'Passed', 'no': 'Failed', 'other': ''});
    return '$_temp0';
  }

  @override
  String get hospitalCheckAsk => 'How did it go?';

  @override
  String get hospitalCheckDay => 'Day of the check';

  @override
  String get hospitalCheckPaper => 'Number on the certificate';

  @override
  String get hospitalOther => 'Someone else';

  @override
  String get hospitalCompany => 'Name of the company';

  @override
  String hospitalRestHours(Object n) {
    return '$n hours of rest';
  }

  @override
  String get hospitalRestDays => 'No shift tomorrow';

  @override
  String get hospitalNobodyRested => 'Nobody of this ward is free and rested.';

  @override
  String get labSamples => 'Samples';

  @override
  String get labOpen => 'in the lab';

  @override
  String get labToSign => 'to sign';

  @override
  String get labLate => 'late';

  @override
  String get labScanTube => 'Scan a tube';

  @override
  String get labNoTubes => 'No samples yet';

  @override
  String get labShow => 'Show';

  @override
  String get labInLab => 'In the lab';

  @override
  String get labReleased => 'Released';

  @override
  String get labTube => 'Tube';

  @override
  String get labPatient => 'Patient';

  @override
  String get labTests => 'Tests';

  @override
  String get labWhere => 'Where';

  @override
  String get labDue => 'Due';

  @override
  String labTrouble(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {'clotted': 'Clotted', 'little': 'Too little blood', 'other': ''});
    return '$_temp0';
  }

  @override
  String get labTroubleWhat => 'It has to be collected again.';

  @override
  String labStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'collected': 'Collected',
      'received': 'Received',
      'running': 'On the machine',
      'checked': 'First check done',
      'released': 'Released',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labNoTube => 'No tube with this number';

  @override
  String labTubeNo(Object no) {
    return 'Tube $no';
  }

  @override
  String get labAgain => 'Collect it again';

  @override
  String get labAgainAsked => 'The ward will collect it again';

  @override
  String get labReceive => 'It has arrived';

  @override
  String get labStart => 'Put it on the machine';

  @override
  String get labEnter => 'Look over the results';

  @override
  String get labType => 'Write down the results';

  @override
  String labTypeFrom(Object machine) {
    return 'Type what $machine shows.';
  }

  @override
  String get labInWords => 'Result in words';

  @override
  String get labGrownUps => 'These ranges are for grown-ups.';

  @override
  String labNoneDoes(Object test) {
    return 'No machine here does $test';
  }

  @override
  String labControlFirst(Object machine) {
    return '$machine: run the control first';
  }

  @override
  String get labWaitsSign => 'Waits for the pathologist';

  @override
  String get labPrintReport => 'Print the report';

  @override
  String get labFirstDone => 'First check done, one to go';

  @override
  String get labResults => 'Results';

  @override
  String labFromMachine(Object machine) {
    return 'From $machine. Change only what is wrong.';
  }

  @override
  String get labFirstCheck => 'First check done';

  @override
  String labRange(Object lo, Object hi) {
    return 'Usual range $lo to $hi';
  }

  @override
  String get labToSignTitle => 'To sign';

  @override
  String get labAllSigned => 'Nothing waits for you';

  @override
  String labCritical(Object name) {
    return '$name: call now';
  }

  @override
  String labOffIn(Object n, Object tests) {
    return '$n out of range, $tests';
  }

  @override
  String get labDoctorKnows => 'The doctor knows';

  @override
  String get labCallFirst => 'Call the doctor first';

  @override
  String labFirstBy(Object name) {
    return 'First check: $name';
  }

  @override
  String labLast(Object value) {
    return 'Last time $value';
  }

  @override
  String get labRunAgain => 'Run again';

  @override
  String get labRunsAgain => 'It runs again';

  @override
  String get labSign => 'Sign';

  @override
  String get labIsReleased => 'Released to the doctor';

  @override
  String get labCallNow => 'Call now';

  @override
  String get labOnDuty => 'On duty';

  @override
  String get labCallPretend => 'This sample makes no calls';

  @override
  String get labIfNoAnswer => 'If there is no answer';

  @override
  String get labReadBack => 'The doctor read the value back';

  @override
  String get labReached => 'The doctor knows';

  @override
  String get labCallNoted => 'Call noted with the time';

  @override
  String get labRound => 'Collection round';

  @override
  String get labNoRound => 'Nothing to collect';

  @override
  String labRoundSay(Object done, Object all) {
    return '$done of $all collected';
  }

  @override
  String get labBox => 'Box at 5 °C, oldest tube 25 min';

  @override
  String get labCollect => 'Collect';

  @override
  String get labWhyNot => 'Why not?';

  @override
  String labReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'away': 'Not in bed',
      'vein': 'No vein found',
      'food': 'Has eaten',
      'no': 'Does not want it',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labWardTold => 'The ward knows';

  @override
  String get labCollected => 'All tubes taken';

  @override
  String labNote(String note) {
    String _temp0 = intl.Intl.selectLogic(note, {'bleeds': 'Bleeds easily. Press for 5 minutes.', 'other': ''});
    return '$_temp0';
  }

  @override
  String get labPerson => 'Person';

  @override
  String get labPersonRight => 'Right person';

  @override
  String get labPersonAsk => 'Ask for the name';

  @override
  String get labScan => 'Scan';

  @override
  String labColour(String colour) {
    String _temp0 = intl.Intl.selectLogic(colour, {
      'yellow': 'Yellow tube',
      'purple': 'Purple tube',
      'grey': 'Grey tube',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labCouldNot => 'Could not collect';

  @override
  String get labMachines => 'Machines';

  @override
  String get labNoMachines => 'No machines listed yet';

  @override
  String get labControlOk => 'Control passed';

  @override
  String get labOut => 'out';

  @override
  String get labRunning => 'running';

  @override
  String labControlSay(Object values) {
    return 'Last controls: $values';
  }

  @override
  String get labControlDue => 'Control is due';

  @override
  String get labRunControl => 'Run the control';

  @override
  String labPickup(Object time) {
    return 'Next pickup $time';
  }

  @override
  String labControlPassed(Object time) {
    return 'Control passed $time';
  }

  @override
  String get labScans => 'Scan room';

  @override
  String get labNoScans => 'No scans today';

  @override
  String get labFormFirst => 'Form F comes first';

  @override
  String get labToday => 'Today';

  @override
  String labScanState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'waiting': 'Waiting',
      'inside': 'Inside now',
      'toReport': 'To report',
      'signed': 'Signed',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labFillForm => 'Fill Form F';

  @override
  String get labCallIn => 'Call in';

  @override
  String get labScanDone => 'Scan is done';

  @override
  String get labSeeReport => 'See the report';

  @override
  String get labWriteReport => 'Write the report';

  @override
  String get labForm => 'Form F';

  @override
  String get labFormSaved => 'Form F is whole';

  @override
  String get labWeek => 'Week';

  @override
  String get labReasonFor => 'Reason';

  @override
  String get labAskedBy => 'Asked by';

  @override
  String get labPatientSays => 'Patient: I do not want to know the sex.';

  @override
  String get labDoctorSays => 'Doctor: I have not told the sex.';

  @override
  String get labRegister => 'Form F register';

  @override
  String get labNoForms => 'No forms yet';

  @override
  String get labFormsWhole => 'All forms are complete';

  @override
  String labFormGaps(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n forms have gaps', one: '1 form has a gap');
    return '$_temp0';
  }

  @override
  String get labReportDue => 'Monthly report due 5 July';

  @override
  String get labMakeReport => 'Print the report';

  @override
  String get labNo => 'No.';

  @override
  String get labDay => 'Day';

  @override
  String get labFormShort => 'Form';

  @override
  String get labWhole => 'Complete';

  @override
  String get labSignMissing => 'Signature missing';

  @override
  String get labReport => 'Scan report';

  @override
  String get labReportSigned => 'Signed and sent';

  @override
  String labPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'lungs': 'Lungs',
      'heart': 'Heart',
      'bones': 'Bones',
      'liver': 'Liver',
      'gallbladder': 'Gallbladder',
      'kidneys': 'Kidneys',
      'spleen': 'Spleen',
      'bladder': 'Bladder',
      'bone': 'Bone',
      'joint': 'Joint',
      'soft': 'Around the bone',
      'right': 'Right breast',
      'left': 'Left breast',
      'armpits': 'Armpits',
      'heartbeat': 'Heartbeat',
      'growth': 'Growth',
      'water': 'Water around the baby',
      'placenta': 'Placenta',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labUsual => 'Usual';

  @override
  String get labWhatYouSee => 'What you see';

  @override
  String get labInShort => 'In short';

  @override
  String labControlFailed(Object time) {
    return 'Control failed $time. The machine stands still.';
  }

  @override
  String get labControlAgain => 'Run the control again';

  @override
  String labControlStops(Object name) {
    return '$name takes no tubes now';
  }

  @override
  String get labControlValue => 'What did the control give?';

  @override
  String labControlRange(Object lo, Object hi) {
    return 'It should be $lo to $hi';
  }

  @override
  String get labWhichMachine => 'On which machine?';

  @override
  String get labAddPerson => 'Add a person';

  @override
  String labAdded(Object name) {
    return '$name is on the list';
  }

  @override
  String get labCounter => 'Lab counter';

  @override
  String get labPickTest => 'Pick a test';

  @override
  String labAgainType(Object name) {
    return '$name: type it again';
  }

  @override
  String get labAgainWhy => 'It is far out of range.';

  @override
  String get labAgainSame => 'It is the same';

  @override
  String get labNotSame => 'Not the same as before. Look at the machine.';

  @override
  String get labComment => 'Comment';

  @override
  String get labCommentAdd => 'Add a comment';

  @override
  String get labCommentChange => 'Change the comment';

  @override
  String get labCorrect => 'Correct the report';

  @override
  String get labCorrectWhat => 'The doctor gets both values.';

  @override
  String get labCorrectSign => 'Sign the new report';

  @override
  String get labCorrectedSent => 'The doctor gets the new report';

  @override
  String labCorrectedWas(Object name, Object value) {
    return '$name corrected, was $value';
  }

  @override
  String get labWhichValue => 'Which value?';

  @override
  String labRightValue(Object name, Object unit) {
    return 'Right value: $name, $unit';
  }

  @override
  String labWas(Object value) {
    return 'It says $value';
  }

  @override
  String get labWhyWrong => 'What was wrong?';

  @override
  String labPictures(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pictures',
      one: '1 picture',
      zero: 'No pictures yet',
    );
    return '$_temp0';
  }

  @override
  String get labCannotWait => 'This cannot wait. A doctor has to know now.';

  @override
  String labToldTo(Object name) {
    return '$name knows';
  }

  @override
  String get labSaidBack => 'The doctor said it back';

  @override
  String labCallWho(Object name) {
    return 'Call $name';
  }

  @override
  String labFormOf(Object no, Object week, Object day) {
    return 'No. $no, week $week, $day';
  }

  @override
  String labFormSignedBy(Object name, Object day) {
    return 'Signed by $name, $day';
  }

  @override
  String get labFormNever => 'The sex of the baby is asked and written nowhere.';

  @override
  String get labRelative => 'Husband or father';

  @override
  String get labAddress => 'Full address';

  @override
  String get labChildren => 'Living children';

  @override
  String labChildrenSay(Object sons, Object daughters) {
    return '$sons sons, $daughters daughters';
  }

  @override
  String get labSons => 'Sons';

  @override
  String get labDaughters => 'Daughters';

  @override
  String get labNotAsked => 'Not asked yet';

  @override
  String get labNone => 'None';

  @override
  String labNoneOf(Object name) {
    return '$name: none';
  }

  @override
  String labFormReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'dates': 'Age of the pregnancy',
      'growth': 'Growth of the baby',
      'bleeding': 'Bleeding',
      'position': 'How the baby lies',
      'water': 'Water around the baby',
      'pain': 'Pain',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get labNeeded => 'Still needed';

  @override
  String get labSignForm => 'Sign Form F';

  @override
  String get labPrintForm => 'Print the form';

  @override
  String labAskToSign(Object name) {
    return 'Ask $name to sign';
  }

  @override
  String labAskedToSign(Object name) {
    return '$name was asked to sign';
  }

  @override
  String labGapsIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n lines missing', one: '1 line missing');
    return '$_temp0';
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
  String get linkPagesWhoCanSee => 'Who sees your record';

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
  String get linkPagesNoStoreYet => 'The app is not in the store yet';

  @override
  String linkPagesFirstLine(Object name) {
    return 'Write to $name';
  }

  @override
  String get linkPagesNotUrgent => 'It can take a while until it is read. For something urgent, call.';

  @override
  String get linkPagesQuick => 'Quick answers';

  @override
  String get linkPagesQuickGood => 'Good, carry on';

  @override
  String get linkPagesQuickCome => 'Please come tomorrow';

  @override
  String get linkPagesQuickCall => 'I will call you today';

  @override
  String get linkPagesYouAre => 'You are';

  @override
  String linkPagesAboutMinutes(Object n) {
    return 'About $n minutes';
  }

  @override
  String linkPagesYourTurn(Object n) {
    return 'Your turn. Room $n';
  }

  @override
  String get linkPagesWasCalled => 'You were called. Ask at the desk';

  @override
  String get linkPagesOver => 'This visit is over';

  @override
  String get linkPagesInside => 'inside now';

  @override
  String get linkPagesBefore => 'before you';

  @override
  String get linkPagesRoom => 'room';

  @override
  String linkPagesLate(Object n) {
    return 'The doctor is $n minutes late.';
  }

  @override
  String get linkPagesCallClinic => 'Call the clinic';

  @override
  String get linkPagesWayThere => 'Way there';

  @override
  String get linkPagesOldToken => 'This number is not from today';

  @override
  String get linkPagesOldTokenNote => 'Ask at the desk for a new one.';

  @override
  String get noticesWhich => 'Which notices';

  @override
  String get noticesNone => 'Nothing new today';

  @override
  String get noticesNow => 'Now';

  @override
  String noticesTitle(String kind, Object name, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n new reports', one: '1 new report');
    String _temp1 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n things need your yes',
      one: '1 thing needs your yes',
    );
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n urgent samples', one: '1 urgent sample');
    String _temp3 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gaps in the register',
      one: '1 gap in the register',
    );
    String _temp4 = intl.Intl.selectLogic(kind, {
      'danger': '$name, dangerous result',
      'call': '$name needs you now',
      'reply': '$name answered your question',
      'wrote': '$name wrote to you',
      'reports': '$_temp0',
      'task': 'New task from $name',
      'coming': '$name is on the way',
      'order': 'New order for $name',
      'arrived': '$name is on the ward now',
      'booked': '$name booked a visit',
      'cancelled': '$name cancelled',
      'late': '$name is running late',
      'worse': '$name feels worse',
      'claim': 'The insurer asks about $name',
      'bedReady': 'Bed $name is ready',
      'approve': '$_temp1',
      'joined': '$name joined the team',
      'paper': '$name needs a signature',
      'low': '$name is running low',
      'urgent': '$_temp2',
      'again': '$name, new sample needed',
      'register': '$_temp3',
      'refill': '$name asks for a refill',
      'away': '$name cannot come tomorrow',
      'clinic': '$name wants to join',
      'other': '$name',
    });
    return '$_temp4';
  }

  @override
  String noticesKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'danger': 'Dangerous results',
      'call': 'Urgent calls',
      'reply': 'Answers after a visit',
      'wrote': 'Messages',
      'reports': 'New reports',
      'task': 'New tasks',
      'coming': 'A doctor is coming',
      'order': 'New orders',
      'arrived': 'New on the ward',
      'booked': 'New bookings',
      'cancelled': 'Cancelled visits',
      'late': 'A doctor is late',
      'worse': 'A patient feels worse',
      'claim': 'Questions of insurers',
      'bedReady': 'Beds that are ready',
      'approve': 'Waiting for your yes',
      'joined': 'New in the team',
      'paper': 'Missing signatures',
      'low': 'Low stock',
      'urgent': 'Urgent samples',
      'again': 'Samples needed again',
      'register': 'Gaps in the register',
      'refill': 'Refills',
      'away': 'Staff who cannot come',
      'clinic': 'New clinics',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get noticesAlways => 'Always on';

  @override
  String get noticesQuiet => 'Quiet when off duty';

  @override
  String get noticesQuietWhat => 'An urgent call still rings';

  @override
  String get noticesCall => 'Needs you now';

  @override
  String get noticesNoCall => 'This call is over';

  @override
  String get noticesWhere => 'Where';

  @override
  String get noticesFrom => 'Called by';

  @override
  String get noticesSince => 'Called';

  @override
  String noticesKnows(Object name) {
    return '$name knows that you are coming';
  }

  @override
  String get noticesComing => 'I am coming';

  @override
  String get noticesOpenBed => 'See the bed';

  @override
  String get noticesCallBack => 'I call back now';

  @override
  String get nurseWard => 'Ward 3';

  @override
  String get nurseInUse => 'in use';

  @override
  String get nurseFree => 'free';

  @override
  String get nurseLeaving => 'leaving';

  @override
  String get nurseSupplies => 'Supplies';

  @override
  String get nurseNoBeds => 'No beds yet';

  @override
  String get nurseShow => 'Show';

  @override
  String nurseMine(Object n) {
    return 'Mine $n';
  }

  @override
  String nurseAll(Object n) {
    return 'Ward $n';
  }

  @override
  String nurseBed(Object no) {
    return 'Bed $no';
  }

  @override
  String get nurseCleaning => 'Being cleaned';

  @override
  String get nurseIsClean => 'It is clean';

  @override
  String nurseBedFree(Object no) {
    return 'Bed $no is free';
  }

  @override
  String get nurseNobody => 'No one is in this bed';

  @override
  String nurseDay(Object n) {
    return 'day $n';
  }

  @override
  String get nurseVitals => 'Vitals';

  @override
  String get nurseGive => 'Medicines';

  @override
  String nurseDue(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n doses due', one: '1 dose due');
    return '$_temp0';
  }

  @override
  String get nurseUsed => 'Items used';

  @override
  String get nurseToDo => 'To do';

  @override
  String get nurseCallDoctor => 'Call the doctor';

  @override
  String get nurseCalling => 'Calling the doctor';

  @override
  String nurseNoAnswer(Object time) {
    return 'No answer, $time';
  }

  @override
  String get nurseRings => 'It rings now';

  @override
  String get nurseIn5 => 'In 5 minutes';

  @override
  String get nurseDoctorCame => 'A doctor is here';

  @override
  String get nurseVitalsSaved => 'Vitals saved';

  @override
  String get nurseSaveAndCall => 'Save and call the doctor';

  @override
  String get nurseLastTime => 'In grey: the last time';

  @override
  String nurseRound(Object time) {
    return '$time round';
  }

  @override
  String get nurseNoDoses => 'No doses are due';

  @override
  String nurseOf(Object n) {
    return 'of $n done';
  }

  @override
  String nurseBarSay(Object done, Object all) {
    return '$done of $all doses are done';
  }

  @override
  String get nurseHeldOne => 'One held';

  @override
  String get nurseBedDone => 'This bed is done';

  @override
  String nurseReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'sick': 'Vomits',
      'low': 'BP or pulse too low',
      'away': 'Not in bed',
      'out': 'Not in stock',
      'no': 'Does not want it',
      'taste': 'Cannot swallow it',
      'enough': 'Feels worse with it',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseGiven(Object name) {
    return '$name given';
  }

  @override
  String nurseNotGiven(Object name) {
    return '$name not given, noted';
  }

  @override
  String nurseLateBy(Object n) {
    return '$n min after due';
  }

  @override
  String get nurseWrist => 'Wristband';

  @override
  String get nurseStrip => 'Medicine strip';

  @override
  String get nurseRightPerson => 'Right person';

  @override
  String get nurseRightMedicine => 'Right medicine';

  @override
  String get nurseScan => 'Scan';

  @override
  String get nurseGivenNow => 'Given';

  @override
  String get nurseHold => 'Hold';

  @override
  String get nurseRefused => 'Refused';

  @override
  String nurseUsedSaved(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n items', one: '1 item');
    return '$_temp0 saved';
  }

  @override
  String nurseLeftHere(Object n) {
    return '$n left';
  }

  @override
  String nurseLess(Object name) {
    return 'One $name less';
  }

  @override
  String nurseMore(Object name) {
    return 'One $name more';
  }

  @override
  String get nurseScanOther => 'Scan something else';

  @override
  String get nurseScanPretend => 'This sample has no camera';

  @override
  String get nurseAsked => 'The store has the request';

  @override
  String get nurseLow => 'Running low';

  @override
  String get nurseOnItsWay => 'On its way';

  @override
  String nurseHereOf(Object n, Object usual) {
    return '$n of $usual';
  }

  @override
  String get nurseAskStore => 'Ask the store';

  @override
  String get nurseNoSupplies => 'No supplies listed yet';

  @override
  String get nurseEnough => 'Enough';

  @override
  String get nurseQueue => 'Vitals first';

  @override
  String get nurseQueueDone => 'All vitals are taken';

  @override
  String get nurseTakeVitals => 'Take the vitals';

  @override
  String get nurseThen => 'Then';

  @override
  String get nurseWithDoctor => 'Done';

  @override
  String get nurseTheatre => 'Theatre';

  @override
  String get nurseNoTheatre => 'No operations today';

  @override
  String nurseStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'ward': 'Still on the ward',
      'theatre': 'In theatre',
      'recovery': 'Waking up',
      'back': 'Back on the ward',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseWardCheck(String check) {
    String _temp0 = intl.Intl.selectLogic(check, {
      'fasting': 'Nothing eaten since 6 AM',
      'consent': 'Consent signed',
      'band': 'Wristband on',
      'rings': 'Rings, teeth out',
      'line': 'IV line works',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseChecksLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n checks', one: '1 check');
    return '$_temp0 left';
  }

  @override
  String get nurseToTheatre => 'Go to theatre';

  @override
  String get nurseOpenStops => 'Open the checklist';

  @override
  String get nurseToday => 'Today';

  @override
  String nurseStop(String stop) {
    String _temp0 = intl.Intl.selectLogic(stop, {
      'sleep': 'Before sleep',
      'cut': 'Before the cut',
      'out': 'Before leaving',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String nurseStopSay(Object n, Object all) {
    return 'Stop $n of $all';
  }

  @override
  String get nurseReadAloud => 'Read it aloud';

  @override
  String nurseStopLine(String line) {
    String _temp0 = intl.Intl.selectLogic(line, {
      'person': 'Name, operation, side',
      'consent': 'Consent signed',
      'mark': 'Side is marked',
      'allergy': 'Allergies known',
      'airway': 'Airway checked',
      'names': 'Names and jobs said',
      'side': 'Patient, operation, side',
      'antibiotic': 'Antibiotic given',
      'scans': 'Scans on the screen',
      'blood': 'Blood ready',
      'count': 'Swabs, needles counted',
      'label': 'Samples labelled',
      'machine': 'Faulty machines noted',
      'plan': 'Plan for waking up',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get nurseYes => 'Yes';

  @override
  String get nurseNo => 'No';

  @override
  String get nurseNotNeeded => 'Not needed';

  @override
  String get nurseBackOnWard => 'Back to the ward';

  @override
  String nurseBackAt(Object time) {
    return 'Back from theatre, $time';
  }

  @override
  String get nurseStopsClosed => 'All three stops are closed';

  @override
  String get nurseSolveFirst => 'Solve this first';

  @override
  String nurseAnswersLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n answers', one: '1 answer');
    return '$_temp0 left';
  }

  @override
  String get nurseStopTeam => 'Team, stop';

  @override
  String get nurseCloseStop => 'Go on';

  @override
  String nurseStopClosed(Object stop) {
    return '$stop: closed';
  }

  @override
  String get nurseHandover => 'Handover';

  @override
  String nurseHandoverSay(Object watch, Object changed, Object same) {
    return '$watch to watch, $changed changed, $same the same';
  }

  @override
  String get nurseWatch => 'Watch closely';

  @override
  String get nurseNothingNew => 'Nothing new';

  @override
  String nurseReadNext(Object name) {
    return 'Next: $name';
  }

  @override
  String get nurseAllRead => 'All read';

  @override
  String nurseCalledAt(Object time) {
    return 'Doctor called, $time';
  }

  @override
  String nurseTheatreAt(Object time) {
    return 'Theatre at $time';
  }

  @override
  String nurseMissed(Object names) {
    return 'Not given: $names';
  }

  @override
  String nurseNewOrders(Object names) {
    return 'New: $names';
  }

  @override
  String nurseStopped(Object names) {
    return 'Stopped: $names';
  }

  @override
  String get nurseNote => 'Note';

  @override
  String get nurseAddNote => 'Add a note';

  @override
  String get nurseLeftForYou => 'Left for you';

  @override
  String get nurseHandedOver => 'Handed over';

  @override
  String get nurseMeasureMore => 'Measure more';

  @override
  String nurseBmi(Object value) {
    return 'BMI $value';
  }

  @override
  String nurseSteadyAt(Object time) {
    return 'Vitals fine, $time';
  }

  @override
  String get nurseNeverMeasured => 'Not measured yet';

  @override
  String get nurseMeasuredBefore => 'Measured before today';

  @override
  String nurseMeasuredAt(Object when) {
    return 'Measured: $when';
  }

  @override
  String get nurseNeedsYou => 'Needs you now';

  @override
  String nurseIsComing(Object name) {
    return '$name is coming';
  }

  @override
  String nurseSaidComing(Object time) {
    return 'Coming, said $time';
  }

  @override
  String get nurseIn10 => 'In 10 minutes';

  @override
  String get nurseWithPain => 'Headache or chest pain';

  @override
  String nurseToken(Object id) {
    return 'Token $id, clinic';
  }

  @override
  String get nurseNothingHigh => 'Nothing dangerous was measured';

  @override
  String nurseTell(Object doctor) {
    return 'Tell $doctor';
  }

  @override
  String get nurseMeasureAgain => 'Measure again';

  @override
  String get nurseTellNow => 'Tell the doctor now';

  @override
  String nurseSitsDown(Object name) {
    return 'Let $name sit down and stay with them.';
  }

  @override
  String get nurseAskPain => 'Headache or chest pain?';

  @override
  String nurseIsTold(Object name) {
    return '$name is told';
  }

  @override
  String nurseGoesNext(Object name, Object room) {
    return '$name goes in next, Room $room.';
  }

  @override
  String get nurseDoctorTold => 'Doctor told';

  @override
  String get nurseNoJobs => 'Nothing to do right now';

  @override
  String nurseJobsSay(Object done, Object all) {
    return '$done of $all done';
  }

  @override
  String nurseJobsLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things to do', one: '1 thing to do');
    return '$_temp0';
  }

  @override
  String nurseAskedBy(Object doctor) {
    return 'Asked by $doctor';
  }

  @override
  String nurseJobGiven(Object name) {
    return 'Given. $name waits 15 minutes.';
  }

  @override
  String nurseJobDone(Object what) {
    return '$what: done';
  }

  @override
  String get nurseNameAsked => 'Name and age asked';

  @override
  String get nurseAllergyAsked => 'Allergies asked, none to this';

  @override
  String nurseBatch(Object batch) {
    return 'Batch $batch';
  }

  @override
  String nurseAgrees(Object name) {
    return '$name agrees';
  }

  @override
  String nurseWaits15(Object name) {
    return '$name waits 15 minutes after it';
  }

  @override
  String get nurseWhere => 'Where?';

  @override
  String nursePlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {'left': 'Left arm', 'right': 'Right arm', 'hip': 'Hip', 'other': ''});
    return '$_temp0';
  }

  @override
  String get nurseWhyHold => 'Why hold it?';

  @override
  String get nurseWhyRefused => 'Why did they say no?';

  @override
  String get nurseOrders => 'Orders';

  @override
  String get nurseByPhone => 'By phone';

  @override
  String get nurseNoOrders => 'Nothing is ordered';

  @override
  String nurseFrom(Object place) {
    return 'Comes from: $place';
  }

  @override
  String get nurseTakeIn => 'Take in';

  @override
  String get nurseTakeInVitals => 'Take in, then the vitals';

  @override
  String nurseTakenIn(Object name) {
    return '$name is in the bed now';
  }

  @override
  String get nurseFirstCheck => 'First check';

  @override
  String get nurseAskFirst => 'Ask this first';

  @override
  String get nursePain => 'Pain';

  @override
  String nursePainOf(Object n) {
    return '$n of 10';
  }

  @override
  String get nurseFalls => 'May they fall?';

  @override
  String get nurseMayFall => 'Stay close when they stand up.';

  @override
  String get nurseSore => 'Sore skin';

  @override
  String get nurseSoreWhere => 'Where is it sore?';

  @override
  String get nurseThings => 'Brought along';

  @override
  String get nurseBedMore => 'More';

  @override
  String get nurseMoveTo => 'To which bed?';

  @override
  String nurseMoved(Object no) {
    return 'Now in bed $no';
  }

  @override
  String get nurseOtherBed => 'To another bed';

  @override
  String get nurseNoFreeBed => 'No bed is free';

  @override
  String get nurseHasLeft => 'Has left';

  @override
  String get nurseNotSentHome => 'No doctor has sent them home';

  @override
  String nurseStillOpen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things are open', one: '1 thing is open');
    return '$_temp0';
  }

  @override
  String nurseLeftAsk(Object name) {
    return 'Has $name left?';
  }

  @override
  String nurseLeftDone(Object no) {
    return 'Bed $no is being cleaned';
  }

  @override
  String nurseLastGiven(Object time) {
    return 'Last given at $time';
  }

  @override
  String nurseAgainFrom(Object time) {
    return 'Again from $time';
  }

  @override
  String get nurseDayFull => 'The most for one day is given';

  @override
  String get nurseNotYetToday => 'Not given yet today';

  @override
  String get nurseWhenNeeded => 'Only when needed';

  @override
  String nurseGiveTo(Object name) {
    return 'Hand over to $name';
  }

  @override
  String nurseWaitsFor(Object name) {
    return 'Waits for $name';
  }

  @override
  String get nurseYoursStill => 'The beds are yours until then.';

  @override
  String nurseReadsIt(Object name) {
    return '$name reads it here';
  }

  @override
  String nurseTookAt(Object name, Object n, Object time) {
    return '$name took $n beds at $time.';
  }

  @override
  String nurseTakeOver(Object name) {
    return '$name: take over';
  }

  @override
  String get nurseITake => 'I take the beds';

  @override
  String nurseReadLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n beds', one: '1 bed');
    return 'Read $_temp0';
  }

  @override
  String get ownerClinic => 'Clinic';

  @override
  String get ownerSettings => 'Clinic settings';

  @override
  String get ownerTaken => 'Taken today';

  @override
  String get ownerSeen => 'seen';

  @override
  String get ownerWaiting => 'waiting';

  @override
  String get ownerMissed => 'missed';

  @override
  String ownerNeedYou(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things need you', one: '1 thing needs you');
    return '$_temp0';
  }

  @override
  String ownerAsk(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'refund': 'Refund',
      'discount': 'Discount',
      'access': 'EMD wants to look',
      'stock': 'Stock correction',
      'copy': 'Record copy',
      'price': 'New price',
      'order': 'Order for the store',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerDue => 'Still due';

  @override
  String get ownerWeek => 'This week';

  @override
  String ownerWeekSay(Object days) {
    return 'Taken on the last 7 days, in thousand rupees: $days';
  }

  @override
  String get ownerThousands => 'Thousand rupees a day';

  @override
  String get ownerWait => 'Wait now';

  @override
  String ownerSeenBy(Object n) {
    return '$n seen';
  }

  @override
  String get ownerMin => 'min';

  @override
  String get ownerYesOrNo => 'Yes or no';

  @override
  String get ownerNothing => 'Nothing waits for you';

  @override
  String get ownerNothingWhat => 'Refunds and access requests show up here.';

  @override
  String get ownerThen => 'Then';

  @override
  String ownerAllowed(Object name) {
    return '$name can go on';
  }

  @override
  String ownerRefused(Object name) {
    return '$name was told no';
  }

  @override
  String get ownerAccessWhat => 'The patient sees this';

  @override
  String get ownerPeople => 'People';

  @override
  String get ownerPeopleWord => 'people';

  @override
  String get ownerHereNow => 'here now';

  @override
  String get ownerInvite => 'Invite someone';

  @override
  String get ownerRights => 'What each job can do';

  @override
  String get ownerName => 'Name';

  @override
  String get ownerJob => 'Job';

  @override
  String get ownerNow => 'Now';

  @override
  String get ownerSignIn => 'Sign-in';

  @override
  String get ownerPasskey => 'Passkey on';

  @override
  String get ownerNoPasskey => 'No passkey';

  @override
  String get ownerInvited => 'Invited, not in yet';

  @override
  String get ownerHere => 'Here';

  @override
  String get ownerAway => 'Not here';

  @override
  String ownerUntil(Object time) {
    return 'Until $time';
  }

  @override
  String get ownerSendInvite => 'Send the invite';

  @override
  String get ownerDoctorCheck => 'EMD checks the registration before they can sign.';

  @override
  String ownerRemoveSure(Object name) {
    return 'Take $name off?';
  }

  @override
  String get ownerSignedOutNow => 'Signed out at once';

  @override
  String get ownerWorkStays => 'Their work stays';

  @override
  String get ownerRemove => 'Remove';

  @override
  String ownerRemoved(Object name) {
    return '$name has no access any more';
  }

  @override
  String get ownerInvitedWhat => 'They have not joined yet.';

  @override
  String get ownerNoPasskeyWhat => 'Signs in with a code by email';

  @override
  String get ownerRegistered => 'Registration checked';

  @override
  String get ownerRegisteredWhat => 'By EMD, may sign';

  @override
  String get ownerDevice => 'Phone';

  @override
  String get ownerDeviceSeen => 'Used today';

  @override
  String get ownerSignOutThere => 'Sign out';

  @override
  String get ownerSignedOutThere => 'That phone is signed out';

  @override
  String get ownerEnds => 'Last day';

  @override
  String get ownerNotHere => 'This person is not here any more';

  @override
  String get ownerCanThey => 'Can they';

  @override
  String ownerRight(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      'book': 'Book and move visits',
      'vitals': 'Write vitals',
      'readRx': 'Read prescriptions',
      'signRx': 'Sign prescriptions',
      'takeFee': 'Take a fee',
      'refund': 'Prepare a refund',
      'dayTotal': 'See the day total',
      'invite': 'Invite people',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerSaveChanges(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n changes', one: '1 change');
    return 'Save $_temp0';
  }

  @override
  String get ownerAlways => 'Always';

  @override
  String get ownerNever => 'Never';

  @override
  String get ownerLocked => 'Always and never are fixed by EMD.';

  @override
  String get ownerHours => 'Hours';

  @override
  String get ownerFees => 'Fee, UPI';

  @override
  String get ownerPrices => 'Prices';

  @override
  String get ownerSite => 'Web page';

  @override
  String get ownerPoster => 'Poster';

  @override
  String get ownerLog => 'Who did what';

  @override
  String get ownerPlan => 'EMD plan and data';

  @override
  String get ownerImport => 'Bring old patients';

  @override
  String get ownerCheck => 'Registration check';

  @override
  String ownerPriceFrom(Object price) {
    return '$price for new bills';
  }

  @override
  String get ownerRateCard => 'Print the rate card';

  @override
  String get ownerNoPrices => 'No prices yet';

  @override
  String ownerPriceGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'visits': 'Visits',
      'care': 'Care',
      'tests': 'Tests',
      'beds': 'Beds',
      'theatre': 'Theatre',
      'packages': 'Packages',
      'papers': 'Papers',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerPriceWas(Object price) {
    return 'Was $price, print the card again';
  }

  @override
  String get ownerCardTitle => 'One list, everywhere';

  @override
  String get ownerPriceWhen => 'Bills already begun keep the old price.';

  @override
  String get ownerSeePage => 'See the page';

  @override
  String get ownerSeePageWhat => 'The sample page is under Patient pages';

  @override
  String get ownerLive => 'Live';

  @override
  String get ownerOpened => 'opened';

  @override
  String get ownerTapped => 'tapped Book';

  @override
  String get ownerBooked => 'booked';

  @override
  String get ownerWordTitle => 'One word has to go';

  @override
  String ownerWordBad(Object word) {
    return '“$word” is not allowed here.';
  }

  @override
  String get ownerWordFix => 'Fix it';

  @override
  String get ownerOnPage => 'On the page';

  @override
  String get ownerAbout => 'About the doctor';

  @override
  String get ownerReady => 'Ready';

  @override
  String get ownerOneWord => 'One word too many';

  @override
  String get ownerLanguages => 'Languages';

  @override
  String get ownerShow => 'Show';

  @override
  String get ownerAll => 'All';

  @override
  String ownerLogKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'records': 'Records',
      'money': 'Money',
      'access': 'Access',
      'house': 'Hospital',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerWhen => 'When';

  @override
  String get ownerWho => 'Who';

  @override
  String get ownerWhat => 'What';

  @override
  String ownerTrial(Object n) {
    return '$n days left to try';
  }

  @override
  String get ownerTrialWhat => 'Nothing is charged before you say so.';

  @override
  String ownerDoctors(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n doctors', one: '1 doctor');
    return '$_temp0';
  }

  @override
  String ownerBranches(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n branches', one: '1 branch');
    return '$_temp0';
  }

  @override
  String get ownerTax => 'GST, 18%';

  @override
  String get ownerAMonth => 'A month';

  @override
  String get ownerPayBy => 'Pay by';

  @override
  String get ownerPayByWhat => 'Not set';

  @override
  String get ownerExport => 'Take all your data';

  @override
  String get ownerLook => 'Worth a look';

  @override
  String get ownerHouse => 'Hospital';

  @override
  String get ownerBeds => 'Beds';

  @override
  String ownerBedsFree(Object n) {
    return '$n free';
  }

  @override
  String get ownerTheatre => 'Theatre';

  @override
  String get ownerDuty => 'Duty';

  @override
  String get ownerMachines => 'Machines';

  @override
  String get ownerStore => 'Store';

  @override
  String get ownerWaste => 'Waste';

  @override
  String get ownerRightsShort => 'Rights';

  @override
  String get ownerOrders => 'Orders';

  @override
  String get ownerRequests => 'Ward requests';

  @override
  String get ownerEachPayment => 'Each payment';

  @override
  String get ownerWhereFrom => 'Where it came from';

  @override
  String get ownerParts => 'By department';

  @override
  String ownerPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'visits': 'Outpatients',
      'stays': 'Stays',
      'pharmacy': 'Pharmacy',
      'lab': 'Lab, scans',
      'insurers': 'Insurers',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerClaims => 'Claims not paid yet';

  @override
  String get ownerLate => 'Late by';

  @override
  String get ownerTakenPage => 'Taken';

  @override
  String get ownerFile => 'Save as a file';

  @override
  String get ownerFileMade => 'The file is made, it opens in Excel';

  @override
  String ownerThanBefore(String by, Object sum, String long) {
    String _temp0 = intl.Intl.selectLogic(by, {'less': '$sum less', 'other': '$sum more'});
    String _temp1 = intl.Intl.selectLogic(long, {
      'day': 'than a week ago',
      'week': 'than the week before',
      'other': 'than the month before',
    });
    return '$_temp0 $_temp1';
  }

  @override
  String get ownerNoPayments => 'Nothing taken';

  @override
  String ownerTimes(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n times', one: 'Once');
    return '$_temp0';
  }

  @override
  String get ownerWhoTook => 'Who took it';

  @override
  String get ownerTookIt => 'Took it';

  @override
  String ownerMoreOf(Object n) {
    return '$n more';
  }

  @override
  String get ownerWentBack => 'Went back';

  @override
  String get ownerHowLong => 'How long';

  @override
  String get ownerSpanWeek => 'Week';

  @override
  String get ownerEarlier => 'Earlier';

  @override
  String get ownerLater => 'Later';

  @override
  String ownerFromTo(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String get ownerNoDue => 'Nobody owes anything';

  @override
  String ownerOwing(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n people', one: '1 person');
    return '$_temp0';
  }

  @override
  String ownerSinceDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'For $n days', one: 'Since yesterday');
    return '$_temp0';
  }

  @override
  String ownerBillNo(Object no) {
    return 'Bill $no';
  }

  @override
  String get ownerDeskCalls => 'The desk calls them';

  @override
  String get ownerRemindOld => 'Have the desk call';

  @override
  String ownerDaysSoFar(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days so far', one: '1 day so far');
    return '$_temp0';
  }

  @override
  String get ownerAccountant => 'File for the accountant';

  @override
  String get ownerLeft => 'Left over so far';

  @override
  String get ownerShort => 'Missing so far';

  @override
  String get ownerCameIn => 'came in';

  @override
  String get ownerWentOut => 'went out';

  @override
  String get ownerCameInFrom => 'Came in from';

  @override
  String get ownerWentOutFor => 'Went out for';

  @override
  String get ownerShares => 'Share of visiting doctors';

  @override
  String ownerShareOf(Object name) {
    return 'Share of $name';
  }

  @override
  String ownerShareLine(Object percent, Object n) {
    return '$percent% of $n visits';
  }

  @override
  String get ownerDecided => 'Decided';

  @override
  String get ownerNoDecided => 'No decisions yet';

  @override
  String get ownerYes => 'Yes';

  @override
  String get ownerNo => 'No';

  @override
  String ownerAskedIt(Object name) {
    return '$name asked';
  }

  @override
  String get ownerYouYes => 'You said yes';

  @override
  String get ownerYouNo => 'You said no';

  @override
  String ownerDid(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'refund': 'The money went back',
      'discount': 'The bill is smaller',
      'access': 'EMD could look for 30 minutes',
      'stock': 'The stock is corrected',
      'copy': 'The copy went to the patient',
      'price': 'The new price counts',
      'order': 'The order went out',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerDaysOff => 'Days off';

  @override
  String ownerLeaveYes(Object name) {
    return '$name has the days off';
  }

  @override
  String get ownerFirstDay => 'First day';

  @override
  String get ownerLastDay => 'Last day';

  @override
  String get ownerTakesOver => 'Takes the shift';

  @override
  String get ownerPerson => 'One of the staff';

  @override
  String get ownerPhone => 'Phone';

  @override
  String ownerCalls(Object name) {
    return 'Calling $name';
  }

  @override
  String ownerHereSince(Object time) {
    return 'Here since $time';
  }

  @override
  String ownerWeekHere(num here, num away) {
    String _temp0 = intl.Intl.pluralLogic(
      here,
      locale: localeName,
      other: '$here days here this week',
      one: '1 day here this week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      away,
      locale: localeName,
      other: '$away missed',
      one: '1 missed',
      zero: 'none missed',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get ownerWhichDays => 'Which days';

  @override
  String get ownerFrom => 'From';

  @override
  String get ownerTo => 'To';

  @override
  String get ownerHeld => 'Sign-in stopped';

  @override
  String ownerHeldNow(Object name) {
    return '$name is kept out for now';
  }

  @override
  String ownerBackIn(Object name) {
    return '$name can sign in again';
  }

  @override
  String get ownerLetIn => 'Let them in';

  @override
  String get ownerStopSignIn => 'Stop their sign-in';

  @override
  String get ownerPriceAdd => 'Add a price';

  @override
  String ownerPriceSoon(Object price, Object day) {
    return '$price from $day';
  }

  @override
  String ownerAgreed(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n agreed rates', one: '1 agreed rate');
    return '$_temp0';
  }

  @override
  String ownerAgreedWith(Object payer) {
    return '$payer pays';
  }

  @override
  String ownerPriceOff(Object name) {
    return 'Take $name off the list?';
  }

  @override
  String get ownerPriceOffWhat => 'Old bills keep their line.';

  @override
  String get ownerPriceTakeOff => 'Take it off the list';

  @override
  String get ownerPriceThere => 'This is on the list already';

  @override
  String ownerPriceNow(Object price) {
    return 'Now $price';
  }

  @override
  String get ownerPriceOnPage => 'Show on the web page';

  @override
  String get ownerKind => 'Kind';

  @override
  String get ownerEveryone => 'Everyone';

  @override
  String get ownerAnyDay => 'Any day';

  @override
  String get ownerWhere => 'Where';

  @override
  String get ownerWatchWhy => 'More than usual, and not on duty.';

  @override
  String get ownerNoPriceYet => 'The price for a hospital is not set yet.';

  @override
  String get ownerPriceOpen => 'Prices are not final.';

  @override
  String get ownerFilesComing => 'The files are being made';

  @override
  String get ownerFilesWhat => 'You get a notice when they are ready. They stay for 7 days.';

  @override
  String get ownerExportTitle => 'All of it, in files you can open';

  @override
  String ownerDataPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'patients': 'Patients and visits',
      'papers': 'Prescriptions, reports',
      'money': 'Money',
      'log': 'Who did what',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String ownerDataKind(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'patients': 'FHIR and Excel',
      'papers': 'PDF',
      'money': 'Excel',
      'log': 'Excel',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get ownerMakeFiles => 'Make the files';

  @override
  String get ownerPayNote => 'Nothing is charged in the trial.';

  @override
  String get ownerHowOften => 'How often';

  @override
  String get ownerEachMonth => 'Each month';

  @override
  String get ownerEachYear => 'Each year';

  @override
  String get ownerByItself => 'Goes by itself';

  @override
  String get ownerToBeSet => 'To be set';

  @override
  String get ownerQuality => 'Quality';

  @override
  String get ownerLicences => 'Licences';

  @override
  String ownerLookUntil(Object time) {
    return 'EMD can look until $time';
  }

  @override
  String get ownerLookEnd => 'End it now';

  @override
  String get ownerShareInvite => 'Share the invite';

  @override
  String get ownerInviteCode => 'Code to join';

  @override
  String ownerInviteText(Object place, Object code) {
    return 'Join $place on EMD. Code $code. https://clinic.example.com/join/$code';
  }

  @override
  String ownerSaid(String say, Object who) {
    String _temp0 = intl.Intl.selectLogic(say, {'yes': '$who said yes', 'other': '$who said no'});
    return '$_temp0';
  }

  @override
  String get ownerMonthWeb => 'This month';

  @override
  String get ownerSiteOff => 'The web page is off';

  @override
  String get ownerSiteOn => 'The web page is live';

  @override
  String get papersPrescription => 'Prescription';

  @override
  String papersSignedAt(Object when) {
    return 'Signed $when';
  }

  @override
  String get papersNotFound => 'This prescription was not found';

  @override
  String get papersCorrect => 'Correct it';

  @override
  String get papersDiagnosis => 'Diagnosis';

  @override
  String papersSuspected(Object name) {
    return '$name, suspected';
  }

  @override
  String get papersTests => 'Tests';

  @override
  String papersTestsIn(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tests, in $n months',
      one: 'Tests, in 1 month',
    );
    return '$_temp0';
  }

  @override
  String get papersAdvice => 'Advice';

  @override
  String get papersNext => 'Next visit';

  @override
  String get papersVersions => 'Versions';

  @override
  String papersVersion(Object n) {
    return 'Version $n';
  }

  @override
  String papersWas(Object text) {
    return 'Was $text';
  }

  @override
  String papersRegistration(Object no) {
    return 'Reg. no. $no';
  }

  @override
  String papersReplaces(Object n, Object when) {
    return 'Version $n. Replaces the one of $when.';
  }

  @override
  String get papersPaper => 'Paper';

  @override
  String get papersRoll => 'Small roll';

  @override
  String get papersLanguage => 'Language';

  @override
  String get papersLetterhead => 'Letterhead';

  @override
  String papersSignVersionSure(Object n, Object name) {
    return 'Sign version $n for $name?';
  }

  @override
  String papersTakenOff(Object name) {
    return '$name, taken off';
  }

  @override
  String papersSignVersion(Object n) {
    return 'Sign version $n';
  }

  @override
  String papersWrong(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'dose': 'Dose',
      'medicine': 'Medicine',
      'days': 'Days',
      'missing': 'Something missing',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String papersNewVersion(Object n) {
    return 'Version $n is signed';
  }

  @override
  String get papersAllSeeIt => 'The patient and the pharmacy see the new one';

  @override
  String get papersWhatWrong => 'What was wrong?';

  @override
  String get papersMedicines => 'Medicines';

  @override
  String get papersAdd => 'Add a medicine';

  @override
  String papersCallToo(Object name) {
    return 'Call $name, too.';
  }

  @override
  String papersPharmacyOpened(Object when) {
    return 'A pharmacy opened it, $when';
  }

  @override
  String get papersOff => 'Off';

  @override
  String get papersNew => 'New';

  @override
  String papersAllergic(Object allergy) {
    return '$allergy allergy';
  }

  @override
  String get papersLetters => 'Letters';

  @override
  String papersLetter(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'Sick note',
      'fit': 'Fitness certificate',
      'referral': 'Referral',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get papersBefore => 'Written before';

  @override
  String get papersNoLetters => 'None yet';

  @override
  String papersRestUntil(Object day) {
    return 'Rest until $day';
  }

  @override
  String get papersLetterSigned => 'Signed, sent to the printer';

  @override
  String get papersRestDays => 'Rest, days';

  @override
  String get papersDayLess => 'One day less';

  @override
  String get papersDayMore => 'One day more';

  @override
  String get papersFrom => 'From';

  @override
  String get papersBack => 'Back at work';

  @override
  String get papersTo => 'To';

  @override
  String papersReason(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'Reason',
      'fit': 'Fit for',
      'referral': 'Question',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String papersReasonHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sick': 'Under treatment, needs rest',
      'fit': 'Work, school or sport',
      'referral': 'Such as: please check the eyes',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get papersSummaryGoes => 'The summary goes with it';

  @override
  String get papersIllnessNotNamed => 'The illness is not named, unless the patient asks';

  @override
  String get papersSignPrint => 'Sign and print';

  @override
  String get papersCode => 'Code for the app of the patient';

  @override
  String get papersRead => 'Read and sign';

  @override
  String get papersNotSigned => 'Not signed yet';

  @override
  String get papersThePatient => 'the patient';

  @override
  String papersExamined(String name, String day) {
    return 'I examined $name on $day.';
  }

  @override
  String papersAdviseRest(int n, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'I advise rest for $n days, from $from to $to.',
      one: 'I advise rest on $from.',
    );
    return '$_temp0';
  }

  @override
  String papersMayReturn(String day) {
    return 'Work or school is fine from $day.';
  }

  @override
  String papersFitFor(String name) {
    return 'In my opinion $name is fit today for this:';
  }

  @override
  String papersToWhom(String to) {
    return 'To $to';
  }

  @override
  String papersPleaseSee(String name) {
    return 'Please see $name. My question:';
  }

  @override
  String get papersInDays => 'In how many days';

  @override
  String get papersOneEach => 'One on each line';

  @override
  String get papersAlso => 'Also on it';

  @override
  String get patientsTitle => 'Patients';

  @override
  String get patientsReports => 'Reports';

  @override
  String patientsReportsNew(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n new reports', one: '1 new report');
    return '$_temp0';
  }

  @override
  String get patientsNone => 'No patients yet';

  @override
  String get patientsNoneWhat => 'They show up here after the first visit.';

  @override
  String get patientsSearch => 'Name, phone or illness';

  @override
  String get patientsShow => 'Show';

  @override
  String get patientsAll => 'All';

  @override
  String patientsLateBack(Object n) {
    return 'Did not come back $n';
  }

  @override
  String get patientsNoMatch => 'No one found';

  @override
  String patientsShouldBe(Object day) {
    return 'Was due $day';
  }

  @override
  String patientsLast(Object day) {
    return 'Last here $day';
  }

  @override
  String get patientsShared => 'Home readings';

  @override
  String get patientsTakes => 'Takes now';

  @override
  String get patientsHappened => 'So far';

  @override
  String patientsLastVisits(Object n) {
    return 'Last $n visits';
  }

  @override
  String get patientsRecord => 'Patient';

  @override
  String patientsTold(Object name) {
    return '$name is told';
  }

  @override
  String get patientsMarkedRead => 'Marked as read';

  @override
  String get patientsNoReports => 'Every report is read';

  @override
  String patientsLabCalled(Object time) {
    return 'Lab called, $time';
  }

  @override
  String get patientsRead => 'Seen';

  @override
  String get patientsTell => 'Tell the patient';

  @override
  String get patientsThen => 'Then';

  @override
  String get patientsAllInRange => 'All in range';

  @override
  String patientsOff(Object n) {
    return '$n out of range';
  }

  @override
  String get patientsRound => 'Ward round';

  @override
  String get patientsBeds => 'patients';

  @override
  String get patientsSeen => 'seen';

  @override
  String get patientsLeaving => 'going home';

  @override
  String get patientsNoBeds => 'No one of yours is on a ward';

  @override
  String patientsBed(Object bed) {
    return 'Bed $bed';
  }

  @override
  String patientsDay(Object n) {
    return 'day $n';
  }

  @override
  String patientsWeek(Object n) {
    return 'week $n';
  }

  @override
  String get patientsOrders => 'Orders';

  @override
  String get patientsAddOrder => 'Add';

  @override
  String patientsSignOrders(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n orders', one: '1 order');
    return 'Sign $_temp0';
  }

  @override
  String get patientsOrdersSigned => 'The ward has it now';

  @override
  String get patientsHome => 'Send home';

  @override
  String get patientsSeenDone => 'Noted';

  @override
  String get patientsWasHere => 'Seen today';

  @override
  String get patientsNoted => 'Round noted';

  @override
  String patientsOpenLines(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n lines need you', one: '1 line needs you');
    return '$_temp0';
  }

  @override
  String patientsLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'operation': 'Operation',
      'stay': 'In hospital',
      'medicines': 'At home',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsNotWritten => 'Not written down';

  @override
  String get patientsTwoAnswers => '4 or 6 weeks?';

  @override
  String patientsWeeks(Object n) {
    return '$n weeks';
  }

  @override
  String get patientsFromOrder => 'From the order';

  @override
  String get patientsFromNote => 'From the theatre note';

  @override
  String get patientsAiDraft => 'Drafted by AI. You sign it.';

  @override
  String get patientsSignSummary => 'Sign';

  @override
  String patientsLinesLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n lines', one: '1 line');
    return 'Fill $_temp0 first';
  }

  @override
  String get patientsAfterHome => 'After home';

  @override
  String get patientsAfter3 => 'Asks about pain and fever';

  @override
  String get patientsAfter14 => 'Visit, 10:30 AM';

  @override
  String get patientsAfter42 => 'X-ray';

  @override
  String patientsBarSay(Object seen, Object all) {
    return '$seen of $all seen';
  }

  @override
  String get patientsAsk => 'Ask';

  @override
  String get patientsWrite => 'Write';

  @override
  String get patientsLetter => 'Letter';

  @override
  String get patientsGrowth => 'Growth';

  @override
  String get patientsStart => 'Start the visit';

  @override
  String patientsQueue(Object name) {
    return 'Put $name in the queue';
  }

  @override
  String patientsInQueue(Object time) {
    return 'In the queue, $time';
  }

  @override
  String get patientsAdd => 'Add a patient';

  @override
  String get patientsNew => 'New';

  @override
  String get patientsActNow => 'Do something now';

  @override
  String get patientsChild => 'Child';

  @override
  String patientsAnswersFor(Object relation, Object name) {
    return '$relation, answers for $name';
  }

  @override
  String patientsCall(Object name) {
    return 'Call $name';
  }

  @override
  String get patientsWeighedToday => 'Weighed today';

  @override
  String get patientsNotWeighed => 'Not weighed today';

  @override
  String get patientsDoseNeeds => 'A dose goes by the weight';

  @override
  String get patientsGrew => 'Weight, year by year';

  @override
  String patientsGrewSay(Object n) {
    return 'Weight over $n years';
  }

  @override
  String get patientsClinician => 'The ranges are samples. For a clinician to confirm.';

  @override
  String patientsVaccines(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Vaccines, $n given', one: 'Vaccines, 1 given');
    return '$_temp0';
  }

  @override
  String patientsGivenOn(Object day) {
    return 'Given $day';
  }

  @override
  String get patientsDue => 'Due';

  @override
  String get patientsVaccine => 'Give a vaccine';

  @override
  String get patientsNoVaccine => 'This vaccine is given already';

  @override
  String patientsNotDue(Object when) {
    return 'Not due yet: $when';
  }

  @override
  String get patientsBatch => 'Batch number';

  @override
  String get patientsBatchNeeded => 'Write the batch number';

  @override
  String get patientsWhere => 'Where';

  @override
  String patientsArm(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'left': 'Left arm',
      'right': 'Right arm',
      'thigh': 'Thigh',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsWell => 'Well today, no fever';

  @override
  String patientsParentYes(Object name) {
    return '$name says yes';
  }

  @override
  String get patientsGiven => 'Given';

  @override
  String patientsOnCard(Object vaccine) {
    return '$vaccine is on the card';
  }

  @override
  String get patientsNow => 'Now';

  @override
  String get patientsNothingNow => 'Nothing is open here';

  @override
  String get patientsAllValues => 'All values';

  @override
  String get patientsAmbulance => 'Ambulance';

  @override
  String get patientsWriteDone => 'Write what was done';

  @override
  String get patientsStays => 'It stays on Today until you write what was done';

  @override
  String patientsDid(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'sent': 'Sent to emergency',
      'again': 'New test today',
      'stopped': 'Stopped a medicine',
      'talked': 'Talked to the patient',
      'nobody': 'Nobody answered',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsClosed => 'Written down';

  @override
  String get patientsWhatDone => 'What was done';

  @override
  String get patientsWhichStopped => 'Which one stops?';

  @override
  String get patientsOneLine => 'One line';

  @override
  String patientsWhatTold(Object name) {
    return 'What you told $name';
  }

  @override
  String get patientsCloseAlert => 'Close it';

  @override
  String get patientsNoOrders => 'Nothing is ordered yet';

  @override
  String get patientsRoundNote => 'One line for today';

  @override
  String get patientsNothingNew => 'Nothing new';

  @override
  String get patientsWhyHold => 'Why hold it?';

  @override
  String get patientsWhyStop => 'Why stop it?';

  @override
  String get patientsHold => 'Hold for now';

  @override
  String get patientsStop => 'Stop it';

  @override
  String get patientsGoOn => 'Go on with it';

  @override
  String get patientsNewDose => 'Change the dose';

  @override
  String patientsDoseNow(Object dose) {
    return 'now $dose';
  }

  @override
  String patientsOrderWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'pressure': 'BP or pulse too low',
      'better': 'No longer needed',
      'reaction': 'A bad reaction',
      'theatre': 'Before the operation',
      'instead': 'Another medicine instead',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsNext => 'What comes next';

  @override
  String get patientsOtherWard => 'To another ward';

  @override
  String get patientsSecond => 'Ask another doctor';

  @override
  String get patientsOtherHospital => 'To another hospital';

  @override
  String get patientsAgainst => 'Leaves against advice';

  @override
  String get patientsDied => 'Has died';

  @override
  String get patientsQuestion => 'Your question';

  @override
  String patientsAskedDoctor(Object name) {
    return '$name has your question';
  }

  @override
  String patientsAskedNote(Object name, Object question) {
    return 'Asked $name: $question';
  }

  @override
  String patientsPaper(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'Going home',
      'refer': 'To another hospital',
      'against': 'Against advice',
      'died': 'After a death',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsPaperSigned(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'Signed, ready to go',
      'refer': 'Signed, ready to go',
      'other': 'Signed',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveNews(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'home': 'Goes home',
      'refer': 'Goes to another hospital',
      'against': 'Leaves against advice',
      'died': 'Has died',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'stitches': 'Stitches out',
      'frame': 'Walking frame',
      'found': 'What it was',
      'advice': 'What to do at home',
      'again': 'Comes back on',
      'where': 'Which hospital',
      'whyThere': 'Why there',
      'travel': 'How they go',
      'risk': 'Risks that you explained',
      'signer': 'Who signed',
      'hour': 'Time of death',
      'cause': 'Cause',
      'family': 'Who was told',
      'police': 'Police case',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'found': 'Such as chest infection, treated',
      'advice': 'Rest, and when to call',
      'where': 'Name and city',
      'whyThere': 'Such as needs heart surgery',
      'risk': 'In the words you used',
      'cause': 'As on the certificate',
      'family': 'Name and relation',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsLeaveAnswer(String a) {
    String _temp0 = intl.Intl.selectLogic(a, {
      'patient': 'The patient',
      'family': 'The family',
      'refused': 'Did not want to sign',
      'ambulance': 'Ambulance',
      'own': 'Own car',
      'yes': 'Yes',
      'no': 'No',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsWardChart => 'Ward chart';

  @override
  String patientsRunning(num n) {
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
  String get patientsOperations => 'Operations';

  @override
  String get patientsNoOperations => 'No operations today';

  @override
  String patientsOperationState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'consent': 'Not signed by the patient',
      'ready': 'Patient has signed',
      'now': 'In theatre',
      'note': 'Your note is missing',
      'done': 'Note written',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsAgreed => 'Written down. The ward sees it.';

  @override
  String get patientsHasAgreed => 'The patient has signed';

  @override
  String get patientsHasSigned => 'The patient has signed';

  @override
  String get patientsTalk => 'You talked about';

  @override
  String patientsTalkedOf(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'what': 'What is done',
      'risks': 'The risks',
      'instead': 'What else is possible',
      'questions': 'Their questions',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsNoteLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'did': 'What was done',
      'found': 'What was found',
      'blood': 'Blood lost',
      'plan': 'After it',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String patientsNoteHint(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'did': 'Such as appendix out, keyhole',
      'found': 'Such as inflamed, not burst',
      'blood': 'Such as 50 ml',
      'plan': 'Such as drink after 6 hours',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get patientsSignNote => 'Sign the note';

  @override
  String get patientsNoteSigned => 'The note is signed';

  @override
  String patientsNoteSignedAt(Object when) {
    return 'Signed $when';
  }

  @override
  String get patientsMetByPerson => 'The family is met by a person.';

  @override
  String patientsVisitFor(Object what) {
    return 'Visit, $what';
  }

  @override
  String get patientsVisitPlain => 'Visit';

  @override
  String patientsSeenBy(Object who, Object when) {
    return 'Seen by $who, $when';
  }

  @override
  String get patientsWasTold => 'The patient was told';

  @override
  String patientsFromDay(Object day) {
    return 'from $day';
  }

  @override
  String patientsNewReport(Object name) {
    return '$name, not seen yet';
  }

  @override
  String patientsInstead(Object dose) {
    return 'Instead of $dose';
  }

  @override
  String get patientsSignAll => 'Sign';

  @override
  String get patientsOffRound => 'Off the round';

  @override
  String get patientsNotOnRound => 'Not on your round';

  @override
  String patientsSignedBy(Object name, Object when) {
    return 'Signed by $name, $when';
  }

  @override
  String patientsSignFor(Object name) {
    return 'Sign for $name?';
  }

  @override
  String patientsEnds(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'died': 'All orders end now',
      'other': 'Orders end when they leave the bed',
    });
    return '$_temp0';
  }

  @override
  String get patientsComesOff => 'Comes off your round';

  @override
  String get pharmacyCounter => 'Counter';

  @override
  String get pharmacyWards => 'From the wards';

  @override
  String pharmacyWardsAsk(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n wards wait', one: '1 ward waits');
    return '$_temp0';
  }

  @override
  String get pharmacyScanRx => 'Scan a prescription';

  @override
  String get pharmacyNobody => 'No one is waiting';

  @override
  String pharmacyLines(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return '$_temp0';
  }

  @override
  String pharmacyMin(Object n) {
    return '$n min';
  }

  @override
  String get pharmacyGive => 'Give medicines';

  @override
  String pharmacyLineAct(String act) {
    String _temp0 = intl.Intl.selectLogic(act, {
      'part': 'Give a part',
      'home': 'Has it at home',
      'swap': 'Another brand',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String pharmacyLineActWhat(String act) {
    String _temp0 = intl.Intl.selectLogic(act, {
      'part': 'The rest stays open',
      'home': 'Not billed',
      'swap': 'The doctor says yes first',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyAskedDoctor => 'The doctor has the question';

  @override
  String get pharmacyPartNoted => 'The rest stays open';

  @override
  String get pharmacyGiven => 'Handed over';

  @override
  String pharmacySignedBy(Object doctor) {
    return 'Signed, $doctor';
  }

  @override
  String get pharmacyAtHome => 'At home already';

  @override
  String pharmacyOf(Object n, Object need) {
    return '$n of $need';
  }

  @override
  String get pharmacyScan => 'Scan';

  @override
  String get pharmacyToPay => 'To pay';

  @override
  String get pharmacyRegisterH1 => 'H1 register';

  @override
  String get pharmacyWritesItself => 'Writes itself';

  @override
  String get pharmacyClashes => 'Interactions not checked';

  @override
  String get pharmacyExplained => 'Explained how to take';

  @override
  String get pharmacyLabels => 'Labels are on';

  @override
  String get pharmacyGiveNow => 'Hand over';

  @override
  String pharmacyGivenTo(Object name) {
    return '$name has the medicines';
  }

  @override
  String get pharmacyHandOver => 'Hand over';

  @override
  String pharmacyLeft(Object n) {
    return '$n left to scan';
  }

  @override
  String get pharmacyRefills => 'Refills';

  @override
  String get pharmacyNoRefills => 'No requests';

  @override
  String pharmacyPackedTold(Object name) {
    return '$name can pick it up';
  }

  @override
  String pharmacyRefillSay(Object given, Object asks, Object allowed) {
    return '$given given, asks for $asks, $allowed allowed';
  }

  @override
  String get pharmacyGivenWord => 'given';

  @override
  String get pharmacyAsks => 'asks now';

  @override
  String get pharmacyAllowed => 'allowed';

  @override
  String pharmacyFits(Object day) {
    return 'Allowed until $day';
  }

  @override
  String get pharmacyUsedUp => 'The prescription is used up';

  @override
  String pharmacyRefillState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'packed': 'Packed, at the counter',
      'toDoctor': 'Waits for the doctor',
      'given': 'Handed over',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyPacked => 'It is packed';

  @override
  String get pharmacyAskDoctor => 'Ask the doctor';

  @override
  String get pharmacyThen => 'Then';

  @override
  String get pharmacyStock => 'Stock';

  @override
  String get pharmacyCount => 'Count a shelf';

  @override
  String get pharmacyNoStock => 'Nothing in stock yet';

  @override
  String get pharmacyShow => 'Show';

  @override
  String pharmacyLow(Object n) {
    return 'Low $n';
  }

  @override
  String pharmacyEnding(Object n) {
    return 'Expiring $n';
  }

  @override
  String get pharmacyAll => 'All';

  @override
  String get pharmacyAllGood => 'Nothing to do here';

  @override
  String pharmacyOrder(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n medicines', one: '1 medicine');
    return 'Order $_temp0';
  }

  @override
  String pharmacyOrdered(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n orders', one: '1 order');
    return '$_temp0 on the list';
  }

  @override
  String pharmacyOnItsWay(Object n) {
    return '$n on the way';
  }

  @override
  String pharmacyEnds(Object when) {
    return 'Ends $when';
  }

  @override
  String get pharmacyOut => 'Out of stock';

  @override
  String pharmacyHave(Object n) {
    return '$n left';
  }

  @override
  String get pharmacyDays => 'days';

  @override
  String get pharmacyMedicine => 'Medicine';

  @override
  String pharmacyHoldSure(Object batch) {
    return 'Take $batch off the shelf?';
  }

  @override
  String get pharmacyHoldWhat => 'It cannot be billed any more.';

  @override
  String get pharmacyHold => 'Take it off';

  @override
  String pharmacyIsHeld(Object batch) {
    return '$batch is off the shelf';
  }

  @override
  String pharmacyShelf(Object name) {
    return 'Shelf $name';
  }

  @override
  String get pharmacyOnShelf => 'on the shelf';

  @override
  String get pharmacyADay => 'a day';

  @override
  String get pharmacyHeldBack => 'Off the shelf';

  @override
  String get pharmacyOrderMonth => 'Order for a month';

  @override
  String get pharmacyWhyGap => 'Why is it different?';

  @override
  String pharmacyGapReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'broken': 'Broken strip',
      'unbilled': 'Given, not billed',
      'unknown': 'Not known',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyCounted => 'The shelf is counted';

  @override
  String pharmacyCountSay(Object n, Object all) {
    return '$n of $all counted';
  }

  @override
  String pharmacyBatchOn(Object batch, Object shelf) {
    return 'Batch $batch, shelf $shelf';
  }

  @override
  String get pharmacyHowMany => 'How many are there?';

  @override
  String get pharmacyInBook => 'in the book';

  @override
  String get pharmacyGap => 'gap';

  @override
  String get pharmacyChoose => 'Choose';

  @override
  String get pharmacyRegister => 'H1 register';

  @override
  String get pharmacyNoRegister => 'No lines yet';

  @override
  String get pharmacyNoGaps => 'No gaps';

  @override
  String pharmacyGaps(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n lines have gaps', one: '1 line has a gap');
    return '$_temp0';
  }

  @override
  String get pharmacyNo => 'No.';

  @override
  String get pharmacyDay => 'Day';

  @override
  String get pharmacyPatient => 'Patient';

  @override
  String get pharmacyDoctor => 'Doctor';

  @override
  String get pharmacyState => 'State';

  @override
  String get pharmacyWhole => 'Complete';

  @override
  String get pharmacyNoAddress => 'Address missing';

  @override
  String pharmacySentTo(Object ward) {
    return 'On its way to $ward';
  }

  @override
  String get pharmacyNoWards => 'No ward is waiting';

  @override
  String get pharmacyUrgent => 'Urgent';

  @override
  String get pharmacySend => 'Send it';

  @override
  String get pharmacySale => 'Sell without a prescription';

  @override
  String get pharmacySaleHint => 'Search';

  @override
  String get pharmacyNeedsRx => 'This needs a prescription';

  @override
  String get pharmacyNeedsRxWhat => 'It cannot be sold here.';

  @override
  String pharmacyEach(Object sum) {
    return '$sum each';
  }

  @override
  String get pharmacyFewer => 'One less';

  @override
  String get pharmacyMore => 'One more';

  @override
  String get pharmacyOnlySimple => 'Only what may be sold without a prescription.';

  @override
  String get pharmacyWalkIn => 'Counter sale';

  @override
  String get pharmacySold => 'Sold, the shelf is updated';

  @override
  String pharmacyTake(Object sum) {
    return 'Take $sum';
  }

  @override
  String get pharmacyPaper => 'Paper prescription';

  @override
  String get pharmacyRegNo => 'Registration number of the doctor';

  @override
  String get pharmacyRegNoNeeded => 'It stands on the paper';

  @override
  String get pharmacyOnPaper => 'On the paper';

  @override
  String get pharmacyAddMedicine => 'Add a medicine';

  @override
  String get pharmacySigned => 'Signed, with a date';

  @override
  String get pharmacySignedWhat => 'I looked at the paper itself.';

  @override
  String get pharmacyPaperHint => 'Name on the paper';

  @override
  String get pharmacyNotHere => 'Not on our shelf';

  @override
  String get pharmacyTimes => 'How it is taken';

  @override
  String get pharmacyTimesWhat => 'As the doctor wrote it';

  @override
  String get pharmacyHowManyWord => 'How many';

  @override
  String get pharmacyScanFirst => 'Scan what you give now';

  @override
  String pharmacyFrom(Object batch) {
    return '$batch';
  }

  @override
  String get pharmacyReturn => 'Take something back';

  @override
  String get pharmacyReturnHint => 'Name or number of the bill';

  @override
  String get pharmacyNoSale => 'No such sale in 7 days';

  @override
  String get pharmacySealed => 'Sealed, and not from the fridge';

  @override
  String get pharmacySealedWhat => 'It does not go on the shelf again.';

  @override
  String get pharmacyAddedLater => 'Added later by';

  @override
  String pharmacyLineWhole(Object no) {
    return 'Line $no is complete';
  }

  @override
  String pharmacyH1Kind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'antibiotic': 'Antibiotics',
      'controlled': 'Also controlled',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyAskAllergy => 'Ask about allergies';

  @override
  String get pharmacyShelfEmpty => 'No more on the shelf';

  @override
  String pharmacyBill(Object no) {
    return 'Bill $no';
  }

  @override
  String get pharmacyBills => 'Bills';

  @override
  String get pharmacyNoBills => 'No bills yet';

  @override
  String pharmacyBillLine(Object n, Object batch, Object when) {
    return '$n, batch $batch, ends $when';
  }

  @override
  String pharmacyLicence(Object no) {
    return 'Licence $no';
  }

  @override
  String get pharmacyPaid => 'Paid';

  @override
  String get pharmacyDoctorAddress => 'Address of the doctor';

  @override
  String get pharmacyDoctorAddressNeeded => 'The H1 register needs it';

  @override
  String get pharmacyCountAgain => 'Count again';

  @override
  String get pharmacyCountedWord => 'counted';

  @override
  String pharmacyCountGaps(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n differences saved',
      one: '1 difference saved',
      zero: 'Everything fits',
    );
    return '$_temp0';
  }

  @override
  String pharmacyCountLess(Object n) {
    return '$n less';
  }

  @override
  String pharmacyCountMore(Object n) {
    return '$n more';
  }

  @override
  String get pharmacyPackedShort => 'Packed';

  @override
  String pharmacyTakeFrom(Object n, Object batch) {
    return 'Take $n from batch $batch';
  }

  @override
  String get pharmacyToCounter => 'To the counter';

  @override
  String get pharmacySendPart => 'Send what is here';

  @override
  String pharmacyOrderedBy(Object doctor) {
    return 'Ordered by $doctor';
  }

  @override
  String get pharmacyBillsHint => 'Name, number or batch';

  @override
  String get setupTitle => 'Your clinic';

  @override
  String setupStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'you': 'You',
      'clinic': 'Clinic',
      'hours': 'Hours',
      'fee': 'Fee',
      'poster': 'Booking poster',
      'helper': 'Helper',
      'patients': 'Old patients',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get setupOpen => 'Open the clinic';

  @override
  String get setupStart => 'Start';

  @override
  String setupNext(Object step) {
    return 'Next: $step';
  }

  @override
  String setupDone(Object n, Object all) {
    return '$n of $all steps done';
  }

  @override
  String get setupReady => 'Ready for your first patient';

  @override
  String get setupFirstDay => 'See patients today';

  @override
  String setupMinutes(Object n) {
    return '$n min';
  }

  @override
  String get setupLater => 'Can wait';

  @override
  String get setupChecking => 'Registration check';

  @override
  String get setupCheckingWhat => 'Signing opens after it';

  @override
  String get setupYourName => 'Your name';

  @override
  String get setupYourNameHint => 'Dr. …';

  @override
  String get setupCouncil => 'Medical council';

  @override
  String get setupChoose => 'Choose';

  @override
  String get setupNumber => 'Registration number';

  @override
  String get setupPhoto => 'Photo of the certificate';

  @override
  String get setupPhotoWhat => 'Take it now';

  @override
  String get setupPhotoTaken => 'Taken';

  @override
  String get setupCallEmd => 'Call EMD';

  @override
  String get setupCallPretend => 'This sample makes no calls';

  @override
  String get setupSent => 'You sent it';

  @override
  String get setupFound => 'Number is in the register';

  @override
  String get setupMatches => 'Name matches';

  @override
  String get setupPerson => 'EMD looks at it';

  @override
  String get setupPersonWhen => 'Now, usually the same day';

  @override
  String get setupMaySign => 'You can sign';

  @override
  String get setupMeanwhile => 'Until then';

  @override
  String get setupQueue => 'Queue and bookings work';

  @override
  String get setupDrafts => 'Drafts work';

  @override
  String get setupSigning => 'Signing is locked';

  @override
  String get setupClinicName => 'Name of the clinic';

  @override
  String get setupCity => 'City';

  @override
  String get setupAddress => 'Address';

  @override
  String get setupPlaces => 'places a day';

  @override
  String setupPlacesSay(Object n) {
    return '$n places on an open day';
  }

  @override
  String get setupDays => 'Open on';

  @override
  String setupWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'Mon',
      'd2': 'Tue',
      'd3': 'Wed',
      'd4': 'Thu',
      'd5': 'Fri',
      'd6': 'Sat',
      'd7': 'Sun',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get setupMorning => 'Morning';

  @override
  String get setupEvening => 'Evening';

  @override
  String get setupClosed => 'Closed';

  @override
  String setupFromTo(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String get setupSetTimes => 'Open';

  @override
  String get setupOpensAt => 'Opens at';

  @override
  String get setupClosesAt => 'Closes at';

  @override
  String get setupVisitLength => 'One visit';

  @override
  String get setupWalkIns => 'Walk-ins';

  @override
  String get setupWalkInsWhat => 'After every 2 booked patients';

  @override
  String get setupFirstVisit => 'First visit, in rupees';

  @override
  String get setupAgainFree => 'Free follow-up';

  @override
  String get setupNever => 'Not free';

  @override
  String setupWithinDays(Object n) {
    return 'Within $n days';
  }

  @override
  String get setupLessDays => 'Fewer days';

  @override
  String get setupMoreDays => 'More days';

  @override
  String get setupUpi => 'UPI ID of the clinic';

  @override
  String get setupUpiHelp => 'You can add it later.';

  @override
  String get setupToYou => 'Goes straight to you';

  @override
  String get setupCashToo => 'Cash works too';

  @override
  String get setupHelperName => 'Name of the helper';

  @override
  String get setupHelperJob => 'Job';

  @override
  String get setupSeesQueue => 'Sees the queue';

  @override
  String get setupTakesFee => 'Takes the fee';

  @override
  String get setupNotesVitals => 'Notes vitals';

  @override
  String get setupNeverSigns => 'Never signs';

  @override
  String setupHelperCode(Object name) {
    return 'Code for $name to join';
  }

  @override
  String setupHelperScan(Object name) {
    return '$name scans this and is in.';
  }

  @override
  String get setupShareLink => 'Share link';

  @override
  String get setupLinkCopied => 'Booking link copied';

  @override
  String get setupQr => 'Code that opens the booking page';

  @override
  String setupDoctorReg(Object doctor, Object number) {
    return '$doctor, Reg. $number';
  }

  @override
  String get setupPosterLanguage => 'Language of the poster';

  @override
  String get setupPickFile => 'Pick a file';

  @override
  String get setupOneByOne => 'Add them one by one';

  @override
  String get setupImportTitle => 'Bring your patient list';

  @override
  String get setupOldSoftware => 'Old software';

  @override
  String get setupPhonebook => 'Phone book';

  @override
  String get setupRowsFound => 'rows found';

  @override
  String get setupGood => 'Name and phone';

  @override
  String get setupNoPhone => 'No phone number';

  @override
  String get setupTwice => 'Maybe twice';

  @override
  String get setupMayTell => 'These are patients of this clinic';

  @override
  String get setupMayTellWhat => 'They get a notice at their next visit.';

  @override
  String setupBring(Object n) {
    return 'Bring in $n patients';
  }

  @override
  String setupBrought(Object n) {
    return '$n patients are in';
  }

  @override
  String get setupDegree => 'Degrees';

  @override
  String get setupField => 'Speciality';

  @override
  String get setupFind => 'Search';

  @override
  String get setupOldPatient => 'Add a patient';

  @override
  String setupPersonIn(Object name) {
    return '$name is in the list';
  }

  @override
  String get setupOnNumber => 'On this number already';

  @override
  String setupTyped(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n added', one: '1 added');
    return '$_temp0';
  }

  @override
  String get setupSaveNext => 'Save, then the next';

  @override
  String get setupDropList => 'Drop the list here';

  @override
  String get setupNameFirst => 'The poster needs the name of the clinic.';

  @override
  String get setupHospital => 'New hospital';

  @override
  String get setupHospitalName => 'Name of the hospital';

  @override
  String get setupHospitalOpen => 'Open the hospital';

  @override
  String get setupGroup => 'Several branches';

  @override
  String get setupGroupName => 'Name of the group';

  @override
  String get setupGroupOpen => 'Go to the branches';

  @override
  String get setupWards => 'Wards';

  @override
  String setupWardOff(Object name) {
    return 'Leave out $name';
  }

  @override
  String get storeStock => 'Store';

  @override
  String storeBasket(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n to buy', zero: 'Nothing to buy');
    return '$_temp0';
  }

  @override
  String get storeNoItems => 'No things in the store yet';

  @override
  String get storeFind => 'Find an item';

  @override
  String get storeThing => 'Item';

  @override
  String get storeShelfWord => 'Shelf';

  @override
  String get storeLeft => 'Left';

  @override
  String get storeLasts => 'Lasts';

  @override
  String get storeDays => 'days';

  @override
  String storeComing(Object n) {
    return '$n on the way';
  }

  @override
  String storeHave(Object n, Object unit) {
    return '$n $unit';
  }

  @override
  String storeLastsSay(Object n) {
    return 'Lasts $n days';
  }

  @override
  String get storeGone => 'Take one off';

  @override
  String storeGoneWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {'broken': 'Broken', 'expired': 'Expired', 'lost': 'Lost', 'other': ''});
    return '$_temp0';
  }

  @override
  String storeWritten(Object name) {
    return '$name, written down';
  }

  @override
  String storeShelf(Object name) {
    return 'Shelf $name';
  }

  @override
  String get storeADay => 'a day';

  @override
  String get storeFrom => 'From';

  @override
  String get storePrice => 'Price';

  @override
  String get storeOnTheWay => 'On the way';

  @override
  String get storeUseFirst => 'Use first, ends';

  @override
  String get storeToBuy => 'To buy';

  @override
  String get storeNothingToBuy => 'Nothing to buy';

  @override
  String get storeBeforeTax => 'Before tax';

  @override
  String storeOverLimit(Object sum) {
    return 'Over $sum, the manager says yes';
  }

  @override
  String get storeAskManager => 'Ask the manager';

  @override
  String get storeSendOrder => 'Send the orders';

  @override
  String get storeManagerAsked => 'The manager has the question';

  @override
  String get storeSent => 'The orders are sent';

  @override
  String get storeOrders => 'Orders';

  @override
  String storeOrder(Object id) {
    return 'Order $id';
  }

  @override
  String get storeNoOrders => 'No orders yet';

  @override
  String get storeClash => 'The bill does not match';

  @override
  String storeStage(String stage) {
    String _temp0 = intl.Intl.selectLogic(stage, {
      'asked': 'Waits for the manager',
      'sent': 'On the way',
      'here': 'Here',
      'matched': 'To pay',
      'paid': 'Paid',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get storeOrdered => 'Ordered';

  @override
  String get storeCame => 'Came';

  @override
  String get storeBilled => 'On the bill';

  @override
  String storeMissing(Object n) {
    return '$n did not come';
  }

  @override
  String storeDearer(Object sum) {
    return '$sum dearer';
  }

  @override
  String get storeFits => 'All fits';

  @override
  String get storeHeld => 'Held back';

  @override
  String get storeCredit => 'Ask to correct the bill';

  @override
  String get storeCreditAsked => 'Asked, the rest will be paid';

  @override
  String get storeIsHere => 'It is here';

  @override
  String get storeGoodsIn => 'Goods in';

  @override
  String get storeOnShelf => 'On the shelf, the bill is checked';

  @override
  String get storeAsOrdered => 'As ordered';

  @override
  String storeWasOrdered(Object n) {
    return '$n were ordered';
  }

  @override
  String get storeBillPhoto => 'Picture of the bill';

  @override
  String get storeTakePhoto => 'Take it';

  @override
  String get storePutAway => 'Put it on the shelf';

  @override
  String get storeAsks => 'Requests';

  @override
  String get storeNoAsks => 'No ward is waiting';

  @override
  String storeUrgent(Object at) {
    return 'Urgent, $at';
  }

  @override
  String get storeSendAll => 'Send it';

  @override
  String get storeThen => 'Then';

  @override
  String storeOnItsWay(Object ward) {
    return 'On its way to $ward';
  }

  @override
  String storeLess(Object name) {
    return 'Less $name';
  }

  @override
  String storeMore(Object name) {
    return 'More $name';
  }

  @override
  String get storeDaysHead => 'Days';

  @override
  String storeSeeAll(Object n) {
    return 'See all $n';
  }

  @override
  String get storeNew => 'Add an item';

  @override
  String get storeName => 'Name of the item';

  @override
  String get storeTwice => 'It is in the store already';

  @override
  String get storeUnit => 'Counted in';

  @override
  String get storeUnitHint => 'Pieces, boxes, rolls';

  @override
  String get storeUsed => 'Used in a day';

  @override
  String get storePriceOne => 'Price of one, in rupees';

  @override
  String get storeNewSupplier => 'New supplier';

  @override
  String storeAdded(Object name) {
    return '$name is in the list';
  }

  @override
  String get storeCountIt => 'Count it';

  @override
  String get storeHowMany => 'How many came';

  @override
  String get storeBatch => 'Batch number';

  @override
  String get storeEnds => 'End date';

  @override
  String get storeEndsSoon => 'Ends in under 90 days. You can send it back.';

  @override
  String get storeNeverEnds => 'It has no end date';

  @override
  String get storeRefused => 'The answer was no';

  @override
  String storeLowSoon(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things last', one: '1 thing lasts');
    return '$_temp0 under a week';
  }

  @override
  String get visitsToday => 'Home visits';

  @override
  String get visitsOne => 'Home visit';

  @override
  String get visitsNone => 'No visits today';

  @override
  String get visitsSeeAsks => 'See requests';

  @override
  String get visitsAllDone => 'All homes done';

  @override
  String visitsSeen(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n homes today', one: '1 home today');
    return '$_temp0';
  }

  @override
  String get visitsAfterThat => 'After that';

  @override
  String get visitsDone => 'Done';

  @override
  String get visitsOpen => 'Open the visit';

  @override
  String visitsStep(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {'planned': 'I am on my way', 'onWay': 'I am here', 'other': ''});
    return '$_temp0';
  }

  @override
  String visitsState(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'planned': 'Not left yet',
      'onWay': 'On the way',
      'there': 'At the home',
      'done': 'Done',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String visitsDialSay(Object name, Object done, Object all) {
    return 'Next: $name. $done of $all homes done';
  }

  @override
  String visitsKm(Object km) {
    return '$km km';
  }

  @override
  String visitsWaySay(Object name, Object km, Object state) {
    return 'You to $name, $km. $state';
  }

  @override
  String get visitsYou => 'You';

  @override
  String get visitsGone => 'This visit is not here any more';

  @override
  String get visitsToDo => 'To do';

  @override
  String get visitsUsed => 'What I used';

  @override
  String get visitsLast => 'Last visit';

  @override
  String visitsOpensDoor(Object who) {
    return '$who, opens the door';
  }

  @override
  String get visitsDirections => 'Directions';

  @override
  String get visitsCall => 'Call';

  @override
  String get visitsUnsafe => 'Not safe';

  @override
  String get visitsLeaveFirst => 'Leave first';

  @override
  String get visitsCall112 => 'Call 112';

  @override
  String get visitsTellContact => 'Tell my contact';

  @override
  String get visitsTellTeam => 'Tell my team';

  @override
  String get visitsTellWhat => 'They get your name and this address.';

  @override
  String get visitsContactTold => 'Your contact was told';

  @override
  String get visitsTeamTold => 'Your team was told';

  @override
  String visitsTask(String work) {
    String _temp0 = intl.Intl.selectLogic(work, {
      'vitals': 'Vitals',
      'injection': 'Injection',
      'drip': 'Drip',
      'dressing': 'Dressing',
      'sample': 'Blood sample',
      'check': 'Doctor visit',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWhyNot => 'Why not?';

  @override
  String visitsReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'order': 'No order from a doctor',
      'refused': 'Patient said no',
      'unwell': 'Too unwell',
      'supplies': 'Something is missing',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsLeaveOut => 'Leave it out';

  @override
  String get visitsNoOrder => 'Needs an order from a doctor';

  @override
  String get visitsOffRange => 'Outside the usual range';

  @override
  String get visitsOffWhat => 'Stay until a doctor has answered.';

  @override
  String get visitsTellDoctor => 'Tell a doctor';

  @override
  String get visitsWhoTold => 'Who was told?';

  @override
  String visitsTold(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'doctor': 'A doctor',
      'ambulance': '112',
      'refused': 'Patient said no',
      'none': 'It can wait',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsSaid => 'What was said?';

  @override
  String get visitsAgain => 'Measure again';

  @override
  String visitsFirstValue(Object what) {
    return 'First $what';
  }

  @override
  String get visitsHow => 'How';

  @override
  String visitsHowHint(String work) {
    String _temp0 = intl.Intl.selectLogic(work, {'drip': '500 ml over 4 hours', 'other': 'Into the muscle, once'});
    return '$_temp0';
  }

  @override
  String visitsByPhone(Object name) {
    return 'By phone: $name';
  }

  @override
  String get visitsCallDoctor => 'Call the doctor';

  @override
  String visitsOrderedBy(Object name) {
    return 'Ordered by $name';
  }

  @override
  String visitsRightPerson(Object name, Object age) {
    return 'This is $name, $age';
  }

  @override
  String get visitsRightStrip => 'Name, strength and expiry match';

  @override
  String get visitsGiven => 'Given';

  @override
  String get visitsAskDoctor => 'Ask a doctor first';

  @override
  String get visitsAskDoctorWhat => 'It opens once a doctor has ordered it.';

  @override
  String get visitsStart => 'Write the visit';

  @override
  String get visitsFinish => 'Finish the visit';

  @override
  String visitsLeft(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n things left', one: '1 thing left');
    return '$_temp0';
  }

  @override
  String get visitsTheySee => 'They know you are coming, not where you are';

  @override
  String get visitsNotPossible => 'Visit not possible';

  @override
  String get visitsWhyNone => 'What happened?';

  @override
  String visitsMiss(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'away': 'Nobody at home',
      'refused': 'Visit not wanted',
      'address': 'Address not found',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String visitsFee(Object sum) {
    return 'Fee: $sum';
  }

  @override
  String visitsWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'Paid by UPI',
      'cash': 'Paid in cash',
      'later': 'Pays later',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsFinished => 'Visit finished';

  @override
  String get visitsAsks => 'Requests';

  @override
  String get visitsNoAsks => 'No requests now';

  @override
  String get visitsPaused => 'New requests are paused';

  @override
  String get visitsMoreAsks => 'More requests';

  @override
  String get visitsArea => 'Area and hours';

  @override
  String get visitsWhen => 'Today';

  @override
  String get visitsYouGet => 'You get';

  @override
  String get visitsNoOrderYet => 'No order from a doctor yet. Ask first.';

  @override
  String get visitsNameAfter => 'Name and address come after your yes.';

  @override
  String get visitsTake => 'Take it';

  @override
  String get visitsPass => 'Not for me';

  @override
  String visitsTaken(Object time) {
    return 'Added at $time';
  }

  @override
  String get visitsTaking => 'New requests';

  @override
  String get visitsKmAround => 'km around';

  @override
  String get visitsHowFar => 'How far you go';

  @override
  String get visitsDays => 'Days';

  @override
  String visitsWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'd1': 'Mon',
      'd2': 'Tue',
      'd3': 'Wed',
      'd4': 'Thu',
      'd5': 'Fri',
      'd6': 'Sat',
      'other': 'Sun',
    });
    return '$_temp0';
  }

  @override
  String get visitsHours => 'Hours';

  @override
  String visitsFromTo(Object from, Object to) {
    return '$from to $to';
  }

  @override
  String get visitsFeeEach => 'Fee';

  @override
  String get visitsFeeLess => 'Lower fee';

  @override
  String get visitsFeeMore => 'Higher fee';

  @override
  String get visitsFirst => 'First visit';

  @override
  String get visitsLastAt => 'Last visit';

  @override
  String get visitsHoursWrong => 'The last visit has to be later';

  @override
  String get visitsMoney => 'Earned';

  @override
  String get visitsNoMoney => 'Nothing earned yet';

  @override
  String get visitsThisMonth => 'This month';

  @override
  String visitsWeeksSay(Object sums) {
    return 'Week by week: $sums';
  }

  @override
  String get visitsFourWeeks => 'The last four weeks';

  @override
  String get visitsStillDue => 'Still due';

  @override
  String get visitsAsked => 'Reminded';

  @override
  String visitsDaysAgo(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n days ago', one: 'Yesterday', zero: 'Today');
    return '$_temp0';
  }

  @override
  String visitsReminded(Object name) {
    return '$name was reminded';
  }

  @override
  String get visitsBoard => 'Home visits';

  @override
  String get visitsWhoGoes => 'Who goes?';

  @override
  String visitsCount(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n homes left',
      one: '1 home left',
      zero: 'No homes left',
    );
    return '$_temp0';
  }

  @override
  String visitsGivenTo(Object name) {
    return '$name has it now';
  }

  @override
  String get visitsAllGiven => 'Every visit has somebody';

  @override
  String get visitsNobodyYet => 'Nobody yet';

  @override
  String get visitsGive => 'Give to';

  @override
  String visitsGiveSay(Object name) {
    return 'Give the visit of $name to somebody';
  }

  @override
  String get visitsTeam => 'On the road';

  @override
  String get visitsWound => 'How does the wound look?';

  @override
  String get visitsWoundDone => 'Dressing is done';

  @override
  String get visitsWoundSizeAsk => 'Size';

  @override
  String visitsWoundSize(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'smaller': 'Smaller',
      'same': 'Same size',
      'bigger': 'Bigger',
      'first': 'First time',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWoundLook => 'How it looks';

  @override
  String visitsWoundState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'clean': 'Clean and dry',
      'wet': 'Wet',
      'red': 'Red around it',
      'smells': 'Smells',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get visitsWoundWorse => 'Tell the doctor before you leave.';

  @override
  String get visitsWoundOwn => 'Anything else you see';

  @override
  String get visitsPicture => 'Picture of the wound';

  @override
  String get visitsPictureTaken => 'Picture taken.';

  @override
  String get visitsPictureSure => 'Does the patient say yes to a picture?';

  @override
  String get visitsPictureWhat => 'Only the wound, never the face. It stays in the record, not on your phone.';

  @override
  String get visitsPictureYes => 'They say yes';

  @override
  String get visitsPeople => 'My patients';

  @override
  String get visitsNoPeople => 'No patients yet';

  @override
  String get visitsAddPatient => 'Add a patient';

  @override
  String visitsNextAt(Object day, Object time) {
    return 'Next visit $day, $time';
  }

  @override
  String get visitsBefore => 'What was done';

  @override
  String get visitsNoneBefore => 'No visit yet';

  @override
  String get visitsPlan => 'Plan a visit';

  @override
  String get visitsWhy => 'What for?';

  @override
  String get visitsStreet => 'House and street';

  @override
  String get visitsAreaOf => 'Area';

  @override
  String get visitsAllergyAsk => 'Allergies, if any';

  @override
  String get visitsNeeded => 'Please fill this in';

  @override
  String get visitsTheyPaid => 'They paid';

  @override
  String visitsPaidNoted(Object name) {
    return '$name has paid';
  }

  @override
  String get visitsNew => 'Add a visit';

  @override
  String get visitsWhatFor => 'What for?';

  @override
  String get visitsOrderedWhat => 'The nurse asks for the paper at the door';

  @override
  String get visitsNeedsOrder => 'This needs the order of a doctor';

  @override
  String get visitsWhere => 'Where';

  @override
  String get visitsWhereNeeded => 'Write where to go';

  @override
  String get visitsNewWhen => 'Time today';

  @override
  String get visitsChooseTime => 'Choose';

  @override
  String get visitsWriteDown => 'Write it down';

  @override
  String get visitsWritten => 'It is on the board. Give it to somebody.';

  @override
  String get visitsWhoOrdered => 'Which doctor ordered it?';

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
  String get hoursShort => 'h';

  @override
  String get minutesShort => 'min';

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

  @override
  String get more => 'More';

  @override
  String roleName(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'doctor': 'Doctor',
      'clinicDoctor': 'Clinic doctor',
      'consultant': 'Hospital doctor',
      'homeDoctor': 'Home-visit doctor',
      'desk': 'Front desk',
      'hospitalDesk': 'Hospital reception',
      'owner': 'Owner',
      'hospitalOwner': 'Hospital owner',
      'waitingRoom': 'Waiting room',
      'nurse': 'Ward nurse',
      'clinicNurse': 'Clinic nurse',
      'ownNurse': 'Private nurse',
      'homeNurse': 'Home nurse',
      'lab': 'Lab',
      'pathologist': 'Pathologist',
      'scan': 'Scan room',
      'pharmacy': 'Pharmacy',
      'billing': 'Billing',
      'store': 'Store',
      'hospital': 'Hospital manager',
      'headOffice': 'Head office',
      'console': 'EMD console',
      'patientPages': 'Patient pages',
      'other': 'Sign in',
    });
    return '$_temp0';
  }

  @override
  String appName(String app) {
    String _temp0 = intl.Intl.selectLogic(app, {
      'owner': 'EMD Owner',
      'reception': 'EMD Reception',
      'doctor': 'EMD Doctor',
      'nurse': 'EMD Nurse',
      'other': 'EMD Clinic',
    });
    return '$_temp0';
  }

  @override
  String placeOfWork(String role) {
    String _temp0 = intl.Intl.selectLogic(role, {
      'doctor': 'My own practice',
      'clinicDoctor': 'Small clinic',
      'consultant': 'Hospital',
      'homeDoctor': 'At home',
      'ownNurse': 'On my own',
      'clinicNurse': 'Small clinic',
      'nurse': 'Hospital',
      'homeNurse': 'Home-care team',
      'desk': 'Clinic',
      'hospitalDesk': 'Hospital',
      'owner': 'Clinic',
      'hospitalOwner': 'Hospital',
      'headOffice': 'Several branches',
      'pathologist': 'Lab reports',
      'scan': 'Scans',
      'lab': 'Lab',
      'billing': 'Billing',
      'pharmacy': 'Pharmacy',
      'hospital': 'Hospital manager',
      'store': 'Store',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get send => 'Send';

  @override
  String get callVerb => 'Call';

  @override
  String get next => 'Next';

  @override
  String get continueOn => 'Continue';

  @override
  String get undo => 'Undo';

  @override
  String get saved => 'Saved';

  @override
  String get print => 'Print';

  @override
  String get printing => 'Sent to the printer';

  @override
  String get other => 'Other';

  @override
  String get search => 'Search';

  @override
  String get nothingHere => 'Nothing here yet';

  @override
  String get allDone => 'All done';

  @override
  String get allow => 'Allow';

  @override
  String get refuse => 'Say no';

  @override
  String get remind => 'Remind';

  @override
  String bedState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'taken': 'In use',
      'free': 'Free',
      'cleaning': 'Being cleaned',
      'held': 'Held',
      'leaving': 'Leaving',
      'bad': 'Needs a person',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get reasonWhy => 'Why';

  @override
  String get reasonOwn => 'In your words';

  @override
  String get vitalPressure => 'BP';

  @override
  String get vitalSlip => 'Is that right? Type it again.';

  @override
  String get vitalOff => 'Outside the usual range';

  @override
  String get vitalOverAge => 'Past the limit for this age';

  @override
  String vitalName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'oxygen': 'Oxygen',
      'pulse': 'Pulse',
      'breaths': 'Breaths a minute',
      'heat': 'Temperature',
      'upper': 'Upper BP',
      'lower': 'Lower BP',
      'sugar': 'Sugar',
      'weight': 'Weight',
      'height': 'Height',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get lineAmount => 'How much each time';

  @override
  String get lineAmountNeeded => 'Enter a number, such as 1 or 0.5';

  @override
  String get lineAnythingElse => 'Anything else';

  @override
  String get lineDays => 'For how many days';

  @override
  String get lineDaysNeeded => 'Enter for how long';

  @override
  String get lineFood => 'Food';

  @override
  String get lineGoesOn => 'Goes on without an end';

  @override
  String get lineGoesOnNote => 'Until you stop it';

  @override
  String get lineMedicine => 'Medicine';

  @override
  String get lineNameNeeded => 'Enter the name';

  @override
  String get lineStrength => 'Strength';

  @override
  String get lineStrengthHint => 'Such as 500 mg';

  @override
  String get lineStrengthNeeded => 'Enter the strength';

  @override
  String get lineTimesNeeded => 'Choose when, or write it under Anything else';

  @override
  String get lineUnit => 'Of what';

  @override
  String get lineUnitHint => 'Tablet, ml, drops';

  @override
  String get lineUnitNeeded => 'Choose tablet, ml or another';

  @override
  String get lineWhen => 'When';

  @override
  String get allergyNeeded => 'Enter a medicine, or choose None known';

  @override
  String allergyAsk(Object name) {
    return 'Is $name allergic to a medicine?';
  }

  @override
  String get allergyMoreThanOne => 'More than one? Put a comma between them.';

  @override
  String get allergyNoneKnown => 'None known';

  @override
  String get lineRemove => 'Remove';

  @override
  String allergyRemove(Object names) {
    return 'Remove the allergy to $names?';
  }

  @override
  String get change => 'Change';

  @override
  String get open => 'Open';

  @override
  String forMinutes(Object n) {
    return '$n min';
  }

  @override
  String relation(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'mother': 'mother', 'father': 'father', 'other': 'relative'});
    return '$_temp0';
  }

  @override
  String reportRange(Object lo, Object hi) {
    return '$lo to $hi';
  }

  @override
  String get personName => 'Name';

  @override
  String get personNameNeeded => 'Write the name';

  @override
  String get personPhone => 'Phone number';

  @override
  String get personPhoneNeeded => '10 digits are needed';

  @override
  String get personAge => 'Age';

  @override
  String get personAgeNeeded => 'Write the age in years';

  @override
  String get personSex => 'Sex';

  @override
  String personSexOf(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'female': 'Female', 'male': 'Male', 'other': 'Other'});
    return '$_temp0';
  }

  @override
  String get personSexNeeded => 'Choose one';

  @override
  String get personGuardian => 'Mother, father or guardian';

  @override
  String get personGuardianNeeded => 'A child needs a grown-up';

  @override
  String get notices => 'Notices';

  @override
  String noticesNew(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n new notices', one: '1 new notice');
    return '$_temp0';
  }

  @override
  String vitalRange(Object lo, Object hi) {
    return 'Usual range: $lo to $hi';
  }

  @override
  String orderKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'medicine': 'Medicine',
      'drip': 'Drip',
      'test': 'Test',
      'care': 'Care',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String orderWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'mouth': 'By mouth',
      'drip': 'Into the drip',
      'injection': 'Injection',
      'nebuliser': 'Nebuliser',
      'skin': 'On the skin',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String orderNeeded(Object why) {
    return 'only for: $why';
  }

  @override
  String orderPerDay(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n times a day', one: 'once a day');
    return '$_temp0';
  }

  @override
  String orderHeld(Object why) {
    return 'Held: $why';
  }

  @override
  String orderStopped(Object why) {
    return 'Stopped: $why';
  }

  @override
  String get orderByPhone => 'By phone';

  @override
  String get orderNotSigned => 'Not signed';

  @override
  String get orderPhoneTitle => 'Order by phone';

  @override
  String get orderNew => 'New order';

  @override
  String orderBed(Object no) {
    return 'Bed $no';
  }

  @override
  String get orderWriteDown => 'Write it down';

  @override
  String get orderAdd => 'Add the order';

  @override
  String get orderWhat => 'What';

  @override
  String orderWhatHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'medicine': 'Such as Paracetamol',
      'drip': 'Such as normal saline',
      'test': 'Such as chest X-ray',
      'care': 'Such as dressing',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get orderWhen => 'When';

  @override
  String orderWhenHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'test': 'Today', 'other': 'Every morning'});
    return '$_temp0';
  }

  @override
  String orderTwice(Object name) {
    return '$name is ordered already';
  }

  @override
  String get orderAddAnyway => 'Add it as well';

  @override
  String orderAllergyHit(Object allergy) {
    return '$allergy allergy: this belongs to it';
  }

  @override
  String get orderAskAllergy => 'Ask now';

  @override
  String orderNotOnList(Object names) {
    return 'Not checked: $names';
  }

  @override
  String get orderNotByPhone => 'This cannot be ordered by phone.';

  @override
  String get orderWhyAnyway => 'Why give it anyway?';

  @override
  String get orderWhyAnywayHint => 'The ward reads this';

  @override
  String orderInSpite(Object why) {
    return 'Given all the same: $why';
  }

  @override
  String get orderDose => 'Dose';

  @override
  String get orderRate => 'How fast, ml/h';

  @override
  String get orderWayAsk => 'Which way';

  @override
  String get orderOften => 'How often';

  @override
  String get orderOnce => 'Once';

  @override
  String get orderIfNeeded => 'Only when needed';

  @override
  String get orderNeededFor => 'When is it needed?';

  @override
  String get orderNeededHint => 'Such as pain';

  @override
  String get orderDays => 'For how many days';

  @override
  String get orderDaysHint => 'Empty: until it is stopped';

  @override
  String get orderWhoSaid => 'Who said it';

  @override
  String get orderReadBack => 'I read it back and they said yes';

  @override
  String get admitTitle => 'Needs a bed';

  @override
  String get admitMove => 'To another ward';

  @override
  String get admitAsk => 'Ask for the bed';

  @override
  String get admitAsked => 'The front desk has it';

  @override
  String get admitWard => 'Which ward';

  @override
  String get admitWhy => 'Why';

  @override
  String get admitNow => 'Right now';

  @override
  String get admitOxygen => 'Needs oxygen';

  @override
  String get chart => 'Chart';

  @override
  String chartPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'results': 'Results',
      'medicines': 'Medicines',
      'fluids': 'Fluids',
      'notes': 'Notes',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chartNoResults => 'No results yet';

  @override
  String get chartNoDoses => 'Nothing was given yet';

  @override
  String get chartNoNotes => 'No notes yet';

  @override
  String chartDose(String end) {
    String _temp0 = intl.Intl.selectLogic(end, {
      'open': 'Due',
      'given': 'Given',
      'held': 'Held',
      'refused': 'Refused',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get chartAddNote => 'Add a note';

  @override
  String get chartNote => 'Note';

  @override
  String get checkShift => 'Check of the shift';

  @override
  String get checkNoPain => 'No pain';

  @override
  String checkFall(String q) {
    String _temp0 = intl.Intl.selectLogic(q, {
      'fell': 'Fell this year',
      'walks': 'Needs help to walk',
      'confused': 'Confused',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String checkPain(Object n) {
    return 'Pain $n of 10';
  }

  @override
  String checkSore(Object where) {
    return 'Sore skin: $where';
  }

  @override
  String get chartNoteHint => 'What is new?';

  @override
  String get fluidsToday => 'Today, in minus out';

  @override
  String get fluidsIn => 'In';

  @override
  String get fluidsOut => 'Out';

  @override
  String get fluidsAdd => 'Add to the chart';

  @override
  String fluidKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'drink': 'Drink',
      'drip': 'Drip',
      'urine': 'Urine',
      'vomit': 'Vomit',
      'drain': 'Drain',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get onCallTonight => 'On call tonight';

  @override
  String onCallRings(Object name) {
    return 'Calling $name';
  }

  @override
  String get operationNew => 'Plan an operation';

  @override
  String get operationMove => 'Another time';

  @override
  String get operationWho => 'Who';

  @override
  String get operationWhoHint => 'Somebody on the ward';

  @override
  String get operationWhat => 'Operation';

  @override
  String get operationWhatHint => 'Such as hernia, left side';

  @override
  String get operationLong => 'How long';

  @override
  String get operationWhen => 'When';

  @override
  String get operationWhenHint => 'Choose a time';

  @override
  String get operationPast => 'This time is over';

  @override
  String operationTaken(Object what, Object time) {
    return '$what needs the room at $time';
  }

  @override
  String get operationRoomAsk => 'Room';

  @override
  String operationRoom(Object n) {
    return 'Room $n';
  }

  @override
  String get operationCancel => 'Cancel it';

  @override
  String get operationCancelAsk => 'Why is it cancelled?';

  @override
  String operationCancelWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'ill': 'Patient has a fever',
      'no': 'Patient says no',
      'room': 'No room or team',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get operationCancelled => 'Cancelled. The ward knows.';

  @override
  String get wentWrong => 'Something went wrong';

  @override
  String incidentKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'fall': 'A fall',
      'medicine': 'Wrong medicine',
      'needle': 'Needle injury',
      'device': 'A machine',
      'other': 'Something else',
    });
    return '$_temp0';
  }

  @override
  String incidentHurt(String hurt) {
    String _temp0 = intl.Intl.selectLogic(hurt, {'no': 'Nobody', 'little': 'A little', 'badly': 'Badly', 'other': ''});
    return '$_temp0';
  }

  @override
  String shiftName(String shift) {
    String _temp0 = intl.Intl.selectLogic(shift, {
      'morning': 'Morning',
      'evening': 'Evening',
      'night': 'Night',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get rupeesWord => 'Rupees';

  @override
  String get spendAdd => 'Add an expense';

  @override
  String get spendFromDrawer => 'Paid from the drawer';

  @override
  String get spendWhat => 'For what';

  @override
  String spentOn(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {
      'pay': 'Pay of the staff',
      'supplies': 'Medicines, supplies',
      'rent': 'Rent',
      'power': 'Electricity',
      'repair': 'Repair',
      'small': 'Small things',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get whoPhone => 'Phone number';

  @override
  String get whoIsIt => 'Who is it?';

  @override
  String get whoNeverHere => 'First time here';

  @override
  String whoLastHere(Object day) {
    return 'Last here $day';
  }

  @override
  String get whoNew => 'New person';

  @override
  String get whoScanAbha => 'Scan ABHA';

  @override
  String get whoTwice => 'Maybe twice in the list';

  @override
  String whoTwiceWhat(Object name) {
    return '$name, same age, other phone';
  }

  @override
  String get whoCompare => 'Compare';

  @override
  String get whoSame => 'The same person?';

  @override
  String get whoAskMerge => 'Ask the doctor to join them';

  @override
  String get whoMergeAsked => 'The doctor will decide';

  @override
  String get whoTwoPeople => 'Two people';

  @override
  String get whoName => 'Name';

  @override
  String get whoAge => 'Age';

  @override
  String get whoFile => 'File';

  @override
  String payWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI',
      'cash': 'Cash',
      'card': 'Card',
      'bank': 'Bank',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get payHow => 'Paid by';

  @override
  String payQr(Object sum) {
    return 'UPI code for $sum';
  }

  @override
  String get payGiven => 'Given';

  @override
  String get payChange => 'Give back';

  @override
  String get payWayWhat => 'Turns to paid when the bank confirms.';

  @override
  String payHave(Object sum) {
    return 'I have $sum';
  }

  @override
  String get payPretend => 'Pretend it is paid';

  @override
  String get discount => 'Discount';

  @override
  String get discountNone => 'None';

  @override
  String get discountOwner => 'The owner says yes first';

  @override
  String discountOf(Object n) {
    return 'Discount, $n%';
  }

  @override
  String get backTitle => 'Give money back';

  @override
  String get backAsked => 'The owner has the question';

  @override
  String get pricePick => 'Price list';

  @override
  String get pricePickHint => 'Test, visit or care';

  @override
  String get pricePickNone => 'Not on the price list';

  @override
  String get backHow => 'How much';

  @override
  String backPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'all': 'All', 'half': 'Half', 'other': 'Other'});
    return '$_temp0';
  }

  @override
  String backTooMuch(Object sum) {
    return 'Only $sum was paid';
  }

  @override
  String backReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'notSeen': 'Did not see the doctor',
      'twice': 'Paid twice',
      'wrong': 'Wrong amount',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String get backAsk => 'Ask the owner';

  @override
  String get backOwner => 'The owner says yes first';

  @override
  String get backWaits => 'Waits for the owner';

  @override
  String get backWent => 'Went back';

  @override
  String discountWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'poor': 'Cannot pay all of it',
      'staff': 'Works here',
      'often': 'Comes often',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get tillEnd => 'Day end';

  @override
  String get tillOpenAgain => 'Open it again';

  @override
  String get tillClosed => 'The day is closed';

  @override
  String get tillTaken => 'Collected';

  @override
  String get tillToClear => 'To clear';

  @override
  String get tillDrawer => 'Cash in the drawer';

  @override
  String get tillCountFirst => 'Count it';

  @override
  String get tillRight => 'Right';

  @override
  String tillList(Object sum) {
    return 'The list says $sum';
  }

  @override
  String tillGap(Object sum, String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'more': 'too much', 'less': 'short', 'other': ''});
    return '$sum $_temp0';
  }

  @override
  String get tillWhyGap => 'Why?';

  @override
  String tillGapReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'change': 'Wrong change',
      'expense': 'Tea or supplies',
      'unknown': 'Not known',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String tillLoose(Object sum) {
    return 'UPI $sum';
  }

  @override
  String get tillNoBill => 'Belongs to no bill';

  @override
  String tillLooseWhat(Object time, Object name) {
    return '$time, the name ends in $name';
  }

  @override
  String get tillClose => 'Close the day';

  @override
  String tillItIs(Object sum) {
    return 'It is $sum';
  }

  @override
  String get tillNoFit => 'No open bill has this sum';

  @override
  String tillLinked(Object name) {
    return 'It belongs to $name now';
  }

  @override
  String get tillDue => 'Still due';

  @override
  String get tillPassOn => 'Hand over the drawer';

  @override
  String get tillPassTo => 'Who takes over';

  @override
  String get tillPassBoth => 'We both counted it';

  @override
  String tillPassed(Object name) {
    return '$name has the drawer now';
  }

  @override
  String tillPassLast(Object name, Object time, Object sum) {
    return '$name took it at $time with $sum';
  }

  @override
  String get operationBy => 'Who operates';

  @override
  String get fileChoose => 'Choose a file';

  @override
  String fileKinds(String kinds, int mb) {
    return '$kinds, up to $mb MB';
  }

  @override
  String fileSending(int n) {
    return '$n% sent';
  }

  @override
  String get fileAdded => 'Added';

  @override
  String get fileOffline => 'Not sent. No internet.';

  @override
  String get fileFault => 'Not sent. That did not work.';

  @override
  String fileWrongKind(String kinds) {
    return 'Only $kinds';
  }

  @override
  String fileTooLarge(int mb) {
    return 'Larger than $mb MB';
  }

  @override
  String fileTakeOut(String name) {
    return 'Take out $name';
  }

  @override
  String get fileOneOnly => 'One file at a time';

  @override
  String get passkeyTitle => 'Is it you?';

  @override
  String get passkeyUse => 'Use the passkey';

  @override
  String logWhere(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {'computer': 'Computer', 'other': 'Phone'});
    return '$_temp0';
  }

  @override
  String logSaid(String yes, Object what) {
    String _temp0 = intl.Intl.selectLogic(yes, {'yes': 'Said yes', 'other': 'Said no'});
    return '$_temp0, $what';
  }

  @override
  String logPrice(Object name, Object price) {
    return 'New price, $name, $price';
  }

  @override
  String logPriceOff(Object name) {
    return '$name is off the price list';
  }

  @override
  String logRemoved(Object name) {
    return 'Removed $name';
  }

  @override
  String logInvited(Object name) {
    return 'Invited $name';
  }

  @override
  String logHeld(Object name) {
    return 'Stopped the sign-in of $name';
  }

  @override
  String logLetIn(Object name) {
    return 'Let $name sign in again';
  }

  @override
  String logJob(Object name, Object job) {
    return '$name, new job, $job';
  }

  @override
  String logHours(Object name) {
    return 'New hours for $name';
  }

  @override
  String logRights(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n rights', one: '1 right');
    return '$_temp0 changed';
  }

  @override
  String get logExport => 'Asked for all data as files';

  @override
  String get logLookEnded => 'Ended the look of EMD';

  @override
  String logMachineOff(Object name) {
    return '$name is out of use';
  }

  @override
  String logMachineOn(Object name) {
    return '$name is in use again';
  }

  @override
  String logMachineCheck(Object name, Object result, Object by) {
    return '$name, $result, $by';
  }

  @override
  String logOrder(Object sum, Object from) {
    return 'Ordered for $sum, $from';
  }

  @override
  String get wardAdd => 'Add a ward';

  @override
  String get wardWhich => 'Where are the new beds?';

  @override
  String get wardNew => 'New ward';

  @override
  String get wardName => 'Name of the ward';

  @override
  String get wardTwice => 'This ward is there already';

  @override
  String get wardBeds => 'Beds';

  @override
  String get wardLess => 'Fewer beds';

  @override
  String get wardMore => 'More beds';

  @override
  String get wardFirst => 'Number of the first bed';

  @override
  String wardTaken(Object no) {
    return 'Bed $no is there already';
  }

  @override
  String wardRange(num n, Object from, Object to) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n beds', one: '1 bed');
    return '$_temp0, $from to $to';
  }

  @override
  String wardAdded(Object name, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n beds', one: '1 bed');
    return '$name, $_temp0 more';
  }

  @override
  String logWard(num n, Object name) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n new beds', one: '1 new bed');
    return '$_temp0 in $name';
  }

  @override
  String logRule(Object rule, Object value) {
    return '$rule: asked for $value';
  }

  @override
  String logSite(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {'yes': 'Web page on', 'other': 'Web page off'});
    return '$_temp0';
  }

  @override
  String logDaysOff(Object name) {
    return 'Days off for $name';
  }

  @override
  String notSent(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n things wait for the internet',
      one: '1 thing waits for the internet',
    );
    return '$_temp0';
  }

  @override
  String get sentAll => 'Everything is sent';

  @override
  String get payNeedsInternet => 'UPI and card need the internet';

  @override
  String reportNotAnswered(Object name, Object value) {
    return '$name $value, not answered yet';
  }

  @override
  String get reportAnswer => 'Act';

  @override
  String get personKnown => 'Same person, or family?';

  @override
  String get personElse => 'Somebody else';

  @override
  String get seenToday => 'Seen today';

  @override
  String get checkNotKnown => 'Name not known, not checked';

  @override
  String get checkInside => 'What is inside?';

  @override
  String get checkInsideHint => 'amoxicillin';

  @override
  String checkTooMuch(Object day, Object most) {
    return '$day a day, the most is $most';
  }

  @override
  String checkPerKg(Object day) {
    return '$day for each kg a day';
  }

  @override
  String checkPerKgMost(Object day, Object most) {
    return '$day for each kg a day, the most is $most';
  }

  @override
  String get checkHigh => 'Too much in a day';

  @override
  String checkHighAsk(Object medicine) {
    return 'Why this much $medicine?';
  }

  @override
  String checkHighWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'short': 'For a few days only',
      'specialist': 'A specialist asked for it',
      'other': 'Took it before without harm',
    });
    return '$_temp0';
  }

  @override
  String get checkGive => 'Give it all the same';

  @override
  String get checkDayDose => 'Highest dose in a day';

  @override
  String checkInsideOf(Object name) {
    return 'What is inside $name?';
  }

  @override
  String get checkIt => 'Check it';

  @override
  String get checkGoOn => 'Go on, not checked';

  @override
  String checkTwice(Object name) {
    return '$name is on it twice';
  }

  @override
  String get checkKeepBoth => 'Keep both';

  @override
  String get checkNot => 'Not checked';

  @override
  String get checkClashes => 'clashes between medicines';

  @override
  String checkDoseOf(Object names) {
    return 'dose of $names';
  }

  @override
  String get orderUnit => 'Unit';

  @override
  String orderUnitName(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'units': 'units', 'puffs': 'puffs', 'other': '$unit'});
    return '$_temp0';
  }

  @override
  String get orderTakeBack => 'Take it back';
}
