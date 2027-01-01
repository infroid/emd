import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_words_en.dart';
import 'app_words_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppWords
/// returned by `AppWords.of(context)`.
///
/// Applications need to include `AppWords.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_words.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppWords.localizationsDelegates,
///   supportedLocales: AppWords.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppWords.supportedLocales
/// property.
abstract class AppWords {
  AppWords(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppWords of(BuildContext context) {
    return Localizations.of<AppWords>(context, AppWords)!;
  }

  static const LocalizationsDelegate<AppWords> delegate = _AppWordsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('hi')];

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @slow.
  ///
  /// In en, this message translates to:
  /// **'Slow connection'**
  String get slow;

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet and try again.'**
  String get offlineBody;

  /// No description provided for @faultTitle.
  ///
  /// In en, this message translates to:
  /// **'That did not work'**
  String get faultTitle;

  /// No description provided for @loadFault.
  ///
  /// In en, this message translates to:
  /// **'This did not load'**
  String get loadFault;

  /// No description provided for @faultBody.
  ///
  /// In en, this message translates to:
  /// **'The fault is on our side. Please try again.'**
  String get faultBody;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @hour.
  ///
  /// In en, this message translates to:
  /// **'Hour'**
  String get hour;

  /// No description provided for @minute.
  ///
  /// In en, this message translates to:
  /// **'Minute'**
  String get minute;

  /// No description provided for @halfOfDay.
  ///
  /// In en, this message translates to:
  /// **'Morning or afternoon'**
  String get halfOfDay;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @sessionEnded.
  ///
  /// In en, this message translates to:
  /// **'You are signed out. Sign in again.'**
  String get sessionEnded;

  /// No description provided for @tab.
  ///
  /// In en, this message translates to:
  /// **'{id, select, owToday{Today} owHouse{Hospital} fdMore{More} hvToday{Visits} hvAsk{Requests} hvPeople{Patients} hvMoney{Earned} dxToday{Today} dxInbox{Follow-ups} dxPatients{Patients} dxRound{Round} owDay{Clinic} owApprove{Yes or no} owStaff{People} owClinic{Clinic} fdToday{Queue} fdWeek{Bookings} fdCalls{Calls} fdClose{Day end} nuWard{Ward} nuRound{Medicines} nuTheatre{Theatre} nuHandover{Handover} nuQueue{Queue} nuAsk{Supplies} lbSamples{Samples} lbRound{Collect} lbMachines{Machines} lbVerify{To sign} lbScans{Scans} lbFormF{Register} pmQueue{Counter} pmRefills{Refills} pmStock{Stock} pmRegister{Registers} blBills{Bills} blStays{Stays} blClaims{Claims} blDay{Day end} skStock{Stock} skOrders{Orders} skAsks{Requests} mgHome{Today} mgBeds{Beds} mgDuty{Duty} mgMachines{Machines} chBoard{Branches} chRules{Rules} chItems{Items} emHome{Inbox} emClinics{Clinics} stMe{Me} other{}}'**
  String tab(String id);

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get noInternet;

  /// No description provided for @noInternetSince.
  ///
  /// In en, this message translates to:
  /// **'No internet, updated {at}'**
  String noInternetSince(String at);

  /// No description provided for @mayBeOld.
  ///
  /// In en, this message translates to:
  /// **'Some of this may be old'**
  String get mayBeOld;

  /// No description provided for @mayBeOldSince.
  ///
  /// In en, this message translates to:
  /// **'Some of this is from {at}'**
  String mayBeOldSince(String at);

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get refresh;

  /// No description provided for @needsInternet.
  ///
  /// In en, this message translates to:
  /// **'This page needs the internet'**
  String get needsInternet;

  /// No description provided for @needsInternetToo.
  ///
  /// In en, this message translates to:
  /// **'This needs the internet'**
  String get needsInternetToo;

  /// No description provided for @notLoaded.
  ///
  /// In en, this message translates to:
  /// **'Not loaded'**
  String get notLoaded;

  /// No description provided for @tableRange.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to} of {of}'**
  String tableRange(int from, int to, int of);

  /// No description provided for @tableAll.
  ///
  /// In en, this message translates to:
  /// **'All {n} shown'**
  String tableAll(int n);

  /// No description provided for @tableBefore.
  ///
  /// In en, this message translates to:
  /// **'Page before'**
  String get tableBefore;

  /// No description provided for @tableNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get tableNext;

  /// No description provided for @tableSort.
  ///
  /// In en, this message translates to:
  /// **'Sort by {column}'**
  String tableSort(String column);

  /// No description provided for @tableUp.
  ///
  /// In en, this message translates to:
  /// **'{column}, sorted up'**
  String tableUp(String column);

  /// No description provided for @tableDown.
  ///
  /// In en, this message translates to:
  /// **'{column}, sorted down'**
  String tableDown(String column);

  /// No description provided for @billingBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get billingBills;

  /// No description provided for @billingBill.
  ///
  /// In en, this message translates to:
  /// **'Bill {no}'**
  String billingBill(Object no);

  /// No description provided for @billingIn.
  ///
  /// In en, this message translates to:
  /// **'taken today'**
  String get billingIn;

  /// No description provided for @billingDue.
  ///
  /// In en, this message translates to:
  /// **'still due'**
  String get billingDue;

  /// No description provided for @billingNone.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get billingNone;

  /// No description provided for @billingAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Everybody has paid'**
  String get billingAllPaid;

  /// No description provided for @billingPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billingPaid;

  /// No description provided for @billingStillDue.
  ///
  /// In en, this message translates to:
  /// **'still due'**
  String get billingStillDue;

  /// No description provided for @billingTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get billingTotal;

  /// No description provided for @billingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print the receipt'**
  String get billingReceipt;

  /// No description provided for @billingTake.
  ///
  /// In en, this message translates to:
  /// **'Take {sum}'**
  String billingTake(Object sum);

  /// No description provided for @billingTaken.
  ///
  /// In en, this message translates to:
  /// **'{name} has paid'**
  String billingTaken(Object name);

  /// No description provided for @billingStays.
  ///
  /// In en, this message translates to:
  /// **'On the ward'**
  String get billingStays;

  /// No description provided for @billingStay.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed}'**
  String billingStay(Object bed);

  /// No description provided for @billingNoStays.
  ///
  /// In en, this message translates to:
  /// **'No one is on a ward'**
  String get billingNoStays;

  /// No description provided for @billingBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get billingBed;

  /// No description provided for @billingWho.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get billingWho;

  /// No description provided for @billingPayer.
  ///
  /// In en, this message translates to:
  /// **'Who pays'**
  String get billingPayer;

  /// No description provided for @billingFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get billingFamily;

  /// No description provided for @billingSoFar.
  ///
  /// In en, this message translates to:
  /// **'So far'**
  String get billingSoFar;

  /// No description provided for @billingUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get billingUsed;

  /// No description provided for @billingUsedSay.
  ///
  /// In en, this message translates to:
  /// **'{n}% used'**
  String billingUsedSay(Object n);

  /// No description provided for @billingPaidAhead.
  ///
  /// In en, this message translates to:
  /// **'{sum} paid ahead'**
  String billingPaidAhead(Object sum);

  /// No description provided for @billingApproved.
  ///
  /// In en, this message translates to:
  /// **'{payer} approved {sum}'**
  String billingApproved(Object payer, Object sum);

  /// No description provided for @billingPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, room{Room} theatre{Theatre} implant{Implant} medicines{Medicines} tests{Tests} other{}}'**
  String billingPart(String part);

  /// No description provided for @billingAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked, waiting'**
  String get billingAsked;

  /// No description provided for @billingAskMore.
  ///
  /// In en, this message translates to:
  /// **'Ask the insurer for more'**
  String get billingAskMore;

  /// No description provided for @billingAskAhead.
  ///
  /// In en, this message translates to:
  /// **'Ask the family for an advance'**
  String get billingAskAhead;

  /// No description provided for @billingClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get billingClaims;

  /// No description provided for @billingClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get billingClaim;

  /// No description provided for @billingNoClaims.
  ///
  /// In en, this message translates to:
  /// **'No claims here'**
  String get billingNoClaims;

  /// No description provided for @billingShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get billingShow;

  /// No description provided for @billingMine.
  ///
  /// In en, this message translates to:
  /// **'We act {n}'**
  String billingMine(Object n);

  /// No description provided for @billingTheirs.
  ///
  /// In en, this message translates to:
  /// **'They act {n}'**
  String billingTheirs(Object n);

  /// No description provided for @billingSum.
  ///
  /// In en, this message translates to:
  /// **'Sum'**
  String get billingSum;

  /// No description provided for @billingSteps.
  ///
  /// In en, this message translates to:
  /// **'Way'**
  String get billingSteps;

  /// No description provided for @billingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get billingNext;

  /// No description provided for @billingStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, asked{Approval asked} approved{Approved, on the ward} papers{Papers} sent{Sent, money due} paid{Paid} other{}}'**
  String billingStage(String stage);

  /// No description provided for @billingAnswerIn.
  ///
  /// In en, this message translates to:
  /// **'Answer within {n} min'**
  String billingAnswerIn(Object n);

  /// No description provided for @billingPaperMissing.
  ///
  /// In en, this message translates to:
  /// **'1 paper is missing'**
  String get billingPaperMissing;

  /// No description provided for @billingCut.
  ///
  /// In en, this message translates to:
  /// **'They took off {sum}'**
  String billingCut(Object sum);

  /// No description provided for @billingUntil.
  ///
  /// In en, this message translates to:
  /// **'Reply due {when}'**
  String billingUntil(Object when);

  /// No description provided for @billingTheyAsk.
  ///
  /// In en, this message translates to:
  /// **'The insurer asks'**
  String get billingTheyAsk;

  /// No description provided for @billingWith.
  ///
  /// In en, this message translates to:
  /// **'{name} has it'**
  String billingWith(Object name);

  /// No description provided for @billingPaper.
  ///
  /// In en, this message translates to:
  /// **'{paper, select, summary{Discharge summary} finalBill{Final bill} reports{Lab reports} theatre{Theatre notes} letter{Approval letter} consent{Patient consent} sticker{Implant sticker} other{}}'**
  String billingPaper(String paper);

  /// No description provided for @billingAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask the doctor'**
  String get billingAskDoctor;

  /// No description provided for @billingAskPerson.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}'**
  String billingAskPerson(Object name);

  /// No description provided for @billingSendClaim.
  ///
  /// In en, this message translates to:
  /// **'Send the claim'**
  String get billingSendClaim;

  /// No description provided for @billingArgue.
  ///
  /// In en, this message translates to:
  /// **'Ask for it back'**
  String get billingArgue;

  /// No description provided for @billingNew.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get billingNew;

  /// No description provided for @billingNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get billingNo;

  /// No description provided for @billingAt.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get billingAt;

  /// No description provided for @billingWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get billingWhatFor;

  /// No description provided for @billingAddLine.
  ///
  /// In en, this message translates to:
  /// **'Add from the price list'**
  String get billingAddLine;

  /// No description provided for @billingTakeOutLine.
  ///
  /// In en, this message translates to:
  /// **'Take a line out'**
  String get billingTakeOutLine;

  /// No description provided for @billingTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out {name}?'**
  String billingTakeOut(Object name);

  /// No description provided for @billingEstimate.
  ///
  /// In en, this message translates to:
  /// **'Print an estimate'**
  String get billingEstimate;

  /// No description provided for @billingEstimateOut.
  ///
  /// In en, this message translates to:
  /// **'Printed. No one owes anything yet.'**
  String get billingEstimateOut;

  /// No description provided for @billingMake.
  ///
  /// In en, this message translates to:
  /// **'Make the bill'**
  String get billingMake;

  /// No description provided for @billingAhead.
  ///
  /// In en, this message translates to:
  /// **'Take an advance'**
  String get billingAhead;

  /// No description provided for @billingPartOnly.
  ///
  /// In en, this message translates to:
  /// **'Only a part'**
  String get billingPartOnly;

  /// No description provided for @billingNoAhead.
  ///
  /// In en, this message translates to:
  /// **'Nothing paid ahead yet'**
  String get billingNoAhead;

  /// No description provided for @billingNotApproved.
  ///
  /// In en, this message translates to:
  /// **'{payer} has not answered yet'**
  String billingNotApproved(Object payer);

  /// No description provided for @billingNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing on the bill yet'**
  String get billingNothingYet;

  /// No description provided for @billingFinal.
  ///
  /// In en, this message translates to:
  /// **'Final bill'**
  String get billingFinal;

  /// No description provided for @billingMakeFinal.
  ///
  /// In en, this message translates to:
  /// **'Make the final bill'**
  String get billingMakeFinal;

  /// No description provided for @billingFinalSure.
  ///
  /// In en, this message translates to:
  /// **'Final bill, {sum}?'**
  String billingFinalSure(Object sum);

  /// No description provided for @billingFinalTo.
  ///
  /// In en, this message translates to:
  /// **'It goes to {payer}. Nothing is added after this.'**
  String billingFinalTo(Object payer);

  /// No description provided for @billingFinalDone.
  ///
  /// In en, this message translates to:
  /// **'The ward knows that the bill is ready'**
  String get billingFinalDone;

  /// No description provided for @billingPrintFinal.
  ///
  /// In en, this message translates to:
  /// **'Print the final bill'**
  String get billingPrintFinal;

  /// No description provided for @billingPrintSoFar.
  ///
  /// In en, this message translates to:
  /// **'Print the bill so far'**
  String get billingPrintSoFar;

  /// No description provided for @billingMoveBed.
  ///
  /// In en, this message translates to:
  /// **'Another bed'**
  String get billingMoveBed;

  /// No description provided for @billingMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Which bed?'**
  String get billingMoveTo;

  /// No description provided for @billingMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} lies in bed {bed} now'**
  String billingMoved(Object name, Object bed);

  /// No description provided for @billingDropPaper.
  ///
  /// In en, this message translates to:
  /// **'Drop the missing paper here'**
  String get billingDropPaper;

  /// No description provided for @billingAddPaper.
  ///
  /// In en, this message translates to:
  /// **'Add the missing paper'**
  String get billingAddPaper;

  /// No description provided for @chainNew.
  ///
  /// In en, this message translates to:
  /// **'New branch'**
  String get chainNew;

  /// No description provided for @chainMoves.
  ///
  /// In en, this message translates to:
  /// **'Between branches'**
  String get chainMoves;

  /// No description provided for @chainNone.
  ///
  /// In en, this message translates to:
  /// **'No branches yet'**
  String get chainNone;

  /// No description provided for @chainVisits.
  ///
  /// In en, this message translates to:
  /// **'visits yesterday'**
  String get chainVisits;

  /// No description provided for @chainBranches.
  ///
  /// In en, this message translates to:
  /// **'branches'**
  String get chainBranches;

  /// No description provided for @chainNeeds.
  ///
  /// In en, this message translates to:
  /// **'needs a call'**
  String get chainNeeds;

  /// No description provided for @chainBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get chainBranch;

  /// No description provided for @chainVisitsHead.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get chainVisitsHead;

  /// No description provided for @chainBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get chainBeds;

  /// No description provided for @chainCollected.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get chainCollected;

  /// No description provided for @chainFortnight.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get chainFortnight;

  /// No description provided for @chainAsked.
  ///
  /// In en, this message translates to:
  /// **'The manager was asked'**
  String get chainAsked;

  /// No description provided for @chainCollects.
  ///
  /// In en, this message translates to:
  /// **'Collects only {n}%'**
  String chainCollects(Object n);

  /// No description provided for @chainVisitsOf.
  ///
  /// In en, this message translates to:
  /// **'{n} visits'**
  String chainVisitsOf(Object n);

  /// No description provided for @chainLimit.
  ///
  /// In en, this message translates to:
  /// **'The group wants {n}%'**
  String chainLimit(Object n);

  /// No description provided for @chainOut.
  ///
  /// In en, this message translates to:
  /// **'Must-haves at zero'**
  String get chainOut;

  /// No description provided for @chainOwnRules.
  ///
  /// In en, this message translates to:
  /// **'Own rules'**
  String get chainOwnRules;

  /// No description provided for @chainAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the manager'**
  String get chainAsk;

  /// No description provided for @chainRules.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get chainRules;

  /// No description provided for @chainNoRules.
  ///
  /// In en, this message translates to:
  /// **'No rules yet'**
  String get chainNoRules;

  /// No description provided for @chainRuleHead.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get chainRuleHead;

  /// No description provided for @chainRule.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, discount{Discount at the desk} refund{Refund needs} fee{Consultation fee} revisit{Fee stays valid} advance{Advance for a bed} dues{Reminder for dues} drawer{Cash in a drawer} other{}}'**
  String chainRule(String rule);

  /// No description provided for @chainMode.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get chainMode;

  /// No description provided for @chainModeName.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, locked{Locked} usual{Usual} open{Open} other{}}'**
  String chainModeName(String mode);

  /// No description provided for @chainModeWhat.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, locked{Every branch copies it} usual{A branch may change it} open{Each branch sets its own} other{}}'**
  String chainModeWhat(String mode);

  /// No description provided for @chainGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get chainGroup;

  /// No description provided for @chainSecond.
  ///
  /// In en, this message translates to:
  /// **'Needs a yes'**
  String get chainSecond;

  /// No description provided for @chainOther.
  ///
  /// In en, this message translates to:
  /// **'{branch} has its own'**
  String chainOther(Object branch);

  /// No description provided for @chainDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String chainDays(Object n);

  /// No description provided for @chainPeople.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}}'**
  String chainPeople(num n);

  /// No description provided for @chainChange.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get chainChange;

  /// No description provided for @chainItems.
  ///
  /// In en, this message translates to:
  /// **'One list'**
  String get chainItems;

  /// No description provided for @chainJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get chainJoined;

  /// No description provided for @chainKept.
  ///
  /// In en, this message translates to:
  /// **'Kept apart'**
  String get chainKept;

  /// No description provided for @chainAllJoined.
  ///
  /// In en, this message translates to:
  /// **'Every thing has one name'**
  String get chainAllJoined;

  /// No description provided for @chainSame.
  ///
  /// In en, this message translates to:
  /// **'Is this the same?'**
  String get chainSame;

  /// No description provided for @chainOurs.
  ///
  /// In en, this message translates to:
  /// **'In our list'**
  String get chainOurs;

  /// No description provided for @chainYesSame.
  ///
  /// In en, this message translates to:
  /// **'Yes, the same'**
  String get chainYesSame;

  /// No description provided for @chainNotSame.
  ///
  /// In en, this message translates to:
  /// **'No, keep both'**
  String get chainNotSame;

  /// No description provided for @chainThen.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Done} other{{n} more}}'**
  String chainThen(num n);

  /// No description provided for @chainNoNew.
  ///
  /// In en, this message translates to:
  /// **'No branch opens soon'**
  String get chainNoNew;

  /// No description provided for @chainOf.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String chainOf(Object n);

  /// No description provided for @chainDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} steps done'**
  String chainDone(Object n, Object all);

  /// No description provided for @chainOpensIn.
  ///
  /// In en, this message translates to:
  /// **'Opens in {n} days'**
  String chainOpensIn(Object n);

  /// No description provided for @chainCopied.
  ///
  /// In en, this message translates to:
  /// **'{n} copied from {branch}'**
  String chainCopied(Object n, Object branch);

  /// No description provided for @chainCanOpen.
  ///
  /// In en, this message translates to:
  /// **'It can open'**
  String get chainCanOpen;

  /// No description provided for @chainStep.
  ///
  /// In en, this message translates to:
  /// **'{step, select, gst{GST number} agreement{Data agreement} licence{Clinic registration} doctors{Doctors checked} page{Web page} practice{Practice run} stock{Opening stock} printer{Label printer} tv{Waiting-room screen} other{}}'**
  String chainStep(String step);

  /// No description provided for @chainReminded.
  ///
  /// In en, this message translates to:
  /// **'Reminded'**
  String get chainReminded;

  /// No description provided for @chainMust.
  ///
  /// In en, this message translates to:
  /// **'Must'**
  String get chainMust;

  /// No description provided for @chainRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind {n} people'**
  String chainRemind(Object n);

  /// No description provided for @chainNoMoves.
  ///
  /// In en, this message translates to:
  /// **'Nobody moves today'**
  String get chainNoMoves;

  /// No description provided for @chainMoveStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, asked{A bed is asked} bed{The bed is kept} way{On the way} there{Arrived} other{}}'**
  String chainMoveStage(String stage);

  /// No description provided for @chainWay.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String chainWay(Object from, Object to);

  /// No description provided for @chainMoveNeeds.
  ///
  /// In en, this message translates to:
  /// **'{needs, select, icu{ICU bed} theatre{operation} near{nearer to home} other{}}'**
  String chainMoveNeeds(String needs);

  /// No description provided for @chainTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'Time left'**
  String get chainTimeLeft;

  /// No description provided for @chainKeepBed.
  ///
  /// In en, this message translates to:
  /// **'{branch} keeps a bed'**
  String chainKeepBed(Object branch);

  /// No description provided for @chainAlso.
  ///
  /// In en, this message translates to:
  /// **'Also'**
  String get chainAlso;

  /// No description provided for @chainMoney.
  ///
  /// In en, this message translates to:
  /// **'Came in'**
  String get chainMoney;

  /// No description provided for @chainTook.
  ///
  /// In en, this message translates to:
  /// **'came in'**
  String get chainTook;

  /// No description provided for @chainTookOf.
  ///
  /// In en, this message translates to:
  /// **'{sum} of {all}'**
  String chainTookOf(Object sum, Object all);

  /// No description provided for @chainFullOf.
  ///
  /// In en, this message translates to:
  /// **'{n}% of {all}'**
  String chainFullOf(Object n, Object all);

  /// No description provided for @chainStaff.
  ///
  /// In en, this message translates to:
  /// **'People at work'**
  String get chainStaff;

  /// No description provided for @chainStart.
  ///
  /// In en, this message translates to:
  /// **'Start a branch'**
  String get chainStart;

  /// No description provided for @chainStartIt.
  ///
  /// In en, this message translates to:
  /// **'Start it'**
  String get chainStartIt;

  /// No description provided for @chainCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get chainCity;

  /// No description provided for @chainLike.
  ///
  /// In en, this message translates to:
  /// **'Like which branch?'**
  String get chainLike;

  /// No description provided for @chainLikeWhat.
  ///
  /// In en, this message translates to:
  /// **'Prices, rules and lists are copied'**
  String get chainLikeWhat;

  /// No description provided for @chainWho.
  ///
  /// In en, this message translates to:
  /// **'Who opens it?'**
  String get chainWho;

  /// No description provided for @chainOpensOn.
  ///
  /// In en, this message translates to:
  /// **'Opens on'**
  String get chainOpensOn;

  /// No description provided for @chainChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get chainChooseDay;

  /// No description provided for @chainStepDone.
  ///
  /// In en, this message translates to:
  /// **'It is done'**
  String get chainStepDone;

  /// No description provided for @chainWants.
  ///
  /// In en, this message translates to:
  /// **'{who} wants {value}'**
  String chainWants(Object who, Object value);

  /// No description provided for @chainYouWant.
  ///
  /// In en, this message translates to:
  /// **'You want {value}'**
  String chainYouWant(Object value);

  /// No description provided for @chainSomebodyElse.
  ///
  /// In en, this message translates to:
  /// **'Somebody else at head office says yes'**
  String get chainSomebodyElse;

  /// No description provided for @chainTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get chainTakeBack;

  /// No description provided for @chainCounts.
  ///
  /// In en, this message translates to:
  /// **'{value} counts from now'**
  String chainCounts(Object value);

  /// No description provided for @chainStays.
  ///
  /// In en, this message translates to:
  /// **'{value} stays'**
  String chainStays(Object value);

  /// No description provided for @chainWanted.
  ///
  /// In en, this message translates to:
  /// **'Wanted'**
  String get chainWanted;

  /// No description provided for @consoleChecks.
  ///
  /// In en, this message translates to:
  /// **'Doctors to check'**
  String get consoleChecks;

  /// No description provided for @consoleNoChecks.
  ///
  /// In en, this message translates to:
  /// **'No doctor is waiting'**
  String get consoleNoChecks;

  /// No description provided for @consoleHealth.
  ///
  /// In en, this message translates to:
  /// **'How we run'**
  String get consoleHealth;

  /// No description provided for @consoleFailed.
  ///
  /// In en, this message translates to:
  /// **'Messages failed'**
  String get consoleFailed;

  /// No description provided for @consoleOf.
  ///
  /// In en, this message translates to:
  /// **'of {n}'**
  String consoleOf(Object n);

  /// No description provided for @consoleOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Records open now'**
  String get consoleOpenNow;

  /// No description provided for @consoleSays.
  ///
  /// In en, this message translates to:
  /// **'{says, select, same{Same name in the register} initials{Only initials fit} missing{Not in the register} other{}}'**
  String consoleSays(String says);

  /// No description provided for @consoleState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, allowed{May sign now} asked{Asked again} called{To be called} open{} other{}}'**
  String consoleState(String state);

  /// No description provided for @consoleMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String consoleMin(Object n);

  /// No description provided for @consoleCheck.
  ///
  /// In en, this message translates to:
  /// **'Check a doctor'**
  String get consoleCheck;

  /// No description provided for @consoleTyped.
  ///
  /// In en, this message translates to:
  /// **'Typed by the doctor'**
  String get consoleTyped;

  /// No description provided for @consoleRegister.
  ///
  /// In en, this message translates to:
  /// **'In the register'**
  String get consoleRegister;

  /// No description provided for @consoleOpenRegister.
  ///
  /// In en, this message translates to:
  /// **'Open the register'**
  String get consoleOpenRegister;

  /// No description provided for @consoleOpensInBrowser.
  ///
  /// In en, this message translates to:
  /// **'It opens in the browser'**
  String get consoleOpensInBrowser;

  /// No description provided for @consoleAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow signing'**
  String get consoleAllow;

  /// No description provided for @consoleCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get consoleCall;

  /// No description provided for @consoleAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask for the number again'**
  String get consoleAskAgain;

  /// No description provided for @consoleClinics.
  ///
  /// In en, this message translates to:
  /// **'Clinics'**
  String get consoleClinics;

  /// No description provided for @consoleClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get consoleClinic;

  /// No description provided for @consoleNoClinics.
  ///
  /// In en, this message translates to:
  /// **'No clinics yet'**
  String get consoleNoClinics;

  /// No description provided for @consoleFind.
  ///
  /// In en, this message translates to:
  /// **'Clinic or ticket'**
  String get consoleFind;

  /// No description provided for @consoleCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get consoleCity;

  /// No description provided for @consoleDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get consoleDoctors;

  /// No description provided for @consoleStateHead.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get consoleStateHead;

  /// No description provided for @consoleTicket.
  ///
  /// In en, this message translates to:
  /// **'They asked'**
  String get consoleTicket;

  /// No description provided for @consoleClinicState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, active{Active} trial{Trial} late{Payment late} other{}}'**
  String consoleClinicState(String state);

  /// No description provided for @consoleTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial, {n} days left'**
  String consoleTrial(Object n);

  /// No description provided for @consoleDoctorsWord.
  ///
  /// In en, this message translates to:
  /// **'doctors'**
  String get consoleDoctorsWord;

  /// No description provided for @consoleVisits.
  ///
  /// In en, this message translates to:
  /// **'visits a week'**
  String get consoleVisits;

  /// No description provided for @consoleSetUp.
  ///
  /// In en, this message translates to:
  /// **'set up'**
  String get consoleSetUp;

  /// No description provided for @consoleTicketNo.
  ///
  /// In en, this message translates to:
  /// **'Ticket {no}'**
  String consoleTicketNo(Object no);

  /// No description provided for @consoleLook.
  ///
  /// In en, this message translates to:
  /// **'Ask to see one record'**
  String get consoleLook;

  /// No description provided for @consoleWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to the clinic'**
  String get consoleWrite;

  /// No description provided for @consoleWritten.
  ///
  /// In en, this message translates to:
  /// **'The chat opens here'**
  String get consoleWritten;

  /// No description provided for @consoleOneRecord.
  ///
  /// In en, this message translates to:
  /// **'One record'**
  String get consoleOneRecord;

  /// No description provided for @consoleWhy.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get consoleWhy;

  /// No description provided for @consoleReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, pdf{A wrong PDF} missing{Something is missing} wrong{It is the wrong person} other{}}'**
  String consoleReason(String why);

  /// No description provided for @consoleChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get consoleChoose;

  /// No description provided for @consoleOnlyOne.
  ///
  /// In en, this message translates to:
  /// **'One prescription, to read only'**
  String get consoleOnlyOne;

  /// No description provided for @consoleHalfHour.
  ///
  /// In en, this message translates to:
  /// **'Shuts after 30 minutes'**
  String get consoleHalfHour;

  /// No description provided for @consoleInLog.
  ///
  /// In en, this message translates to:
  /// **'The patient sees it in the log'**
  String get consoleInLog;

  /// No description provided for @consoleGlass.
  ///
  /// In en, this message translates to:
  /// **'{step, select, reason{Ask the owner first} waiting{Waiting for the owner} open{Open, to read only} shut{It is shut} other{}}'**
  String consoleGlass(String step);

  /// No description provided for @consoleShutsIn.
  ///
  /// In en, this message translates to:
  /// **'Shuts in'**
  String get consoleShutsIn;

  /// No description provided for @consoleAskOwner.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner'**
  String get consoleAskOwner;

  /// No description provided for @consolePretendYes.
  ///
  /// In en, this message translates to:
  /// **'Pretend they said yes'**
  String get consolePretendYes;

  /// No description provided for @consoleShut.
  ///
  /// In en, this message translates to:
  /// **'Shut it now'**
  String get consoleShut;

  /// No description provided for @consultVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get consultVisit;

  /// No description provided for @consultAskFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask before you prescribe'**
  String get consultAskFirst;

  /// No description provided for @consultListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get consultListening;

  /// No description provided for @consultWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing it down'**
  String get consultWriting;

  /// No description provided for @consultPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get consultPaused;

  /// No description provided for @consultNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Not recording'**
  String get consultNotRecording;

  /// No description provided for @consultStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get consultStart;

  /// No description provided for @consultPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get consultPause;

  /// No description provided for @consultAgreedAtCheckIn.
  ///
  /// In en, this message translates to:
  /// **'{name} agreed to recording at check-in.'**
  String consultAgreedAtCheckIn(String name);

  /// No description provided for @consultAgrees.
  ///
  /// In en, this message translates to:
  /// **'{name} agrees to recording'**
  String consultAgrees(String name);

  /// No description provided for @consultAskFirstAudio.
  ///
  /// In en, this message translates to:
  /// **'Ask first. Audio is deleted once you sign.'**
  String get consultAskFirstAudio;

  /// No description provided for @consultCannotRecord.
  ///
  /// In en, this message translates to:
  /// **'This app cannot record yet. Write the prescription yourself.'**
  String get consultCannotRecord;

  /// No description provided for @consultNoMicrophone.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not allowed. You can still write the prescription.'**
  String get consultNoMicrophone;

  /// No description provided for @consultOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get consultOpenSettings;

  /// No description provided for @consultNotUsable.
  ///
  /// In en, this message translates to:
  /// **'That recording could not be used. Please write it yourself.'**
  String get consultNotUsable;

  /// No description provided for @consultUnsent.
  ///
  /// In en, this message translates to:
  /// **'{time} is not written down yet. It is only on this phone.'**
  String consultUnsent(String time);

  /// No description provided for @consultNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get consultNotes;

  /// No description provided for @consultVitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get consultVitals;

  /// No description provided for @consultVitalsAndHistory.
  ///
  /// In en, this message translates to:
  /// **'Vitals and history'**
  String get consultVitalsAndHistory;

  /// No description provided for @consultTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get consultTests;

  /// No description provided for @consultTestsMany.
  ///
  /// In en, this message translates to:
  /// **'Tests, {n}'**
  String consultTestsMany(int n);

  /// No description provided for @consultDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft prescription'**
  String get consultDraft;

  /// No description provided for @consultStopAndDraft.
  ///
  /// In en, this message translates to:
  /// **'Stop and draft prescription'**
  String get consultStopAndDraft;

  /// No description provided for @consultIsSigned.
  ///
  /// In en, this message translates to:
  /// **'This visit is signed'**
  String get consultIsSigned;

  /// No description provided for @consultSeePrescription.
  ///
  /// In en, this message translates to:
  /// **'See the prescription'**
  String get consultSeePrescription;

  /// No description provided for @consultNothingHeard.
  ///
  /// In en, this message translates to:
  /// **'Nothing heard yet.'**
  String get consultNothingHeard;

  /// No description provided for @consultYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get consultYou;

  /// No description provided for @consultOwnNote.
  ///
  /// In en, this message translates to:
  /// **'Your own note'**
  String get consultOwnNote;

  /// No description provided for @consultOnlyClinic.
  ///
  /// In en, this message translates to:
  /// **'Only the clinic sees this'**
  String get consultOnlyClinic;

  /// No description provided for @consultDeleteRecording.
  ///
  /// In en, this message translates to:
  /// **'Delete the recording'**
  String get consultDeleteRecording;

  /// No description provided for @consultDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the recording?'**
  String get consultDeleteTitle;

  /// No description provided for @consultDeleteAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio and text go'**
  String get consultDeleteAudio;

  /// No description provided for @consultDraftStays.
  ///
  /// In en, this message translates to:
  /// **'The draft stays'**
  String get consultDraftStays;

  /// No description provided for @consultDeleteIt.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get consultDeleteIt;

  /// No description provided for @consultDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recording deleted'**
  String get consultDeleted;

  /// No description provided for @consultNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get consultNothingRecorded;

  /// No description provided for @consultHas.
  ///
  /// In en, this message translates to:
  /// **'Has'**
  String get consultHas;

  /// No description provided for @consultTakes.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get consultTakes;

  /// No description provided for @consultLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get consultLastVisit;

  /// No description provided for @consultWhatShared.
  ///
  /// In en, this message translates to:
  /// **'What {name} tracked'**
  String consultWhatShared(String name);

  /// No description provided for @consultSharedLogged.
  ///
  /// In en, this message translates to:
  /// **'The patient sees that you looked'**
  String get consultSharedLogged;

  /// No description provided for @consultTestsToOrder.
  ///
  /// In en, this message translates to:
  /// **'Tests to order'**
  String get consultTestsToOrder;

  /// No description provided for @consultAnotherTest.
  ///
  /// In en, this message translates to:
  /// **'Another test'**
  String get consultAnotherTest;

  /// No description provided for @consultNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get consultNow;

  /// No description provided for @consultInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In 1 month} other{In {n} months}}'**
  String consultInMonths(int n);

  /// No description provided for @consultRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get consultRemove;

  /// No description provided for @consultPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get consultPrescription;

  /// No description provided for @consultMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get consultMedicines;

  /// No description provided for @consultAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get consultAdd;

  /// No description provided for @consultReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for you to sign'**
  String get consultReady;

  /// No description provided for @consultNothingWritten.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written yet'**
  String get consultNothingWritten;

  /// No description provided for @consultIncompleteMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line is not complete} other{{n} lines are not complete}}'**
  String consultIncompleteMany(int n);

  /// No description provided for @consultChangedMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 dose changed} other{{n} doses changed}}'**
  String consultChangedMany(int n);

  /// No description provided for @consultCannotStay.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One medicine cannot stay} other{{n} medicines cannot stay}}'**
  String consultCannotStay(int n);

  /// No description provided for @consultAllergiesFirst.
  ///
  /// In en, this message translates to:
  /// **'One question first'**
  String get consultAllergiesFirst;

  /// No description provided for @consultAiDraft.
  ///
  /// In en, this message translates to:
  /// **'AI draft. Check each line.'**
  String get consultAiDraft;

  /// No description provided for @consultAiAddsNothing.
  ///
  /// In en, this message translates to:
  /// **'Add what you prescribe. AI adds nothing.'**
  String get consultAiAddsNothing;

  /// No description provided for @consultNothingUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Nothing was understood. Add what you prescribe.'**
  String get consultNothingUnderstood;

  /// No description provided for @consultCheck.
  ///
  /// In en, this message translates to:
  /// **'Check {medicine}'**
  String consultCheck(String medicine);

  /// No description provided for @consultAskAllergies.
  ///
  /// In en, this message translates to:
  /// **'Ask about allergies'**
  String get consultAskAllergies;

  /// No description provided for @consultSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get consultSign;

  /// No description provided for @consultHit.
  ///
  /// In en, this message translates to:
  /// **'{medicine} and the allergy to {allergy}'**
  String consultHit(String medicine, String allergy);

  /// No description provided for @consultChangeOrRemove.
  ///
  /// In en, this message translates to:
  /// **'Change or remove it before you sign.'**
  String get consultChangeOrRemove;

  /// No description provided for @consultNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get consultNew;

  /// No description provided for @consultIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Not complete'**
  String get consultIncomplete;

  /// No description provided for @consultPerDay.
  ///
  /// In en, this message translates to:
  /// **'Was {was}, now {now} daily'**
  String consultPerDay(String was, String now);

  /// No description provided for @consultWas.
  ///
  /// In en, this message translates to:
  /// **'Was {dose}'**
  String consultWas(String dose);

  /// No description provided for @consultYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said “{words}”'**
  String consultYouSaid(String words);

  /// No description provided for @consultFromVisit.
  ///
  /// In en, this message translates to:
  /// **'Heard in this visit'**
  String get consultFromVisit;

  /// No description provided for @consultYouTyped.
  ///
  /// In en, this message translates to:
  /// **'You typed this'**
  String get consultYouTyped;

  /// No description provided for @consultFromLast.
  ///
  /// In en, this message translates to:
  /// **'From the last prescription'**
  String get consultFromLast;

  /// No description provided for @consultNotAsLast.
  ///
  /// In en, this message translates to:
  /// **'Not the same as last time.'**
  String get consultNotAsLast;

  /// No description provided for @consultNotAsHeard.
  ///
  /// In en, this message translates to:
  /// **'Not what the draft said.'**
  String get consultNotAsHeard;

  /// No description provided for @consultNoLength.
  ///
  /// In en, this message translates to:
  /// **'No end given'**
  String get consultNoLength;

  /// No description provided for @consultConfirmDose.
  ///
  /// In en, this message translates to:
  /// **'Confirm this dose'**
  String get consultConfirmDose;

  /// No description provided for @consultConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{medicine} confirmed'**
  String consultConfirmed(String medicine);

  /// No description provided for @consultChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get consultChange;

  /// No description provided for @consultRemoved.
  ///
  /// In en, this message translates to:
  /// **'{medicine} removed'**
  String consultRemoved(String medicine);

  /// No description provided for @consultAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get consultAddMedicine;

  /// No description provided for @consultAddMedicineNow.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get consultAddMedicineNow;

  /// No description provided for @consultIsAllergicTo.
  ///
  /// In en, this message translates to:
  /// **'{name} is allergic to {allergy}'**
  String consultIsAllergicTo(String name, String allergy);

  /// No description provided for @consultAlsoOnIt.
  ///
  /// In en, this message translates to:
  /// **'Also on it'**
  String get consultAlsoOnIt;

  /// No description provided for @consultDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get consultDiagnosis;

  /// No description provided for @consultAddDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Add a diagnosis'**
  String get consultAddDiagnosis;

  /// No description provided for @consultAnotherDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Another diagnosis'**
  String get consultAnotherDiagnosis;

  /// No description provided for @consultSuspected.
  ///
  /// In en, this message translates to:
  /// **'{diagnosis}, suspected'**
  String consultSuspected(String diagnosis);

  /// No description provided for @consultOnlySuspected.
  ///
  /// In en, this message translates to:
  /// **'Only suspected'**
  String get consultOnlySuspected;

  /// No description provided for @consultTestsNow.
  ///
  /// In en, this message translates to:
  /// **'Tests, now'**
  String get consultTestsNow;

  /// No description provided for @consultTestsInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tests, in 1 month} other{Tests, in {n} months}}'**
  String consultTestsInMonths(int n);

  /// No description provided for @consultAddTest.
  ///
  /// In en, this message translates to:
  /// **'Add a test'**
  String get consultAddTest;

  /// No description provided for @consultAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get consultAdvice;

  /// No description provided for @consultAddAdvice.
  ///
  /// In en, this message translates to:
  /// **'Add advice'**
  String get consultAddAdvice;

  /// No description provided for @consultWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What should they do?'**
  String get consultWhatToDo;

  /// No description provided for @consultNextVisit.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get consultNextVisit;

  /// No description provided for @consultAddNext.
  ///
  /// In en, this message translates to:
  /// **'Add the next visit'**
  String get consultAddNext;

  /// No description provided for @consultNextIn.
  ///
  /// In en, this message translates to:
  /// **'Next visit in {n} days'**
  String consultNextIn(int n);

  /// No description provided for @consultReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder on'**
  String get consultReminderOn;

  /// No description provided for @consultReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder off'**
  String get consultReminderOff;

  /// No description provided for @consultNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get consultNone;

  /// No description provided for @consultRemindPatient.
  ///
  /// In en, this message translates to:
  /// **'Remind the patient'**
  String get consultRemindPatient;

  /// No description provided for @consultAround.
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String consultAround(String date);

  /// No description provided for @consultSignFor.
  ///
  /// In en, this message translates to:
  /// **'Sign for {name}?'**
  String consultSignFor(String name);

  /// No description provided for @consultSignAndSend.
  ///
  /// In en, this message translates to:
  /// **'Sign and send to {name}'**
  String consultSignAndSend(String name);

  /// No description provided for @consultAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get consultAllergies;

  /// No description provided for @consultLookAgain.
  ///
  /// In en, this message translates to:
  /// **'The draft has changed. Nothing was signed. Look again.'**
  String get consultLookAgain;

  /// No description provided for @consultNotTheDoctor.
  ///
  /// In en, this message translates to:
  /// **'Only the doctor of this visit can sign.'**
  String get consultNotTheDoctor;

  /// No description provided for @consultNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Nothing was signed or sent'**
  String get consultNotSigned;

  /// No description provided for @consultSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get consultSigned;

  /// No description provided for @consultCanOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} can open the prescription now.'**
  String consultCanOpen(String name);

  /// No description provided for @consultNextPatient.
  ///
  /// In en, this message translates to:
  /// **'Next patient'**
  String get consultNextPatient;

  /// No description provided for @consultBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get consultBackToToday;

  /// No description provided for @consultShared.
  ///
  /// In en, this message translates to:
  /// **'Shared page'**
  String get consultShared;

  /// No description provided for @consultStartVisit.
  ///
  /// In en, this message translates to:
  /// **'Start the visit'**
  String get consultStartVisit;

  /// No description provided for @consultSharedUntil.
  ///
  /// In en, this message translates to:
  /// **'Shared until {time}'**
  String consultSharedUntil(String time);

  /// No description provided for @consultNotShared.
  ///
  /// In en, this message translates to:
  /// **'This page is not shared'**
  String get consultNotShared;

  /// No description provided for @consultNotSharedNote.
  ///
  /// In en, this message translates to:
  /// **'The patient has not shared it, or has stopped.'**
  String get consultNotSharedNote;

  /// No description provided for @consultSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String consultSince(String date);

  /// No description provided for @consultSinceUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Since {date}, not checked'**
  String consultSinceUnchecked(String date);

  /// No description provided for @consultAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get consultAll;

  /// No description provided for @consultAllMeasures.
  ///
  /// In en, this message translates to:
  /// **'All measures'**
  String get consultAllMeasures;

  /// No description provided for @consultPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get consultPressure;

  /// No description provided for @consultMeasuredAtHome.
  ///
  /// In en, this message translates to:
  /// **'Measured at home, not checked'**
  String get consultMeasuredAtHome;

  /// No description provided for @consultDosesTaken.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get consultDosesTaken;

  /// No description provided for @consultOfDoses.
  ///
  /// In en, this message translates to:
  /// **'of {n} doses'**
  String consultOfDoses(int n);

  /// No description provided for @consultReadings.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reading} other{{n} readings}}'**
  String consultReadings(int n);

  /// No description provided for @consultNoChange.
  ///
  /// In en, this message translates to:
  /// **'no change'**
  String get consultNoChange;

  /// No description provided for @consultBefore.
  ///
  /// In en, this message translates to:
  /// **'was {value}'**
  String consultBefore(String value);

  /// No description provided for @consultBand.
  ///
  /// In en, this message translates to:
  /// **'{name}, target {low} to {high}'**
  String consultBand(String name, String low, String high);

  /// No description provided for @consultSayLine.
  ///
  /// In en, this message translates to:
  /// **'{name} over {n} readings, from {first} to {last}'**
  String consultSayLine(String name, int n, String first, String last);

  /// No description provided for @consultTalkAbout.
  ///
  /// In en, this message translates to:
  /// **'Talk about'**
  String get consultTalkAbout;

  /// No description provided for @consultLastTested.
  ///
  /// In en, this message translates to:
  /// **'Last {date}'**
  String consultLastTested(String date);

  /// No description provided for @consultTestDue.
  ///
  /// In en, this message translates to:
  /// **'Never tested here'**
  String get consultTestDue;

  /// No description provided for @consultScan.
  ///
  /// In en, this message translates to:
  /// **'{name} scans this once, within 24 hours.'**
  String consultScan(String name);

  /// No description provided for @consultCode.
  ///
  /// In en, this message translates to:
  /// **'Code for the visit of {name}'**
  String consultCode(String name);

  /// No description provided for @consultTwice.
  ///
  /// In en, this message translates to:
  /// **'One medicine is on it twice'**
  String get consultTwice;

  /// No description provided for @consultTogether.
  ///
  /// In en, this message translates to:
  /// **'Together {total} a day'**
  String consultTogether(Object total);

  /// No description provided for @consultAlsoThere.
  ///
  /// In en, this message translates to:
  /// **'Also on it: {line}'**
  String consultAlsoThere(Object line);

  /// No description provided for @consultKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both, on purpose'**
  String get consultKeepBoth;

  /// No description provided for @consultUncheckedMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One allergy was not checked} other{{n} allergies were not checked}}'**
  String consultUncheckedMany(num n);

  /// No description provided for @consultLookUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Look at what was not checked'**
  String get consultLookUnchecked;

  /// No description provided for @consultWhatChecked.
  ///
  /// In en, this message translates to:
  /// **'What was checked'**
  String get consultWhatChecked;

  /// No description provided for @consultInSpite.
  ///
  /// In en, this message translates to:
  /// **'Given in spite of the allergy'**
  String get consultInSpite;

  /// No description provided for @consultNoClash.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for {names}'**
  String consultNoClash(Object names);

  /// No description provided for @consultNoClashShort.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get consultNoClashShort;

  /// No description provided for @consultClashes.
  ///
  /// In en, this message translates to:
  /// **'Clashes between medicines'**
  String get consultClashes;

  /// No description provided for @consultSameTwice.
  ///
  /// In en, this message translates to:
  /// **'Same medicine twice'**
  String get consultSameTwice;

  /// No description provided for @consultNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get consultNo;

  /// No description provided for @consultOnPurpose.
  ///
  /// In en, this message translates to:
  /// **'On purpose'**
  String get consultOnPurpose;

  /// No description provided for @consultNotOnList.
  ///
  /// In en, this message translates to:
  /// **'Not on the list'**
  String get consultNotOnList;

  /// No description provided for @consultFamilyAndBrands.
  ///
  /// In en, this message translates to:
  /// **'Family and brands'**
  String get consultFamilyAndBrands;

  /// No description provided for @consultMedicinesMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine} other{{n} medicines}}'**
  String consultMedicinesMany(num n);

  /// No description provided for @consultLooked.
  ///
  /// In en, this message translates to:
  /// **'I looked at what was not checked'**
  String get consultLooked;

  /// No description provided for @consultGiveAllTheSame.
  ///
  /// In en, this message translates to:
  /// **'Give it all the same'**
  String get consultGiveAllTheSame;

  /// No description provided for @consultWhyGive.
  ///
  /// In en, this message translates to:
  /// **'Why {medicine} all the same?'**
  String consultWhyGive(Object medicine);

  /// No description provided for @consultTookBefore.
  ///
  /// In en, this message translates to:
  /// **'Took it before without harm'**
  String get consultTookBefore;

  /// No description provided for @consultNoOther.
  ///
  /// In en, this message translates to:
  /// **'No other choice'**
  String get consultNoOther;

  /// No description provided for @consultDoubtful.
  ///
  /// In en, this message translates to:
  /// **'The allergy is doubtful'**
  String get consultDoubtful;

  /// No description provided for @consultToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get consultToday;

  /// No description provided for @consultInGrey.
  ///
  /// In en, this message translates to:
  /// **'In grey: the last time'**
  String get consultInGrey;

  /// No description provided for @consultChildRanges.
  ///
  /// In en, this message translates to:
  /// **'No ranges are shown for a child'**
  String get consultChildRanges;

  /// No description provided for @consultComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get consultComplaint;

  /// No description provided for @consultFound.
  ///
  /// In en, this message translates to:
  /// **'What I found'**
  String get consultFound;

  /// No description provided for @consultFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Such as chest, belly, feet'**
  String get consultFoundHint;

  /// No description provided for @consultMeasuredBy.
  ///
  /// In en, this message translates to:
  /// **'{name}, {time}'**
  String consultMeasuredBy(Object name, Object time);

  /// No description provided for @consultWriteToday.
  ///
  /// In en, this message translates to:
  /// **'Write today’s values'**
  String get consultWriteToday;

  /// No description provided for @consultChangeToday.
  ///
  /// In en, this message translates to:
  /// **'Change today’s values'**
  String get consultChangeToday;

  /// No description provided for @consultBeforeToday.
  ///
  /// In en, this message translates to:
  /// **'Before today'**
  String get consultBeforeToday;

  /// No description provided for @consultWhoIsWith.
  ///
  /// In en, this message translates to:
  /// **'Who is with the child?'**
  String get consultWhoIsWith;

  /// No description provided for @consultParentAgrees.
  ///
  /// In en, this message translates to:
  /// **'A parent agrees to recording'**
  String get consultParentAgrees;

  /// No description provided for @consultAgreesFor.
  ///
  /// In en, this message translates to:
  /// **'{parent} agrees for {child}'**
  String consultAgreesFor(Object parent, Object child);

  /// No description provided for @consultWeightFirst.
  ///
  /// In en, this message translates to:
  /// **'Weigh first'**
  String get consultWeightFirst;

  /// No description provided for @consultNoWeight.
  ///
  /// In en, this message translates to:
  /// **'Not weighed today'**
  String get consultNoWeight;

  /// No description provided for @consultDoseByWeight.
  ///
  /// In en, this message translates to:
  /// **'Weighs {weight} today'**
  String consultDoseByWeight(Object weight);

  /// No description provided for @consultWeighs.
  ///
  /// In en, this message translates to:
  /// **'{weight}, today'**
  String consultWeighs(Object weight);

  /// No description provided for @consultWith.
  ///
  /// In en, this message translates to:
  /// **'With {name}, {relation}'**
  String consultWith(Object name, Object relation);

  /// No description provided for @consultPlan.
  ///
  /// In en, this message translates to:
  /// **'Follow-up plan'**
  String get consultPlan;

  /// No description provided for @consultTargets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get consultTargets;

  /// No description provided for @consultSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get consultSet;

  /// No description provided for @consultUnder.
  ///
  /// In en, this message translates to:
  /// **'under {n}'**
  String consultUnder(Object n);

  /// No description provided for @consultUnderUnit.
  ///
  /// In en, this message translates to:
  /// **'Under, {unit}'**
  String consultUnderUnit(Object unit);

  /// No description provided for @consultNoTarget.
  ///
  /// In en, this message translates to:
  /// **'Without a target no value gets a colour.'**
  String get consultNoTarget;

  /// No description provided for @consultWeAsk.
  ///
  /// In en, this message translates to:
  /// **'The app asks {name}'**
  String consultWeAsk(Object name);

  /// No description provided for @consultHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you?'**
  String get consultHowAreYou;

  /// No description provided for @consultNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Not asked'**
  String get consultNotAsked;

  /// No description provided for @consultDaily.
  ///
  /// In en, this message translates to:
  /// **'Readings every morning'**
  String get consultDaily;

  /// No description provided for @consultWhichDay.
  ///
  /// In en, this message translates to:
  /// **'On which day'**
  String get consultWhichDay;

  /// No description provided for @consultMoreValues.
  ///
  /// In en, this message translates to:
  /// **'Oxygen, temperature, sugar, height'**
  String get consultMoreValues;

  /// No description provided for @consultUsual.
  ///
  /// In en, this message translates to:
  /// **'My usual ones'**
  String get consultUsual;

  /// No description provided for @consultUsualNone.
  ///
  /// In en, this message translates to:
  /// **'No usual prescription yet'**
  String get consultUsualNone;

  /// No description provided for @consultUsualKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep this one as usual'**
  String get consultUsualKeep;

  /// No description provided for @consultUsualName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get consultUsualName;

  /// No description provided for @consultUsualHint.
  ///
  /// In en, this message translates to:
  /// **'Such as \"Fever, adult\"'**
  String get consultUsualHint;

  /// No description provided for @consultUsualKept.
  ///
  /// In en, this message translates to:
  /// **'{name} is kept'**
  String consultUsualKept(Object name);

  /// No description provided for @consultUsualAdd.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Pick a medicine} =1{Add 1 medicine} other{Add {n} medicines}}'**
  String consultUsualAdd(num n);

  /// No description provided for @consultUsualAdded.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine added} other{{n} medicines added}}'**
  String consultUsualAdded(num n);

  /// No description provided for @consultUsualDrop.
  ///
  /// In en, this message translates to:
  /// **'Take off the list'**
  String get consultUsualDrop;

  /// No description provided for @consultUsualChild.
  ///
  /// In en, this message translates to:
  /// **'For adults only. For a child, type each dose by weight.'**
  String get consultUsualChild;

  /// No description provided for @consultStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get consultStops;

  /// No description provided for @consultGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Goes on as before'**
  String get consultGoesOn;

  /// No description provided for @consultNotKnownMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One name is not known} other{{n} names are not known}}'**
  String consultNotKnownMany(num n);

  /// No description provided for @consultTooMuchMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One dose is too high} other{{n} doses are too high}}'**
  String consultTooMuchMany(num n);

  /// No description provided for @consultWithin.
  ///
  /// In en, this message translates to:
  /// **'Within the limit'**
  String get consultWithin;

  /// No description provided for @consultNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Name not known'**
  String get consultNotKnown;

  /// No description provided for @consultWho.
  ///
  /// In en, this message translates to:
  /// **'Who is it?'**
  String get consultWho;

  /// No description provided for @consultNamelessHead.
  ///
  /// In en, this message translates to:
  /// **'Name and age first'**
  String get consultNamelessHead;

  /// No description provided for @consultEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency, nobody knows'**
  String get consultEmergency;

  /// No description provided for @consultNameKnown.
  ///
  /// In en, this message translates to:
  /// **'The name is known'**
  String get consultNameKnown;

  /// No description provided for @consultUnknown.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, male{Unknown man} female{Unknown woman} other{Unknown person}}'**
  String consultUnknown(String sex);

  /// No description provided for @consultAboutAge.
  ///
  /// In en, this message translates to:
  /// **'About how old?'**
  String get consultAboutAge;

  /// No description provided for @dayOver.
  ///
  /// In en, this message translates to:
  /// **'{date}, {seen} seen, {waiting} waiting'**
  String dayOver(String date, int seen, int waiting);

  /// No description provided for @daySayDial.
  ///
  /// In en, this message translates to:
  /// **'{name} is next. {seen} seen today, {left} to come'**
  String daySayDial(String name, int seen, int left);

  /// No description provided for @dayStart.
  ///
  /// In en, this message translates to:
  /// **'Start the visit'**
  String get dayStart;

  /// No description provided for @dayFeeDue.
  ///
  /// In en, this message translates to:
  /// **'fee due'**
  String get dayFeeDue;

  /// No description provided for @dayNotHere.
  ///
  /// In en, this message translates to:
  /// **'not here yet'**
  String get dayNotHere;

  /// No description provided for @dayRepliesNeedYou.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reply needs you} other{{n} replies need you}}'**
  String dayRepliesNeedYou(int n);

  /// No description provided for @dayRepliesMissing.
  ///
  /// In en, this message translates to:
  /// **'Replies could not be loaded'**
  String get dayRepliesMissing;

  /// No description provided for @dayAfterThat.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get dayAfterThat;

  /// No description provided for @dayNobody.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting'**
  String get dayNobody;

  /// No description provided for @dayAddWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Add a walk-in'**
  String get dayAddWalkIn;

  /// No description provided for @dayNextFree.
  ///
  /// In en, this message translates to:
  /// **'Next free time'**
  String get dayNextFree;

  /// No description provided for @dayReason.
  ///
  /// In en, this message translates to:
  /// **'Reason, if they say'**
  String get dayReason;

  /// No description provided for @dayAddToQueue.
  ///
  /// In en, this message translates to:
  /// **'Add to the queue'**
  String get dayAddToQueue;

  /// No description provided for @dayInQueue.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the queue for {time}'**
  String dayInQueue(String name, String time);

  /// No description provided for @dayAgeNotRecorded.
  ///
  /// In en, this message translates to:
  /// **'Age not recorded'**
  String get dayAgeNotRecorded;

  /// No description provided for @dayHereWaiting.
  ///
  /// In en, this message translates to:
  /// **'Here, waiting'**
  String get dayHereWaiting;

  /// No description provided for @dayNotHereSign.
  ///
  /// In en, this message translates to:
  /// **'Not here yet'**
  String get dayNotHereSign;

  /// No description provided for @dayBookedOn.
  ///
  /// In en, this message translates to:
  /// **'{by, select, app{Booked in the app} website{Booked on the website} other{Walked in}}'**
  String dayBookedOn(String by);

  /// No description provided for @dayFee.
  ///
  /// In en, this message translates to:
  /// **'{state, select, due{{amount} due} paid{Paid {amount}} back{{amount} refunded} other{{amount}}}'**
  String dayFee(String state, String amount);

  /// No description provided for @dayTakeNext.
  ///
  /// In en, this message translates to:
  /// **'Take next'**
  String get dayTakeNext;

  /// No description provided for @dayIsNext.
  ///
  /// In en, this message translates to:
  /// **'{name} is next'**
  String dayIsNext(String name);

  /// No description provided for @dayFollowUps.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get dayFollowUps;

  /// No description provided for @dayShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get dayShow;

  /// No description provided for @dayNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you'**
  String get dayNeedsYou;

  /// No description provided for @dayRoutine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get dayRoutine;

  /// No description provided for @dayRedFlag.
  ///
  /// In en, this message translates to:
  /// **'Possible red flag'**
  String get dayRedFlag;

  /// No description provided for @dayRedFlagWith.
  ///
  /// In en, this message translates to:
  /// **'Possible red flag: {symptoms}'**
  String dayRedFlagWith(String symptoms);

  /// No description provided for @dayPleaseReview.
  ///
  /// In en, this message translates to:
  /// **'Please review'**
  String get dayPleaseReview;

  /// No description provided for @dayAMessage.
  ///
  /// In en, this message translates to:
  /// **'A message'**
  String get dayAMessage;

  /// No description provided for @daySaySymptoms.
  ///
  /// In en, this message translates to:
  /// **'{name}: {symptoms}'**
  String daySaySymptoms(String name, String symptoms);

  /// No description provided for @dayNewSince.
  ///
  /// In en, this message translates to:
  /// **'New since the visit: {symptoms}.'**
  String dayNewSince(String symptoms);

  /// No description provided for @dayStillThere.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Not gone: {symptoms}.} =1{Not gone after 1 day: {symptoms}.} other{Not gone after {n} days: {symptoms}.}}'**
  String dayStillThere(int n, String symptoms);

  /// No description provided for @dayFeelsWorse.
  ///
  /// In en, this message translates to:
  /// **'Feels worse.'**
  String get dayFeelsWorse;

  /// No description provided for @dayStarted.
  ///
  /// In en, this message translates to:
  /// **'Started {names}.'**
  String dayStarted(String names);

  /// No description provided for @dayYouCalled.
  ///
  /// In en, this message translates to:
  /// **'You opened the call {ago}.'**
  String dayYouCalled(String ago);

  /// No description provided for @dayYouWrote.
  ///
  /// In en, this message translates to:
  /// **'You wrote {ago}.'**
  String dayYouWrote(String ago);

  /// No description provided for @dayOfferOpen.
  ///
  /// In en, this message translates to:
  /// **'Visit offered for {time}, no answer yet.'**
  String dayOfferOpen(String time);

  /// No description provided for @dayOfferTaken.
  ///
  /// In en, this message translates to:
  /// **'{name} comes at {time}.'**
  String dayOfferTaken(String name, String time);

  /// No description provided for @dayOfferOther.
  ///
  /// In en, this message translates to:
  /// **'{name} cannot come at {time}.'**
  String dayOfferOther(String name, String time);

  /// No description provided for @dayCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String dayCall(String name);

  /// No description provided for @dayCallAgain.
  ///
  /// In en, this message translates to:
  /// **'Call {name} again'**
  String dayCallAgain(String name);

  /// No description provided for @dayOpenReadings.
  ///
  /// In en, this message translates to:
  /// **'Open the readings of {name}'**
  String dayOpenReadings(String name);

  /// No description provided for @dayWriteTo.
  ///
  /// In en, this message translates to:
  /// **'Write to {name}'**
  String dayWriteTo(String name);

  /// No description provided for @dayMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get dayMarkDone;

  /// No description provided for @dayOffer.
  ///
  /// In en, this message translates to:
  /// **'Offer a visit today'**
  String get dayOffer;

  /// No description provided for @dayOffered.
  ///
  /// In en, this message translates to:
  /// **'Visit offered for {time}'**
  String dayOffered(String time);

  /// No description provided for @dayNoTimeToday.
  ///
  /// In en, this message translates to:
  /// **'No free time is left today'**
  String get dayNoTimeToday;

  /// No description provided for @dayFollowUpOff.
  ///
  /// In en, this message translates to:
  /// **'This patient stopped messages. Please call.'**
  String get dayFollowUpOff;

  /// No description provided for @dayIsDone.
  ///
  /// In en, this message translates to:
  /// **'{name} is done'**
  String dayIsDone(String name);

  /// No description provided for @dayNeedsAgain.
  ///
  /// In en, this message translates to:
  /// **'{name} needs you again'**
  String dayNeedsAgain(String name);

  /// No description provided for @dayThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get dayThen;

  /// No description provided for @dayAiSorts.
  ///
  /// In en, this message translates to:
  /// **'Sorted by AI. It can be wrong.'**
  String get dayAiSorts;

  /// No description provided for @dayNoReply.
  ///
  /// In en, this message translates to:
  /// **'No reply needs you'**
  String get dayNoReply;

  /// No description provided for @dayAiCanMiss.
  ///
  /// In en, this message translates to:
  /// **'AI sorts these and can miss one.'**
  String get dayAiCanMiss;

  /// No description provided for @daySeeRoutine.
  ///
  /// In en, this message translates to:
  /// **'See routine replies'**
  String get daySeeRoutine;

  /// No description provided for @dayOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get dayOnTrack;

  /// No description provided for @dayAsPlanned.
  ///
  /// In en, this message translates to:
  /// **'Took medicines as planned'**
  String get dayAsPlanned;

  /// No description provided for @dayOnTrackMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 patient on track} other{{n} patients on track}}'**
  String dayOnTrackMany(int n);

  /// No description provided for @dayOnTrackNote.
  ///
  /// In en, this message translates to:
  /// **'Took medicines as planned. AI sorted these and can be wrong.'**
  String get dayOnTrackNote;

  /// No description provided for @dayReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get dayReadAll;

  /// No description provided for @dayMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'{n} marked as read'**
  String dayMarkedRead(int n);

  /// No description provided for @dayRefills.
  ///
  /// In en, this message translates to:
  /// **'Refill requests'**
  String get dayRefills;

  /// No description provided for @dayRefillsNote.
  ///
  /// In en, this message translates to:
  /// **'Check the dose and the last visit first.'**
  String get dayRefillsNote;

  /// No description provided for @dayRefillOf.
  ///
  /// In en, this message translates to:
  /// **'{name}, seen {date}'**
  String dayRefillOf(String name, String date);

  /// No description provided for @dayRefillNoVisit.
  ///
  /// In en, this message translates to:
  /// **'{name}, no visit recorded'**
  String dayRefillNoVisit(String name);

  /// No description provided for @dayApprove.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Approve refill} =1{Approve refill} other{Approve {n} refills}}'**
  String dayApprove(int n);

  /// No description provided for @dayApproved.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Refill approved} other{{n} refills approved}}'**
  String dayApproved(int n);

  /// No description provided for @dayRefillDone.
  ///
  /// In en, this message translates to:
  /// **'{medicine}, refill approved'**
  String dayRefillDone(String medicine);

  /// No description provided for @dayReadDone.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get dayReadDone;

  /// No description provided for @dayNoRoutine.
  ///
  /// In en, this message translates to:
  /// **'No routine replies'**
  String get dayNoRoutine;

  /// No description provided for @dayNothingDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is done yet'**
  String get dayNothingDone;

  /// No description provided for @dayPutBack.
  ///
  /// In en, this message translates to:
  /// **'Put {name} back'**
  String dayPutBack(String name);

  /// No description provided for @dayToCall.
  ///
  /// In en, this message translates to:
  /// **'To call'**
  String get dayToCall;

  /// No description provided for @dayWithoutApp.
  ///
  /// In en, this message translates to:
  /// **'Check-in, no app'**
  String get dayWithoutApp;

  /// No description provided for @dayNoNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get dayNoNumber;

  /// No description provided for @dayVisitedOn.
  ///
  /// In en, this message translates to:
  /// **'Visit on {date}'**
  String dayVisitedOn(String date);

  /// No description provided for @daySeen.
  ///
  /// In en, this message translates to:
  /// **'Seen, stop ringing'**
  String get daySeen;

  /// No description provided for @daySeenAt.
  ///
  /// In en, this message translates to:
  /// **'Seen {ago}'**
  String daySeenAt(String ago);

  /// No description provided for @dayAway.
  ///
  /// In en, this message translates to:
  /// **'Late or away'**
  String get dayAway;

  /// No description provided for @dayAwayKind.
  ///
  /// In en, this message translates to:
  /// **'{how, select, late{I am late} hours{Some hours} days{Days} other{}}'**
  String dayAwayKind(String how);

  /// No description provided for @dayHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get dayHowLong;

  /// No description provided for @dayFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get dayFrom;

  /// No description provided for @dayUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get dayUntil;

  /// No description provided for @dayUntilDay.
  ///
  /// In en, this message translates to:
  /// **'until {day}'**
  String dayUntilDay(Object day);

  /// No description provided for @dayFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String dayFromTo(Object from, Object to);

  /// No description provided for @dayPeopleThen.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No one has a visit then} =1{1 person has a visit then} other{{n} people have a visit then}}'**
  String dayPeopleThen(num n);

  /// No description provided for @dayTheyRead.
  ///
  /// In en, this message translates to:
  /// **'In the app, or by a call from the desk.'**
  String get dayTheyRead;

  /// No description provided for @dayTheyPick.
  ///
  /// In en, this message translates to:
  /// **'They pick a new time, or the desk calls.'**
  String get dayTheyPick;

  /// No description provided for @dayTellPeople.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tell 1 person} other{Tell {n} people}}'**
  String dayTellPeople(num n);

  /// No description provided for @dayToldPeople.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person is told} other{{n} people are told}}'**
  String dayToldPeople(num n);

  /// No description provided for @dayTextLate.
  ///
  /// In en, this message translates to:
  /// **'{doctor} is running {n} min late. Please come later.'**
  String dayTextLate(Object doctor, Object n);

  /// No description provided for @dayTextHours.
  ///
  /// In en, this message translates to:
  /// **'{doctor} is away on {day}, {from} to {to}. Please pick another time.'**
  String dayTextHours(Object doctor, Object day, Object from, Object to);

  /// No description provided for @dayTextDay.
  ///
  /// In en, this message translates to:
  /// **'{doctor} is away on {day}. Please pick another day.'**
  String dayTextDay(Object doctor, Object day);

  /// No description provided for @dayTextDays.
  ///
  /// In en, this message translates to:
  /// **'{doctor} is away from {day} to {last}. Please pick another day.'**
  String dayTextDays(Object doctor, Object day, Object last);

  /// No description provided for @dayOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get dayOpenAgain;

  /// No description provided for @dayLabCalled.
  ///
  /// In en, this message translates to:
  /// **'{name}, lab called {time}'**
  String dayLabCalled(Object name, Object time);

  /// No description provided for @dayOutpatients.
  ///
  /// In en, this message translates to:
  /// **'Outpatients'**
  String get dayOutpatients;

  /// No description provided for @dayWith.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String dayWith(Object name);

  /// No description provided for @dayNotInFile.
  ///
  /// In en, this message translates to:
  /// **'Not in the file of {name}'**
  String dayNotInFile(Object name);

  /// No description provided for @dayNotInFileAsk.
  ///
  /// In en, this message translates to:
  /// **'Give {medicine} all the same?'**
  String dayNotInFileAsk(Object medicine);

  /// No description provided for @dayRefillAnyway.
  ///
  /// In en, this message translates to:
  /// **'Yes, give it'**
  String get dayRefillAnyway;

  /// No description provided for @deskWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get deskWaiting;

  /// No description provided for @deskSeen.
  ///
  /// In en, this message translates to:
  /// **'seen'**
  String get deskSeen;

  /// No description provided for @deskDue.
  ///
  /// In en, this message translates to:
  /// **'due'**
  String get deskDue;

  /// No description provided for @deskAddWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Add a walk-in'**
  String get deskAddWalkIn;

  /// No description provided for @deskAdmit.
  ///
  /// In en, this message translates to:
  /// **'Admit to a bed'**
  String get deskAdmit;

  /// No description provided for @deskScreen.
  ///
  /// In en, this message translates to:
  /// **'Waiting-room screen'**
  String get deskScreen;

  /// No description provided for @deskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get deskDoctor;

  /// No description provided for @deskRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {n}'**
  String deskRoom(Object n);

  /// No description provided for @deskOnTime.
  ///
  /// In en, this message translates to:
  /// **'{subject}, on time'**
  String deskOnTime(Object subject);

  /// No description provided for @deskLateBy.
  ///
  /// In en, this message translates to:
  /// **'{n} min late'**
  String deskLateBy(Object n);

  /// No description provided for @deskBarSay.
  ///
  /// In en, this message translates to:
  /// **'{seen} seen, {waiting} waiting, {free} free'**
  String deskBarSay(Object seen, Object waiting, Object free);

  /// No description provided for @deskInside.
  ///
  /// In en, this message translates to:
  /// **'Inside now'**
  String get deskInside;

  /// No description provided for @deskNobody.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting'**
  String get deskNobody;

  /// No description provided for @deskWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get deskWalkIn;

  /// No description provided for @deskPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private visit'**
  String get deskPrivate;

  /// No description provided for @deskCalledTwice.
  ///
  /// In en, this message translates to:
  /// **'Called twice, not there'**
  String get deskCalledTwice;

  /// No description provided for @deskNotHere.
  ///
  /// In en, this message translates to:
  /// **'Not here yet'**
  String get deskNotHere;

  /// No description provided for @deskPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get deskPaid;

  /// No description provided for @deskNobodyNext.
  ///
  /// In en, this message translates to:
  /// **'No one to call'**
  String get deskNobodyNext;

  /// No description provided for @deskCall.
  ///
  /// In en, this message translates to:
  /// **'Call {token}'**
  String deskCall(Object token);

  /// No description provided for @deskCalled.
  ///
  /// In en, this message translates to:
  /// **'{token}, please go to room {room}'**
  String deskCalled(Object token, Object room);

  /// No description provided for @deskWhyUp.
  ///
  /// In en, this message translates to:
  /// **'Why move up?'**
  String get deskWhyUp;

  /// No description provided for @deskReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, unwell{Feels unwell} old{Very old} pregnant{Pregnant} baby{Small baby} other{}}'**
  String deskReason(String why);

  /// No description provided for @deskMovedUp.
  ///
  /// In en, this message translates to:
  /// **'{token} is next. Saved in the log.'**
  String deskMovedUp(Object token);

  /// No description provided for @deskUnwell.
  ///
  /// In en, this message translates to:
  /// **'Unwell now'**
  String get deskUnwell;

  /// No description provided for @deskUnwellSure.
  ///
  /// In en, this message translates to:
  /// **'Call the doctor now?'**
  String get deskUnwellSure;

  /// No description provided for @deskUnwellWhat.
  ///
  /// In en, this message translates to:
  /// **'Doctor and nurse are alerted at once'**
  String get deskUnwellWhat;

  /// No description provided for @deskUnwellSos.
  ///
  /// In en, this message translates to:
  /// **'In danger? Call 112'**
  String get deskUnwellSos;

  /// No description provided for @deskUnwellTell.
  ///
  /// In en, this message translates to:
  /// **'Alert them'**
  String get deskUnwellTell;

  /// No description provided for @deskUnwellTold.
  ///
  /// In en, this message translates to:
  /// **'Doctor alerted'**
  String get deskUnwellTold;

  /// No description provided for @deskCancelSure.
  ///
  /// In en, this message translates to:
  /// **'Cancel {token}?'**
  String deskCancelSure(Object token);

  /// No description provided for @deskCancelWhat.
  ///
  /// In en, this message translates to:
  /// **'The patient is told. A paid fee goes back.'**
  String get deskCancelWhat;

  /// No description provided for @deskCancelVisit.
  ///
  /// In en, this message translates to:
  /// **'Cancel visit'**
  String get deskCancelVisit;

  /// No description provided for @deskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Visit cancelled'**
  String get deskCancelled;

  /// No description provided for @deskBookedFor.
  ///
  /// In en, this message translates to:
  /// **'Booked for {time}'**
  String deskBookedFor(Object time);

  /// No description provided for @deskTakeFee.
  ///
  /// In en, this message translates to:
  /// **'Take {fee}'**
  String deskTakeFee(Object fee);

  /// No description provided for @deskArrived.
  ///
  /// In en, this message translates to:
  /// **'They are here'**
  String get deskArrived;

  /// No description provided for @deskHere.
  ///
  /// In en, this message translates to:
  /// **'Here'**
  String get deskHere;

  /// No description provided for @deskIsHere.
  ///
  /// In en, this message translates to:
  /// **'{token} is in the queue'**
  String deskIsHere(Object token);

  /// No description provided for @deskMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get deskMoveUp;

  /// No description provided for @deskAway.
  ///
  /// In en, this message translates to:
  /// **'Not there'**
  String get deskAway;

  /// No description provided for @deskMarkedAway.
  ///
  /// In en, this message translates to:
  /// **'{token} goes behind the others'**
  String deskMarkedAway(Object token);

  /// No description provided for @deskToken.
  ///
  /// In en, this message translates to:
  /// **'Token'**
  String get deskToken;

  /// No description provided for @deskCallPretend.
  ///
  /// In en, this message translates to:
  /// **'This sample makes no calls'**
  String get deskCallPretend;

  /// No description provided for @deskWhyHere.
  ///
  /// In en, this message translates to:
  /// **'Why are they here?'**
  String get deskWhyHere;

  /// No description provided for @deskWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, fever{Fever} sugar{BP, sugar} report{Report} followUp{Follow-up} private{Private} other{Other}}'**
  String deskWhy(String why);

  /// No description provided for @deskWhichDoctor.
  ///
  /// In en, this message translates to:
  /// **'Which doctor?'**
  String get deskWhichDoctor;

  /// No description provided for @deskGiveToken.
  ///
  /// In en, this message translates to:
  /// **'Give a token'**
  String get deskGiveToken;

  /// No description provided for @deskGiveTokenWait.
  ///
  /// In en, this message translates to:
  /// **'Give a token, {n} min'**
  String deskGiveTokenWait(Object n);

  /// No description provided for @deskChildrenOnly.
  ///
  /// In en, this message translates to:
  /// **'Children only'**
  String get deskChildrenOnly;

  /// No description provided for @deskWaitAbout.
  ///
  /// In en, this message translates to:
  /// **'About {n} min'**
  String deskWaitAbout(Object n);

  /// No description provided for @deskTokenGone.
  ///
  /// In en, this message translates to:
  /// **'This token is not in use'**
  String get deskTokenGone;

  /// No description provided for @deskAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {n} minutes'**
  String deskAboutMinutes(Object n);

  /// No description provided for @deskTokenQr.
  ///
  /// In en, this message translates to:
  /// **'Code with the live wait of {token}'**
  String deskTokenQr(Object token);

  /// No description provided for @deskTokenScan.
  ///
  /// In en, this message translates to:
  /// **'Scan to follow the queue'**
  String get deskTokenScan;

  /// No description provided for @deskNewNumber.
  ///
  /// In en, this message translates to:
  /// **'New number'**
  String get deskNewNumber;

  /// No description provided for @deskNumberChanged.
  ///
  /// In en, this message translates to:
  /// **'Number changed'**
  String get deskNumberChanged;

  /// No description provided for @deskCopy.
  ///
  /// In en, this message translates to:
  /// **'Record copy'**
  String get deskCopy;

  /// No description provided for @deskCopyWhat.
  ///
  /// In en, this message translates to:
  /// **'The owner sends it, not the desk.'**
  String get deskCopyWhat;

  /// No description provided for @deskCopyAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask for the copy'**
  String get deskCopyAsk;

  /// No description provided for @deskCopyTime.
  ///
  /// In en, this message translates to:
  /// **'Within 72 hours'**
  String get deskCopyTime;

  /// No description provided for @deskCopyOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner checks it'**
  String get deskCopyOwner;

  /// No description provided for @deskCopyAsked.
  ///
  /// In en, this message translates to:
  /// **'The owner has the request'**
  String get deskCopyAsked;

  /// No description provided for @deskBookVisit.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get deskBookVisit;

  /// No description provided for @deskSamePhone.
  ///
  /// In en, this message translates to:
  /// **'On the same phone'**
  String get deskSamePhone;

  /// No description provided for @deskVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get deskVisits;

  /// No description provided for @deskFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get deskFee;

  /// No description provided for @deskFeeFor.
  ///
  /// In en, this message translates to:
  /// **'Visit with {doctor}'**
  String deskFeeFor(Object doctor);

  /// No description provided for @deskGot.
  ///
  /// In en, this message translates to:
  /// **'{fee} received'**
  String deskGot(Object fee);

  /// No description provided for @deskRunningLate.
  ///
  /// In en, this message translates to:
  /// **'Running late'**
  String get deskRunningLate;

  /// No description provided for @deskHowLate.
  ///
  /// In en, this message translates to:
  /// **'How late?'**
  String get deskHowLate;

  /// No description provided for @deskOnTimeShort.
  ///
  /// In en, this message translates to:
  /// **'On time'**
  String get deskOnTimeShort;

  /// No description provided for @deskOnTimeAgain.
  ///
  /// In en, this message translates to:
  /// **'On time again'**
  String get deskOnTimeAgain;

  /// No description provided for @deskMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String deskMinutes(Object n);

  /// No description provided for @deskTellWhom.
  ///
  /// In en, this message translates to:
  /// **'Who hears it?'**
  String get deskTellWhom;

  /// No description provided for @deskWaitingHere.
  ///
  /// In en, this message translates to:
  /// **'Waiting here'**
  String get deskWaitingHere;

  /// No description provided for @deskComing.
  ///
  /// In en, this message translates to:
  /// **'Still to come'**
  String get deskComing;

  /// No description provided for @deskPeople.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}}'**
  String deskPeople(num n);

  /// No description provided for @deskTheyRead.
  ///
  /// In en, this message translates to:
  /// **'They read'**
  String get deskTheyRead;

  /// No description provided for @deskLateText.
  ///
  /// In en, this message translates to:
  /// **'{doctor} is running about {n} min late. Your new time is near {time}.'**
  String deskLateText(Object doctor, Object n, Object time);

  /// No description provided for @deskTell.
  ///
  /// In en, this message translates to:
  /// **'Tell {n, plural, =1{1 person} other{{n} people}}'**
  String deskTell(num n);

  /// No description provided for @deskTold.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person was} other{{n} people were}} told'**
  String deskTold(num n);

  /// No description provided for @deskWeek.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get deskWeek;

  /// No description provided for @deskFreeTimes.
  ///
  /// In en, this message translates to:
  /// **'Free times'**
  String get deskFreeTimes;

  /// No description provided for @deskNoneFree.
  ///
  /// In en, this message translates to:
  /// **'Nothing free this day'**
  String get deskNoneFree;

  /// No description provided for @deskFreeCount.
  ///
  /// In en, this message translates to:
  /// **'{n} free'**
  String deskFreeCount(Object n);

  /// No description provided for @deskBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked, {n}'**
  String deskBooked(Object n);

  /// No description provided for @deskNoneBooked.
  ///
  /// In en, this message translates to:
  /// **'No bookings yet'**
  String get deskNoneBooked;

  /// No description provided for @deskBook.
  ///
  /// In en, this message translates to:
  /// **'Book it'**
  String get deskBook;

  /// No description provided for @deskMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to'**
  String get deskMoveTo;

  /// No description provided for @deskMoveHere.
  ///
  /// In en, this message translates to:
  /// **'Move it here'**
  String get deskMoveHere;

  /// No description provided for @deskMovedTo.
  ///
  /// In en, this message translates to:
  /// **'{name} moved to {time}'**
  String deskMovedTo(Object name, Object time);

  /// No description provided for @deskCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get deskCalls;

  /// No description provided for @deskNoCalls.
  ///
  /// In en, this message translates to:
  /// **'No one to call'**
  String get deskNoCalls;

  /// No description provided for @deskNoCallsWhat.
  ///
  /// In en, this message translates to:
  /// **'People without the app show up here.'**
  String get deskNoCallsWhat;

  /// No description provided for @deskThenCall.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get deskThenCall;

  /// No description provided for @deskCallWhy.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, worse{Feels worse, day {about}} late{Doctor is late, booked {about}} tomorrow{Visit tomorrow, {about}} followUp{Question on day {about}} missed{Missed today, {about}} due{Still owes {about}} other{}}'**
  String deskCallWhy(String kind, Object about);

  /// No description provided for @deskCallSay.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, worse{“The doctor knows and calls you back. How are you now?”} late{“The doctor is 25 minutes late. Come a little later?”} tomorrow{“Are you coming tomorrow at {about}?”} followUp{“How are you feeling since the visit?”} missed{“Shall we find a new time?”} due{“{about} is still open. You can pay by UPI.”} other{}}'**
  String deskCallSay(String kind, Object about);

  /// No description provided for @deskNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get deskNoAnswer;

  /// No description provided for @deskNoAnswerTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{No answer once} other{No answer {n} times}}'**
  String deskNoAnswerTimes(num n);

  /// No description provided for @deskTryLater.
  ///
  /// In en, this message translates to:
  /// **'{name} comes up again later'**
  String deskTryLater(Object name);

  /// No description provided for @deskReachedToday.
  ///
  /// In en, this message translates to:
  /// **'{n} reached today'**
  String deskReachedToday(Object n);

  /// No description provided for @deskAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by {doctor}'**
  String deskAskedBy(Object doctor);

  /// No description provided for @deskBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get deskBed;

  /// No description provided for @deskWhoPays.
  ///
  /// In en, this message translates to:
  /// **'Who pays?'**
  String get deskWhoPays;

  /// No description provided for @deskConsent.
  ///
  /// In en, this message translates to:
  /// **'The patient agrees'**
  String get deskConsent;

  /// No description provided for @deskConsentWhat.
  ///
  /// In en, this message translates to:
  /// **'Read out in their language, then signed.'**
  String get deskConsentWhat;

  /// No description provided for @deskAdmitNow.
  ///
  /// In en, this message translates to:
  /// **'Give the bed'**
  String get deskAdmitNow;

  /// No description provided for @deskAdmitted.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed} is theirs'**
  String deskAdmitted(Object bed);

  /// No description provided for @deskTvLate.
  ///
  /// In en, this message translates to:
  /// **'About {n} min late'**
  String deskTvLate(Object n);

  /// No description provided for @deskTvAsk.
  ///
  /// In en, this message translates to:
  /// **'टोकन दिखाएँ. Please show your token.'**
  String get deskTvAsk;

  /// No description provided for @deskTvFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get deskTvFree;

  /// No description provided for @deskTvNext.
  ///
  /// In en, this message translates to:
  /// **'Next {token}'**
  String deskTvNext(Object token);

  /// No description provided for @deskMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get deskMore;

  /// No description provided for @deskBookings.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get deskBookings;

  /// No description provided for @deskCallList.
  ///
  /// In en, this message translates to:
  /// **'Calls to make'**
  String get deskCallList;

  /// No description provided for @deskHomeVisits.
  ///
  /// In en, this message translates to:
  /// **'Home visits'**
  String get deskHomeVisits;

  /// No description provided for @deskClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get deskClaims;

  /// No description provided for @deskReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get deskReceipt;

  /// No description provided for @deskPartOnly.
  ///
  /// In en, this message translates to:
  /// **'Take a part'**
  String get deskPartOnly;

  /// No description provided for @deskVisitToday.
  ///
  /// In en, this message translates to:
  /// **'Visit today'**
  String get deskVisitToday;

  /// No description provided for @deskCancelPaid.
  ///
  /// In en, this message translates to:
  /// **'{sum} was paid. The owner is asked to give it back.'**
  String deskCancelPaid(Object sum);

  /// No description provided for @deskNewTime.
  ///
  /// In en, this message translates to:
  /// **'New time'**
  String get deskNewTime;

  /// No description provided for @deskFind.
  ///
  /// In en, this message translates to:
  /// **'Find a patient'**
  String get deskFind;

  /// No description provided for @deskFindHint.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or token'**
  String get deskFindHint;

  /// No description provided for @deskFoundNobody.
  ///
  /// In en, this message translates to:
  /// **'No one found'**
  String get deskFoundNobody;

  /// No description provided for @deskHereNow.
  ///
  /// In en, this message translates to:
  /// **'Here now'**
  String get deskHereNow;

  /// No description provided for @deskFound.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}}'**
  String deskFound(num n);

  /// No description provided for @deskInQueue.
  ///
  /// In en, this message translates to:
  /// **'In the queue, {token}'**
  String deskInQueue(Object token);

  /// No description provided for @deskOnWard.
  ///
  /// In en, this message translates to:
  /// **'On a ward'**
  String get deskOnWard;

  /// No description provided for @deskWardBed.
  ///
  /// In en, this message translates to:
  /// **'{ward}, bed {bed}'**
  String deskWardBed(Object ward, Object bed);

  /// No description provided for @deskPassPrint.
  ///
  /// In en, this message translates to:
  /// **'Print a pass'**
  String get deskPassPrint;

  /// No description provided for @deskPassPrinted.
  ///
  /// In en, this message translates to:
  /// **'Pass for {name} printed'**
  String deskPassPrinted(Object name);

  /// No description provided for @deskPassAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask who they are first'**
  String get deskPassAsk;

  /// No description provided for @deskPassWho.
  ///
  /// In en, this message translates to:
  /// **'Name of the visitor'**
  String get deskPassWho;

  /// No description provided for @deskPassHours.
  ///
  /// In en, this message translates to:
  /// **'Visiting time'**
  String get deskPassHours;

  /// No description provided for @deskPassFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String deskPassFromTo(Object from, Object to);

  /// No description provided for @deskPassPeople.
  ///
  /// In en, this message translates to:
  /// **'People at a time'**
  String get deskPassPeople;

  /// No description provided for @deskPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get deskPatient;

  /// No description provided for @deskOpenBooking.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get deskOpenBooking;

  /// No description provided for @deskFileNo.
  ///
  /// In en, this message translates to:
  /// **'File {no}'**
  String deskFileNo(Object no);

  /// No description provided for @deskComesWith.
  ///
  /// In en, this message translates to:
  /// **'Comes with them'**
  String get deskComesWith;

  /// No description provided for @deskCopyFor.
  ///
  /// In en, this message translates to:
  /// **'Record copy for {name}'**
  String deskCopyFor(Object name);

  /// No description provided for @deskCopyAtDesk.
  ///
  /// In en, this message translates to:
  /// **'Asked at the desk'**
  String get deskCopyAtDesk;

  /// No description provided for @deskOneBooking.
  ///
  /// In en, this message translates to:
  /// **'Booked already'**
  String get deskOneBooking;

  /// No description provided for @deskBookedAlready.
  ///
  /// In en, this message translates to:
  /// **'{day}, {time}. It moves to the new time.'**
  String deskBookedAlready(Object day, Object time);

  /// No description provided for @deskMoveVisit.
  ///
  /// In en, this message translates to:
  /// **'Move the visit'**
  String get deskMoveVisit;

  /// No description provided for @deskCancelOf.
  ///
  /// In en, this message translates to:
  /// **'Cancel the visit of {name}?'**
  String deskCancelOf(Object name);

  /// No description provided for @deskWhichDay.
  ///
  /// In en, this message translates to:
  /// **'Which day?'**
  String get deskWhichDay;

  /// No description provided for @deskBookedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get deskBookedTitle;

  /// No description provided for @deskSlotFree.
  ///
  /// In en, this message translates to:
  /// **'This time is free again'**
  String get deskSlotFree;

  /// No description provided for @deskSlipQr.
  ///
  /// In en, this message translates to:
  /// **'Code with the booking'**
  String get deskSlipQr;

  /// No description provided for @deskMoveOrCancel.
  ///
  /// In en, this message translates to:
  /// **'Move or cancel'**
  String get deskMoveOrCancel;

  /// No description provided for @deskOtherDay.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get deskOtherDay;

  /// No description provided for @deskBookingFor.
  ///
  /// In en, this message translates to:
  /// **'Choose a time for them'**
  String get deskBookingFor;

  /// No description provided for @deskBookingForOther.
  ///
  /// In en, this message translates to:
  /// **'Book for somebody else'**
  String get deskBookingForOther;

  /// No description provided for @deskClosedThen.
  ///
  /// In en, this message translates to:
  /// **'Closed this day'**
  String get deskClosedThen;

  /// No description provided for @deskCallEnd.
  ///
  /// In en, this message translates to:
  /// **'{end, select, reached{Talked} coming{They come} notComing{Not coming} newTime{New time} better{Better} same{Same} worse{Worse} other{}}'**
  String deskCallEnd(String end);

  /// No description provided for @deskCallSaved.
  ///
  /// In en, this message translates to:
  /// **'Written down'**
  String get deskCallSaved;

  /// No description provided for @deskFreed.
  ///
  /// In en, this message translates to:
  /// **'{time} tomorrow is free again'**
  String deskFreed(Object time);

  /// No description provided for @deskByPhone.
  ///
  /// In en, this message translates to:
  /// **'By phone, +91 {phone}'**
  String deskByPhone(Object phone);

  /// No description provided for @deskDoctorKnows.
  ///
  /// In en, this message translates to:
  /// **'The doctor calls them back'**
  String get deskDoctorKnows;

  /// No description provided for @deskWorseTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} feels worse'**
  String deskWorseTitle(Object name);

  /// No description provided for @deskWorseTell.
  ///
  /// In en, this message translates to:
  /// **'Tell the doctor'**
  String get deskWorseTell;

  /// No description provided for @deskWorseDanger.
  ///
  /// In en, this message translates to:
  /// **'Cannot breathe or wake? 112'**
  String get deskWorseDanger;

  /// No description provided for @deskWorseNoAdvice.
  ///
  /// In en, this message translates to:
  /// **'Give no advice yourself'**
  String get deskWorseNoAdvice;

  /// No description provided for @deskWorseWords.
  ///
  /// In en, this message translates to:
  /// **'In their words'**
  String get deskWorseWords;

  /// No description provided for @deskNobodyToAdmit.
  ///
  /// In en, this message translates to:
  /// **'No one waits for a bed'**
  String get deskNobodyToAdmit;

  /// No description provided for @deskNobodyToAdmitWhat.
  ///
  /// In en, this message translates to:
  /// **'Doctors ask for a bed from their app.'**
  String get deskNobodyToAdmitWhat;

  /// No description provided for @deskPapersMissing.
  ///
  /// In en, this message translates to:
  /// **'Papers missing'**
  String get deskPapersMissing;

  /// No description provided for @deskPapersWhat.
  ///
  /// In en, this message translates to:
  /// **'Family and payment are open'**
  String get deskPapersWhat;

  /// No description provided for @deskEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency without a request'**
  String get deskEmergency;

  /// No description provided for @deskEmergencyRoom.
  ///
  /// In en, this message translates to:
  /// **'the emergency room'**
  String get deskEmergencyRoom;

  /// No description provided for @deskEmergencyName.
  ///
  /// In en, this message translates to:
  /// **'Name, as far as known'**
  String get deskEmergencyName;

  /// No description provided for @deskEmergencyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Or: unknown man'**
  String get deskEmergencyNameHint;

  /// No description provided for @deskEmergencyAge.
  ///
  /// In en, this message translates to:
  /// **'Age, about'**
  String get deskEmergencyAge;

  /// No description provided for @deskEmergencyWhy.
  ///
  /// In en, this message translates to:
  /// **'Write what happened'**
  String get deskEmergencyWhy;

  /// No description provided for @deskStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {all}'**
  String deskStep(Object n, Object all);

  /// No description provided for @deskWardFull.
  ///
  /// In en, this message translates to:
  /// **'No bed is free in {ward}. Choose another ward.'**
  String deskWardFull(Object ward);

  /// No description provided for @deskBedNo.
  ///
  /// In en, this message translates to:
  /// **'Bed {no}'**
  String deskBedNo(Object no);

  /// No description provided for @deskADay.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get deskADay;

  /// No description provided for @deskPapersLater.
  ///
  /// In en, this message translates to:
  /// **'Papers later'**
  String get deskPapersLater;

  /// No description provided for @deskAdmitDone.
  ///
  /// In en, this message translates to:
  /// **'Admit them'**
  String get deskAdmitDone;

  /// No description provided for @deskRelative.
  ///
  /// In en, this message translates to:
  /// **'Who is with them'**
  String get deskRelative;

  /// No description provided for @deskRelativePhone.
  ///
  /// In en, this message translates to:
  /// **'Their phone number'**
  String get deskRelativePhone;

  /// No description provided for @deskCardSeen.
  ///
  /// In en, this message translates to:
  /// **'I saw an ID card'**
  String get deskCardSeen;

  /// No description provided for @deskCardSeenWhat.
  ///
  /// In en, this message translates to:
  /// **'The number is not kept.'**
  String get deskCardSeenWhat;

  /// No description provided for @deskPolice.
  ///
  /// In en, this message translates to:
  /// **'A case for the police'**
  String get deskPolice;

  /// No description provided for @deskPoliceWhat.
  ///
  /// In en, this message translates to:
  /// **'Accident, poison, burn or violence.'**
  String get deskPoliceWhat;

  /// No description provided for @deskPoliceNext.
  ///
  /// In en, this message translates to:
  /// **'The doctor writes the police note. Treatment goes on.'**
  String get deskPoliceNext;

  /// No description provided for @deskPayer.
  ///
  /// In en, this message translates to:
  /// **'{who, select, family{Family} insurer{Insurer} government{PM-JAY} other{}}'**
  String deskPayer(String who);

  /// No description provided for @deskAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance, in rupees'**
  String get deskAdvance;

  /// No description provided for @deskAdvanceWhat.
  ///
  /// In en, this message translates to:
  /// **'Treatment does not wait for it.'**
  String get deskAdvanceWhat;

  /// No description provided for @deskWhichInsurer.
  ///
  /// In en, this message translates to:
  /// **'Which insurer'**
  String get deskWhichInsurer;

  /// No description provided for @deskPolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy number'**
  String get deskPolicy;

  /// No description provided for @deskPolicyNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose the insurer and write the number'**
  String get deskPolicyNeeded;

  /// No description provided for @deskSchemeWhat.
  ///
  /// In en, this message translates to:
  /// **'Check the scheme card.'**
  String get deskSchemeWhat;

  /// No description provided for @deskCopySent.
  ///
  /// In en, this message translates to:
  /// **'Sent {when}'**
  String deskCopySent(Object when);

  /// No description provided for @deskCopyNo.
  ///
  /// In en, this message translates to:
  /// **'The owner said no'**
  String get deskCopyNo;

  /// No description provided for @deskOpenToken.
  ///
  /// In en, this message translates to:
  /// **'Open {token}'**
  String deskOpenToken(Object token);

  /// No description provided for @deskDueToday.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person owes} other{{n} people owe}}'**
  String deskDueToday(num n);

  /// No description provided for @deskDueNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything'**
  String get deskDueNone;

  /// No description provided for @deskCallAloud.
  ///
  /// In en, this message translates to:
  /// **'Call it yourself: {token}, room {room}'**
  String deskCallAloud(Object token, Object room);

  /// No description provided for @deskTellYourself.
  ///
  /// In en, this message translates to:
  /// **'No internet. Go and tell the doctor now.'**
  String get deskTellYourself;

  /// No description provided for @entryApp.
  ///
  /// In en, this message translates to:
  /// **'EMD Clinic'**
  String get entryApp;

  /// No description provided for @entryWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to work'**
  String get entryWelcome;

  /// No description provided for @entryPasskey.
  ///
  /// In en, this message translates to:
  /// **'Passkey'**
  String get entryPasskey;

  /// No description provided for @entryEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get entryEmail;

  /// No description provided for @entryNewClinic.
  ///
  /// In en, this message translates to:
  /// **'Start a clinic or hospital'**
  String get entryNewClinic;

  /// No description provided for @entryHaveInvite.
  ///
  /// In en, this message translates to:
  /// **'I have an invite'**
  String get entryHaveInvite;

  /// No description provided for @entrySamples.
  ///
  /// In en, this message translates to:
  /// **'All sample apps'**
  String get entrySamples;

  /// No description provided for @entryYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get entryYourEmail;

  /// No description provided for @entryEmailWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get entryEmailWrong;

  /// No description provided for @entrySendCode.
  ///
  /// In en, this message translates to:
  /// **'Send the code'**
  String get entrySendCode;

  /// No description provided for @entryCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get entryCheckEmail;

  /// No description provided for @entryCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits'**
  String get entryCodeSent;

  /// No description provided for @entryCodeTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}'**
  String entryCodeTo(Object email);

  /// No description provided for @entryCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6 digit code'**
  String get entryCodeLabel;

  /// No description provided for @entryCodeRules.
  ///
  /// In en, this message translates to:
  /// **'EMD never calls to ask for it.'**
  String get entryCodeRules;

  /// No description provided for @entryCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not right. {n, plural, =1{1 try} other{{n} tries}} left.'**
  String entryCodeWrong(num n);

  /// No description provided for @entryLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Send a new code.'**
  String get entryLocked;

  /// No description provided for @entrySendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get entrySendAgain;

  /// No description provided for @entryNewCode.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way'**
  String get entryNewCode;

  /// No description provided for @entrySampleCode.
  ///
  /// In en, this message translates to:
  /// **'Sample code: {code}'**
  String entrySampleCode(Object code);

  /// No description provided for @entryWhich.
  ///
  /// In en, this message translates to:
  /// **'Where do you work?'**
  String get entryWhich;

  /// No description provided for @entryShared.
  ///
  /// In en, this message translates to:
  /// **'Shared computer'**
  String get entryShared;

  /// No description provided for @entryLockedScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen locked'**
  String get entryLockedScreen;

  /// No description provided for @entryWhoAreYou.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get entryWhoAreYou;

  /// No description provided for @entryPin.
  ///
  /// In en, this message translates to:
  /// **'Your PIN'**
  String get entryPin;

  /// No description provided for @entryPinWrong.
  ///
  /// In en, this message translates to:
  /// **'That PIN is not right. Try again.'**
  String get entryPinWrong;

  /// No description provided for @entrySamplePin.
  ///
  /// In en, this message translates to:
  /// **'Sample PIN: {pin}'**
  String entrySamplePin(Object pin);

  /// No description provided for @entryInvite.
  ///
  /// In en, this message translates to:
  /// **'You are invited'**
  String get entryInvite;

  /// No description provided for @entryInvitedAs.
  ///
  /// In en, this message translates to:
  /// **'wants you to join as: {role}'**
  String entryInvitedAs(Object role);

  /// No description provided for @entryAccept.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get entryAccept;

  /// No description provided for @entryNotMe.
  ///
  /// In en, this message translates to:
  /// **'This is not for me'**
  String get entryNotMe;

  /// No description provided for @entryTold.
  ///
  /// In en, this message translates to:
  /// **'We told them'**
  String get entryTold;

  /// No description provided for @entryLogged.
  ///
  /// In en, this message translates to:
  /// **'What you do is saved under your name.'**
  String get entryLogged;

  /// No description provided for @entryMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get entryMe;

  /// No description provided for @entrySwitch.
  ///
  /// In en, this message translates to:
  /// **'Where I work'**
  String get entrySwitch;

  /// No description provided for @entryLock.
  ///
  /// In en, this message translates to:
  /// **'Lock this screen'**
  String get entryLock;

  /// No description provided for @entryLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get entryLanguage;

  /// No description provided for @entryLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get entryLook;

  /// No description provided for @entryAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get entryAuto;

  /// No description provided for @entryLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get entryLight;

  /// No description provided for @entryDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get entryDark;

  /// No description provided for @entrySignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get entrySignOut;

  /// No description provided for @entrySignOutSure.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get entrySignOutSure;

  /// No description provided for @entrySignedOut.
  ///
  /// In en, this message translates to:
  /// **'You are signed out'**
  String get entrySignedOut;

  /// No description provided for @entryOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get entryOnDuty;

  /// No description provided for @entryUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String entryUntil(Object time);

  /// No description provided for @entryOffDuty.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get entryOffDuty;

  /// No description provided for @entryCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'You are on duty'**
  String get entryCheckedIn;

  /// No description provided for @entryCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out at {time}'**
  String entryCheckedOut(Object time);

  /// No description provided for @entryEdges.
  ///
  /// In en, this message translates to:
  /// **'Clear edges'**
  String get entryEdges;

  /// No description provided for @entryWhichApp.
  ///
  /// In en, this message translates to:
  /// **'Pick your app'**
  String get entryWhichApp;

  /// No description provided for @entryOtherJobs.
  ///
  /// In en, this message translates to:
  /// **'Other jobs'**
  String get entryOtherJobs;

  /// No description provided for @entryBeside.
  ///
  /// In en, this message translates to:
  /// **'Beside the apps'**
  String get entryBeside;

  /// No description provided for @entrySettings.
  ///
  /// In en, this message translates to:
  /// **'{role, select, doctor{Clinic settings} other{My visits and hours}}'**
  String entrySettings(String role);

  /// No description provided for @entryMay.
  ///
  /// In en, this message translates to:
  /// **'{role, select, hospital{Beds and duty} desk{Sees the queue} clinicDoctor{Sees the queue} consultant{Sees the ward} nurse{Sees the ward} clinicNurse{Sees the queue} billing{Makes bills} pharmacy{Gives medicines} lab{Tests samples} scan{Sees scans} store{Orders supplies} other{Sees their work}}'**
  String entryMay(String role);

  /// No description provided for @entryMayToo.
  ///
  /// In en, this message translates to:
  /// **'{role, select, hospital{Gives beds} desk{Takes the fee} clinicDoctor{Signs prescriptions} consultant{Signs prescriptions} nurse{Gives medicines} clinicNurse{Writes vitals} billing{Takes payments} pharmacy{Counts the stock} lab{Writes results} scan{Writes reports} store{Counts the stock} other{Writes their part}}'**
  String entryMayToo(String role);

  /// No description provided for @entryNever.
  ///
  /// In en, this message translates to:
  /// **'{role, select, hospital{No prescriptions} desk{No prescriptions} clinicDoctor{No money pages} consultant{No money pages} nurse{No bills} clinicNurse{No bills} billing{No prescriptions} pharmacy{Never signs} store{No patients} other{No bills}}'**
  String entryNever(String role);

  /// No description provided for @entryOwn.
  ///
  /// In en, this message translates to:
  /// **'My details'**
  String get entryOwn;

  /// No description provided for @entryHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get entryHelp;

  /// No description provided for @entryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get entryName;

  /// No description provided for @entryNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write your name'**
  String get entryNameNeeded;

  /// No description provided for @entryPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get entryPhone;

  /// No description provided for @entryPhoneWho.
  ///
  /// In en, this message translates to:
  /// **'Only the people you work with see it'**
  String get entryPhoneWho;

  /// No description provided for @entryPhoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'10 digits are needed'**
  String get entryPhoneNeeded;

  /// No description provided for @entryEmailName.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get entryEmailName;

  /// No description provided for @entryEmailNeeded.
  ///
  /// In en, this message translates to:
  /// **'This email is not complete'**
  String get entryEmailNeeded;

  /// No description provided for @entryRegistration.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get entryRegistration;

  /// No description provided for @entryRegistrationHow.
  ///
  /// In en, this message translates to:
  /// **'Checked. To change it, call us.'**
  String get entryRegistrationHow;

  /// No description provided for @entryHelpSearch.
  ///
  /// In en, this message translates to:
  /// **'Ask how something works'**
  String get entryHelpSearch;

  /// No description provided for @entryNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer for that'**
  String get entryNoAnswer;

  /// No description provided for @entryNoAnswerWhat.
  ///
  /// In en, this message translates to:
  /// **'Call or write, a person answers.'**
  String get entryNoAnswerWhat;

  /// No description provided for @entryPerson.
  ///
  /// In en, this message translates to:
  /// **'Talk to a person'**
  String get entryPerson;

  /// No description provided for @entryCallEmd.
  ///
  /// In en, this message translates to:
  /// **'Call EaseMyDisease'**
  String get entryCallEmd;

  /// No description provided for @entryWriteEmd.
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get entryWriteEmd;

  /// No description provided for @entryNoNames.
  ///
  /// In en, this message translates to:
  /// **'Please write no patient names.'**
  String get entryNoNames;

  /// No description provided for @entrySentEmd.
  ///
  /// In en, this message translates to:
  /// **'We have it. We answer by email.'**
  String get entrySentEmd;

  /// No description provided for @entryWhatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get entryWhatHappened;

  /// No description provided for @entryAsk.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, correct{Correct a prescription} print{Print on my letterhead} away{I am late, or away} team{Add somebody to the team} find{Find a patient} late{A doctor is late} share{Give a copy of the record} price{Change a price} who{Who can see what} doctor{Call the doctor} wrong{I typed a wrong value} place{Work in another place} noNet{No internet} offline{No internet} other{}}'**
  String entryAsk(String topic);

  /// No description provided for @entryAnswer.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, correct{Open the patient, then the visit, then Correct. The old version stays, and the patient sees the new one.} print{Sign, then Print. The letterhead can be switched off for your own paper.} away{Press Late or away under today. Everybody with a visit then is told.} team{Open Staff, then Invite. They come in with a code.} find{Type a name, a phone number or a token on top of the queue.} late{Press the doctor on top of the queue, then Late.} share{Open the patient, then Copy of the record. The patient has to say yes.} price{Open Prices and press the line. Old bills stay as they are.} who{Open Staff, then a person. Every look at a record is in the log.} doctor{Open the patient and press Call the doctor. You see when they are coming.} wrong{Open the vitals again and save the right value. Tell the doctor if they saw the wrong one.} place{Open Me, then Change place. Each place has its own list.} noNet{Go on with calls, tokens and cash. They are kept here and sent later. UPI, bookings and alarms need the internet.} offline{Nothing is saved without internet. Keep the page open and try again when the line is back.} other{}}'**
  String entryAnswer(String topic);

  /// No description provided for @entryWeek.
  ///
  /// In en, this message translates to:
  /// **'My week'**
  String get entryWeek;

  /// No description provided for @entryLeave.
  ///
  /// In en, this message translates to:
  /// **'Ask for leave'**
  String get entryLeave;

  /// No description provided for @entryCanYou.
  ///
  /// In en, this message translates to:
  /// **'Can you come on {day}?'**
  String entryCanYou(Object day);

  /// No description provided for @entryOnLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get entryOnLeave;

  /// No description provided for @entryDayOff.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get entryDayOff;

  /// No description provided for @entryAskedFor.
  ///
  /// In en, this message translates to:
  /// **'{day}: {state, select, open{asked, no answer yet} yes{agreed} no{not possible} other{}}'**
  String entryAskedFor(Object day, String state);

  /// No description provided for @entrySaidYes.
  ///
  /// In en, this message translates to:
  /// **'It is in your week now'**
  String get entrySaidYes;

  /// No description provided for @entrySaidNo.
  ///
  /// In en, this message translates to:
  /// **'The manager knows'**
  String get entrySaidNo;

  /// No description provided for @entryLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get entryLastDay;

  /// No description provided for @entryFirstDay.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get entryFirstDay;

  /// No description provided for @entryLeaveAsked.
  ///
  /// In en, this message translates to:
  /// **'The manager has it'**
  String get entryLeaveAsked;

  /// No description provided for @entrySwap.
  ///
  /// In en, this message translates to:
  /// **'Somebody else takes it'**
  String get entrySwap;

  /// No description provided for @entryWhoTakes.
  ///
  /// In en, this message translates to:
  /// **'Who takes it'**
  String get entryWhoTakes;

  /// No description provided for @entryWrongSent.
  ///
  /// In en, this message translates to:
  /// **'Thank you, it is written down'**
  String get entryWrongSent;

  /// No description provided for @entryWrongReads.
  ///
  /// In en, this message translates to:
  /// **'The hospital reads it to make things safer. Nobody is blamed.'**
  String get entryWrongReads;

  /// No description provided for @entryWrongWhat.
  ///
  /// In en, this message translates to:
  /// **'What was it'**
  String get entryWrongWhat;

  /// No description provided for @entryWrongHurt.
  ///
  /// In en, this message translates to:
  /// **'Who was hurt?'**
  String get entryWrongHurt;

  /// No description provided for @entryWrongDoctor.
  ///
  /// In en, this message translates to:
  /// **'Call a doctor first.'**
  String get entryWrongDoctor;

  /// No description provided for @entryWrongWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get entryWrongWhere;

  /// No description provided for @entryWrongWhereHint.
  ///
  /// In en, this message translates to:
  /// **'Such as Ward 3'**
  String get entryWrongWhereHint;

  /// No description provided for @entryWrongHow.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get entryWrongHow;

  /// No description provided for @entryAskManager.
  ///
  /// In en, this message translates to:
  /// **'Ask the manager'**
  String get entryAskManager;

  /// No description provided for @entryInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Your invite code'**
  String get entryInviteCode;

  /// No description provided for @entryInviteUnknown.
  ///
  /// In en, this message translates to:
  /// **'This code does not open anything. Ask for a new one.'**
  String get entryInviteUnknown;

  /// No description provided for @entryInviteOther.
  ///
  /// In en, this message translates to:
  /// **'This seat is in the {app} app.'**
  String entryInviteOther(Object app);

  /// No description provided for @entrySampleInvite.
  ///
  /// In en, this message translates to:
  /// **'Sample code: {code}'**
  String entrySampleInvite(Object code);

  /// No description provided for @entryStartWhat.
  ///
  /// In en, this message translates to:
  /// **'What do you start?'**
  String get entryStartWhat;

  /// No description provided for @entryPinWait.
  ///
  /// In en, this message translates to:
  /// **'Five wrong tries. Wait {n} seconds.'**
  String entryPinWait(Object n);

  /// No description provided for @hospitalLeaving.
  ///
  /// In en, this message translates to:
  /// **'Leaving today'**
  String get hospitalLeaving;

  /// No description provided for @hospitalTheatre.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get hospitalTheatre;

  /// No description provided for @hospitalWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste round'**
  String get hospitalWaste;

  /// No description provided for @hospitalNoWards.
  ///
  /// In en, this message translates to:
  /// **'No wards yet'**
  String get hospitalNoWards;

  /// No description provided for @hospitalFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get hospitalFull;

  /// No description provided for @hospitalFree.
  ///
  /// In en, this message translates to:
  /// **'free now'**
  String get hospitalFree;

  /// No description provided for @hospitalLeave.
  ///
  /// In en, this message translates to:
  /// **'leave today'**
  String get hospitalLeave;

  /// No description provided for @hospitalBedsWord.
  ///
  /// In en, this message translates to:
  /// **'beds'**
  String get hospitalBedsWord;

  /// No description provided for @hospitalWard.
  ///
  /// In en, this message translates to:
  /// **'Ward'**
  String get hospitalWard;

  /// No description provided for @hospitalBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get hospitalBeds;

  /// No description provided for @hospitalFreeHead.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get hospitalFreeHead;

  /// No description provided for @hospitalWardSay.
  ///
  /// In en, this message translates to:
  /// **'{ward}, {taken} taken, {free} free'**
  String hospitalWardSay(Object ward, Object taken, Object free);

  /// No description provided for @hospitalNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs a person'**
  String get hospitalNeeds;

  /// No description provided for @hospitalNoNeeds.
  ///
  /// In en, this message translates to:
  /// **'Nothing waits'**
  String get hospitalNoNeeds;

  /// No description provided for @hospitalNeed.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, bed{{about} needs a bed} clean{Bed {about} is not clean} insurer{{about} waits for the insurer} nurse{{about}, 1 nurse short tonight} machine{{about} is overdue} order{Order of {about}} other{}}'**
  String hospitalNeed(String kind, Object about);

  /// No description provided for @hospitalMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String hospitalMin(Object n);

  /// No description provided for @hospitalCleanerCalled.
  ///
  /// In en, this message translates to:
  /// **'Cleaning is on its way'**
  String get hospitalCleanerCalled;

  /// No description provided for @hospitalOrderOf.
  ///
  /// In en, this message translates to:
  /// **'Order for {sum}?'**
  String hospitalOrderOf(Object sum);

  /// No description provided for @hospitalYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, order it'**
  String get hospitalYes;

  /// No description provided for @hospitalNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get hospitalNo;

  /// No description provided for @hospitalOrderYes.
  ///
  /// In en, this message translates to:
  /// **'The store can order'**
  String get hospitalOrderYes;

  /// No description provided for @hospitalOrderNo.
  ///
  /// In en, this message translates to:
  /// **'The store knows'**
  String get hospitalOrderNo;

  /// No description provided for @hospitalBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {no}'**
  String hospitalBed(Object no);

  /// No description provided for @hospitalBedGiven.
  ///
  /// In en, this message translates to:
  /// **'{name} gets bed {no}'**
  String hospitalBedGiven(Object name, Object no);

  /// No description provided for @hospitalIsClean.
  ///
  /// In en, this message translates to:
  /// **'Bed {no} is free'**
  String hospitalIsClean(Object no);

  /// No description provided for @hospitalGiveBed.
  ///
  /// In en, this message translates to:
  /// **'Give it to {name}'**
  String hospitalGiveBed(Object name);

  /// No description provided for @hospitalItIsClean.
  ///
  /// In en, this message translates to:
  /// **'It is clean'**
  String get hospitalItIsClean;

  /// No description provided for @hospitalBedFree.
  ///
  /// In en, this message translates to:
  /// **'Bed {no} can be cleaned'**
  String hospitalBedFree(Object no);

  /// No description provided for @hospitalNoLeavers.
  ///
  /// In en, this message translates to:
  /// **'Nobody leaves today'**
  String get hospitalNoLeavers;

  /// No description provided for @hospitalToldFor.
  ///
  /// In en, this message translates to:
  /// **'Told \"home today\", {span} ago'**
  String hospitalToldFor(Object span);

  /// No description provided for @hospitalHold.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, summary{Summary} bill{Bill} medicines{Medicines} other{}}'**
  String hospitalHold(String kind);

  /// No description provided for @hospitalReminded.
  ///
  /// In en, this message translates to:
  /// **'Reminded'**
  String get hospitalReminded;

  /// No description provided for @hospitalGone.
  ///
  /// In en, this message translates to:
  /// **'They have left'**
  String get hospitalGone;

  /// No description provided for @hospitalHoldsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing} other{{n} things}} left'**
  String hospitalHoldsLeft(num n);

  /// No description provided for @hospitalAlso.
  ///
  /// In en, this message translates to:
  /// **'Also leaving'**
  String get hospitalAlso;

  /// No description provided for @hospitalReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to leave'**
  String get hospitalReady;

  /// No description provided for @hospitalNoTheatre.
  ///
  /// In en, this message translates to:
  /// **'No operations today'**
  String get hospitalNoTheatre;

  /// No description provided for @hospitalRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {n}'**
  String hospitalRoom(Object n);

  /// No description provided for @hospitalStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, ward{On the ward} theatre{In theatre} recovery{Waking up} back{Back on the ward} other{}}'**
  String hospitalStage(String stage);

  /// No description provided for @hospitalOps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 operation} other{{n} operations}}'**
  String hospitalOps(num n);

  /// No description provided for @hospitalDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get hospitalDuty;

  /// No description provided for @hospitalShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get hospitalShift;

  /// No description provided for @hospitalShiftName.
  ///
  /// In en, this message translates to:
  /// **'{shift, select, morning{Morning} evening{Evening} night{Night} other{}}'**
  String hospitalShiftName(String shift);

  /// No description provided for @hospitalAllHere.
  ///
  /// In en, this message translates to:
  /// **'Everybody is here'**
  String get hospitalAllHere;

  /// No description provided for @hospitalShort.
  ///
  /// In en, this message translates to:
  /// **'{ward} tonight, 1 short'**
  String hospitalShort(Object ward);

  /// No description provided for @hospitalAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked'**
  String get hospitalAsked;

  /// No description provided for @hospitalFirstYes.
  ///
  /// In en, this message translates to:
  /// **'The first yes gets it'**
  String get hospitalFirstYes;

  /// No description provided for @hospitalAskAll.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Ask them} other{Ask all {n}}}'**
  String hospitalAskAll(num n);

  /// No description provided for @hospitalHere.
  ///
  /// In en, this message translates to:
  /// **'{here} of {need} here'**
  String hospitalHere(Object here, Object need);

  /// No description provided for @hospitalMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get hospitalMachines;

  /// No description provided for @hospitalMachine.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get hospitalMachine;

  /// No description provided for @hospitalNoMachines.
  ///
  /// In en, this message translates to:
  /// **'No machines yet'**
  String get hospitalNoMachines;

  /// No description provided for @hospitalDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get hospitalDays;

  /// No description provided for @hospitalMachineWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, pressure{Pressure test} calibration{Calibration} contract{Yearly contract} broken{Repair} daily{Yearly check} other{}}'**
  String hospitalMachineWhy(String why);

  /// No description provided for @hospitalMachineState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, stopped{Do not use} repair{In repair} ready{Ready} other{}}'**
  String hospitalMachineState(String state);

  /// No description provided for @hospitalLate.
  ///
  /// In en, this message translates to:
  /// **'{n} days late'**
  String hospitalLate(Object n);

  /// No description provided for @hospitalIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Today} other{in {n} days}}'**
  String hospitalIn(num n);

  /// No description provided for @hospitalEngineer.
  ///
  /// In en, this message translates to:
  /// **'Engineer'**
  String get hospitalEngineer;

  /// No description provided for @hospitalNotBooked.
  ///
  /// In en, this message translates to:
  /// **'Not booked'**
  String get hospitalNotBooked;

  /// No description provided for @hospitalOutOfUse.
  ///
  /// In en, this message translates to:
  /// **'Do not use'**
  String get hospitalOutOfUse;

  /// No description provided for @hospitalBookEngineer.
  ///
  /// In en, this message translates to:
  /// **'Book an engineer'**
  String get hospitalBookEngineer;

  /// No description provided for @hospitalWasteDone.
  ///
  /// In en, this message translates to:
  /// **'The round is saved'**
  String get hospitalWasteDone;

  /// No description provided for @hospitalKilos.
  ///
  /// In en, this message translates to:
  /// **'{n} kg went out'**
  String hospitalKilos(Object n);

  /// No description provided for @hospitalKiloWord.
  ///
  /// In en, this message translates to:
  /// **'Kilograms'**
  String get hospitalKiloWord;

  /// No description provided for @hospitalSlip.
  ///
  /// In en, this message translates to:
  /// **'Slip of the van'**
  String get hospitalSlip;

  /// No description provided for @hospitalTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a picture'**
  String get hospitalTakePhoto;

  /// No description provided for @hospitalSaveRound.
  ///
  /// In en, this message translates to:
  /// **'Save the round'**
  String get hospitalSaveRound;

  /// No description provided for @hospitalBag.
  ///
  /// In en, this message translates to:
  /// **'{bag, select, yellow{Yellow} red{Red} white{White} blue{Blue} other{}}'**
  String hospitalBag(String bag);

  /// No description provided for @hospitalAPatient.
  ///
  /// In en, this message translates to:
  /// **'A patient'**
  String get hospitalAPatient;

  /// No description provided for @hospitalWardFree.
  ///
  /// In en, this message translates to:
  /// **'{ward}, {free} free'**
  String hospitalWardFree(Object ward, Object free);

  /// No description provided for @hospitalOxygen.
  ///
  /// In en, this message translates to:
  /// **'oxygen'**
  String get hospitalOxygen;

  /// No description provided for @hospitalMove.
  ///
  /// In en, this message translates to:
  /// **'Move to another bed'**
  String get hospitalMove;

  /// No description provided for @hospitalMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Where does {name} go?'**
  String hospitalMoveTo(Object name);

  /// No description provided for @hospitalMoved.
  ///
  /// In en, this message translates to:
  /// **'{name} is now in bed {no}'**
  String hospitalMoved(Object name, Object no);

  /// No description provided for @hospitalWeek.
  ///
  /// In en, this message translates to:
  /// **'The week'**
  String get hospitalWeek;

  /// No description provided for @hospitalDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get hospitalDay;

  /// No description provided for @hospitalPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get hospitalPerson;

  /// No description provided for @hospitalOff.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get hospitalOff;

  /// No description provided for @hospitalOnLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get hospitalOnLeave;

  /// No description provided for @hospitalLeaveAsks.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Leave} other{Leave, {n} ask}}'**
  String hospitalLeaveAsks(num n);

  /// No description provided for @hospitalLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Who asks for leave?'**
  String get hospitalLeaveTitle;

  /// No description provided for @hospitalNoLeave.
  ///
  /// In en, this message translates to:
  /// **'Nobody asks for leave'**
  String get hospitalNoLeave;

  /// No description provided for @hospitalTakes.
  ///
  /// In en, this message translates to:
  /// **'{name} takes the shift'**
  String hospitalTakes(Object name);

  /// No description provided for @hospitalRest.
  ///
  /// In en, this message translates to:
  /// **'Only {n} hours of rest'**
  String hospitalRest(Object n);

  /// No description provided for @hospitalRestWhat.
  ///
  /// In en, this message translates to:
  /// **'Eleven hours between two shifts are usual.'**
  String get hospitalRestWhat;

  /// No description provided for @hospitalPlanAnyway.
  ///
  /// In en, this message translates to:
  /// **'Plan it anyway'**
  String get hospitalPlanAnyway;

  /// No description provided for @hospitalQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get hospitalQuality;

  /// No description provided for @hospitalLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get hospitalLicences;

  /// No description provided for @hospitalNothingWrong.
  ///
  /// In en, this message translates to:
  /// **'Nothing was reported'**
  String get hospitalNothingWrong;

  /// No description provided for @hospitalCount.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, fall{falls} medicine{medicines} needle{needles} other{}}'**
  String hospitalCount(String kind);

  /// No description provided for @hospitalThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get hospitalThisMonth;

  /// No description provided for @hospitalNeedsAnswer.
  ///
  /// In en, this message translates to:
  /// **'What changes?'**
  String get hospitalNeedsAnswer;

  /// No description provided for @hospitalAllAnswered.
  ///
  /// In en, this message translates to:
  /// **'All have an answer'**
  String get hospitalAllAnswered;

  /// No description provided for @hospitalChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get hospitalChanged;

  /// No description provided for @hospitalHurt.
  ///
  /// In en, this message translates to:
  /// **'Hurt'**
  String get hospitalHurt;

  /// No description provided for @hospitalWhatChanges.
  ///
  /// In en, this message translates to:
  /// **'What changes from now on'**
  String get hospitalWhatChanges;

  /// No description provided for @hospitalNewPaper.
  ///
  /// In en, this message translates to:
  /// **'The new one is here'**
  String get hospitalNewPaper;

  /// No description provided for @hospitalPaperAsked.
  ///
  /// In en, this message translates to:
  /// **'New one asked for'**
  String get hospitalPaperAsked;

  /// No description provided for @hospitalEnds.
  ///
  /// In en, this message translates to:
  /// **'Valid until'**
  String get hospitalEnds;

  /// No description provided for @hospitalAddPaper.
  ///
  /// In en, this message translates to:
  /// **'Add a licence'**
  String get hospitalAddPaper;

  /// No description provided for @hospitalNoPapers.
  ///
  /// In en, this message translates to:
  /// **'No licences yet'**
  String get hospitalNoPapers;

  /// No description provided for @hospitalPaperName.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get hospitalPaperName;

  /// No description provided for @hospitalPaperNo.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get hospitalPaperNo;

  /// No description provided for @hospitalChooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose a day'**
  String get hospitalChooseDay;

  /// No description provided for @hospitalAddMachine.
  ///
  /// In en, this message translates to:
  /// **'Add a machine'**
  String get hospitalAddMachine;

  /// No description provided for @hospitalMachineName.
  ///
  /// In en, this message translates to:
  /// **'Name of the machine'**
  String get hospitalMachineName;

  /// No description provided for @hospitalPlace.
  ///
  /// In en, this message translates to:
  /// **'Where it stands'**
  String get hospitalPlace;

  /// No description provided for @hospitalNextCheck.
  ///
  /// In en, this message translates to:
  /// **'Next check'**
  String get hospitalNextCheck;

  /// No description provided for @hospitalServiced.
  ///
  /// In en, this message translates to:
  /// **'The engineer was here'**
  String get hospitalServiced;

  /// No description provided for @hospitalServicedBy.
  ///
  /// In en, this message translates to:
  /// **'Who did it?'**
  String get hospitalServicedBy;

  /// No description provided for @hospitalPast.
  ///
  /// In en, this message translates to:
  /// **'Done before'**
  String get hospitalPast;

  /// No description provided for @hospitalRounds.
  ///
  /// In en, this message translates to:
  /// **'Earlier rounds'**
  String get hospitalRounds;

  /// No description provided for @hospitalDropPaper.
  ///
  /// In en, this message translates to:
  /// **'Drop the paper here'**
  String get hospitalDropPaper;

  /// No description provided for @hospitalWithPaper.
  ///
  /// In en, this message translates to:
  /// **'{day}, with paper'**
  String hospitalWithPaper(String day);

  /// No description provided for @hospitalAddScan.
  ///
  /// In en, this message translates to:
  /// **'Add the paper'**
  String get hospitalAddScan;

  /// No description provided for @hospitalStaysOut.
  ///
  /// In en, this message translates to:
  /// **'Out of use until an engineer has passed it'**
  String get hospitalStaysOut;

  /// No description provided for @hospitalBackInUse.
  ///
  /// In en, this message translates to:
  /// **'Use it again?'**
  String get hospitalBackInUse;

  /// No description provided for @hospitalBackInUseYes.
  ///
  /// In en, this message translates to:
  /// **'It can be used'**
  String get hospitalBackInUseYes;

  /// No description provided for @hospitalCheckResult.
  ///
  /// In en, this message translates to:
  /// **'{passed, select, yes{Passed} no{Failed} other{}}'**
  String hospitalCheckResult(String passed);

  /// No description provided for @hospitalCheckAsk.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get hospitalCheckAsk;

  /// No description provided for @hospitalCheckDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the check'**
  String get hospitalCheckDay;

  /// No description provided for @hospitalCheckPaper.
  ///
  /// In en, this message translates to:
  /// **'Number on the certificate'**
  String get hospitalCheckPaper;

  /// No description provided for @hospitalOther.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get hospitalOther;

  /// No description provided for @hospitalCompany.
  ///
  /// In en, this message translates to:
  /// **'Name of the company'**
  String get hospitalCompany;

  /// No description provided for @hospitalRestHours.
  ///
  /// In en, this message translates to:
  /// **'{n} hours of rest'**
  String hospitalRestHours(Object n);

  /// No description provided for @hospitalRestDays.
  ///
  /// In en, this message translates to:
  /// **'No shift tomorrow'**
  String get hospitalRestDays;

  /// No description provided for @hospitalNobodyRested.
  ///
  /// In en, this message translates to:
  /// **'Nobody of this ward is free and rested.'**
  String get hospitalNobodyRested;

  /// No description provided for @labSamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get labSamples;

  /// No description provided for @labOpen.
  ///
  /// In en, this message translates to:
  /// **'in the lab'**
  String get labOpen;

  /// No description provided for @labToSign.
  ///
  /// In en, this message translates to:
  /// **'to sign'**
  String get labToSign;

  /// No description provided for @labLate.
  ///
  /// In en, this message translates to:
  /// **'late'**
  String get labLate;

  /// No description provided for @labScanTube.
  ///
  /// In en, this message translates to:
  /// **'Scan a tube'**
  String get labScanTube;

  /// No description provided for @labNoTubes.
  ///
  /// In en, this message translates to:
  /// **'No samples yet'**
  String get labNoTubes;

  /// No description provided for @labShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get labShow;

  /// No description provided for @labInLab.
  ///
  /// In en, this message translates to:
  /// **'In the lab'**
  String get labInLab;

  /// No description provided for @labReleased.
  ///
  /// In en, this message translates to:
  /// **'Released'**
  String get labReleased;

  /// No description provided for @labTube.
  ///
  /// In en, this message translates to:
  /// **'Tube'**
  String get labTube;

  /// No description provided for @labPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get labPatient;

  /// No description provided for @labTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get labTests;

  /// No description provided for @labWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get labWhere;

  /// No description provided for @labDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get labDue;

  /// No description provided for @labTrouble.
  ///
  /// In en, this message translates to:
  /// **'{what, select, clotted{Clotted} little{Too little blood} other{}}'**
  String labTrouble(String what);

  /// No description provided for @labTroubleWhat.
  ///
  /// In en, this message translates to:
  /// **'It has to be collected again.'**
  String get labTroubleWhat;

  /// No description provided for @labStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, collected{Collected} received{Received} running{On the machine} checked{First check done} released{Released} other{}}'**
  String labStage(String stage);

  /// No description provided for @labNoTube.
  ///
  /// In en, this message translates to:
  /// **'No tube with this number'**
  String get labNoTube;

  /// No description provided for @labTubeNo.
  ///
  /// In en, this message translates to:
  /// **'Tube {no}'**
  String labTubeNo(Object no);

  /// No description provided for @labAgain.
  ///
  /// In en, this message translates to:
  /// **'Collect it again'**
  String get labAgain;

  /// No description provided for @labAgainAsked.
  ///
  /// In en, this message translates to:
  /// **'The ward will collect it again'**
  String get labAgainAsked;

  /// No description provided for @labReceive.
  ///
  /// In en, this message translates to:
  /// **'It has arrived'**
  String get labReceive;

  /// No description provided for @labStart.
  ///
  /// In en, this message translates to:
  /// **'Put it on the machine'**
  String get labStart;

  /// No description provided for @labEnter.
  ///
  /// In en, this message translates to:
  /// **'Look over the results'**
  String get labEnter;

  /// No description provided for @labType.
  ///
  /// In en, this message translates to:
  /// **'Write down the results'**
  String get labType;

  /// No description provided for @labTypeFrom.
  ///
  /// In en, this message translates to:
  /// **'Type what {machine} shows.'**
  String labTypeFrom(Object machine);

  /// No description provided for @labInWords.
  ///
  /// In en, this message translates to:
  /// **'Result in words'**
  String get labInWords;

  /// No description provided for @labGrownUps.
  ///
  /// In en, this message translates to:
  /// **'These ranges are for grown-ups.'**
  String get labGrownUps;

  /// No description provided for @labNoneDoes.
  ///
  /// In en, this message translates to:
  /// **'No machine here does {test}'**
  String labNoneDoes(Object test);

  /// No description provided for @labControlFirst.
  ///
  /// In en, this message translates to:
  /// **'{machine}: run the control first'**
  String labControlFirst(Object machine);

  /// No description provided for @labWaitsSign.
  ///
  /// In en, this message translates to:
  /// **'Waits for the pathologist'**
  String get labWaitsSign;

  /// No description provided for @labPrintReport.
  ///
  /// In en, this message translates to:
  /// **'Print the report'**
  String get labPrintReport;

  /// No description provided for @labFirstDone.
  ///
  /// In en, this message translates to:
  /// **'First check done, one to go'**
  String get labFirstDone;

  /// No description provided for @labResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get labResults;

  /// No description provided for @labFromMachine.
  ///
  /// In en, this message translates to:
  /// **'From {machine}. Change only what is wrong.'**
  String labFromMachine(Object machine);

  /// No description provided for @labFirstCheck.
  ///
  /// In en, this message translates to:
  /// **'First check done'**
  String get labFirstCheck;

  /// No description provided for @labRange.
  ///
  /// In en, this message translates to:
  /// **'Usual range {lo} to {hi}'**
  String labRange(Object lo, Object hi);

  /// No description provided for @labToSignTitle.
  ///
  /// In en, this message translates to:
  /// **'To sign'**
  String get labToSignTitle;

  /// No description provided for @labAllSigned.
  ///
  /// In en, this message translates to:
  /// **'Nothing waits for you'**
  String get labAllSigned;

  /// No description provided for @labCritical.
  ///
  /// In en, this message translates to:
  /// **'{name}: call now'**
  String labCritical(Object name);

  /// No description provided for @labOffIn.
  ///
  /// In en, this message translates to:
  /// **'{n} out of range, {tests}'**
  String labOffIn(Object n, Object tests);

  /// No description provided for @labDoctorKnows.
  ///
  /// In en, this message translates to:
  /// **'The doctor knows'**
  String get labDoctorKnows;

  /// No description provided for @labCallFirst.
  ///
  /// In en, this message translates to:
  /// **'Call the doctor first'**
  String get labCallFirst;

  /// No description provided for @labFirstBy.
  ///
  /// In en, this message translates to:
  /// **'First check: {name}'**
  String labFirstBy(Object name);

  /// No description provided for @labLast.
  ///
  /// In en, this message translates to:
  /// **'Last time {value}'**
  String labLast(Object value);

  /// No description provided for @labRunAgain.
  ///
  /// In en, this message translates to:
  /// **'Run again'**
  String get labRunAgain;

  /// No description provided for @labRunsAgain.
  ///
  /// In en, this message translates to:
  /// **'It runs again'**
  String get labRunsAgain;

  /// No description provided for @labSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get labSign;

  /// No description provided for @labIsReleased.
  ///
  /// In en, this message translates to:
  /// **'Released to the doctor'**
  String get labIsReleased;

  /// No description provided for @labCallNow.
  ///
  /// In en, this message translates to:
  /// **'Call now'**
  String get labCallNow;

  /// No description provided for @labOnDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get labOnDuty;

  /// No description provided for @labCallPretend.
  ///
  /// In en, this message translates to:
  /// **'This sample makes no calls'**
  String get labCallPretend;

  /// No description provided for @labIfNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'If there is no answer'**
  String get labIfNoAnswer;

  /// No description provided for @labReadBack.
  ///
  /// In en, this message translates to:
  /// **'The doctor read the value back'**
  String get labReadBack;

  /// No description provided for @labReached.
  ///
  /// In en, this message translates to:
  /// **'The doctor knows'**
  String get labReached;

  /// No description provided for @labCallNoted.
  ///
  /// In en, this message translates to:
  /// **'Call noted with the time'**
  String get labCallNoted;

  /// No description provided for @labRound.
  ///
  /// In en, this message translates to:
  /// **'Collection round'**
  String get labRound;

  /// No description provided for @labNoRound.
  ///
  /// In en, this message translates to:
  /// **'Nothing to collect'**
  String get labNoRound;

  /// No description provided for @labRoundSay.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} collected'**
  String labRoundSay(Object done, Object all);

  /// No description provided for @labBox.
  ///
  /// In en, this message translates to:
  /// **'Box at 5 °C, oldest tube 25 min'**
  String get labBox;

  /// No description provided for @labCollect.
  ///
  /// In en, this message translates to:
  /// **'Collect'**
  String get labCollect;

  /// No description provided for @labWhyNot.
  ///
  /// In en, this message translates to:
  /// **'Why not?'**
  String get labWhyNot;

  /// No description provided for @labReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, away{Not in bed} vein{No vein found} food{Has eaten} no{Does not want it} other{}}'**
  String labReason(String why);

  /// No description provided for @labWardTold.
  ///
  /// In en, this message translates to:
  /// **'The ward knows'**
  String get labWardTold;

  /// No description provided for @labCollected.
  ///
  /// In en, this message translates to:
  /// **'All tubes taken'**
  String get labCollected;

  /// No description provided for @labNote.
  ///
  /// In en, this message translates to:
  /// **'{note, select, bleeds{Bleeds easily. Press for 5 minutes.} other{}}'**
  String labNote(String note);

  /// No description provided for @labPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get labPerson;

  /// No description provided for @labPersonRight.
  ///
  /// In en, this message translates to:
  /// **'Right person'**
  String get labPersonRight;

  /// No description provided for @labPersonAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask for the name'**
  String get labPersonAsk;

  /// No description provided for @labScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get labScan;

  /// No description provided for @labColour.
  ///
  /// In en, this message translates to:
  /// **'{colour, select, yellow{Yellow tube} purple{Purple tube} grey{Grey tube} other{}}'**
  String labColour(String colour);

  /// No description provided for @labCouldNot.
  ///
  /// In en, this message translates to:
  /// **'Could not collect'**
  String get labCouldNot;

  /// No description provided for @labMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get labMachines;

  /// No description provided for @labNoMachines.
  ///
  /// In en, this message translates to:
  /// **'No machines listed yet'**
  String get labNoMachines;

  /// No description provided for @labControlOk.
  ///
  /// In en, this message translates to:
  /// **'Control passed'**
  String get labControlOk;

  /// No description provided for @labOut.
  ///
  /// In en, this message translates to:
  /// **'out'**
  String get labOut;

  /// No description provided for @labRunning.
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get labRunning;

  /// No description provided for @labControlSay.
  ///
  /// In en, this message translates to:
  /// **'Last controls: {values}'**
  String labControlSay(Object values);

  /// No description provided for @labControlDue.
  ///
  /// In en, this message translates to:
  /// **'Control is due'**
  String get labControlDue;

  /// No description provided for @labRunControl.
  ///
  /// In en, this message translates to:
  /// **'Run the control'**
  String get labRunControl;

  /// No description provided for @labPickup.
  ///
  /// In en, this message translates to:
  /// **'Next pickup {time}'**
  String labPickup(Object time);

  /// No description provided for @labControlPassed.
  ///
  /// In en, this message translates to:
  /// **'Control passed {time}'**
  String labControlPassed(Object time);

  /// No description provided for @labScans.
  ///
  /// In en, this message translates to:
  /// **'Scan room'**
  String get labScans;

  /// No description provided for @labNoScans.
  ///
  /// In en, this message translates to:
  /// **'No scans today'**
  String get labNoScans;

  /// No description provided for @labFormFirst.
  ///
  /// In en, this message translates to:
  /// **'Form F comes first'**
  String get labFormFirst;

  /// No description provided for @labToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get labToday;

  /// No description provided for @labScanState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, waiting{Waiting} inside{Inside now} toReport{To report} signed{Signed} other{}}'**
  String labScanState(String state);

  /// No description provided for @labFillForm.
  ///
  /// In en, this message translates to:
  /// **'Fill Form F'**
  String get labFillForm;

  /// No description provided for @labCallIn.
  ///
  /// In en, this message translates to:
  /// **'Call in'**
  String get labCallIn;

  /// No description provided for @labScanDone.
  ///
  /// In en, this message translates to:
  /// **'Scan is done'**
  String get labScanDone;

  /// No description provided for @labSeeReport.
  ///
  /// In en, this message translates to:
  /// **'See the report'**
  String get labSeeReport;

  /// No description provided for @labWriteReport.
  ///
  /// In en, this message translates to:
  /// **'Write the report'**
  String get labWriteReport;

  /// No description provided for @labForm.
  ///
  /// In en, this message translates to:
  /// **'Form F'**
  String get labForm;

  /// No description provided for @labFormSaved.
  ///
  /// In en, this message translates to:
  /// **'Form F is whole'**
  String get labFormSaved;

  /// No description provided for @labWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get labWeek;

  /// No description provided for @labReasonFor.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get labReasonFor;

  /// No description provided for @labAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by'**
  String get labAskedBy;

  /// No description provided for @labPatientSays.
  ///
  /// In en, this message translates to:
  /// **'Patient: I do not want to know the sex.'**
  String get labPatientSays;

  /// No description provided for @labDoctorSays.
  ///
  /// In en, this message translates to:
  /// **'Doctor: I have not told the sex.'**
  String get labDoctorSays;

  /// No description provided for @labRegister.
  ///
  /// In en, this message translates to:
  /// **'Form F register'**
  String get labRegister;

  /// No description provided for @labNoForms.
  ///
  /// In en, this message translates to:
  /// **'No forms yet'**
  String get labNoForms;

  /// No description provided for @labFormsWhole.
  ///
  /// In en, this message translates to:
  /// **'All forms are complete'**
  String get labFormsWhole;

  /// No description provided for @labFormGaps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 form has a gap} other{{n} forms have gaps}}'**
  String labFormGaps(num n);

  /// No description provided for @labReportDue.
  ///
  /// In en, this message translates to:
  /// **'Monthly report due 5 July'**
  String get labReportDue;

  /// No description provided for @labMakeReport.
  ///
  /// In en, this message translates to:
  /// **'Print the report'**
  String get labMakeReport;

  /// No description provided for @labNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get labNo;

  /// No description provided for @labDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get labDay;

  /// No description provided for @labFormShort.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get labFormShort;

  /// No description provided for @labWhole.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get labWhole;

  /// No description provided for @labSignMissing.
  ///
  /// In en, this message translates to:
  /// **'Signature missing'**
  String get labSignMissing;

  /// No description provided for @labReport.
  ///
  /// In en, this message translates to:
  /// **'Scan report'**
  String get labReport;

  /// No description provided for @labReportSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed and sent'**
  String get labReportSigned;

  /// No description provided for @labPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, lungs{Lungs} heart{Heart} bones{Bones} liver{Liver} gallbladder{Gallbladder} kidneys{Kidneys} spleen{Spleen} bladder{Bladder} bone{Bone} joint{Joint} soft{Around the bone} right{Right breast} left{Left breast} armpits{Armpits} heartbeat{Heartbeat} growth{Growth} water{Water around the baby} placenta{Placenta} other{}}'**
  String labPart(String part);

  /// No description provided for @labUsual.
  ///
  /// In en, this message translates to:
  /// **'Usual'**
  String get labUsual;

  /// No description provided for @labWhatYouSee.
  ///
  /// In en, this message translates to:
  /// **'What you see'**
  String get labWhatYouSee;

  /// No description provided for @labInShort.
  ///
  /// In en, this message translates to:
  /// **'In short'**
  String get labInShort;

  /// No description provided for @labControlFailed.
  ///
  /// In en, this message translates to:
  /// **'Control failed {time}. The machine stands still.'**
  String labControlFailed(Object time);

  /// No description provided for @labControlAgain.
  ///
  /// In en, this message translates to:
  /// **'Run the control again'**
  String get labControlAgain;

  /// No description provided for @labControlStops.
  ///
  /// In en, this message translates to:
  /// **'{name} takes no tubes now'**
  String labControlStops(Object name);

  /// No description provided for @labControlValue.
  ///
  /// In en, this message translates to:
  /// **'What did the control give?'**
  String get labControlValue;

  /// No description provided for @labControlRange.
  ///
  /// In en, this message translates to:
  /// **'It should be {lo} to {hi}'**
  String labControlRange(Object lo, Object hi);

  /// No description provided for @labWhichMachine.
  ///
  /// In en, this message translates to:
  /// **'On which machine?'**
  String get labWhichMachine;

  /// No description provided for @labAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get labAddPerson;

  /// No description provided for @labAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the list'**
  String labAdded(Object name);

  /// No description provided for @labCounter.
  ///
  /// In en, this message translates to:
  /// **'Lab counter'**
  String get labCounter;

  /// No description provided for @labPickTest.
  ///
  /// In en, this message translates to:
  /// **'Pick a test'**
  String get labPickTest;

  /// No description provided for @labAgainType.
  ///
  /// In en, this message translates to:
  /// **'{name}: type it again'**
  String labAgainType(Object name);

  /// No description provided for @labAgainWhy.
  ///
  /// In en, this message translates to:
  /// **'It is far out of range.'**
  String get labAgainWhy;

  /// No description provided for @labAgainSame.
  ///
  /// In en, this message translates to:
  /// **'It is the same'**
  String get labAgainSame;

  /// No description provided for @labNotSame.
  ///
  /// In en, this message translates to:
  /// **'Not the same as before. Look at the machine.'**
  String get labNotSame;

  /// No description provided for @labComment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get labComment;

  /// No description provided for @labCommentAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a comment'**
  String get labCommentAdd;

  /// No description provided for @labCommentChange.
  ///
  /// In en, this message translates to:
  /// **'Change the comment'**
  String get labCommentChange;

  /// No description provided for @labCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the report'**
  String get labCorrect;

  /// No description provided for @labCorrectWhat.
  ///
  /// In en, this message translates to:
  /// **'The doctor gets both values.'**
  String get labCorrectWhat;

  /// No description provided for @labCorrectSign.
  ///
  /// In en, this message translates to:
  /// **'Sign the new report'**
  String get labCorrectSign;

  /// No description provided for @labCorrectedSent.
  ///
  /// In en, this message translates to:
  /// **'The doctor gets the new report'**
  String get labCorrectedSent;

  /// No description provided for @labCorrectedWas.
  ///
  /// In en, this message translates to:
  /// **'{name} corrected, was {value}'**
  String labCorrectedWas(Object name, Object value);

  /// No description provided for @labWhichValue.
  ///
  /// In en, this message translates to:
  /// **'Which value?'**
  String get labWhichValue;

  /// No description provided for @labRightValue.
  ///
  /// In en, this message translates to:
  /// **'Right value: {name}, {unit}'**
  String labRightValue(Object name, Object unit);

  /// No description provided for @labWas.
  ///
  /// In en, this message translates to:
  /// **'It says {value}'**
  String labWas(Object value);

  /// No description provided for @labWhyWrong.
  ///
  /// In en, this message translates to:
  /// **'What was wrong?'**
  String get labWhyWrong;

  /// No description provided for @labPictures.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No pictures yet} =1{1 picture} other{{n} pictures}}'**
  String labPictures(num n);

  /// No description provided for @labCannotWait.
  ///
  /// In en, this message translates to:
  /// **'This cannot wait. A doctor has to know now.'**
  String get labCannotWait;

  /// No description provided for @labToldTo.
  ///
  /// In en, this message translates to:
  /// **'{name} knows'**
  String labToldTo(Object name);

  /// No description provided for @labSaidBack.
  ///
  /// In en, this message translates to:
  /// **'The doctor said it back'**
  String get labSaidBack;

  /// No description provided for @labCallWho.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String labCallWho(Object name);

  /// No description provided for @labFormOf.
  ///
  /// In en, this message translates to:
  /// **'No. {no}, week {week}, {day}'**
  String labFormOf(Object no, Object week, Object day);

  /// No description provided for @labFormSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name}, {day}'**
  String labFormSignedBy(Object name, Object day);

  /// No description provided for @labFormNever.
  ///
  /// In en, this message translates to:
  /// **'The sex of the baby is asked and written nowhere.'**
  String get labFormNever;

  /// No description provided for @labRelative.
  ///
  /// In en, this message translates to:
  /// **'Husband or father'**
  String get labRelative;

  /// No description provided for @labAddress.
  ///
  /// In en, this message translates to:
  /// **'Full address'**
  String get labAddress;

  /// No description provided for @labChildren.
  ///
  /// In en, this message translates to:
  /// **'Living children'**
  String get labChildren;

  /// No description provided for @labChildrenSay.
  ///
  /// In en, this message translates to:
  /// **'{sons} sons, {daughters} daughters'**
  String labChildrenSay(Object sons, Object daughters);

  /// No description provided for @labSons.
  ///
  /// In en, this message translates to:
  /// **'Sons'**
  String get labSons;

  /// No description provided for @labDaughters.
  ///
  /// In en, this message translates to:
  /// **'Daughters'**
  String get labDaughters;

  /// No description provided for @labNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get labNotAsked;

  /// No description provided for @labNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get labNone;

  /// No description provided for @labNoneOf.
  ///
  /// In en, this message translates to:
  /// **'{name}: none'**
  String labNoneOf(Object name);

  /// No description provided for @labFormReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, dates{Age of the pregnancy} growth{Growth of the baby} bleeding{Bleeding} position{How the baby lies} water{Water around the baby} pain{Pain} other{}}'**
  String labFormReason(String reason);

  /// No description provided for @labNeeded.
  ///
  /// In en, this message translates to:
  /// **'Still needed'**
  String get labNeeded;

  /// No description provided for @labSignForm.
  ///
  /// In en, this message translates to:
  /// **'Sign Form F'**
  String get labSignForm;

  /// No description provided for @labPrintForm.
  ///
  /// In en, this message translates to:
  /// **'Print the form'**
  String get labPrintForm;

  /// No description provided for @labAskToSign.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to sign'**
  String labAskToSign(Object name);

  /// No description provided for @labAskedToSign.
  ///
  /// In en, this message translates to:
  /// **'{name} was asked to sign'**
  String labAskedToSign(Object name);

  /// No description provided for @labGapsIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line missing} other{{n} lines missing}}'**
  String labGapsIn(num n);

  /// No description provided for @linkPagesMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get linkPagesMessage;

  /// No description provided for @linkPagesSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get linkPagesSend;

  /// No description provided for @linkPagesCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String linkPagesCall(String name);

  /// No description provided for @linkPagesSample.
  ///
  /// In en, this message translates to:
  /// **'Sample chat'**
  String get linkPagesSample;

  /// No description provided for @linkPagesNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing here is sent'**
  String get linkPagesNothingSent;

  /// No description provided for @linkPagesNobodyCalled.
  ///
  /// In en, this message translates to:
  /// **'Only a sample. Nobody is called.'**
  String get linkPagesNobodyCalled;

  /// No description provided for @linkPagesAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get linkPagesAnswers;

  /// No description provided for @linkPagesFromDoctor.
  ///
  /// In en, this message translates to:
  /// **'{time}, from the doctor'**
  String linkPagesFromDoctor(String time);

  /// No description provided for @linkPagesAutomatic.
  ///
  /// In en, this message translates to:
  /// **'{time}, automatic'**
  String linkPagesAutomatic(String time);

  /// No description provided for @linkPagesDayAfter.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Day of the visit} other{Day {n} after the visit}}'**
  String linkPagesDayAfter(int n);

  /// No description provided for @linkPagesChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get linkPagesChat;

  /// No description provided for @linkPagesNoChat.
  ///
  /// In en, this message translates to:
  /// **'This chat is not here'**
  String get linkPagesNoChat;

  /// No description provided for @linkPagesNoChatNote.
  ///
  /// In en, this message translates to:
  /// **'It may be older than the list of follow-ups.'**
  String get linkPagesNoChatNote;

  /// No description provided for @linkPagesMessagesOff.
  ///
  /// In en, this message translates to:
  /// **'They stopped messages. Please call.'**
  String get linkPagesMessagesOff;

  /// No description provided for @linkPagesYourVisit.
  ///
  /// In en, this message translates to:
  /// **'Your visit'**
  String get linkPagesYourVisit;

  /// No description provided for @linkPagesNoVisit.
  ///
  /// In en, this message translates to:
  /// **'This link shows no visit'**
  String get linkPagesNoVisit;

  /// No description provided for @linkPagesNoVisitNote.
  ///
  /// In en, this message translates to:
  /// **'Ask the clinic to send it again.'**
  String get linkPagesNoVisitNote;

  /// No description provided for @linkPagesDailyTablets.
  ///
  /// In en, this message translates to:
  /// **'Tablets'**
  String get linkPagesDailyTablets;

  /// No description provided for @linkPagesMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get linkPagesMedicines;

  /// No description provided for @linkPagesReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get linkPagesReminders;

  /// No description provided for @linkPagesOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get linkPagesOn;

  /// No description provided for @linkPagesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get linkPagesOff;

  /// No description provided for @linkPagesSomeOn.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all}'**
  String linkPagesSomeOn(int n, int all);

  /// No description provided for @linkPagesAskAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount is not written here. Ask the clinic.'**
  String get linkPagesAskAmount;

  /// No description provided for @linkPagesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get linkPagesClose;

  /// No description provided for @linkPagesRemindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get linkPagesRemindMe;

  /// No description provided for @linkPagesNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Your phone does not allow notifications, so nothing is on.'**
  String get linkPagesNoNotifications;

  /// No description provided for @linkPagesOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get linkPagesOpenSettings;

  /// No description provided for @linkPagesNext.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get linkPagesNext;

  /// No description provided for @linkPagesBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get linkPagesBooked;

  /// No description provided for @linkPagesCallToChange.
  ///
  /// In en, this message translates to:
  /// **'Call to change it'**
  String get linkPagesCallToChange;

  /// No description provided for @linkPagesCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get linkPagesCheckIn;

  /// No description provided for @linkPagesSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get linkPagesSent;

  /// No description provided for @linkPagesLog.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, glucose{Log sugar} other{Log a reading}}'**
  String linkPagesLog(String measure);

  /// No description provided for @linkPagesTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get linkPagesTests;

  /// No description provided for @linkPagesInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In 1 month} other{In {n} months}}'**
  String linkPagesInMonths(int n);

  /// No description provided for @linkPagesTestsBy.
  ///
  /// In en, this message translates to:
  /// **'Tests, by {date}'**
  String linkPagesTestsBy(String date);

  /// No description provided for @linkPagesAnyLab.
  ///
  /// In en, this message translates to:
  /// **'At a lab you choose'**
  String get linkPagesAnyLab;

  /// No description provided for @linkPagesMyRecord.
  ///
  /// In en, this message translates to:
  /// **'Your record'**
  String get linkPagesMyRecord;

  /// No description provided for @linkPagesDoctorGets.
  ///
  /// In en, this message translates to:
  /// **'{doctor} gets your check-in.'**
  String linkPagesDoctorGets(String doctor);

  /// No description provided for @linkPagesAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get linkPagesAdvice;

  /// No description provided for @linkPagesTranslated.
  ///
  /// In en, this message translates to:
  /// **'Translated by a machine from: {original}'**
  String linkPagesTranslated(String original);

  /// No description provided for @linkPagesSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {doctor}'**
  String linkPagesSignedBy(String doctor);

  /// No description provided for @linkPagesPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get linkPagesPrescription;

  /// No description provided for @linkPagesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download prescription'**
  String get linkPagesDownload;

  /// No description provided for @linkPagesValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get linkPagesValue;

  /// No description provided for @linkPagesValueIn.
  ///
  /// In en, this message translates to:
  /// **'Value in {unit}'**
  String linkPagesValueIn(String unit);

  /// No description provided for @linkPagesNumberNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get linkPagesNumberNeeded;

  /// No description provided for @linkPagesNumberBetween.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {low} to {high}'**
  String linkPagesNumberBetween(String low, String high);

  /// No description provided for @linkPagesOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Kept on this phone only'**
  String get linkPagesOnlyHere;

  /// No description provided for @linkPagesSavedHere.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get linkPagesSavedHere;

  /// No description provided for @linkPagesDayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Day {n} check-in'**
  String linkPagesDayCheckIn(int n);

  /// No description provided for @linkPagesStep.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {of}'**
  String linkPagesStep(int at, int of);

  /// No description provided for @linkPagesHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get linkPagesHowAreYou;

  /// No description provided for @linkPagesDaysOn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day on {medicine}} other{{n} days on {medicine}}}'**
  String linkPagesDaysOn(int n, String medicine);

  /// No description provided for @linkPagesSinceVisit.
  ///
  /// In en, this message translates to:
  /// **'Since the visit on {date}'**
  String linkPagesSinceVisit(String date);

  /// No description provided for @linkPagesAnyOfThese.
  ///
  /// In en, this message translates to:
  /// **'Any of these?'**
  String get linkPagesAnyOfThese;

  /// No description provided for @linkPagesAllThatFit.
  ///
  /// In en, this message translates to:
  /// **'Pick all that fit'**
  String get linkPagesAllThatFit;

  /// No description provided for @linkPagesNoneOfThese.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get linkPagesNoneOfThese;

  /// No description provided for @linkPagesAnythingElse.
  ///
  /// In en, this message translates to:
  /// **'Anything else for {doctor}?'**
  String linkPagesAnythingElse(String doctor);

  /// No description provided for @linkPagesCanBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'You can leave it empty'**
  String get linkPagesCanBeEmpty;

  /// No description provided for @linkPagesYourWords.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get linkPagesYourWords;

  /// No description provided for @linkPagesUnwell.
  ///
  /// In en, this message translates to:
  /// **'Faint or very unwell?'**
  String get linkPagesUnwell;

  /// No description provided for @linkPagesUnwellNow.
  ///
  /// In en, this message translates to:
  /// **'Call 112 or go to the nearest hospital now.'**
  String get linkPagesUnwellNow;

  /// No description provided for @linkPagesUnwellNoWait.
  ///
  /// In en, this message translates to:
  /// **'Call 112 or go to the nearest hospital. Don’t wait for a reply.'**
  String get linkPagesUnwellNoWait;

  /// No description provided for @linkPagesNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get linkPagesNextStep;

  /// No description provided for @linkPagesSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {doctor}'**
  String linkPagesSendTo(String doctor);

  /// No description provided for @linkPagesSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {doctor}'**
  String linkPagesSentTo(String doctor);

  /// No description provided for @linkPagesNotRead.
  ///
  /// In en, this message translates to:
  /// **'The doctor may not have read it yet.'**
  String get linkPagesNotRead;

  /// No description provided for @linkPagesWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who sees your record'**
  String get linkPagesWhoCanSee;

  /// No description provided for @linkPagesUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String linkPagesUntil(String date);

  /// No description provided for @linkPagesNeverOpened.
  ///
  /// In en, this message translates to:
  /// **'Not opened yet'**
  String get linkPagesNeverOpened;

  /// No description provided for @linkPagesKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{Visits} prescription{Prescriptions} diagnosticReport{Lab reports} wellness{Home readings} immunization{Vaccines} invoice{Bills} dischargeSummary{Hospital stays} other{Other papers}}'**
  String linkPagesKind(String kind);

  /// No description provided for @linkPagesNobody.
  ///
  /// In en, this message translates to:
  /// **'No one can see it now'**
  String get linkPagesNobody;

  /// No description provided for @linkPagesNobodyNote.
  ///
  /// In en, this message translates to:
  /// **'What was already seen or saved stays with them.'**
  String get linkPagesNobodyNote;

  /// No description provided for @linkPagesWhoSaw.
  ///
  /// In en, this message translates to:
  /// **'Who saw your records'**
  String get linkPagesWhoSaw;

  /// No description provided for @linkPagesLastTimeOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the last time is kept here'**
  String get linkPagesLastTimeOnly;

  /// No description provided for @linkPagesIfYouAgree.
  ///
  /// In en, this message translates to:
  /// **'Only if you agree'**
  String get linkPagesIfYouAgree;

  /// No description provided for @linkPagesCheckInsUntil.
  ///
  /// In en, this message translates to:
  /// **'Check-ins, until {date}'**
  String linkPagesCheckInsUntil(String date);

  /// No description provided for @linkPagesSayFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Reminders and check-ins of the clinic'**
  String get linkPagesSayFollowUp;

  /// No description provided for @linkPagesImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve EMD'**
  String get linkPagesImprove;

  /// No description provided for @linkPagesAnonymised.
  ///
  /// In en, this message translates to:
  /// **'With your anonymised data'**
  String get linkPagesAnonymised;

  /// No description provided for @linkPagesSayImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve EMD with your anonymised data'**
  String get linkPagesSayImprove;

  /// No description provided for @linkPagesNowSees.
  ///
  /// In en, this message translates to:
  /// **'{name} can see {n} of {all} kinds'**
  String linkPagesNowSees(String name, int n, int all);

  /// No description provided for @linkPagesStop.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}?'**
  String linkPagesStop(String name);

  /// No description provided for @linkPagesStopNote.
  ///
  /// In en, this message translates to:
  /// **'This stops future access. What they saw or saved stays with them.'**
  String get linkPagesStopNote;

  /// No description provided for @linkPagesWithdrawAccess.
  ///
  /// In en, this message translates to:
  /// **'Withdraw access'**
  String get linkPagesWithdrawAccess;

  /// No description provided for @linkPagesKeepSharing.
  ///
  /// In en, this message translates to:
  /// **'Keep sharing'**
  String get linkPagesKeepSharing;

  /// No description provided for @linkPagesStopped.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer see your record'**
  String linkPagesStopped(String name);

  /// No description provided for @linkPagesChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get linkPagesChange;

  /// No description provided for @linkPagesWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get linkPagesWithdraw;

  /// No description provided for @linkPagesOrderOnly.
  ///
  /// In en, this message translates to:
  /// **'The test order only'**
  String get linkPagesOrderOnly;

  /// No description provided for @linkPagesWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get linkPagesWhy;

  /// No description provided for @linkPagesEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get linkPagesEnds;

  /// No description provided for @linkPagesLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get linkPagesLastUsed;

  /// No description provided for @linkPagesTreatment.
  ///
  /// In en, this message translates to:
  /// **'Your treatment at this clinic'**
  String get linkPagesTreatment;

  /// No description provided for @linkPagesToRun.
  ///
  /// In en, this message translates to:
  /// **'To run the tests your doctor ordered: {tests}'**
  String linkPagesToRun(String tests);

  /// No description provided for @linkPagesWhatCanTheySee.
  ///
  /// In en, this message translates to:
  /// **'What can they see?'**
  String get linkPagesWhatCanTheySee;

  /// No description provided for @linkPagesNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'To share nothing, go back and withdraw.'**
  String get linkPagesNothingChosen;

  /// No description provided for @linkPagesBook.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get linkPagesBook;

  /// No description provided for @linkPagesPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get linkPagesPickTime;

  /// No description provided for @linkPagesFreeTimes.
  ///
  /// In en, this message translates to:
  /// **'Free times'**
  String get linkPagesFreeTimes;

  /// No description provided for @linkPagesNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times'**
  String get linkPagesNoTimes;

  /// No description provided for @linkPagesNoTimesNote.
  ///
  /// In en, this message translates to:
  /// **'Please call the clinic.'**
  String get linkPagesNoTimesNote;

  /// No description provided for @linkPagesEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency? Call 112.'**
  String get linkPagesEmergency;

  /// No description provided for @linkPagesWhoFor.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get linkPagesWhoFor;

  /// No description provided for @linkPagesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get linkPagesName;

  /// No description provided for @linkPagesNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write a name'**
  String get linkPagesNameNeeded;

  /// No description provided for @linkPagesPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get linkPagesPhone;

  /// No description provided for @linkPagesPhoneWhy.
  ///
  /// In en, this message translates to:
  /// **'Only for this visit'**
  String get linkPagesPhoneWhy;

  /// No description provided for @linkPagesPhoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write 10 digits'**
  String get linkPagesPhoneNeeded;

  /// No description provided for @linkPagesBookIt.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get linkPagesBookIt;

  /// No description provided for @linkPagesBookFor.
  ///
  /// In en, this message translates to:
  /// **'Book, {fee}'**
  String linkPagesBookFor(String fee);

  /// No description provided for @linkPagesTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Somebody just took this time. Pick another.'**
  String get linkPagesTimeTaken;

  /// No description provided for @linkPagesPayThere.
  ///
  /// In en, this message translates to:
  /// **'{fee}, pay at the clinic'**
  String linkPagesPayThere(String fee);

  /// No description provided for @linkPagesCallsYou.
  ///
  /// In en, this message translates to:
  /// **'The clinic calls {phone}'**
  String linkPagesCallsYou(String phone);

  /// No description provided for @linkPagesShareRecords.
  ///
  /// In en, this message translates to:
  /// **'Share your records'**
  String get linkPagesShareRecords;

  /// No description provided for @linkPagesShareRecordsNote.
  ///
  /// In en, this message translates to:
  /// **'With this clinic, for this visit. Withdraw any time.'**
  String get linkPagesShareRecordsNote;

  /// No description provided for @linkPagesSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Only a preview. You would sign in first.'**
  String get linkPagesSignInFirst;

  /// No description provided for @linkPagesPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {fee} now'**
  String linkPagesPayNow(String fee);

  /// No description provided for @linkPagesUpiSample.
  ///
  /// In en, this message translates to:
  /// **'Only a preview. This would open your UPI app.'**
  String get linkPagesUpiSample;

  /// No description provided for @linkPagesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the visit'**
  String get linkPagesCancel;

  /// No description provided for @linkPagesCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this visit?'**
  String get linkPagesCancelAsk;

  /// No description provided for @linkPagesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get linkPagesKeep;

  /// No description provided for @linkPagesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Nothing is booked.'**
  String get linkPagesCancelled;

  /// No description provided for @linkPagesBirthYear.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get linkPagesBirthYear;

  /// No description provided for @linkPagesBirthYearWhy.
  ///
  /// In en, this message translates to:
  /// **'So that only you open this visit.'**
  String get linkPagesBirthYearWhy;

  /// No description provided for @linkPagesYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get linkPagesYear;

  /// No description provided for @linkPagesWrongYear.
  ///
  /// In en, this message translates to:
  /// **'That is not the year the clinic has.'**
  String get linkPagesWrongYear;

  /// No description provided for @linkPagesOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the visit'**
  String get linkPagesOpen;

  /// No description provided for @linkPagesCodeEnded.
  ///
  /// In en, this message translates to:
  /// **'This code has ended'**
  String get linkPagesCodeEnded;

  /// No description provided for @linkPagesCodeEndedNote.
  ///
  /// In en, this message translates to:
  /// **'It opens once, for a day. Ask the clinic for a new one.'**
  String get linkPagesCodeEndedNote;

  /// No description provided for @linkPagesToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to your calendar'**
  String get linkPagesToCalendar;

  /// No description provided for @linkPagesVisitWith.
  ///
  /// In en, this message translates to:
  /// **'Visit, {doctor}'**
  String linkPagesVisitWith(String doctor);

  /// No description provided for @linkPagesGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get linkPagesGetApp;

  /// No description provided for @linkPagesNoStoreYet.
  ///
  /// In en, this message translates to:
  /// **'The app is not in the store yet'**
  String get linkPagesNoStoreYet;

  /// No description provided for @linkPagesFirstLine.
  ///
  /// In en, this message translates to:
  /// **'Write to {name}'**
  String linkPagesFirstLine(Object name);

  /// No description provided for @linkPagesNotUrgent.
  ///
  /// In en, this message translates to:
  /// **'It can take a while until it is read. For something urgent, call.'**
  String get linkPagesNotUrgent;

  /// No description provided for @linkPagesQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick answers'**
  String get linkPagesQuick;

  /// No description provided for @linkPagesQuickGood.
  ///
  /// In en, this message translates to:
  /// **'Good, carry on'**
  String get linkPagesQuickGood;

  /// No description provided for @linkPagesQuickCome.
  ///
  /// In en, this message translates to:
  /// **'Please come tomorrow'**
  String get linkPagesQuickCome;

  /// No description provided for @linkPagesQuickCall.
  ///
  /// In en, this message translates to:
  /// **'I will call you today'**
  String get linkPagesQuickCall;

  /// No description provided for @linkPagesYouAre.
  ///
  /// In en, this message translates to:
  /// **'You are'**
  String get linkPagesYouAre;

  /// No description provided for @linkPagesAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {n} minutes'**
  String linkPagesAboutMinutes(Object n);

  /// No description provided for @linkPagesYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn. Room {n}'**
  String linkPagesYourTurn(Object n);

  /// No description provided for @linkPagesWasCalled.
  ///
  /// In en, this message translates to:
  /// **'You were called. Ask at the desk'**
  String get linkPagesWasCalled;

  /// No description provided for @linkPagesOver.
  ///
  /// In en, this message translates to:
  /// **'This visit is over'**
  String get linkPagesOver;

  /// No description provided for @linkPagesInside.
  ///
  /// In en, this message translates to:
  /// **'inside now'**
  String get linkPagesInside;

  /// No description provided for @linkPagesBefore.
  ///
  /// In en, this message translates to:
  /// **'before you'**
  String get linkPagesBefore;

  /// No description provided for @linkPagesRoom.
  ///
  /// In en, this message translates to:
  /// **'room'**
  String get linkPagesRoom;

  /// No description provided for @linkPagesLate.
  ///
  /// In en, this message translates to:
  /// **'The doctor is {n} minutes late.'**
  String linkPagesLate(Object n);

  /// No description provided for @linkPagesCallClinic.
  ///
  /// In en, this message translates to:
  /// **'Call the clinic'**
  String get linkPagesCallClinic;

  /// No description provided for @linkPagesWayThere.
  ///
  /// In en, this message translates to:
  /// **'Way there'**
  String get linkPagesWayThere;

  /// No description provided for @linkPagesOldToken.
  ///
  /// In en, this message translates to:
  /// **'This number is not from today'**
  String get linkPagesOldToken;

  /// No description provided for @linkPagesOldTokenNote.
  ///
  /// In en, this message translates to:
  /// **'Ask at the desk for a new one.'**
  String get linkPagesOldTokenNote;

  /// No description provided for @noticesWhich.
  ///
  /// In en, this message translates to:
  /// **'Which notices'**
  String get noticesWhich;

  /// No description provided for @noticesNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing new today'**
  String get noticesNone;

  /// No description provided for @noticesNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get noticesNow;

  /// No description provided for @noticesTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, danger{{name}, dangerous result} call{{name} needs you now} reply{{name} answered your question} wrote{{name} wrote to you} reports{{n, plural, =1{1 new report} other{{n} new reports}}} task{New task from {name}} coming{{name} is on the way} order{New order for {name}} arrived{{name} is on the ward now} booked{{name} booked a visit} cancelled{{name} cancelled} late{{name} is running late} worse{{name} feels worse} claim{The insurer asks about {name}} bedReady{Bed {name} is ready} approve{{n, plural, =1{1 thing needs your yes} other{{n} things need your yes}}} joined{{name} joined the team} paper{{name} needs a signature} low{{name} is running low} urgent{{n, plural, =1{1 urgent sample} other{{n} urgent samples}}} again{{name}, new sample needed} register{{n, plural, =1{1 gap in the register} other{{n} gaps in the register}}} refill{{name} asks for a refill} away{{name} cannot come tomorrow} clinic{{name} wants to join} other{{name}}}'**
  String noticesTitle(String kind, Object name, num n);

  /// No description provided for @noticesKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, danger{Dangerous results} call{Urgent calls} reply{Answers after a visit} wrote{Messages} reports{New reports} task{New tasks} coming{A doctor is coming} order{New orders} arrived{New on the ward} booked{New bookings} cancelled{Cancelled visits} late{A doctor is late} worse{A patient feels worse} claim{Questions of insurers} bedReady{Beds that are ready} approve{Waiting for your yes} joined{New in the team} paper{Missing signatures} low{Low stock} urgent{Urgent samples} again{Samples needed again} register{Gaps in the register} refill{Refills} away{Staff who cannot come} clinic{New clinics} other{Other}}'**
  String noticesKind(String kind);

  /// No description provided for @noticesAlways.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get noticesAlways;

  /// No description provided for @noticesQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet when off duty'**
  String get noticesQuiet;

  /// No description provided for @noticesQuietWhat.
  ///
  /// In en, this message translates to:
  /// **'An urgent call still rings'**
  String get noticesQuietWhat;

  /// No description provided for @noticesCall.
  ///
  /// In en, this message translates to:
  /// **'Needs you now'**
  String get noticesCall;

  /// No description provided for @noticesNoCall.
  ///
  /// In en, this message translates to:
  /// **'This call is over'**
  String get noticesNoCall;

  /// No description provided for @noticesWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get noticesWhere;

  /// No description provided for @noticesFrom.
  ///
  /// In en, this message translates to:
  /// **'Called by'**
  String get noticesFrom;

  /// No description provided for @noticesSince.
  ///
  /// In en, this message translates to:
  /// **'Called'**
  String get noticesSince;

  /// No description provided for @noticesKnows.
  ///
  /// In en, this message translates to:
  /// **'{name} knows that you are coming'**
  String noticesKnows(Object name);

  /// No description provided for @noticesComing.
  ///
  /// In en, this message translates to:
  /// **'I am coming'**
  String get noticesComing;

  /// No description provided for @noticesOpenBed.
  ///
  /// In en, this message translates to:
  /// **'See the bed'**
  String get noticesOpenBed;

  /// No description provided for @noticesCallBack.
  ///
  /// In en, this message translates to:
  /// **'I call back now'**
  String get noticesCallBack;

  /// No description provided for @nurseWard.
  ///
  /// In en, this message translates to:
  /// **'Ward 3'**
  String get nurseWard;

  /// No description provided for @nurseInUse.
  ///
  /// In en, this message translates to:
  /// **'in use'**
  String get nurseInUse;

  /// No description provided for @nurseFree.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get nurseFree;

  /// No description provided for @nurseLeaving.
  ///
  /// In en, this message translates to:
  /// **'leaving'**
  String get nurseLeaving;

  /// No description provided for @nurseSupplies.
  ///
  /// In en, this message translates to:
  /// **'Supplies'**
  String get nurseSupplies;

  /// No description provided for @nurseNoBeds.
  ///
  /// In en, this message translates to:
  /// **'No beds yet'**
  String get nurseNoBeds;

  /// No description provided for @nurseShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get nurseShow;

  /// No description provided for @nurseMine.
  ///
  /// In en, this message translates to:
  /// **'Mine {n}'**
  String nurseMine(Object n);

  /// No description provided for @nurseAll.
  ///
  /// In en, this message translates to:
  /// **'Ward {n}'**
  String nurseAll(Object n);

  /// No description provided for @nurseBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {no}'**
  String nurseBed(Object no);

  /// No description provided for @nurseCleaning.
  ///
  /// In en, this message translates to:
  /// **'Being cleaned'**
  String get nurseCleaning;

  /// No description provided for @nurseIsClean.
  ///
  /// In en, this message translates to:
  /// **'It is clean'**
  String get nurseIsClean;

  /// No description provided for @nurseBedFree.
  ///
  /// In en, this message translates to:
  /// **'Bed {no} is free'**
  String nurseBedFree(Object no);

  /// No description provided for @nurseNobody.
  ///
  /// In en, this message translates to:
  /// **'No one is in this bed'**
  String get nurseNobody;

  /// No description provided for @nurseDay.
  ///
  /// In en, this message translates to:
  /// **'day {n}'**
  String nurseDay(Object n);

  /// No description provided for @nurseVitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get nurseVitals;

  /// No description provided for @nurseGive.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get nurseGive;

  /// No description provided for @nurseDue.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 dose due} other{{n} doses due}}'**
  String nurseDue(num n);

  /// No description provided for @nurseUsed.
  ///
  /// In en, this message translates to:
  /// **'Items used'**
  String get nurseUsed;

  /// No description provided for @nurseToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get nurseToDo;

  /// No description provided for @nurseCallDoctor.
  ///
  /// In en, this message translates to:
  /// **'Call the doctor'**
  String get nurseCallDoctor;

  /// No description provided for @nurseCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling the doctor'**
  String get nurseCalling;

  /// No description provided for @nurseNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer, {time}'**
  String nurseNoAnswer(Object time);

  /// No description provided for @nurseRings.
  ///
  /// In en, this message translates to:
  /// **'It rings now'**
  String get nurseRings;

  /// No description provided for @nurseIn5.
  ///
  /// In en, this message translates to:
  /// **'In 5 minutes'**
  String get nurseIn5;

  /// No description provided for @nurseDoctorCame.
  ///
  /// In en, this message translates to:
  /// **'A doctor is here'**
  String get nurseDoctorCame;

  /// No description provided for @nurseVitalsSaved.
  ///
  /// In en, this message translates to:
  /// **'Vitals saved'**
  String get nurseVitalsSaved;

  /// No description provided for @nurseSaveAndCall.
  ///
  /// In en, this message translates to:
  /// **'Save and call the doctor'**
  String get nurseSaveAndCall;

  /// No description provided for @nurseLastTime.
  ///
  /// In en, this message translates to:
  /// **'In grey: the last time'**
  String get nurseLastTime;

  /// No description provided for @nurseRound.
  ///
  /// In en, this message translates to:
  /// **'{time} round'**
  String nurseRound(Object time);

  /// No description provided for @nurseNoDoses.
  ///
  /// In en, this message translates to:
  /// **'No doses are due'**
  String get nurseNoDoses;

  /// No description provided for @nurseOf.
  ///
  /// In en, this message translates to:
  /// **'of {n} done'**
  String nurseOf(Object n);

  /// No description provided for @nurseBarSay.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} doses are done'**
  String nurseBarSay(Object done, Object all);

  /// No description provided for @nurseHeldOne.
  ///
  /// In en, this message translates to:
  /// **'One held'**
  String get nurseHeldOne;

  /// No description provided for @nurseBedDone.
  ///
  /// In en, this message translates to:
  /// **'This bed is done'**
  String get nurseBedDone;

  /// No description provided for @nurseReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, sick{Vomits} low{BP or pulse too low} away{Not in bed} out{Not in stock} no{Does not want it} taste{Cannot swallow it} enough{Feels worse with it} other{}}'**
  String nurseReason(String why);

  /// No description provided for @nurseGiven.
  ///
  /// In en, this message translates to:
  /// **'{name} given'**
  String nurseGiven(Object name);

  /// No description provided for @nurseNotGiven.
  ///
  /// In en, this message translates to:
  /// **'{name} not given, noted'**
  String nurseNotGiven(Object name);

  /// No description provided for @nurseLateBy.
  ///
  /// In en, this message translates to:
  /// **'{n} min after due'**
  String nurseLateBy(Object n);

  /// No description provided for @nurseWrist.
  ///
  /// In en, this message translates to:
  /// **'Wristband'**
  String get nurseWrist;

  /// No description provided for @nurseStrip.
  ///
  /// In en, this message translates to:
  /// **'Medicine strip'**
  String get nurseStrip;

  /// No description provided for @nurseRightPerson.
  ///
  /// In en, this message translates to:
  /// **'Right person'**
  String get nurseRightPerson;

  /// No description provided for @nurseRightMedicine.
  ///
  /// In en, this message translates to:
  /// **'Right medicine'**
  String get nurseRightMedicine;

  /// No description provided for @nurseScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get nurseScan;

  /// No description provided for @nurseGivenNow.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get nurseGivenNow;

  /// No description provided for @nurseHold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get nurseHold;

  /// No description provided for @nurseRefused.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get nurseRefused;

  /// No description provided for @nurseUsedSaved.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 item} other{{n} items}} saved'**
  String nurseUsedSaved(num n);

  /// No description provided for @nurseLeftHere.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String nurseLeftHere(Object n);

  /// No description provided for @nurseLess.
  ///
  /// In en, this message translates to:
  /// **'One {name} less'**
  String nurseLess(Object name);

  /// No description provided for @nurseMore.
  ///
  /// In en, this message translates to:
  /// **'One {name} more'**
  String nurseMore(Object name);

  /// No description provided for @nurseScanOther.
  ///
  /// In en, this message translates to:
  /// **'Scan something else'**
  String get nurseScanOther;

  /// No description provided for @nurseScanPretend.
  ///
  /// In en, this message translates to:
  /// **'This sample has no camera'**
  String get nurseScanPretend;

  /// No description provided for @nurseAsked.
  ///
  /// In en, this message translates to:
  /// **'The store has the request'**
  String get nurseAsked;

  /// No description provided for @nurseLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get nurseLow;

  /// No description provided for @nurseOnItsWay.
  ///
  /// In en, this message translates to:
  /// **'On its way'**
  String get nurseOnItsWay;

  /// No description provided for @nurseHereOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {usual}'**
  String nurseHereOf(Object n, Object usual);

  /// No description provided for @nurseAskStore.
  ///
  /// In en, this message translates to:
  /// **'Ask the store'**
  String get nurseAskStore;

  /// No description provided for @nurseNoSupplies.
  ///
  /// In en, this message translates to:
  /// **'No supplies listed yet'**
  String get nurseNoSupplies;

  /// No description provided for @nurseEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough'**
  String get nurseEnough;

  /// No description provided for @nurseQueue.
  ///
  /// In en, this message translates to:
  /// **'Vitals first'**
  String get nurseQueue;

  /// No description provided for @nurseQueueDone.
  ///
  /// In en, this message translates to:
  /// **'All vitals are taken'**
  String get nurseQueueDone;

  /// No description provided for @nurseTakeVitals.
  ///
  /// In en, this message translates to:
  /// **'Take the vitals'**
  String get nurseTakeVitals;

  /// No description provided for @nurseThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get nurseThen;

  /// No description provided for @nurseWithDoctor.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get nurseWithDoctor;

  /// No description provided for @nurseTheatre.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get nurseTheatre;

  /// No description provided for @nurseNoTheatre.
  ///
  /// In en, this message translates to:
  /// **'No operations today'**
  String get nurseNoTheatre;

  /// No description provided for @nurseStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, ward{Still on the ward} theatre{In theatre} recovery{Waking up} back{Back on the ward} other{}}'**
  String nurseStage(String stage);

  /// No description provided for @nurseWardCheck.
  ///
  /// In en, this message translates to:
  /// **'{check, select, fasting{Nothing eaten since 6 AM} consent{Consent signed} band{Wristband on} rings{Rings, teeth out} line{IV line works} other{}}'**
  String nurseWardCheck(String check);

  /// No description provided for @nurseChecksLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 check} other{{n} checks}} left'**
  String nurseChecksLeft(num n);

  /// No description provided for @nurseToTheatre.
  ///
  /// In en, this message translates to:
  /// **'Go to theatre'**
  String get nurseToTheatre;

  /// No description provided for @nurseOpenStops.
  ///
  /// In en, this message translates to:
  /// **'Open the checklist'**
  String get nurseOpenStops;

  /// No description provided for @nurseToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get nurseToday;

  /// No description provided for @nurseStop.
  ///
  /// In en, this message translates to:
  /// **'{stop, select, sleep{Before sleep} cut{Before the cut} out{Before leaving} other{}}'**
  String nurseStop(String stop);

  /// No description provided for @nurseStopSay.
  ///
  /// In en, this message translates to:
  /// **'Stop {n} of {all}'**
  String nurseStopSay(Object n, Object all);

  /// No description provided for @nurseReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read it aloud'**
  String get nurseReadAloud;

  /// No description provided for @nurseStopLine.
  ///
  /// In en, this message translates to:
  /// **'{line, select, person{Name, operation, side} consent{Consent signed} mark{Side is marked} allergy{Allergies known} airway{Airway checked} names{Names and jobs said} side{Patient, operation, side} antibiotic{Antibiotic given} scans{Scans on the screen} blood{Blood ready} count{Swabs, needles counted} label{Samples labelled} machine{Faulty machines noted} plan{Plan for waking up} other{}}'**
  String nurseStopLine(String line);

  /// No description provided for @nurseYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get nurseYes;

  /// No description provided for @nurseNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get nurseNo;

  /// No description provided for @nurseNotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Not needed'**
  String get nurseNotNeeded;

  /// No description provided for @nurseBackOnWard.
  ///
  /// In en, this message translates to:
  /// **'Back to the ward'**
  String get nurseBackOnWard;

  /// No description provided for @nurseBackAt.
  ///
  /// In en, this message translates to:
  /// **'Back from theatre, {time}'**
  String nurseBackAt(Object time);

  /// No description provided for @nurseStopsClosed.
  ///
  /// In en, this message translates to:
  /// **'All three stops are closed'**
  String get nurseStopsClosed;

  /// No description provided for @nurseSolveFirst.
  ///
  /// In en, this message translates to:
  /// **'Solve this first'**
  String get nurseSolveFirst;

  /// No description provided for @nurseAnswersLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer} other{{n} answers}} left'**
  String nurseAnswersLeft(num n);

  /// No description provided for @nurseStopTeam.
  ///
  /// In en, this message translates to:
  /// **'Team, stop'**
  String get nurseStopTeam;

  /// No description provided for @nurseCloseStop.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get nurseCloseStop;

  /// No description provided for @nurseStopClosed.
  ///
  /// In en, this message translates to:
  /// **'{stop}: closed'**
  String nurseStopClosed(Object stop);

  /// No description provided for @nurseHandover.
  ///
  /// In en, this message translates to:
  /// **'Handover'**
  String get nurseHandover;

  /// No description provided for @nurseHandoverSay.
  ///
  /// In en, this message translates to:
  /// **'{watch} to watch, {changed} changed, {same} the same'**
  String nurseHandoverSay(Object watch, Object changed, Object same);

  /// No description provided for @nurseWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch closely'**
  String get nurseWatch;

  /// No description provided for @nurseNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get nurseNothingNew;

  /// No description provided for @nurseReadNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nurseReadNext(Object name);

  /// No description provided for @nurseAllRead.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get nurseAllRead;

  /// No description provided for @nurseCalledAt.
  ///
  /// In en, this message translates to:
  /// **'Doctor called, {time}'**
  String nurseCalledAt(Object time);

  /// No description provided for @nurseTheatreAt.
  ///
  /// In en, this message translates to:
  /// **'Theatre at {time}'**
  String nurseTheatreAt(Object time);

  /// No description provided for @nurseMissed.
  ///
  /// In en, this message translates to:
  /// **'Not given: {names}'**
  String nurseMissed(Object names);

  /// No description provided for @nurseNewOrders.
  ///
  /// In en, this message translates to:
  /// **'New: {names}'**
  String nurseNewOrders(Object names);

  /// No description provided for @nurseStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped: {names}'**
  String nurseStopped(Object names);

  /// No description provided for @nurseNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get nurseNote;

  /// No description provided for @nurseAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get nurseAddNote;

  /// No description provided for @nurseLeftForYou.
  ///
  /// In en, this message translates to:
  /// **'Left for you'**
  String get nurseLeftForYou;

  /// No description provided for @nurseHandedOver.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get nurseHandedOver;

  /// No description provided for @nurseMeasureMore.
  ///
  /// In en, this message translates to:
  /// **'Measure more'**
  String get nurseMeasureMore;

  /// No description provided for @nurseBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI {value}'**
  String nurseBmi(Object value);

  /// No description provided for @nurseSteadyAt.
  ///
  /// In en, this message translates to:
  /// **'Vitals fine, {time}'**
  String nurseSteadyAt(Object time);

  /// No description provided for @nurseNeverMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get nurseNeverMeasured;

  /// No description provided for @nurseMeasuredBefore.
  ///
  /// In en, this message translates to:
  /// **'Measured before today'**
  String get nurseMeasuredBefore;

  /// No description provided for @nurseMeasuredAt.
  ///
  /// In en, this message translates to:
  /// **'Measured: {when}'**
  String nurseMeasuredAt(Object when);

  /// No description provided for @nurseNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Needs you now'**
  String get nurseNeedsYou;

  /// No description provided for @nurseIsComing.
  ///
  /// In en, this message translates to:
  /// **'{name} is coming'**
  String nurseIsComing(Object name);

  /// No description provided for @nurseSaidComing.
  ///
  /// In en, this message translates to:
  /// **'Coming, said {time}'**
  String nurseSaidComing(Object time);

  /// No description provided for @nurseIn10.
  ///
  /// In en, this message translates to:
  /// **'In 10 minutes'**
  String get nurseIn10;

  /// No description provided for @nurseWithPain.
  ///
  /// In en, this message translates to:
  /// **'Headache or chest pain'**
  String get nurseWithPain;

  /// No description provided for @nurseToken.
  ///
  /// In en, this message translates to:
  /// **'Token {id}, clinic'**
  String nurseToken(Object id);

  /// No description provided for @nurseNothingHigh.
  ///
  /// In en, this message translates to:
  /// **'Nothing dangerous was measured'**
  String get nurseNothingHigh;

  /// No description provided for @nurseTell.
  ///
  /// In en, this message translates to:
  /// **'Tell {doctor}'**
  String nurseTell(Object doctor);

  /// No description provided for @nurseMeasureAgain.
  ///
  /// In en, this message translates to:
  /// **'Measure again'**
  String get nurseMeasureAgain;

  /// No description provided for @nurseTellNow.
  ///
  /// In en, this message translates to:
  /// **'Tell the doctor now'**
  String get nurseTellNow;

  /// No description provided for @nurseSitsDown.
  ///
  /// In en, this message translates to:
  /// **'Let {name} sit down and stay with them.'**
  String nurseSitsDown(Object name);

  /// No description provided for @nurseAskPain.
  ///
  /// In en, this message translates to:
  /// **'Headache or chest pain?'**
  String get nurseAskPain;

  /// No description provided for @nurseIsTold.
  ///
  /// In en, this message translates to:
  /// **'{name} is told'**
  String nurseIsTold(Object name);

  /// No description provided for @nurseGoesNext.
  ///
  /// In en, this message translates to:
  /// **'{name} goes in next, Room {room}.'**
  String nurseGoesNext(Object name, Object room);

  /// No description provided for @nurseDoctorTold.
  ///
  /// In en, this message translates to:
  /// **'Doctor told'**
  String get nurseDoctorTold;

  /// No description provided for @nurseNoJobs.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do right now'**
  String get nurseNoJobs;

  /// No description provided for @nurseJobsSay.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} done'**
  String nurseJobsSay(Object done, Object all);

  /// No description provided for @nurseJobsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing to do} other{{n} things to do}}'**
  String nurseJobsLeft(num n);

  /// No description provided for @nurseAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by {doctor}'**
  String nurseAskedBy(Object doctor);

  /// No description provided for @nurseJobGiven.
  ///
  /// In en, this message translates to:
  /// **'Given. {name} waits 15 minutes.'**
  String nurseJobGiven(Object name);

  /// No description provided for @nurseJobDone.
  ///
  /// In en, this message translates to:
  /// **'{what}: done'**
  String nurseJobDone(Object what);

  /// No description provided for @nurseNameAsked.
  ///
  /// In en, this message translates to:
  /// **'Name and age asked'**
  String get nurseNameAsked;

  /// No description provided for @nurseAllergyAsked.
  ///
  /// In en, this message translates to:
  /// **'Allergies asked, none to this'**
  String get nurseAllergyAsked;

  /// No description provided for @nurseBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}'**
  String nurseBatch(Object batch);

  /// No description provided for @nurseAgrees.
  ///
  /// In en, this message translates to:
  /// **'{name} agrees'**
  String nurseAgrees(Object name);

  /// No description provided for @nurseWaits15.
  ///
  /// In en, this message translates to:
  /// **'{name} waits 15 minutes after it'**
  String nurseWaits15(Object name);

  /// No description provided for @nurseWhere.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get nurseWhere;

  /// No description provided for @nursePlace.
  ///
  /// In en, this message translates to:
  /// **'{place, select, left{Left arm} right{Right arm} hip{Hip} other{}}'**
  String nursePlace(String place);

  /// No description provided for @nurseWhyHold.
  ///
  /// In en, this message translates to:
  /// **'Why hold it?'**
  String get nurseWhyHold;

  /// No description provided for @nurseWhyRefused.
  ///
  /// In en, this message translates to:
  /// **'Why did they say no?'**
  String get nurseWhyRefused;

  /// No description provided for @nurseOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get nurseOrders;

  /// No description provided for @nurseByPhone.
  ///
  /// In en, this message translates to:
  /// **'By phone'**
  String get nurseByPhone;

  /// No description provided for @nurseNoOrders.
  ///
  /// In en, this message translates to:
  /// **'Nothing is ordered'**
  String get nurseNoOrders;

  /// No description provided for @nurseFrom.
  ///
  /// In en, this message translates to:
  /// **'Comes from: {place}'**
  String nurseFrom(Object place);

  /// No description provided for @nurseTakeIn.
  ///
  /// In en, this message translates to:
  /// **'Take in'**
  String get nurseTakeIn;

  /// No description provided for @nurseTakeInVitals.
  ///
  /// In en, this message translates to:
  /// **'Take in, then the vitals'**
  String get nurseTakeInVitals;

  /// No description provided for @nurseTakenIn.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the bed now'**
  String nurseTakenIn(Object name);

  /// No description provided for @nurseFirstCheck.
  ///
  /// In en, this message translates to:
  /// **'First check'**
  String get nurseFirstCheck;

  /// No description provided for @nurseAskFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask this first'**
  String get nurseAskFirst;

  /// No description provided for @nursePain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get nursePain;

  /// No description provided for @nursePainOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of 10'**
  String nursePainOf(Object n);

  /// No description provided for @nurseFalls.
  ///
  /// In en, this message translates to:
  /// **'May they fall?'**
  String get nurseFalls;

  /// No description provided for @nurseMayFall.
  ///
  /// In en, this message translates to:
  /// **'Stay close when they stand up.'**
  String get nurseMayFall;

  /// No description provided for @nurseSore.
  ///
  /// In en, this message translates to:
  /// **'Sore skin'**
  String get nurseSore;

  /// No description provided for @nurseSoreWhere.
  ///
  /// In en, this message translates to:
  /// **'Where is it sore?'**
  String get nurseSoreWhere;

  /// No description provided for @nurseThings.
  ///
  /// In en, this message translates to:
  /// **'Brought along'**
  String get nurseThings;

  /// No description provided for @nurseBedMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get nurseBedMore;

  /// No description provided for @nurseMoveTo.
  ///
  /// In en, this message translates to:
  /// **'To which bed?'**
  String get nurseMoveTo;

  /// No description provided for @nurseMoved.
  ///
  /// In en, this message translates to:
  /// **'Now in bed {no}'**
  String nurseMoved(Object no);

  /// No description provided for @nurseOtherBed.
  ///
  /// In en, this message translates to:
  /// **'To another bed'**
  String get nurseOtherBed;

  /// No description provided for @nurseNoFreeBed.
  ///
  /// In en, this message translates to:
  /// **'No bed is free'**
  String get nurseNoFreeBed;

  /// No description provided for @nurseHasLeft.
  ///
  /// In en, this message translates to:
  /// **'Has left'**
  String get nurseHasLeft;

  /// No description provided for @nurseNotSentHome.
  ///
  /// In en, this message translates to:
  /// **'No doctor has sent them home'**
  String get nurseNotSentHome;

  /// No description provided for @nurseStillOpen.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing is open} other{{n} things are open}}'**
  String nurseStillOpen(num n);

  /// No description provided for @nurseLeftAsk.
  ///
  /// In en, this message translates to:
  /// **'Has {name} left?'**
  String nurseLeftAsk(Object name);

  /// No description provided for @nurseLeftDone.
  ///
  /// In en, this message translates to:
  /// **'Bed {no} is being cleaned'**
  String nurseLeftDone(Object no);

  /// No description provided for @nurseLastGiven.
  ///
  /// In en, this message translates to:
  /// **'Last given at {time}'**
  String nurseLastGiven(Object time);

  /// No description provided for @nurseAgainFrom.
  ///
  /// In en, this message translates to:
  /// **'Again from {time}'**
  String nurseAgainFrom(Object time);

  /// No description provided for @nurseDayFull.
  ///
  /// In en, this message translates to:
  /// **'The most for one day is given'**
  String get nurseDayFull;

  /// No description provided for @nurseNotYetToday.
  ///
  /// In en, this message translates to:
  /// **'Not given yet today'**
  String get nurseNotYetToday;

  /// No description provided for @nurseWhenNeeded.
  ///
  /// In en, this message translates to:
  /// **'Only when needed'**
  String get nurseWhenNeeded;

  /// No description provided for @nurseGiveTo.
  ///
  /// In en, this message translates to:
  /// **'Hand over to {name}'**
  String nurseGiveTo(Object name);

  /// No description provided for @nurseWaitsFor.
  ///
  /// In en, this message translates to:
  /// **'Waits for {name}'**
  String nurseWaitsFor(Object name);

  /// No description provided for @nurseYoursStill.
  ///
  /// In en, this message translates to:
  /// **'The beds are yours until then.'**
  String get nurseYoursStill;

  /// No description provided for @nurseReadsIt.
  ///
  /// In en, this message translates to:
  /// **'{name} reads it here'**
  String nurseReadsIt(Object name);

  /// No description provided for @nurseTookAt.
  ///
  /// In en, this message translates to:
  /// **'{name} took {n} beds at {time}.'**
  String nurseTookAt(Object name, Object n, Object time);

  /// No description provided for @nurseTakeOver.
  ///
  /// In en, this message translates to:
  /// **'{name}: take over'**
  String nurseTakeOver(Object name);

  /// No description provided for @nurseITake.
  ///
  /// In en, this message translates to:
  /// **'I take the beds'**
  String get nurseITake;

  /// No description provided for @nurseReadLeft.
  ///
  /// In en, this message translates to:
  /// **'Read {n, plural, =1{1 bed} other{{n} beds}}'**
  String nurseReadLeft(num n);

  /// No description provided for @ownerClinic.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get ownerClinic;

  /// No description provided for @ownerSettings.
  ///
  /// In en, this message translates to:
  /// **'Clinic settings'**
  String get ownerSettings;

  /// No description provided for @ownerTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken today'**
  String get ownerTaken;

  /// No description provided for @ownerSeen.
  ///
  /// In en, this message translates to:
  /// **'seen'**
  String get ownerSeen;

  /// No description provided for @ownerWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get ownerWaiting;

  /// No description provided for @ownerMissed.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get ownerMissed;

  /// No description provided for @ownerNeedYou.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing needs you} other{{n} things need you}}'**
  String ownerNeedYou(num n);

  /// No description provided for @ownerAsk.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, refund{Refund} discount{Discount} access{EMD wants to look} stock{Stock correction} copy{Record copy} price{New price} order{Order for the store} other{}}'**
  String ownerAsk(String kind);

  /// No description provided for @ownerDue.
  ///
  /// In en, this message translates to:
  /// **'Still due'**
  String get ownerDue;

  /// No description provided for @ownerWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get ownerWeek;

  /// No description provided for @ownerWeekSay.
  ///
  /// In en, this message translates to:
  /// **'Taken on the last 7 days, in thousand rupees: {days}'**
  String ownerWeekSay(Object days);

  /// No description provided for @ownerThousands.
  ///
  /// In en, this message translates to:
  /// **'Thousand rupees a day'**
  String get ownerThousands;

  /// No description provided for @ownerWait.
  ///
  /// In en, this message translates to:
  /// **'Wait now'**
  String get ownerWait;

  /// No description provided for @ownerSeenBy.
  ///
  /// In en, this message translates to:
  /// **'{n} seen'**
  String ownerSeenBy(Object n);

  /// No description provided for @ownerMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get ownerMin;

  /// No description provided for @ownerYesOrNo.
  ///
  /// In en, this message translates to:
  /// **'Yes or no'**
  String get ownerYesOrNo;

  /// No description provided for @ownerNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing waits for you'**
  String get ownerNothing;

  /// No description provided for @ownerNothingWhat.
  ///
  /// In en, this message translates to:
  /// **'Refunds and access requests show up here.'**
  String get ownerNothingWhat;

  /// No description provided for @ownerThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get ownerThen;

  /// No description provided for @ownerAllowed.
  ///
  /// In en, this message translates to:
  /// **'{name} can go on'**
  String ownerAllowed(Object name);

  /// No description provided for @ownerRefused.
  ///
  /// In en, this message translates to:
  /// **'{name} was told no'**
  String ownerRefused(Object name);

  /// No description provided for @ownerAccessWhat.
  ///
  /// In en, this message translates to:
  /// **'The patient sees this'**
  String get ownerAccessWhat;

  /// No description provided for @ownerPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get ownerPeople;

  /// No description provided for @ownerPeopleWord.
  ///
  /// In en, this message translates to:
  /// **'people'**
  String get ownerPeopleWord;

  /// No description provided for @ownerHereNow.
  ///
  /// In en, this message translates to:
  /// **'here now'**
  String get ownerHereNow;

  /// No description provided for @ownerInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get ownerInvite;

  /// No description provided for @ownerRights.
  ///
  /// In en, this message translates to:
  /// **'What each job can do'**
  String get ownerRights;

  /// No description provided for @ownerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get ownerName;

  /// No description provided for @ownerJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get ownerJob;

  /// No description provided for @ownerNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get ownerNow;

  /// No description provided for @ownerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign-in'**
  String get ownerSignIn;

  /// No description provided for @ownerPasskey.
  ///
  /// In en, this message translates to:
  /// **'Passkey on'**
  String get ownerPasskey;

  /// No description provided for @ownerNoPasskey.
  ///
  /// In en, this message translates to:
  /// **'No passkey'**
  String get ownerNoPasskey;

  /// No description provided for @ownerInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited, not in yet'**
  String get ownerInvited;

  /// No description provided for @ownerHere.
  ///
  /// In en, this message translates to:
  /// **'Here'**
  String get ownerHere;

  /// No description provided for @ownerAway.
  ///
  /// In en, this message translates to:
  /// **'Not here'**
  String get ownerAway;

  /// No description provided for @ownerUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String ownerUntil(Object time);

  /// No description provided for @ownerSendInvite.
  ///
  /// In en, this message translates to:
  /// **'Send the invite'**
  String get ownerSendInvite;

  /// No description provided for @ownerDoctorCheck.
  ///
  /// In en, this message translates to:
  /// **'EMD checks the registration before they can sign.'**
  String get ownerDoctorCheck;

  /// No description provided for @ownerRemoveSure.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off?'**
  String ownerRemoveSure(Object name);

  /// No description provided for @ownerSignedOutNow.
  ///
  /// In en, this message translates to:
  /// **'Signed out at once'**
  String get ownerSignedOutNow;

  /// No description provided for @ownerWorkStays.
  ///
  /// In en, this message translates to:
  /// **'Their work stays'**
  String get ownerWorkStays;

  /// No description provided for @ownerRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get ownerRemove;

  /// No description provided for @ownerRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} has no access any more'**
  String ownerRemoved(Object name);

  /// No description provided for @ownerInvitedWhat.
  ///
  /// In en, this message translates to:
  /// **'They have not joined yet.'**
  String get ownerInvitedWhat;

  /// No description provided for @ownerNoPasskeyWhat.
  ///
  /// In en, this message translates to:
  /// **'Signs in with a code by email'**
  String get ownerNoPasskeyWhat;

  /// No description provided for @ownerRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registration checked'**
  String get ownerRegistered;

  /// No description provided for @ownerRegisteredWhat.
  ///
  /// In en, this message translates to:
  /// **'By EMD, may sign'**
  String get ownerRegisteredWhat;

  /// No description provided for @ownerDevice.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get ownerDevice;

  /// No description provided for @ownerDeviceSeen.
  ///
  /// In en, this message translates to:
  /// **'Used today'**
  String get ownerDeviceSeen;

  /// No description provided for @ownerSignOutThere.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get ownerSignOutThere;

  /// No description provided for @ownerSignedOutThere.
  ///
  /// In en, this message translates to:
  /// **'That phone is signed out'**
  String get ownerSignedOutThere;

  /// No description provided for @ownerEnds.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get ownerEnds;

  /// No description provided for @ownerNotHere.
  ///
  /// In en, this message translates to:
  /// **'This person is not here any more'**
  String get ownerNotHere;

  /// No description provided for @ownerCanThey.
  ///
  /// In en, this message translates to:
  /// **'Can they'**
  String get ownerCanThey;

  /// No description provided for @ownerRight.
  ///
  /// In en, this message translates to:
  /// **'{right, select, book{Book and move visits} vitals{Write vitals} readRx{Read prescriptions} signRx{Sign prescriptions} takeFee{Take a fee} refund{Prepare a refund} dayTotal{See the day total} invite{Invite people} other{}}'**
  String ownerRight(String right);

  /// No description provided for @ownerSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save {n, plural, =1{1 change} other{{n} changes}}'**
  String ownerSaveChanges(num n);

  /// No description provided for @ownerAlways.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get ownerAlways;

  /// No description provided for @ownerNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get ownerNever;

  /// No description provided for @ownerLocked.
  ///
  /// In en, this message translates to:
  /// **'Always and never are fixed by EMD.'**
  String get ownerLocked;

  /// No description provided for @ownerHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get ownerHours;

  /// No description provided for @ownerFees.
  ///
  /// In en, this message translates to:
  /// **'Fee, UPI'**
  String get ownerFees;

  /// No description provided for @ownerPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get ownerPrices;

  /// No description provided for @ownerSite.
  ///
  /// In en, this message translates to:
  /// **'Web page'**
  String get ownerSite;

  /// No description provided for @ownerPoster.
  ///
  /// In en, this message translates to:
  /// **'Poster'**
  String get ownerPoster;

  /// No description provided for @ownerLog.
  ///
  /// In en, this message translates to:
  /// **'Who did what'**
  String get ownerLog;

  /// No description provided for @ownerPlan.
  ///
  /// In en, this message translates to:
  /// **'EMD plan and data'**
  String get ownerPlan;

  /// No description provided for @ownerImport.
  ///
  /// In en, this message translates to:
  /// **'Bring old patients'**
  String get ownerImport;

  /// No description provided for @ownerCheck.
  ///
  /// In en, this message translates to:
  /// **'Registration check'**
  String get ownerCheck;

  /// No description provided for @ownerPriceFrom.
  ///
  /// In en, this message translates to:
  /// **'{price} for new bills'**
  String ownerPriceFrom(Object price);

  /// No description provided for @ownerRateCard.
  ///
  /// In en, this message translates to:
  /// **'Print the rate card'**
  String get ownerRateCard;

  /// No description provided for @ownerNoPrices.
  ///
  /// In en, this message translates to:
  /// **'No prices yet'**
  String get ownerNoPrices;

  /// No description provided for @ownerPriceGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, visits{Visits} care{Care} tests{Tests} beds{Beds} theatre{Theatre} packages{Packages} papers{Papers} other{}}'**
  String ownerPriceGroup(String group);

  /// No description provided for @ownerPriceWas.
  ///
  /// In en, this message translates to:
  /// **'Was {price}, print the card again'**
  String ownerPriceWas(Object price);

  /// No description provided for @ownerCardTitle.
  ///
  /// In en, this message translates to:
  /// **'One list, everywhere'**
  String get ownerCardTitle;

  /// No description provided for @ownerPriceWhen.
  ///
  /// In en, this message translates to:
  /// **'Bills already begun keep the old price.'**
  String get ownerPriceWhen;

  /// No description provided for @ownerSeePage.
  ///
  /// In en, this message translates to:
  /// **'See the page'**
  String get ownerSeePage;

  /// No description provided for @ownerSeePageWhat.
  ///
  /// In en, this message translates to:
  /// **'The sample page is under Patient pages'**
  String get ownerSeePageWhat;

  /// No description provided for @ownerLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get ownerLive;

  /// No description provided for @ownerOpened.
  ///
  /// In en, this message translates to:
  /// **'opened'**
  String get ownerOpened;

  /// No description provided for @ownerTapped.
  ///
  /// In en, this message translates to:
  /// **'tapped Book'**
  String get ownerTapped;

  /// No description provided for @ownerBooked.
  ///
  /// In en, this message translates to:
  /// **'booked'**
  String get ownerBooked;

  /// No description provided for @ownerWordTitle.
  ///
  /// In en, this message translates to:
  /// **'One word has to go'**
  String get ownerWordTitle;

  /// No description provided for @ownerWordBad.
  ///
  /// In en, this message translates to:
  /// **'“{word}” is not allowed here.'**
  String ownerWordBad(Object word);

  /// No description provided for @ownerWordFix.
  ///
  /// In en, this message translates to:
  /// **'Fix it'**
  String get ownerWordFix;

  /// No description provided for @ownerOnPage.
  ///
  /// In en, this message translates to:
  /// **'On the page'**
  String get ownerOnPage;

  /// No description provided for @ownerAbout.
  ///
  /// In en, this message translates to:
  /// **'About the doctor'**
  String get ownerAbout;

  /// No description provided for @ownerReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ownerReady;

  /// No description provided for @ownerOneWord.
  ///
  /// In en, this message translates to:
  /// **'One word too many'**
  String get ownerOneWord;

  /// No description provided for @ownerLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get ownerLanguages;

  /// No description provided for @ownerShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get ownerShow;

  /// No description provided for @ownerAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ownerAll;

  /// No description provided for @ownerLogKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, records{Records} money{Money} access{Access} house{Hospital} other{}}'**
  String ownerLogKind(String kind);

  /// No description provided for @ownerWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get ownerWhen;

  /// No description provided for @ownerWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get ownerWho;

  /// No description provided for @ownerWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get ownerWhat;

  /// No description provided for @ownerTrial.
  ///
  /// In en, this message translates to:
  /// **'{n} days left to try'**
  String ownerTrial(Object n);

  /// No description provided for @ownerTrialWhat.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged before you say so.'**
  String get ownerTrialWhat;

  /// No description provided for @ownerDoctors.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 doctor} other{{n} doctors}}'**
  String ownerDoctors(num n);

  /// No description provided for @ownerBranches.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 branch} other{{n} branches}}'**
  String ownerBranches(num n);

  /// No description provided for @ownerTax.
  ///
  /// In en, this message translates to:
  /// **'GST, 18%'**
  String get ownerTax;

  /// No description provided for @ownerAMonth.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get ownerAMonth;

  /// No description provided for @ownerPayBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by'**
  String get ownerPayBy;

  /// No description provided for @ownerPayByWhat.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get ownerPayByWhat;

  /// No description provided for @ownerExport.
  ///
  /// In en, this message translates to:
  /// **'Take all your data'**
  String get ownerExport;

  /// No description provided for @ownerLook.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get ownerLook;

  /// No description provided for @ownerHouse.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get ownerHouse;

  /// No description provided for @ownerBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get ownerBeds;

  /// No description provided for @ownerBedsFree.
  ///
  /// In en, this message translates to:
  /// **'{n} free'**
  String ownerBedsFree(Object n);

  /// No description provided for @ownerTheatre.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get ownerTheatre;

  /// No description provided for @ownerDuty.
  ///
  /// In en, this message translates to:
  /// **'Duty'**
  String get ownerDuty;

  /// No description provided for @ownerMachines.
  ///
  /// In en, this message translates to:
  /// **'Machines'**
  String get ownerMachines;

  /// No description provided for @ownerStore.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get ownerStore;

  /// No description provided for @ownerWaste.
  ///
  /// In en, this message translates to:
  /// **'Waste'**
  String get ownerWaste;

  /// No description provided for @ownerRightsShort.
  ///
  /// In en, this message translates to:
  /// **'Rights'**
  String get ownerRightsShort;

  /// No description provided for @ownerOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ownerOrders;

  /// No description provided for @ownerRequests.
  ///
  /// In en, this message translates to:
  /// **'Ward requests'**
  String get ownerRequests;

  /// No description provided for @ownerEachPayment.
  ///
  /// In en, this message translates to:
  /// **'Each payment'**
  String get ownerEachPayment;

  /// No description provided for @ownerWhereFrom.
  ///
  /// In en, this message translates to:
  /// **'Where it came from'**
  String get ownerWhereFrom;

  /// No description provided for @ownerParts.
  ///
  /// In en, this message translates to:
  /// **'By department'**
  String get ownerParts;

  /// No description provided for @ownerPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, visits{Outpatients} stays{Stays} pharmacy{Pharmacy} lab{Lab, scans} insurers{Insurers} other{}}'**
  String ownerPart(String part);

  /// No description provided for @ownerClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims not paid yet'**
  String get ownerClaims;

  /// No description provided for @ownerLate.
  ///
  /// In en, this message translates to:
  /// **'Late by'**
  String get ownerLate;

  /// No description provided for @ownerTakenPage.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get ownerTakenPage;

  /// No description provided for @ownerFile.
  ///
  /// In en, this message translates to:
  /// **'Save as a file'**
  String get ownerFile;

  /// No description provided for @ownerFileMade.
  ///
  /// In en, this message translates to:
  /// **'The file is made, it opens in Excel'**
  String get ownerFileMade;

  /// No description provided for @ownerThanBefore.
  ///
  /// In en, this message translates to:
  /// **'{by, select, less{{sum} less} other{{sum} more}} {long, select, day{than a week ago} week{than the week before} other{than the month before}}'**
  String ownerThanBefore(String by, Object sum, String long);

  /// No description provided for @ownerNoPayments.
  ///
  /// In en, this message translates to:
  /// **'Nothing taken'**
  String get ownerNoPayments;

  /// No description provided for @ownerTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Once} other{{n} times}}'**
  String ownerTimes(num n);

  /// No description provided for @ownerWhoTook.
  ///
  /// In en, this message translates to:
  /// **'Who took it'**
  String get ownerWhoTook;

  /// No description provided for @ownerTookIt.
  ///
  /// In en, this message translates to:
  /// **'Took it'**
  String get ownerTookIt;

  /// No description provided for @ownerMoreOf.
  ///
  /// In en, this message translates to:
  /// **'{n} more'**
  String ownerMoreOf(Object n);

  /// No description provided for @ownerWentBack.
  ///
  /// In en, this message translates to:
  /// **'Went back'**
  String get ownerWentBack;

  /// No description provided for @ownerHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get ownerHowLong;

  /// No description provided for @ownerSpanWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get ownerSpanWeek;

  /// No description provided for @ownerEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get ownerEarlier;

  /// No description provided for @ownerLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get ownerLater;

  /// No description provided for @ownerFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String ownerFromTo(Object from, Object to);

  /// No description provided for @ownerNoDue.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes anything'**
  String get ownerNoDue;

  /// No description provided for @ownerOwing.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 person} other{{n} people}}'**
  String ownerOwing(num n);

  /// No description provided for @ownerSinceDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Since yesterday} other{For {n} days}}'**
  String ownerSinceDays(num n);

  /// No description provided for @ownerBillNo.
  ///
  /// In en, this message translates to:
  /// **'Bill {no}'**
  String ownerBillNo(Object no);

  /// No description provided for @ownerDeskCalls.
  ///
  /// In en, this message translates to:
  /// **'The desk calls them'**
  String get ownerDeskCalls;

  /// No description provided for @ownerRemindOld.
  ///
  /// In en, this message translates to:
  /// **'Have the desk call'**
  String get ownerRemindOld;

  /// No description provided for @ownerDaysSoFar.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day so far} other{{n} days so far}}'**
  String ownerDaysSoFar(num n);

  /// No description provided for @ownerAccountant.
  ///
  /// In en, this message translates to:
  /// **'File for the accountant'**
  String get ownerAccountant;

  /// No description provided for @ownerLeft.
  ///
  /// In en, this message translates to:
  /// **'Left over so far'**
  String get ownerLeft;

  /// No description provided for @ownerShort.
  ///
  /// In en, this message translates to:
  /// **'Missing so far'**
  String get ownerShort;

  /// No description provided for @ownerCameIn.
  ///
  /// In en, this message translates to:
  /// **'came in'**
  String get ownerCameIn;

  /// No description provided for @ownerWentOut.
  ///
  /// In en, this message translates to:
  /// **'went out'**
  String get ownerWentOut;

  /// No description provided for @ownerCameInFrom.
  ///
  /// In en, this message translates to:
  /// **'Came in from'**
  String get ownerCameInFrom;

  /// No description provided for @ownerWentOutFor.
  ///
  /// In en, this message translates to:
  /// **'Went out for'**
  String get ownerWentOutFor;

  /// No description provided for @ownerShares.
  ///
  /// In en, this message translates to:
  /// **'Share of visiting doctors'**
  String get ownerShares;

  /// No description provided for @ownerShareOf.
  ///
  /// In en, this message translates to:
  /// **'Share of {name}'**
  String ownerShareOf(Object name);

  /// No description provided for @ownerShareLine.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {n} visits'**
  String ownerShareLine(Object percent, Object n);

  /// No description provided for @ownerDecided.
  ///
  /// In en, this message translates to:
  /// **'Decided'**
  String get ownerDecided;

  /// No description provided for @ownerNoDecided.
  ///
  /// In en, this message translates to:
  /// **'No decisions yet'**
  String get ownerNoDecided;

  /// No description provided for @ownerYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get ownerYes;

  /// No description provided for @ownerNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get ownerNo;

  /// No description provided for @ownerAskedIt.
  ///
  /// In en, this message translates to:
  /// **'{name} asked'**
  String ownerAskedIt(Object name);

  /// No description provided for @ownerYouYes.
  ///
  /// In en, this message translates to:
  /// **'You said yes'**
  String get ownerYouYes;

  /// No description provided for @ownerYouNo.
  ///
  /// In en, this message translates to:
  /// **'You said no'**
  String get ownerYouNo;

  /// No description provided for @ownerDid.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, refund{The money went back} discount{The bill is smaller} access{EMD could look for 30 minutes} stock{The stock is corrected} copy{The copy went to the patient} price{The new price counts} order{The order went out} other{}}'**
  String ownerDid(String kind);

  /// No description provided for @ownerDaysOff.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get ownerDaysOff;

  /// No description provided for @ownerLeaveYes.
  ///
  /// In en, this message translates to:
  /// **'{name} has the days off'**
  String ownerLeaveYes(Object name);

  /// No description provided for @ownerFirstDay.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get ownerFirstDay;

  /// No description provided for @ownerLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last day'**
  String get ownerLastDay;

  /// No description provided for @ownerTakesOver.
  ///
  /// In en, this message translates to:
  /// **'Takes the shift'**
  String get ownerTakesOver;

  /// No description provided for @ownerPerson.
  ///
  /// In en, this message translates to:
  /// **'One of the staff'**
  String get ownerPerson;

  /// No description provided for @ownerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get ownerPhone;

  /// No description provided for @ownerCalls.
  ///
  /// In en, this message translates to:
  /// **'Calling {name}'**
  String ownerCalls(Object name);

  /// No description provided for @ownerHereSince.
  ///
  /// In en, this message translates to:
  /// **'Here since {time}'**
  String ownerHereSince(Object time);

  /// No description provided for @ownerWeekHere.
  ///
  /// In en, this message translates to:
  /// **'{here, plural, =1{1 day here this week} other{{here} days here this week}}, {away, plural, =0{none missed} =1{1 missed} other{{away} missed}}'**
  String ownerWeekHere(num here, num away);

  /// No description provided for @ownerWhichDays.
  ///
  /// In en, this message translates to:
  /// **'Which days'**
  String get ownerWhichDays;

  /// No description provided for @ownerFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get ownerFrom;

  /// No description provided for @ownerTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get ownerTo;

  /// No description provided for @ownerHeld.
  ///
  /// In en, this message translates to:
  /// **'Sign-in stopped'**
  String get ownerHeld;

  /// No description provided for @ownerHeldNow.
  ///
  /// In en, this message translates to:
  /// **'{name} is kept out for now'**
  String ownerHeldNow(Object name);

  /// No description provided for @ownerBackIn.
  ///
  /// In en, this message translates to:
  /// **'{name} can sign in again'**
  String ownerBackIn(Object name);

  /// No description provided for @ownerLetIn.
  ///
  /// In en, this message translates to:
  /// **'Let them in'**
  String get ownerLetIn;

  /// No description provided for @ownerStopSignIn.
  ///
  /// In en, this message translates to:
  /// **'Stop their sign-in'**
  String get ownerStopSignIn;

  /// No description provided for @ownerPriceAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a price'**
  String get ownerPriceAdd;

  /// No description provided for @ownerPriceSoon.
  ///
  /// In en, this message translates to:
  /// **'{price} from {day}'**
  String ownerPriceSoon(Object price, Object day);

  /// No description provided for @ownerAgreed.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 agreed rate} other{{n} agreed rates}}'**
  String ownerAgreed(num n);

  /// No description provided for @ownerAgreedWith.
  ///
  /// In en, this message translates to:
  /// **'{payer} pays'**
  String ownerAgreedWith(Object payer);

  /// No description provided for @ownerPriceOff.
  ///
  /// In en, this message translates to:
  /// **'Take {name} off the list?'**
  String ownerPriceOff(Object name);

  /// No description provided for @ownerPriceOffWhat.
  ///
  /// In en, this message translates to:
  /// **'Old bills keep their line.'**
  String get ownerPriceOffWhat;

  /// No description provided for @ownerPriceTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Take it off the list'**
  String get ownerPriceTakeOff;

  /// No description provided for @ownerPriceThere.
  ///
  /// In en, this message translates to:
  /// **'This is on the list already'**
  String get ownerPriceThere;

  /// No description provided for @ownerPriceNow.
  ///
  /// In en, this message translates to:
  /// **'Now {price}'**
  String ownerPriceNow(Object price);

  /// No description provided for @ownerPriceOnPage.
  ///
  /// In en, this message translates to:
  /// **'Show on the web page'**
  String get ownerPriceOnPage;

  /// No description provided for @ownerKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get ownerKind;

  /// No description provided for @ownerEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get ownerEveryone;

  /// No description provided for @ownerAnyDay.
  ///
  /// In en, this message translates to:
  /// **'Any day'**
  String get ownerAnyDay;

  /// No description provided for @ownerWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get ownerWhere;

  /// No description provided for @ownerWatchWhy.
  ///
  /// In en, this message translates to:
  /// **'More than usual, and not on duty.'**
  String get ownerWatchWhy;

  /// No description provided for @ownerNoPriceYet.
  ///
  /// In en, this message translates to:
  /// **'The price for a hospital is not set yet.'**
  String get ownerNoPriceYet;

  /// No description provided for @ownerPriceOpen.
  ///
  /// In en, this message translates to:
  /// **'Prices are not final.'**
  String get ownerPriceOpen;

  /// No description provided for @ownerFilesComing.
  ///
  /// In en, this message translates to:
  /// **'The files are being made'**
  String get ownerFilesComing;

  /// No description provided for @ownerFilesWhat.
  ///
  /// In en, this message translates to:
  /// **'You get a notice when they are ready. They stay for 7 days.'**
  String get ownerFilesWhat;

  /// No description provided for @ownerExportTitle.
  ///
  /// In en, this message translates to:
  /// **'All of it, in files you can open'**
  String get ownerExportTitle;

  /// No description provided for @ownerDataPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, patients{Patients and visits} papers{Prescriptions, reports} money{Money} log{Who did what} other{}}'**
  String ownerDataPart(String part);

  /// No description provided for @ownerDataKind.
  ///
  /// In en, this message translates to:
  /// **'{part, select, patients{FHIR and Excel} papers{PDF} money{Excel} log{Excel} other{}}'**
  String ownerDataKind(String part);

  /// No description provided for @ownerMakeFiles.
  ///
  /// In en, this message translates to:
  /// **'Make the files'**
  String get ownerMakeFiles;

  /// No description provided for @ownerPayNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is charged in the trial.'**
  String get ownerPayNote;

  /// No description provided for @ownerHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get ownerHowOften;

  /// No description provided for @ownerEachMonth.
  ///
  /// In en, this message translates to:
  /// **'Each month'**
  String get ownerEachMonth;

  /// No description provided for @ownerEachYear.
  ///
  /// In en, this message translates to:
  /// **'Each year'**
  String get ownerEachYear;

  /// No description provided for @ownerByItself.
  ///
  /// In en, this message translates to:
  /// **'Goes by itself'**
  String get ownerByItself;

  /// No description provided for @ownerToBeSet.
  ///
  /// In en, this message translates to:
  /// **'To be set'**
  String get ownerToBeSet;

  /// No description provided for @ownerQuality.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get ownerQuality;

  /// No description provided for @ownerLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get ownerLicences;

  /// No description provided for @ownerLookUntil.
  ///
  /// In en, this message translates to:
  /// **'EMD can look until {time}'**
  String ownerLookUntil(Object time);

  /// No description provided for @ownerLookEnd.
  ///
  /// In en, this message translates to:
  /// **'End it now'**
  String get ownerLookEnd;

  /// No description provided for @ownerShareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share the invite'**
  String get ownerShareInvite;

  /// No description provided for @ownerInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Code to join'**
  String get ownerInviteCode;

  /// No description provided for @ownerInviteText.
  ///
  /// In en, this message translates to:
  /// **'Join {place} on EMD. Code {code}. https://clinic.example.com/join/{code}'**
  String ownerInviteText(Object place, Object code);

  /// No description provided for @ownerSaid.
  ///
  /// In en, this message translates to:
  /// **'{say, select, yes{{who} said yes} other{{who} said no}}'**
  String ownerSaid(String say, Object who);

  /// No description provided for @ownerMonthWeb.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get ownerMonthWeb;

  /// No description provided for @ownerSiteOff.
  ///
  /// In en, this message translates to:
  /// **'The web page is off'**
  String get ownerSiteOff;

  /// No description provided for @ownerSiteOn.
  ///
  /// In en, this message translates to:
  /// **'The web page is live'**
  String get ownerSiteOn;

  /// No description provided for @papersPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get papersPrescription;

  /// No description provided for @papersSignedAt.
  ///
  /// In en, this message translates to:
  /// **'Signed {when}'**
  String papersSignedAt(Object when);

  /// No description provided for @papersNotFound.
  ///
  /// In en, this message translates to:
  /// **'This prescription was not found'**
  String get papersNotFound;

  /// No description provided for @papersCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct it'**
  String get papersCorrect;

  /// No description provided for @papersDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get papersDiagnosis;

  /// No description provided for @papersSuspected.
  ///
  /// In en, this message translates to:
  /// **'{name}, suspected'**
  String papersSuspected(Object name);

  /// No description provided for @papersTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get papersTests;

  /// No description provided for @papersTestsIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tests, in 1 month} other{Tests, in {n} months}}'**
  String papersTestsIn(num n);

  /// No description provided for @papersAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get papersAdvice;

  /// No description provided for @papersNext.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get papersNext;

  /// No description provided for @papersVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get papersVersions;

  /// No description provided for @papersVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {n}'**
  String papersVersion(Object n);

  /// No description provided for @papersWas.
  ///
  /// In en, this message translates to:
  /// **'Was {text}'**
  String papersWas(Object text);

  /// No description provided for @papersRegistration.
  ///
  /// In en, this message translates to:
  /// **'Reg. no. {no}'**
  String papersRegistration(Object no);

  /// No description provided for @papersReplaces.
  ///
  /// In en, this message translates to:
  /// **'Version {n}. Replaces the one of {when}.'**
  String papersReplaces(Object n, Object when);

  /// No description provided for @papersPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get papersPaper;

  /// No description provided for @papersRoll.
  ///
  /// In en, this message translates to:
  /// **'Small roll'**
  String get papersRoll;

  /// No description provided for @papersLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get papersLanguage;

  /// No description provided for @papersLetterhead.
  ///
  /// In en, this message translates to:
  /// **'Letterhead'**
  String get papersLetterhead;

  /// No description provided for @papersSignVersionSure.
  ///
  /// In en, this message translates to:
  /// **'Sign version {n} for {name}?'**
  String papersSignVersionSure(Object n, Object name);

  /// No description provided for @papersTakenOff.
  ///
  /// In en, this message translates to:
  /// **'{name}, taken off'**
  String papersTakenOff(Object name);

  /// No description provided for @papersSignVersion.
  ///
  /// In en, this message translates to:
  /// **'Sign version {n}'**
  String papersSignVersion(Object n);

  /// No description provided for @papersWrong.
  ///
  /// In en, this message translates to:
  /// **'{what, select, dose{Dose} medicine{Medicine} days{Days} missing{Something missing} other{Other}}'**
  String papersWrong(String what);

  /// No description provided for @papersNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {n} is signed'**
  String papersNewVersion(Object n);

  /// No description provided for @papersAllSeeIt.
  ///
  /// In en, this message translates to:
  /// **'The patient and the pharmacy see the new one'**
  String get papersAllSeeIt;

  /// No description provided for @papersWhatWrong.
  ///
  /// In en, this message translates to:
  /// **'What was wrong?'**
  String get papersWhatWrong;

  /// No description provided for @papersMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get papersMedicines;

  /// No description provided for @papersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get papersAdd;

  /// No description provided for @papersCallToo.
  ///
  /// In en, this message translates to:
  /// **'Call {name}, too.'**
  String papersCallToo(Object name);

  /// No description provided for @papersPharmacyOpened.
  ///
  /// In en, this message translates to:
  /// **'A pharmacy opened it, {when}'**
  String papersPharmacyOpened(Object when);

  /// No description provided for @papersOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get papersOff;

  /// No description provided for @papersNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get papersNew;

  /// No description provided for @papersAllergic.
  ///
  /// In en, this message translates to:
  /// **'{allergy} allergy'**
  String papersAllergic(Object allergy);

  /// No description provided for @papersLetters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get papersLetters;

  /// No description provided for @papersLetter.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, sick{Sick note} fit{Fitness certificate} referral{Referral} other{}}'**
  String papersLetter(String kind);

  /// No description provided for @papersBefore.
  ///
  /// In en, this message translates to:
  /// **'Written before'**
  String get papersBefore;

  /// No description provided for @papersNoLetters.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get papersNoLetters;

  /// No description provided for @papersRestUntil.
  ///
  /// In en, this message translates to:
  /// **'Rest until {day}'**
  String papersRestUntil(Object day);

  /// No description provided for @papersLetterSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed, sent to the printer'**
  String get papersLetterSigned;

  /// No description provided for @papersRestDays.
  ///
  /// In en, this message translates to:
  /// **'Rest, days'**
  String get papersRestDays;

  /// No description provided for @papersDayLess.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get papersDayLess;

  /// No description provided for @papersDayMore.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get papersDayMore;

  /// No description provided for @papersFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get papersFrom;

  /// No description provided for @papersBack.
  ///
  /// In en, this message translates to:
  /// **'Back at work'**
  String get papersBack;

  /// No description provided for @papersTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get papersTo;

  /// No description provided for @papersReason.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, sick{Reason} fit{Fit for} referral{Question} other{}}'**
  String papersReason(String kind);

  /// No description provided for @papersReasonHint.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, sick{Under treatment, needs rest} fit{Work, school or sport} referral{Such as: please check the eyes} other{}}'**
  String papersReasonHint(String kind);

  /// No description provided for @papersSummaryGoes.
  ///
  /// In en, this message translates to:
  /// **'The summary goes with it'**
  String get papersSummaryGoes;

  /// No description provided for @papersIllnessNotNamed.
  ///
  /// In en, this message translates to:
  /// **'The illness is not named, unless the patient asks'**
  String get papersIllnessNotNamed;

  /// No description provided for @papersSignPrint.
  ///
  /// In en, this message translates to:
  /// **'Sign and print'**
  String get papersSignPrint;

  /// No description provided for @papersCode.
  ///
  /// In en, this message translates to:
  /// **'Code for the app of the patient'**
  String get papersCode;

  /// No description provided for @papersRead.
  ///
  /// In en, this message translates to:
  /// **'Read and sign'**
  String get papersRead;

  /// No description provided for @papersNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get papersNotSigned;

  /// No description provided for @papersThePatient.
  ///
  /// In en, this message translates to:
  /// **'the patient'**
  String get papersThePatient;

  /// No description provided for @papersExamined.
  ///
  /// In en, this message translates to:
  /// **'I examined {name} on {day}.'**
  String papersExamined(String name, String day);

  /// No description provided for @papersAdviseRest.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{I advise rest on {from}.} other{I advise rest for {n} days, from {from} to {to}.}}'**
  String papersAdviseRest(int n, String from, String to);

  /// No description provided for @papersMayReturn.
  ///
  /// In en, this message translates to:
  /// **'Work or school is fine from {day}.'**
  String papersMayReturn(String day);

  /// No description provided for @papersFitFor.
  ///
  /// In en, this message translates to:
  /// **'In my opinion {name} is fit today for this:'**
  String papersFitFor(String name);

  /// No description provided for @papersToWhom.
  ///
  /// In en, this message translates to:
  /// **'To {to}'**
  String papersToWhom(String to);

  /// No description provided for @papersPleaseSee.
  ///
  /// In en, this message translates to:
  /// **'Please see {name}. My question:'**
  String papersPleaseSee(String name);

  /// No description provided for @papersInDays.
  ///
  /// In en, this message translates to:
  /// **'In how many days'**
  String get papersInDays;

  /// No description provided for @papersOneEach.
  ///
  /// In en, this message translates to:
  /// **'One on each line'**
  String get papersOneEach;

  /// No description provided for @papersAlso.
  ///
  /// In en, this message translates to:
  /// **'Also on it'**
  String get papersAlso;

  /// No description provided for @patientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Patients'**
  String get patientsTitle;

  /// No description provided for @patientsReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get patientsReports;

  /// No description provided for @patientsReportsNew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new report} other{{n} new reports}}'**
  String patientsReportsNew(num n);

  /// No description provided for @patientsNone.
  ///
  /// In en, this message translates to:
  /// **'No patients yet'**
  String get patientsNone;

  /// No description provided for @patientsNoneWhat.
  ///
  /// In en, this message translates to:
  /// **'They show up here after the first visit.'**
  String get patientsNoneWhat;

  /// No description provided for @patientsSearch.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or illness'**
  String get patientsSearch;

  /// No description provided for @patientsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get patientsShow;

  /// No description provided for @patientsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get patientsAll;

  /// No description provided for @patientsLateBack.
  ///
  /// In en, this message translates to:
  /// **'Did not come back {n}'**
  String patientsLateBack(Object n);

  /// No description provided for @patientsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one found'**
  String get patientsNoMatch;

  /// No description provided for @patientsShouldBe.
  ///
  /// In en, this message translates to:
  /// **'Was due {day}'**
  String patientsShouldBe(Object day);

  /// No description provided for @patientsLast.
  ///
  /// In en, this message translates to:
  /// **'Last here {day}'**
  String patientsLast(Object day);

  /// No description provided for @patientsShared.
  ///
  /// In en, this message translates to:
  /// **'Home readings'**
  String get patientsShared;

  /// No description provided for @patientsTakes.
  ///
  /// In en, this message translates to:
  /// **'Takes now'**
  String get patientsTakes;

  /// No description provided for @patientsHappened.
  ///
  /// In en, this message translates to:
  /// **'So far'**
  String get patientsHappened;

  /// No description provided for @patientsLastVisits.
  ///
  /// In en, this message translates to:
  /// **'Last {n} visits'**
  String patientsLastVisits(Object n);

  /// No description provided for @patientsRecord.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get patientsRecord;

  /// No description provided for @patientsTold.
  ///
  /// In en, this message translates to:
  /// **'{name} is told'**
  String patientsTold(Object name);

  /// No description provided for @patientsMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'Marked as read'**
  String get patientsMarkedRead;

  /// No description provided for @patientsNoReports.
  ///
  /// In en, this message translates to:
  /// **'Every report is read'**
  String get patientsNoReports;

  /// No description provided for @patientsLabCalled.
  ///
  /// In en, this message translates to:
  /// **'Lab called, {time}'**
  String patientsLabCalled(Object time);

  /// No description provided for @patientsRead.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get patientsRead;

  /// No description provided for @patientsTell.
  ///
  /// In en, this message translates to:
  /// **'Tell the patient'**
  String get patientsTell;

  /// No description provided for @patientsThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get patientsThen;

  /// No description provided for @patientsAllInRange.
  ///
  /// In en, this message translates to:
  /// **'All in range'**
  String get patientsAllInRange;

  /// No description provided for @patientsOff.
  ///
  /// In en, this message translates to:
  /// **'{n} out of range'**
  String patientsOff(Object n);

  /// No description provided for @patientsRound.
  ///
  /// In en, this message translates to:
  /// **'Ward round'**
  String get patientsRound;

  /// No description provided for @patientsBeds.
  ///
  /// In en, this message translates to:
  /// **'patients'**
  String get patientsBeds;

  /// No description provided for @patientsSeen.
  ///
  /// In en, this message translates to:
  /// **'seen'**
  String get patientsSeen;

  /// No description provided for @patientsLeaving.
  ///
  /// In en, this message translates to:
  /// **'going home'**
  String get patientsLeaving;

  /// No description provided for @patientsNoBeds.
  ///
  /// In en, this message translates to:
  /// **'No one of yours is on a ward'**
  String get patientsNoBeds;

  /// No description provided for @patientsBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {bed}'**
  String patientsBed(Object bed);

  /// No description provided for @patientsDay.
  ///
  /// In en, this message translates to:
  /// **'day {n}'**
  String patientsDay(Object n);

  /// No description provided for @patientsWeek.
  ///
  /// In en, this message translates to:
  /// **'week {n}'**
  String patientsWeek(Object n);

  /// No description provided for @patientsOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get patientsOrders;

  /// No description provided for @patientsAddOrder.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get patientsAddOrder;

  /// No description provided for @patientsSignOrders.
  ///
  /// In en, this message translates to:
  /// **'Sign {n, plural, =1{1 order} other{{n} orders}}'**
  String patientsSignOrders(num n);

  /// No description provided for @patientsOrdersSigned.
  ///
  /// In en, this message translates to:
  /// **'The ward has it now'**
  String get patientsOrdersSigned;

  /// No description provided for @patientsHome.
  ///
  /// In en, this message translates to:
  /// **'Send home'**
  String get patientsHome;

  /// No description provided for @patientsSeenDone.
  ///
  /// In en, this message translates to:
  /// **'Noted'**
  String get patientsSeenDone;

  /// No description provided for @patientsWasHere.
  ///
  /// In en, this message translates to:
  /// **'Seen today'**
  String get patientsWasHere;

  /// No description provided for @patientsNoted.
  ///
  /// In en, this message translates to:
  /// **'Round noted'**
  String get patientsNoted;

  /// No description provided for @patientsOpenLines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line needs you} other{{n} lines need you}}'**
  String patientsOpenLines(num n);

  /// No description provided for @patientsLine.
  ///
  /// In en, this message translates to:
  /// **'{key, select, operation{Operation} stay{In hospital} medicines{At home} other{}}'**
  String patientsLine(String key);

  /// No description provided for @patientsNotWritten.
  ///
  /// In en, this message translates to:
  /// **'Not written down'**
  String get patientsNotWritten;

  /// No description provided for @patientsTwoAnswers.
  ///
  /// In en, this message translates to:
  /// **'4 or 6 weeks?'**
  String get patientsTwoAnswers;

  /// No description provided for @patientsWeeks.
  ///
  /// In en, this message translates to:
  /// **'{n} weeks'**
  String patientsWeeks(Object n);

  /// No description provided for @patientsFromOrder.
  ///
  /// In en, this message translates to:
  /// **'From the order'**
  String get patientsFromOrder;

  /// No description provided for @patientsFromNote.
  ///
  /// In en, this message translates to:
  /// **'From the theatre note'**
  String get patientsFromNote;

  /// No description provided for @patientsAiDraft.
  ///
  /// In en, this message translates to:
  /// **'Drafted by AI. You sign it.'**
  String get patientsAiDraft;

  /// No description provided for @patientsSignSummary.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get patientsSignSummary;

  /// No description provided for @patientsLinesLeft.
  ///
  /// In en, this message translates to:
  /// **'Fill {n, plural, =1{1 line} other{{n} lines}} first'**
  String patientsLinesLeft(num n);

  /// No description provided for @patientsAfterHome.
  ///
  /// In en, this message translates to:
  /// **'After home'**
  String get patientsAfterHome;

  /// No description provided for @patientsAfter3.
  ///
  /// In en, this message translates to:
  /// **'Asks about pain and fever'**
  String get patientsAfter3;

  /// No description provided for @patientsAfter14.
  ///
  /// In en, this message translates to:
  /// **'Visit, 10:30 AM'**
  String get patientsAfter14;

  /// No description provided for @patientsAfter42.
  ///
  /// In en, this message translates to:
  /// **'X-ray'**
  String get patientsAfter42;

  /// No description provided for @patientsBarSay.
  ///
  /// In en, this message translates to:
  /// **'{seen} of {all} seen'**
  String patientsBarSay(Object seen, Object all);

  /// No description provided for @patientsAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get patientsAsk;

  /// No description provided for @patientsWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get patientsWrite;

  /// No description provided for @patientsLetter.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get patientsLetter;

  /// No description provided for @patientsGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get patientsGrowth;

  /// No description provided for @patientsStart.
  ///
  /// In en, this message translates to:
  /// **'Start the visit'**
  String get patientsStart;

  /// No description provided for @patientsQueue.
  ///
  /// In en, this message translates to:
  /// **'Put {name} in the queue'**
  String patientsQueue(Object name);

  /// No description provided for @patientsInQueue.
  ///
  /// In en, this message translates to:
  /// **'In the queue, {time}'**
  String patientsInQueue(Object time);

  /// No description provided for @patientsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a patient'**
  String get patientsAdd;

  /// No description provided for @patientsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get patientsNew;

  /// No description provided for @patientsActNow.
  ///
  /// In en, this message translates to:
  /// **'Do something now'**
  String get patientsActNow;

  /// No description provided for @patientsChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get patientsChild;

  /// No description provided for @patientsAnswersFor.
  ///
  /// In en, this message translates to:
  /// **'{relation}, answers for {name}'**
  String patientsAnswersFor(Object relation, Object name);

  /// No description provided for @patientsCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String patientsCall(Object name);

  /// No description provided for @patientsWeighedToday.
  ///
  /// In en, this message translates to:
  /// **'Weighed today'**
  String get patientsWeighedToday;

  /// No description provided for @patientsNotWeighed.
  ///
  /// In en, this message translates to:
  /// **'Not weighed today'**
  String get patientsNotWeighed;

  /// No description provided for @patientsDoseNeeds.
  ///
  /// In en, this message translates to:
  /// **'A dose goes by the weight'**
  String get patientsDoseNeeds;

  /// No description provided for @patientsGrew.
  ///
  /// In en, this message translates to:
  /// **'Weight, year by year'**
  String get patientsGrew;

  /// No description provided for @patientsGrewSay.
  ///
  /// In en, this message translates to:
  /// **'Weight over {n} years'**
  String patientsGrewSay(Object n);

  /// No description provided for @patientsClinician.
  ///
  /// In en, this message translates to:
  /// **'The ranges are samples. For a clinician to confirm.'**
  String get patientsClinician;

  /// No description provided for @patientsVaccines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Vaccines, 1 given} other{Vaccines, {n} given}}'**
  String patientsVaccines(num n);

  /// No description provided for @patientsGivenOn.
  ///
  /// In en, this message translates to:
  /// **'Given {day}'**
  String patientsGivenOn(Object day);

  /// No description provided for @patientsDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get patientsDue;

  /// No description provided for @patientsVaccine.
  ///
  /// In en, this message translates to:
  /// **'Give a vaccine'**
  String get patientsVaccine;

  /// No description provided for @patientsNoVaccine.
  ///
  /// In en, this message translates to:
  /// **'This vaccine is given already'**
  String get patientsNoVaccine;

  /// No description provided for @patientsNotDue.
  ///
  /// In en, this message translates to:
  /// **'Not due yet: {when}'**
  String patientsNotDue(Object when);

  /// No description provided for @patientsBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch number'**
  String get patientsBatch;

  /// No description provided for @patientsBatchNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write the batch number'**
  String get patientsBatchNeeded;

  /// No description provided for @patientsWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get patientsWhere;

  /// No description provided for @patientsArm.
  ///
  /// In en, this message translates to:
  /// **'{place, select, left{Left arm} right{Right arm} thigh{Thigh} other{}}'**
  String patientsArm(String place);

  /// No description provided for @patientsWell.
  ///
  /// In en, this message translates to:
  /// **'Well today, no fever'**
  String get patientsWell;

  /// No description provided for @patientsParentYes.
  ///
  /// In en, this message translates to:
  /// **'{name} says yes'**
  String patientsParentYes(Object name);

  /// No description provided for @patientsGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get patientsGiven;

  /// No description provided for @patientsOnCard.
  ///
  /// In en, this message translates to:
  /// **'{vaccine} is on the card'**
  String patientsOnCard(Object vaccine);

  /// No description provided for @patientsNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get patientsNow;

  /// No description provided for @patientsNothingNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing is open here'**
  String get patientsNothingNow;

  /// No description provided for @patientsAllValues.
  ///
  /// In en, this message translates to:
  /// **'All values'**
  String get patientsAllValues;

  /// No description provided for @patientsAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get patientsAmbulance;

  /// No description provided for @patientsWriteDone.
  ///
  /// In en, this message translates to:
  /// **'Write what was done'**
  String get patientsWriteDone;

  /// No description provided for @patientsStays.
  ///
  /// In en, this message translates to:
  /// **'It stays on Today until you write what was done'**
  String get patientsStays;

  /// No description provided for @patientsDid.
  ///
  /// In en, this message translates to:
  /// **'{what, select, sent{Sent to emergency} again{New test today} stopped{Stopped a medicine} talked{Talked to the patient} nobody{Nobody answered} other{}}'**
  String patientsDid(String what);

  /// No description provided for @patientsClosed.
  ///
  /// In en, this message translates to:
  /// **'Written down'**
  String get patientsClosed;

  /// No description provided for @patientsWhatDone.
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get patientsWhatDone;

  /// No description provided for @patientsWhichStopped.
  ///
  /// In en, this message translates to:
  /// **'Which one stops?'**
  String get patientsWhichStopped;

  /// No description provided for @patientsOneLine.
  ///
  /// In en, this message translates to:
  /// **'One line'**
  String get patientsOneLine;

  /// No description provided for @patientsWhatTold.
  ///
  /// In en, this message translates to:
  /// **'What you told {name}'**
  String patientsWhatTold(Object name);

  /// No description provided for @patientsCloseAlert.
  ///
  /// In en, this message translates to:
  /// **'Close it'**
  String get patientsCloseAlert;

  /// No description provided for @patientsNoOrders.
  ///
  /// In en, this message translates to:
  /// **'Nothing is ordered yet'**
  String get patientsNoOrders;

  /// No description provided for @patientsRoundNote.
  ///
  /// In en, this message translates to:
  /// **'One line for today'**
  String get patientsRoundNote;

  /// No description provided for @patientsNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get patientsNothingNew;

  /// No description provided for @patientsWhyHold.
  ///
  /// In en, this message translates to:
  /// **'Why hold it?'**
  String get patientsWhyHold;

  /// No description provided for @patientsWhyStop.
  ///
  /// In en, this message translates to:
  /// **'Why stop it?'**
  String get patientsWhyStop;

  /// No description provided for @patientsHold.
  ///
  /// In en, this message translates to:
  /// **'Hold for now'**
  String get patientsHold;

  /// No description provided for @patientsStop.
  ///
  /// In en, this message translates to:
  /// **'Stop it'**
  String get patientsStop;

  /// No description provided for @patientsGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on with it'**
  String get patientsGoOn;

  /// No description provided for @patientsNewDose.
  ///
  /// In en, this message translates to:
  /// **'Change the dose'**
  String get patientsNewDose;

  /// No description provided for @patientsDoseNow.
  ///
  /// In en, this message translates to:
  /// **'now {dose}'**
  String patientsDoseNow(Object dose);

  /// No description provided for @patientsOrderWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, pressure{BP or pulse too low} better{No longer needed} reaction{A bad reaction} theatre{Before the operation} instead{Another medicine instead} other{}}'**
  String patientsOrderWhy(String why);

  /// No description provided for @patientsNext.
  ///
  /// In en, this message translates to:
  /// **'What comes next'**
  String get patientsNext;

  /// No description provided for @patientsOtherWard.
  ///
  /// In en, this message translates to:
  /// **'To another ward'**
  String get patientsOtherWard;

  /// No description provided for @patientsSecond.
  ///
  /// In en, this message translates to:
  /// **'Ask another doctor'**
  String get patientsSecond;

  /// No description provided for @patientsOtherHospital.
  ///
  /// In en, this message translates to:
  /// **'To another hospital'**
  String get patientsOtherHospital;

  /// No description provided for @patientsAgainst.
  ///
  /// In en, this message translates to:
  /// **'Leaves against advice'**
  String get patientsAgainst;

  /// No description provided for @patientsDied.
  ///
  /// In en, this message translates to:
  /// **'Has died'**
  String get patientsDied;

  /// No description provided for @patientsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get patientsQuestion;

  /// No description provided for @patientsAskedDoctor.
  ///
  /// In en, this message translates to:
  /// **'{name} has your question'**
  String patientsAskedDoctor(Object name);

  /// No description provided for @patientsAskedNote.
  ///
  /// In en, this message translates to:
  /// **'Asked {name}: {question}'**
  String patientsAskedNote(Object name, Object question);

  /// No description provided for @patientsPaper.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, home{Going home} refer{To another hospital} against{Against advice} died{After a death} other{}}'**
  String patientsPaper(String kind);

  /// No description provided for @patientsPaperSigned.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, home{Signed, ready to go} refer{Signed, ready to go} other{Signed}}'**
  String patientsPaperSigned(String kind);

  /// No description provided for @patientsLeaveNews.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, home{Goes home} refer{Goes to another hospital} against{Leaves against advice} died{Has died} other{}}'**
  String patientsLeaveNews(String kind);

  /// No description provided for @patientsLeaveLine.
  ///
  /// In en, this message translates to:
  /// **'{key, select, stitches{Stitches out} frame{Walking frame} found{What it was} advice{What to do at home} again{Comes back on} where{Which hospital} whyThere{Why there} travel{How they go} risk{Risks that you explained} signer{Who signed} hour{Time of death} cause{Cause} family{Who was told} police{Police case} other{}}'**
  String patientsLeaveLine(String key);

  /// No description provided for @patientsLeaveHint.
  ///
  /// In en, this message translates to:
  /// **'{key, select, found{Such as chest infection, treated} advice{Rest, and when to call} where{Name and city} whyThere{Such as needs heart surgery} risk{In the words you used} cause{As on the certificate} family{Name and relation} other{}}'**
  String patientsLeaveHint(String key);

  /// No description provided for @patientsLeaveAnswer.
  ///
  /// In en, this message translates to:
  /// **'{a, select, patient{The patient} family{The family} refused{Did not want to sign} ambulance{Ambulance} own{Own car} yes{Yes} no{No} other{}}'**
  String patientsLeaveAnswer(String a);

  /// No description provided for @patientsWardChart.
  ///
  /// In en, this message translates to:
  /// **'Ward chart'**
  String get patientsWardChart;

  /// No description provided for @patientsRunning.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No medicines} =1{1 medicine} other{{n} medicines}}'**
  String patientsRunning(num n);

  /// No description provided for @patientsOperations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get patientsOperations;

  /// No description provided for @patientsNoOperations.
  ///
  /// In en, this message translates to:
  /// **'No operations today'**
  String get patientsNoOperations;

  /// No description provided for @patientsOperationState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, consent{Not signed by the patient} ready{Patient has signed} now{In theatre} note{Your note is missing} done{Note written} other{}}'**
  String patientsOperationState(String state);

  /// No description provided for @patientsAgreed.
  ///
  /// In en, this message translates to:
  /// **'Written down. The ward sees it.'**
  String get patientsAgreed;

  /// No description provided for @patientsHasAgreed.
  ///
  /// In en, this message translates to:
  /// **'The patient has signed'**
  String get patientsHasAgreed;

  /// No description provided for @patientsHasSigned.
  ///
  /// In en, this message translates to:
  /// **'The patient has signed'**
  String get patientsHasSigned;

  /// No description provided for @patientsTalk.
  ///
  /// In en, this message translates to:
  /// **'You talked about'**
  String get patientsTalk;

  /// No description provided for @patientsTalkedOf.
  ///
  /// In en, this message translates to:
  /// **'{what, select, what{What is done} risks{The risks} instead{What else is possible} questions{Their questions} other{}}'**
  String patientsTalkedOf(String what);

  /// No description provided for @patientsNoteLine.
  ///
  /// In en, this message translates to:
  /// **'{key, select, did{What was done} found{What was found} blood{Blood lost} plan{After it} other{}}'**
  String patientsNoteLine(String key);

  /// No description provided for @patientsNoteHint.
  ///
  /// In en, this message translates to:
  /// **'{key, select, did{Such as appendix out, keyhole} found{Such as inflamed, not burst} blood{Such as 50 ml} plan{Such as drink after 6 hours} other{}}'**
  String patientsNoteHint(String key);

  /// No description provided for @patientsSignNote.
  ///
  /// In en, this message translates to:
  /// **'Sign the note'**
  String get patientsSignNote;

  /// No description provided for @patientsNoteSigned.
  ///
  /// In en, this message translates to:
  /// **'The note is signed'**
  String get patientsNoteSigned;

  /// No description provided for @patientsNoteSignedAt.
  ///
  /// In en, this message translates to:
  /// **'Signed {when}'**
  String patientsNoteSignedAt(Object when);

  /// No description provided for @patientsMetByPerson.
  ///
  /// In en, this message translates to:
  /// **'The family is met by a person.'**
  String get patientsMetByPerson;

  /// No description provided for @patientsVisitFor.
  ///
  /// In en, this message translates to:
  /// **'Visit, {what}'**
  String patientsVisitFor(Object what);

  /// No description provided for @patientsVisitPlain.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get patientsVisitPlain;

  /// No description provided for @patientsSeenBy.
  ///
  /// In en, this message translates to:
  /// **'Seen by {who}, {when}'**
  String patientsSeenBy(Object who, Object when);

  /// No description provided for @patientsWasTold.
  ///
  /// In en, this message translates to:
  /// **'The patient was told'**
  String get patientsWasTold;

  /// No description provided for @patientsFromDay.
  ///
  /// In en, this message translates to:
  /// **'from {day}'**
  String patientsFromDay(Object day);

  /// No description provided for @patientsNewReport.
  ///
  /// In en, this message translates to:
  /// **'{name}, not seen yet'**
  String patientsNewReport(Object name);

  /// No description provided for @patientsInstead.
  ///
  /// In en, this message translates to:
  /// **'Instead of {dose}'**
  String patientsInstead(Object dose);

  /// No description provided for @patientsSignAll.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get patientsSignAll;

  /// No description provided for @patientsOffRound.
  ///
  /// In en, this message translates to:
  /// **'Off the round'**
  String get patientsOffRound;

  /// No description provided for @patientsNotOnRound.
  ///
  /// In en, this message translates to:
  /// **'Not on your round'**
  String get patientsNotOnRound;

  /// No description provided for @patientsSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {name}, {when}'**
  String patientsSignedBy(Object name, Object when);

  /// No description provided for @patientsSignFor.
  ///
  /// In en, this message translates to:
  /// **'Sign for {name}?'**
  String patientsSignFor(Object name);

  /// No description provided for @patientsEnds.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, died{All orders end now} other{Orders end when they leave the bed}}'**
  String patientsEnds(String kind);

  /// No description provided for @patientsComesOff.
  ///
  /// In en, this message translates to:
  /// **'Comes off your round'**
  String get patientsComesOff;

  /// No description provided for @pharmacyCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get pharmacyCounter;

  /// No description provided for @pharmacyWards.
  ///
  /// In en, this message translates to:
  /// **'From the wards'**
  String get pharmacyWards;

  /// No description provided for @pharmacyWardsAsk.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ward waits} other{{n} wards wait}}'**
  String pharmacyWardsAsk(num n);

  /// No description provided for @pharmacyScanRx.
  ///
  /// In en, this message translates to:
  /// **'Scan a prescription'**
  String get pharmacyScanRx;

  /// No description provided for @pharmacyNobody.
  ///
  /// In en, this message translates to:
  /// **'No one is waiting'**
  String get pharmacyNobody;

  /// No description provided for @pharmacyLines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine} other{{n} medicines}}'**
  String pharmacyLines(num n);

  /// No description provided for @pharmacyMin.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String pharmacyMin(Object n);

  /// No description provided for @pharmacyGive.
  ///
  /// In en, this message translates to:
  /// **'Give medicines'**
  String get pharmacyGive;

  /// No description provided for @pharmacyLineAct.
  ///
  /// In en, this message translates to:
  /// **'{act, select, part{Give a part} home{Has it at home} swap{Another brand} other{}}'**
  String pharmacyLineAct(String act);

  /// No description provided for @pharmacyLineActWhat.
  ///
  /// In en, this message translates to:
  /// **'{act, select, part{The rest stays open} home{Not billed} swap{The doctor says yes first} other{}}'**
  String pharmacyLineActWhat(String act);

  /// No description provided for @pharmacyAskedDoctor.
  ///
  /// In en, this message translates to:
  /// **'The doctor has the question'**
  String get pharmacyAskedDoctor;

  /// No description provided for @pharmacyPartNoted.
  ///
  /// In en, this message translates to:
  /// **'The rest stays open'**
  String get pharmacyPartNoted;

  /// No description provided for @pharmacyGiven.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get pharmacyGiven;

  /// No description provided for @pharmacySignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed, {doctor}'**
  String pharmacySignedBy(Object doctor);

  /// No description provided for @pharmacyAtHome.
  ///
  /// In en, this message translates to:
  /// **'At home already'**
  String get pharmacyAtHome;

  /// No description provided for @pharmacyOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {need}'**
  String pharmacyOf(Object n, Object need);

  /// No description provided for @pharmacyScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get pharmacyScan;

  /// No description provided for @pharmacyToPay.
  ///
  /// In en, this message translates to:
  /// **'To pay'**
  String get pharmacyToPay;

  /// No description provided for @pharmacyRegisterH1.
  ///
  /// In en, this message translates to:
  /// **'H1 register'**
  String get pharmacyRegisterH1;

  /// No description provided for @pharmacyWritesItself.
  ///
  /// In en, this message translates to:
  /// **'Writes itself'**
  String get pharmacyWritesItself;

  /// No description provided for @pharmacyClashes.
  ///
  /// In en, this message translates to:
  /// **'Interactions not checked'**
  String get pharmacyClashes;

  /// No description provided for @pharmacyExplained.
  ///
  /// In en, this message translates to:
  /// **'Explained how to take'**
  String get pharmacyExplained;

  /// No description provided for @pharmacyLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels are on'**
  String get pharmacyLabels;

  /// No description provided for @pharmacyGiveNow.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get pharmacyGiveNow;

  /// No description provided for @pharmacyGivenTo.
  ///
  /// In en, this message translates to:
  /// **'{name} has the medicines'**
  String pharmacyGivenTo(Object name);

  /// No description provided for @pharmacyHandOver.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get pharmacyHandOver;

  /// No description provided for @pharmacyLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left to scan'**
  String pharmacyLeft(Object n);

  /// No description provided for @pharmacyRefills.
  ///
  /// In en, this message translates to:
  /// **'Refills'**
  String get pharmacyRefills;

  /// No description provided for @pharmacyNoRefills.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get pharmacyNoRefills;

  /// No description provided for @pharmacyPackedTold.
  ///
  /// In en, this message translates to:
  /// **'{name} can pick it up'**
  String pharmacyPackedTold(Object name);

  /// No description provided for @pharmacyRefillSay.
  ///
  /// In en, this message translates to:
  /// **'{given} given, asks for {asks}, {allowed} allowed'**
  String pharmacyRefillSay(Object given, Object asks, Object allowed);

  /// No description provided for @pharmacyGivenWord.
  ///
  /// In en, this message translates to:
  /// **'given'**
  String get pharmacyGivenWord;

  /// No description provided for @pharmacyAsks.
  ///
  /// In en, this message translates to:
  /// **'asks now'**
  String get pharmacyAsks;

  /// No description provided for @pharmacyAllowed.
  ///
  /// In en, this message translates to:
  /// **'allowed'**
  String get pharmacyAllowed;

  /// No description provided for @pharmacyFits.
  ///
  /// In en, this message translates to:
  /// **'Allowed until {day}'**
  String pharmacyFits(Object day);

  /// No description provided for @pharmacyUsedUp.
  ///
  /// In en, this message translates to:
  /// **'The prescription is used up'**
  String get pharmacyUsedUp;

  /// No description provided for @pharmacyRefillState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, packed{Packed, at the counter} toDoctor{Waits for the doctor} given{Handed over} other{}}'**
  String pharmacyRefillState(String state);

  /// No description provided for @pharmacyPacked.
  ///
  /// In en, this message translates to:
  /// **'It is packed'**
  String get pharmacyPacked;

  /// No description provided for @pharmacyAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask the doctor'**
  String get pharmacyAskDoctor;

  /// No description provided for @pharmacyThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get pharmacyThen;

  /// No description provided for @pharmacyStock.
  ///
  /// In en, this message translates to:
  /// **'Stock'**
  String get pharmacyStock;

  /// No description provided for @pharmacyCount.
  ///
  /// In en, this message translates to:
  /// **'Count a shelf'**
  String get pharmacyCount;

  /// No description provided for @pharmacyNoStock.
  ///
  /// In en, this message translates to:
  /// **'Nothing in stock yet'**
  String get pharmacyNoStock;

  /// No description provided for @pharmacyShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get pharmacyShow;

  /// No description provided for @pharmacyLow.
  ///
  /// In en, this message translates to:
  /// **'Low {n}'**
  String pharmacyLow(Object n);

  /// No description provided for @pharmacyEnding.
  ///
  /// In en, this message translates to:
  /// **'Expiring {n}'**
  String pharmacyEnding(Object n);

  /// No description provided for @pharmacyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pharmacyAll;

  /// No description provided for @pharmacyAllGood.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do here'**
  String get pharmacyAllGood;

  /// No description provided for @pharmacyOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {n, plural, =1{1 medicine} other{{n} medicines}}'**
  String pharmacyOrder(num n);

  /// No description provided for @pharmacyOrdered.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 order} other{{n} orders}} on the list'**
  String pharmacyOrdered(num n);

  /// No description provided for @pharmacyOnItsWay.
  ///
  /// In en, this message translates to:
  /// **'{n} on the way'**
  String pharmacyOnItsWay(Object n);

  /// No description provided for @pharmacyEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {when}'**
  String pharmacyEnds(Object when);

  /// No description provided for @pharmacyOut.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get pharmacyOut;

  /// No description provided for @pharmacyHave.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String pharmacyHave(Object n);

  /// No description provided for @pharmacyDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get pharmacyDays;

  /// No description provided for @pharmacyMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get pharmacyMedicine;

  /// No description provided for @pharmacyHoldSure.
  ///
  /// In en, this message translates to:
  /// **'Take {batch} off the shelf?'**
  String pharmacyHoldSure(Object batch);

  /// No description provided for @pharmacyHoldWhat.
  ///
  /// In en, this message translates to:
  /// **'It cannot be billed any more.'**
  String get pharmacyHoldWhat;

  /// No description provided for @pharmacyHold.
  ///
  /// In en, this message translates to:
  /// **'Take it off'**
  String get pharmacyHold;

  /// No description provided for @pharmacyIsHeld.
  ///
  /// In en, this message translates to:
  /// **'{batch} is off the shelf'**
  String pharmacyIsHeld(Object batch);

  /// No description provided for @pharmacyShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf {name}'**
  String pharmacyShelf(Object name);

  /// No description provided for @pharmacyOnShelf.
  ///
  /// In en, this message translates to:
  /// **'on the shelf'**
  String get pharmacyOnShelf;

  /// No description provided for @pharmacyADay.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get pharmacyADay;

  /// No description provided for @pharmacyHeldBack.
  ///
  /// In en, this message translates to:
  /// **'Off the shelf'**
  String get pharmacyHeldBack;

  /// No description provided for @pharmacyOrderMonth.
  ///
  /// In en, this message translates to:
  /// **'Order for a month'**
  String get pharmacyOrderMonth;

  /// No description provided for @pharmacyWhyGap.
  ///
  /// In en, this message translates to:
  /// **'Why is it different?'**
  String get pharmacyWhyGap;

  /// No description provided for @pharmacyGapReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, broken{Broken strip} unbilled{Given, not billed} unknown{Not known} other{}}'**
  String pharmacyGapReason(String why);

  /// No description provided for @pharmacyCounted.
  ///
  /// In en, this message translates to:
  /// **'The shelf is counted'**
  String get pharmacyCounted;

  /// No description provided for @pharmacyCountSay.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} counted'**
  String pharmacyCountSay(Object n, Object all);

  /// No description provided for @pharmacyBatchOn.
  ///
  /// In en, this message translates to:
  /// **'Batch {batch}, shelf {shelf}'**
  String pharmacyBatchOn(Object batch, Object shelf);

  /// No description provided for @pharmacyHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many are there?'**
  String get pharmacyHowMany;

  /// No description provided for @pharmacyInBook.
  ///
  /// In en, this message translates to:
  /// **'in the book'**
  String get pharmacyInBook;

  /// No description provided for @pharmacyGap.
  ///
  /// In en, this message translates to:
  /// **'gap'**
  String get pharmacyGap;

  /// No description provided for @pharmacyChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get pharmacyChoose;

  /// No description provided for @pharmacyRegister.
  ///
  /// In en, this message translates to:
  /// **'H1 register'**
  String get pharmacyRegister;

  /// No description provided for @pharmacyNoRegister.
  ///
  /// In en, this message translates to:
  /// **'No lines yet'**
  String get pharmacyNoRegister;

  /// No description provided for @pharmacyNoGaps.
  ///
  /// In en, this message translates to:
  /// **'No gaps'**
  String get pharmacyNoGaps;

  /// No description provided for @pharmacyGaps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line has a gap} other{{n} lines have gaps}}'**
  String pharmacyGaps(num n);

  /// No description provided for @pharmacyNo.
  ///
  /// In en, this message translates to:
  /// **'No.'**
  String get pharmacyNo;

  /// No description provided for @pharmacyDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get pharmacyDay;

  /// No description provided for @pharmacyPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get pharmacyPatient;

  /// No description provided for @pharmacyDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get pharmacyDoctor;

  /// No description provided for @pharmacyState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get pharmacyState;

  /// No description provided for @pharmacyWhole.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get pharmacyWhole;

  /// No description provided for @pharmacyNoAddress.
  ///
  /// In en, this message translates to:
  /// **'Address missing'**
  String get pharmacyNoAddress;

  /// No description provided for @pharmacySentTo.
  ///
  /// In en, this message translates to:
  /// **'On its way to {ward}'**
  String pharmacySentTo(Object ward);

  /// No description provided for @pharmacyNoWards.
  ///
  /// In en, this message translates to:
  /// **'No ward is waiting'**
  String get pharmacyNoWards;

  /// No description provided for @pharmacyUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get pharmacyUrgent;

  /// No description provided for @pharmacySend.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get pharmacySend;

  /// No description provided for @pharmacySale.
  ///
  /// In en, this message translates to:
  /// **'Sell without a prescription'**
  String get pharmacySale;

  /// No description provided for @pharmacySaleHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pharmacySaleHint;

  /// No description provided for @pharmacyNeedsRx.
  ///
  /// In en, this message translates to:
  /// **'This needs a prescription'**
  String get pharmacyNeedsRx;

  /// No description provided for @pharmacyNeedsRxWhat.
  ///
  /// In en, this message translates to:
  /// **'It cannot be sold here.'**
  String get pharmacyNeedsRxWhat;

  /// No description provided for @pharmacyEach.
  ///
  /// In en, this message translates to:
  /// **'{sum} each'**
  String pharmacyEach(Object sum);

  /// No description provided for @pharmacyFewer.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get pharmacyFewer;

  /// No description provided for @pharmacyMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get pharmacyMore;

  /// No description provided for @pharmacyOnlySimple.
  ///
  /// In en, this message translates to:
  /// **'Only what may be sold without a prescription.'**
  String get pharmacyOnlySimple;

  /// No description provided for @pharmacyWalkIn.
  ///
  /// In en, this message translates to:
  /// **'Counter sale'**
  String get pharmacyWalkIn;

  /// No description provided for @pharmacySold.
  ///
  /// In en, this message translates to:
  /// **'Sold, the shelf is updated'**
  String get pharmacySold;

  /// No description provided for @pharmacyTake.
  ///
  /// In en, this message translates to:
  /// **'Take {sum}'**
  String pharmacyTake(Object sum);

  /// No description provided for @pharmacyPaper.
  ///
  /// In en, this message translates to:
  /// **'Paper prescription'**
  String get pharmacyPaper;

  /// No description provided for @pharmacyRegNo.
  ///
  /// In en, this message translates to:
  /// **'Registration number of the doctor'**
  String get pharmacyRegNo;

  /// No description provided for @pharmacyRegNoNeeded.
  ///
  /// In en, this message translates to:
  /// **'It stands on the paper'**
  String get pharmacyRegNoNeeded;

  /// No description provided for @pharmacyOnPaper.
  ///
  /// In en, this message translates to:
  /// **'On the paper'**
  String get pharmacyOnPaper;

  /// No description provided for @pharmacyAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get pharmacyAddMedicine;

  /// No description provided for @pharmacySigned.
  ///
  /// In en, this message translates to:
  /// **'Signed, with a date'**
  String get pharmacySigned;

  /// No description provided for @pharmacySignedWhat.
  ///
  /// In en, this message translates to:
  /// **'I looked at the paper itself.'**
  String get pharmacySignedWhat;

  /// No description provided for @pharmacyPaperHint.
  ///
  /// In en, this message translates to:
  /// **'Name on the paper'**
  String get pharmacyPaperHint;

  /// No description provided for @pharmacyNotHere.
  ///
  /// In en, this message translates to:
  /// **'Not on our shelf'**
  String get pharmacyNotHere;

  /// No description provided for @pharmacyTimes.
  ///
  /// In en, this message translates to:
  /// **'How it is taken'**
  String get pharmacyTimes;

  /// No description provided for @pharmacyTimesWhat.
  ///
  /// In en, this message translates to:
  /// **'As the doctor wrote it'**
  String get pharmacyTimesWhat;

  /// No description provided for @pharmacyHowManyWord.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get pharmacyHowManyWord;

  /// No description provided for @pharmacyScanFirst.
  ///
  /// In en, this message translates to:
  /// **'Scan what you give now'**
  String get pharmacyScanFirst;

  /// No description provided for @pharmacyFrom.
  ///
  /// In en, this message translates to:
  /// **'{batch}'**
  String pharmacyFrom(Object batch);

  /// No description provided for @pharmacyReturn.
  ///
  /// In en, this message translates to:
  /// **'Take something back'**
  String get pharmacyReturn;

  /// No description provided for @pharmacyReturnHint.
  ///
  /// In en, this message translates to:
  /// **'Name or number of the bill'**
  String get pharmacyReturnHint;

  /// No description provided for @pharmacyNoSale.
  ///
  /// In en, this message translates to:
  /// **'No such sale in 7 days'**
  String get pharmacyNoSale;

  /// No description provided for @pharmacySealed.
  ///
  /// In en, this message translates to:
  /// **'Sealed, and not from the fridge'**
  String get pharmacySealed;

  /// No description provided for @pharmacySealedWhat.
  ///
  /// In en, this message translates to:
  /// **'It does not go on the shelf again.'**
  String get pharmacySealedWhat;

  /// No description provided for @pharmacyAddedLater.
  ///
  /// In en, this message translates to:
  /// **'Added later by'**
  String get pharmacyAddedLater;

  /// No description provided for @pharmacyLineWhole.
  ///
  /// In en, this message translates to:
  /// **'Line {no} is complete'**
  String pharmacyLineWhole(Object no);

  /// No description provided for @pharmacyH1Kind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, antibiotic{Antibiotics} controlled{Also controlled} other{}}'**
  String pharmacyH1Kind(String kind);

  /// No description provided for @pharmacyAskAllergy.
  ///
  /// In en, this message translates to:
  /// **'Ask about allergies'**
  String get pharmacyAskAllergy;

  /// No description provided for @pharmacyShelfEmpty.
  ///
  /// In en, this message translates to:
  /// **'No more on the shelf'**
  String get pharmacyShelfEmpty;

  /// No description provided for @pharmacyBill.
  ///
  /// In en, this message translates to:
  /// **'Bill {no}'**
  String pharmacyBill(Object no);

  /// No description provided for @pharmacyBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get pharmacyBills;

  /// No description provided for @pharmacyNoBills.
  ///
  /// In en, this message translates to:
  /// **'No bills yet'**
  String get pharmacyNoBills;

  /// No description provided for @pharmacyBillLine.
  ///
  /// In en, this message translates to:
  /// **'{n}, batch {batch}, ends {when}'**
  String pharmacyBillLine(Object n, Object batch, Object when);

  /// No description provided for @pharmacyLicence.
  ///
  /// In en, this message translates to:
  /// **'Licence {no}'**
  String pharmacyLicence(Object no);

  /// No description provided for @pharmacyPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pharmacyPaid;

  /// No description provided for @pharmacyDoctorAddress.
  ///
  /// In en, this message translates to:
  /// **'Address of the doctor'**
  String get pharmacyDoctorAddress;

  /// No description provided for @pharmacyDoctorAddressNeeded.
  ///
  /// In en, this message translates to:
  /// **'The H1 register needs it'**
  String get pharmacyDoctorAddressNeeded;

  /// No description provided for @pharmacyCountAgain.
  ///
  /// In en, this message translates to:
  /// **'Count again'**
  String get pharmacyCountAgain;

  /// No description provided for @pharmacyCountedWord.
  ///
  /// In en, this message translates to:
  /// **'counted'**
  String get pharmacyCountedWord;

  /// No description provided for @pharmacyCountGaps.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Everything fits} =1{1 difference saved} other{{n} differences saved}}'**
  String pharmacyCountGaps(num n);

  /// No description provided for @pharmacyCountLess.
  ///
  /// In en, this message translates to:
  /// **'{n} less'**
  String pharmacyCountLess(Object n);

  /// No description provided for @pharmacyCountMore.
  ///
  /// In en, this message translates to:
  /// **'{n} more'**
  String pharmacyCountMore(Object n);

  /// No description provided for @pharmacyPackedShort.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get pharmacyPackedShort;

  /// No description provided for @pharmacyTakeFrom.
  ///
  /// In en, this message translates to:
  /// **'Take {n} from batch {batch}'**
  String pharmacyTakeFrom(Object n, Object batch);

  /// No description provided for @pharmacyToCounter.
  ///
  /// In en, this message translates to:
  /// **'To the counter'**
  String get pharmacyToCounter;

  /// No description provided for @pharmacySendPart.
  ///
  /// In en, this message translates to:
  /// **'Send what is here'**
  String get pharmacySendPart;

  /// No description provided for @pharmacyOrderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered by {doctor}'**
  String pharmacyOrderedBy(Object doctor);

  /// No description provided for @pharmacyBillsHint.
  ///
  /// In en, this message translates to:
  /// **'Name, number or batch'**
  String get pharmacyBillsHint;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Your clinic'**
  String get setupTitle;

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'{step, select, you{You} clinic{Clinic} hours{Hours} fee{Fee} poster{Booking poster} helper{Helper} patients{Old patients} other{}}'**
  String setupStep(String step);

  /// No description provided for @setupOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the clinic'**
  String get setupOpen;

  /// No description provided for @setupStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// No description provided for @setupNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String setupNext(Object step);

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} steps done'**
  String setupDone(Object n, Object all);

  /// No description provided for @setupReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for your first patient'**
  String get setupReady;

  /// No description provided for @setupFirstDay.
  ///
  /// In en, this message translates to:
  /// **'See patients today'**
  String get setupFirstDay;

  /// No description provided for @setupMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String setupMinutes(Object n);

  /// No description provided for @setupLater.
  ///
  /// In en, this message translates to:
  /// **'Can wait'**
  String get setupLater;

  /// No description provided for @setupChecking.
  ///
  /// In en, this message translates to:
  /// **'Registration check'**
  String get setupChecking;

  /// No description provided for @setupCheckingWhat.
  ///
  /// In en, this message translates to:
  /// **'Signing opens after it'**
  String get setupCheckingWhat;

  /// No description provided for @setupYourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get setupYourName;

  /// No description provided for @setupYourNameHint.
  ///
  /// In en, this message translates to:
  /// **'Dr. …'**
  String get setupYourNameHint;

  /// No description provided for @setupCouncil.
  ///
  /// In en, this message translates to:
  /// **'Medical council'**
  String get setupCouncil;

  /// No description provided for @setupChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get setupChoose;

  /// No description provided for @setupNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get setupNumber;

  /// No description provided for @setupPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo of the certificate'**
  String get setupPhoto;

  /// No description provided for @setupPhotoWhat.
  ///
  /// In en, this message translates to:
  /// **'Take it now'**
  String get setupPhotoWhat;

  /// No description provided for @setupPhotoTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get setupPhotoTaken;

  /// No description provided for @setupCallEmd.
  ///
  /// In en, this message translates to:
  /// **'Call EMD'**
  String get setupCallEmd;

  /// No description provided for @setupCallPretend.
  ///
  /// In en, this message translates to:
  /// **'This sample makes no calls'**
  String get setupCallPretend;

  /// No description provided for @setupSent.
  ///
  /// In en, this message translates to:
  /// **'You sent it'**
  String get setupSent;

  /// No description provided for @setupFound.
  ///
  /// In en, this message translates to:
  /// **'Number is in the register'**
  String get setupFound;

  /// No description provided for @setupMatches.
  ///
  /// In en, this message translates to:
  /// **'Name matches'**
  String get setupMatches;

  /// No description provided for @setupPerson.
  ///
  /// In en, this message translates to:
  /// **'EMD looks at it'**
  String get setupPerson;

  /// No description provided for @setupPersonWhen.
  ///
  /// In en, this message translates to:
  /// **'Now, usually the same day'**
  String get setupPersonWhen;

  /// No description provided for @setupMaySign.
  ///
  /// In en, this message translates to:
  /// **'You can sign'**
  String get setupMaySign;

  /// No description provided for @setupMeanwhile.
  ///
  /// In en, this message translates to:
  /// **'Until then'**
  String get setupMeanwhile;

  /// No description provided for @setupQueue.
  ///
  /// In en, this message translates to:
  /// **'Queue and bookings work'**
  String get setupQueue;

  /// No description provided for @setupDrafts.
  ///
  /// In en, this message translates to:
  /// **'Drafts work'**
  String get setupDrafts;

  /// No description provided for @setupSigning.
  ///
  /// In en, this message translates to:
  /// **'Signing is locked'**
  String get setupSigning;

  /// No description provided for @setupClinicName.
  ///
  /// In en, this message translates to:
  /// **'Name of the clinic'**
  String get setupClinicName;

  /// No description provided for @setupCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get setupCity;

  /// No description provided for @setupAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get setupAddress;

  /// No description provided for @setupPlaces.
  ///
  /// In en, this message translates to:
  /// **'places a day'**
  String get setupPlaces;

  /// No description provided for @setupPlacesSay.
  ///
  /// In en, this message translates to:
  /// **'{n} places on an open day'**
  String setupPlacesSay(Object n);

  /// No description provided for @setupDays.
  ///
  /// In en, this message translates to:
  /// **'Open on'**
  String get setupDays;

  /// No description provided for @setupWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day, select, d1{Mon} d2{Tue} d3{Wed} d4{Thu} d5{Fri} d6{Sat} d7{Sun} other{}}'**
  String setupWeekday(String day);

  /// No description provided for @setupMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get setupMorning;

  /// No description provided for @setupEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get setupEvening;

  /// No description provided for @setupClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get setupClosed;

  /// No description provided for @setupFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String setupFromTo(Object from, Object to);

  /// No description provided for @setupSetTimes.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get setupSetTimes;

  /// No description provided for @setupOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens at'**
  String get setupOpensAt;

  /// No description provided for @setupClosesAt.
  ///
  /// In en, this message translates to:
  /// **'Closes at'**
  String get setupClosesAt;

  /// No description provided for @setupVisitLength.
  ///
  /// In en, this message translates to:
  /// **'One visit'**
  String get setupVisitLength;

  /// No description provided for @setupWalkIns.
  ///
  /// In en, this message translates to:
  /// **'Walk-ins'**
  String get setupWalkIns;

  /// No description provided for @setupWalkInsWhat.
  ///
  /// In en, this message translates to:
  /// **'After every 2 booked patients'**
  String get setupWalkInsWhat;

  /// No description provided for @setupFirstVisit.
  ///
  /// In en, this message translates to:
  /// **'First visit, in rupees'**
  String get setupFirstVisit;

  /// No description provided for @setupAgainFree.
  ///
  /// In en, this message translates to:
  /// **'Free follow-up'**
  String get setupAgainFree;

  /// No description provided for @setupNever.
  ///
  /// In en, this message translates to:
  /// **'Not free'**
  String get setupNever;

  /// No description provided for @setupWithinDays.
  ///
  /// In en, this message translates to:
  /// **'Within {n} days'**
  String setupWithinDays(Object n);

  /// No description provided for @setupLessDays.
  ///
  /// In en, this message translates to:
  /// **'Fewer days'**
  String get setupLessDays;

  /// No description provided for @setupMoreDays.
  ///
  /// In en, this message translates to:
  /// **'More days'**
  String get setupMoreDays;

  /// No description provided for @setupUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI ID of the clinic'**
  String get setupUpi;

  /// No description provided for @setupUpiHelp.
  ///
  /// In en, this message translates to:
  /// **'You can add it later.'**
  String get setupUpiHelp;

  /// No description provided for @setupToYou.
  ///
  /// In en, this message translates to:
  /// **'Goes straight to you'**
  String get setupToYou;

  /// No description provided for @setupCashToo.
  ///
  /// In en, this message translates to:
  /// **'Cash works too'**
  String get setupCashToo;

  /// No description provided for @setupHelperName.
  ///
  /// In en, this message translates to:
  /// **'Name of the helper'**
  String get setupHelperName;

  /// No description provided for @setupHelperJob.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get setupHelperJob;

  /// No description provided for @setupSeesQueue.
  ///
  /// In en, this message translates to:
  /// **'Sees the queue'**
  String get setupSeesQueue;

  /// No description provided for @setupTakesFee.
  ///
  /// In en, this message translates to:
  /// **'Takes the fee'**
  String get setupTakesFee;

  /// No description provided for @setupNotesVitals.
  ///
  /// In en, this message translates to:
  /// **'Notes vitals'**
  String get setupNotesVitals;

  /// No description provided for @setupNeverSigns.
  ///
  /// In en, this message translates to:
  /// **'Never signs'**
  String get setupNeverSigns;

  /// No description provided for @setupHelperCode.
  ///
  /// In en, this message translates to:
  /// **'Code for {name} to join'**
  String setupHelperCode(Object name);

  /// No description provided for @setupHelperScan.
  ///
  /// In en, this message translates to:
  /// **'{name} scans this and is in.'**
  String setupHelperScan(Object name);

  /// No description provided for @setupShareLink.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get setupShareLink;

  /// No description provided for @setupLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Booking link copied'**
  String get setupLinkCopied;

  /// No description provided for @setupQr.
  ///
  /// In en, this message translates to:
  /// **'Code that opens the booking page'**
  String get setupQr;

  /// No description provided for @setupDoctorReg.
  ///
  /// In en, this message translates to:
  /// **'{doctor}, Reg. {number}'**
  String setupDoctorReg(Object doctor, Object number);

  /// No description provided for @setupPosterLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language of the poster'**
  String get setupPosterLanguage;

  /// No description provided for @setupPickFile.
  ///
  /// In en, this message translates to:
  /// **'Pick a file'**
  String get setupPickFile;

  /// No description provided for @setupOneByOne.
  ///
  /// In en, this message translates to:
  /// **'Add them one by one'**
  String get setupOneByOne;

  /// No description provided for @setupImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your patient list'**
  String get setupImportTitle;

  /// No description provided for @setupOldSoftware.
  ///
  /// In en, this message translates to:
  /// **'Old software'**
  String get setupOldSoftware;

  /// No description provided for @setupPhonebook.
  ///
  /// In en, this message translates to:
  /// **'Phone book'**
  String get setupPhonebook;

  /// No description provided for @setupRowsFound.
  ///
  /// In en, this message translates to:
  /// **'rows found'**
  String get setupRowsFound;

  /// No description provided for @setupGood.
  ///
  /// In en, this message translates to:
  /// **'Name and phone'**
  String get setupGood;

  /// No description provided for @setupNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get setupNoPhone;

  /// No description provided for @setupTwice.
  ///
  /// In en, this message translates to:
  /// **'Maybe twice'**
  String get setupTwice;

  /// No description provided for @setupMayTell.
  ///
  /// In en, this message translates to:
  /// **'These are patients of this clinic'**
  String get setupMayTell;

  /// No description provided for @setupMayTellWhat.
  ///
  /// In en, this message translates to:
  /// **'They get a notice at their next visit.'**
  String get setupMayTellWhat;

  /// No description provided for @setupBring.
  ///
  /// In en, this message translates to:
  /// **'Bring in {n} patients'**
  String setupBring(Object n);

  /// No description provided for @setupBrought.
  ///
  /// In en, this message translates to:
  /// **'{n} patients are in'**
  String setupBrought(Object n);

  /// No description provided for @setupDegree.
  ///
  /// In en, this message translates to:
  /// **'Degrees'**
  String get setupDegree;

  /// No description provided for @setupField.
  ///
  /// In en, this message translates to:
  /// **'Speciality'**
  String get setupField;

  /// No description provided for @setupFind.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get setupFind;

  /// No description provided for @setupOldPatient.
  ///
  /// In en, this message translates to:
  /// **'Add a patient'**
  String get setupOldPatient;

  /// No description provided for @setupPersonIn.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the list'**
  String setupPersonIn(Object name);

  /// No description provided for @setupOnNumber.
  ///
  /// In en, this message translates to:
  /// **'On this number already'**
  String get setupOnNumber;

  /// No description provided for @setupTyped.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 added} other{{n} added}}'**
  String setupTyped(num n);

  /// No description provided for @setupSaveNext.
  ///
  /// In en, this message translates to:
  /// **'Save, then the next'**
  String get setupSaveNext;

  /// No description provided for @setupDropList.
  ///
  /// In en, this message translates to:
  /// **'Drop the list here'**
  String get setupDropList;

  /// No description provided for @setupNameFirst.
  ///
  /// In en, this message translates to:
  /// **'The poster needs the name of the clinic.'**
  String get setupNameFirst;

  /// No description provided for @setupHospital.
  ///
  /// In en, this message translates to:
  /// **'New hospital'**
  String get setupHospital;

  /// No description provided for @setupHospitalName.
  ///
  /// In en, this message translates to:
  /// **'Name of the hospital'**
  String get setupHospitalName;

  /// No description provided for @setupHospitalOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the hospital'**
  String get setupHospitalOpen;

  /// No description provided for @setupGroup.
  ///
  /// In en, this message translates to:
  /// **'Several branches'**
  String get setupGroup;

  /// No description provided for @setupGroupName.
  ///
  /// In en, this message translates to:
  /// **'Name of the group'**
  String get setupGroupName;

  /// No description provided for @setupGroupOpen.
  ///
  /// In en, this message translates to:
  /// **'Go to the branches'**
  String get setupGroupOpen;

  /// No description provided for @setupWards.
  ///
  /// In en, this message translates to:
  /// **'Wards'**
  String get setupWards;

  /// No description provided for @setupWardOff.
  ///
  /// In en, this message translates to:
  /// **'Leave out {name}'**
  String setupWardOff(Object name);

  /// No description provided for @storeStock.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeStock;

  /// No description provided for @storeBasket.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing to buy} other{{n} to buy}}'**
  String storeBasket(num n);

  /// No description provided for @storeNoItems.
  ///
  /// In en, this message translates to:
  /// **'No things in the store yet'**
  String get storeNoItems;

  /// No description provided for @storeFind.
  ///
  /// In en, this message translates to:
  /// **'Find an item'**
  String get storeFind;

  /// No description provided for @storeThing.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get storeThing;

  /// No description provided for @storeShelfWord.
  ///
  /// In en, this message translates to:
  /// **'Shelf'**
  String get storeShelfWord;

  /// No description provided for @storeLeft.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get storeLeft;

  /// No description provided for @storeLasts.
  ///
  /// In en, this message translates to:
  /// **'Lasts'**
  String get storeLasts;

  /// No description provided for @storeDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get storeDays;

  /// No description provided for @storeComing.
  ///
  /// In en, this message translates to:
  /// **'{n} on the way'**
  String storeComing(Object n);

  /// No description provided for @storeHave.
  ///
  /// In en, this message translates to:
  /// **'{n} {unit}'**
  String storeHave(Object n, Object unit);

  /// No description provided for @storeLastsSay.
  ///
  /// In en, this message translates to:
  /// **'Lasts {n} days'**
  String storeLastsSay(Object n);

  /// No description provided for @storeGone.
  ///
  /// In en, this message translates to:
  /// **'Take one off'**
  String get storeGone;

  /// No description provided for @storeGoneWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, broken{Broken} expired{Expired} lost{Lost} other{}}'**
  String storeGoneWhy(String why);

  /// No description provided for @storeWritten.
  ///
  /// In en, this message translates to:
  /// **'{name}, written down'**
  String storeWritten(Object name);

  /// No description provided for @storeShelf.
  ///
  /// In en, this message translates to:
  /// **'Shelf {name}'**
  String storeShelf(Object name);

  /// No description provided for @storeADay.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get storeADay;

  /// No description provided for @storeFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get storeFrom;

  /// No description provided for @storePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get storePrice;

  /// No description provided for @storeOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On the way'**
  String get storeOnTheWay;

  /// No description provided for @storeUseFirst.
  ///
  /// In en, this message translates to:
  /// **'Use first, ends'**
  String get storeUseFirst;

  /// No description provided for @storeToBuy.
  ///
  /// In en, this message translates to:
  /// **'To buy'**
  String get storeToBuy;

  /// No description provided for @storeNothingToBuy.
  ///
  /// In en, this message translates to:
  /// **'Nothing to buy'**
  String get storeNothingToBuy;

  /// No description provided for @storeBeforeTax.
  ///
  /// In en, this message translates to:
  /// **'Before tax'**
  String get storeBeforeTax;

  /// No description provided for @storeOverLimit.
  ///
  /// In en, this message translates to:
  /// **'Over {sum}, the manager says yes'**
  String storeOverLimit(Object sum);

  /// No description provided for @storeAskManager.
  ///
  /// In en, this message translates to:
  /// **'Ask the manager'**
  String get storeAskManager;

  /// No description provided for @storeSendOrder.
  ///
  /// In en, this message translates to:
  /// **'Send the orders'**
  String get storeSendOrder;

  /// No description provided for @storeManagerAsked.
  ///
  /// In en, this message translates to:
  /// **'The manager has the question'**
  String get storeManagerAsked;

  /// No description provided for @storeSent.
  ///
  /// In en, this message translates to:
  /// **'The orders are sent'**
  String get storeSent;

  /// No description provided for @storeOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get storeOrders;

  /// No description provided for @storeOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {id}'**
  String storeOrder(Object id);

  /// No description provided for @storeNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get storeNoOrders;

  /// No description provided for @storeClash.
  ///
  /// In en, this message translates to:
  /// **'The bill does not match'**
  String get storeClash;

  /// No description provided for @storeStage.
  ///
  /// In en, this message translates to:
  /// **'{stage, select, asked{Waits for the manager} sent{On the way} here{Here} matched{To pay} paid{Paid} other{}}'**
  String storeStage(String stage);

  /// No description provided for @storeOrdered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get storeOrdered;

  /// No description provided for @storeCame.
  ///
  /// In en, this message translates to:
  /// **'Came'**
  String get storeCame;

  /// No description provided for @storeBilled.
  ///
  /// In en, this message translates to:
  /// **'On the bill'**
  String get storeBilled;

  /// No description provided for @storeMissing.
  ///
  /// In en, this message translates to:
  /// **'{n} did not come'**
  String storeMissing(Object n);

  /// No description provided for @storeDearer.
  ///
  /// In en, this message translates to:
  /// **'{sum} dearer'**
  String storeDearer(Object sum);

  /// No description provided for @storeFits.
  ///
  /// In en, this message translates to:
  /// **'All fits'**
  String get storeFits;

  /// No description provided for @storeHeld.
  ///
  /// In en, this message translates to:
  /// **'Held back'**
  String get storeHeld;

  /// No description provided for @storeCredit.
  ///
  /// In en, this message translates to:
  /// **'Ask to correct the bill'**
  String get storeCredit;

  /// No description provided for @storeCreditAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked, the rest will be paid'**
  String get storeCreditAsked;

  /// No description provided for @storeIsHere.
  ///
  /// In en, this message translates to:
  /// **'It is here'**
  String get storeIsHere;

  /// No description provided for @storeGoodsIn.
  ///
  /// In en, this message translates to:
  /// **'Goods in'**
  String get storeGoodsIn;

  /// No description provided for @storeOnShelf.
  ///
  /// In en, this message translates to:
  /// **'On the shelf, the bill is checked'**
  String get storeOnShelf;

  /// No description provided for @storeAsOrdered.
  ///
  /// In en, this message translates to:
  /// **'As ordered'**
  String get storeAsOrdered;

  /// No description provided for @storeWasOrdered.
  ///
  /// In en, this message translates to:
  /// **'{n} were ordered'**
  String storeWasOrdered(Object n);

  /// No description provided for @storeBillPhoto.
  ///
  /// In en, this message translates to:
  /// **'Picture of the bill'**
  String get storeBillPhoto;

  /// No description provided for @storeTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take it'**
  String get storeTakePhoto;

  /// No description provided for @storePutAway.
  ///
  /// In en, this message translates to:
  /// **'Put it on the shelf'**
  String get storePutAway;

  /// No description provided for @storeAsks.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get storeAsks;

  /// No description provided for @storeNoAsks.
  ///
  /// In en, this message translates to:
  /// **'No ward is waiting'**
  String get storeNoAsks;

  /// No description provided for @storeUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent, {at}'**
  String storeUrgent(Object at);

  /// No description provided for @storeSendAll.
  ///
  /// In en, this message translates to:
  /// **'Send it'**
  String get storeSendAll;

  /// No description provided for @storeThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get storeThen;

  /// No description provided for @storeOnItsWay.
  ///
  /// In en, this message translates to:
  /// **'On its way to {ward}'**
  String storeOnItsWay(Object ward);

  /// No description provided for @storeLess.
  ///
  /// In en, this message translates to:
  /// **'Less {name}'**
  String storeLess(Object name);

  /// No description provided for @storeMore.
  ///
  /// In en, this message translates to:
  /// **'More {name}'**
  String storeMore(Object name);

  /// No description provided for @storeDaysHead.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get storeDaysHead;

  /// No description provided for @storeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all {n}'**
  String storeSeeAll(Object n);

  /// No description provided for @storeNew.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get storeNew;

  /// No description provided for @storeName.
  ///
  /// In en, this message translates to:
  /// **'Name of the item'**
  String get storeName;

  /// No description provided for @storeTwice.
  ///
  /// In en, this message translates to:
  /// **'It is in the store already'**
  String get storeTwice;

  /// No description provided for @storeUnit.
  ///
  /// In en, this message translates to:
  /// **'Counted in'**
  String get storeUnit;

  /// No description provided for @storeUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Pieces, boxes, rolls'**
  String get storeUnitHint;

  /// No description provided for @storeUsed.
  ///
  /// In en, this message translates to:
  /// **'Used in a day'**
  String get storeUsed;

  /// No description provided for @storePriceOne.
  ///
  /// In en, this message translates to:
  /// **'Price of one, in rupees'**
  String get storePriceOne;

  /// No description provided for @storeNewSupplier.
  ///
  /// In en, this message translates to:
  /// **'New supplier'**
  String get storeNewSupplier;

  /// No description provided for @storeAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} is in the list'**
  String storeAdded(Object name);

  /// No description provided for @storeCountIt.
  ///
  /// In en, this message translates to:
  /// **'Count it'**
  String get storeCountIt;

  /// No description provided for @storeHowMany.
  ///
  /// In en, this message translates to:
  /// **'How many came'**
  String get storeHowMany;

  /// No description provided for @storeBatch.
  ///
  /// In en, this message translates to:
  /// **'Batch number'**
  String get storeBatch;

  /// No description provided for @storeEnds.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get storeEnds;

  /// No description provided for @storeEndsSoon.
  ///
  /// In en, this message translates to:
  /// **'Ends in under 90 days. You can send it back.'**
  String get storeEndsSoon;

  /// No description provided for @storeNeverEnds.
  ///
  /// In en, this message translates to:
  /// **'It has no end date'**
  String get storeNeverEnds;

  /// No description provided for @storeRefused.
  ///
  /// In en, this message translates to:
  /// **'The answer was no'**
  String get storeRefused;

  /// No description provided for @storeLowSoon.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing lasts} other{{n} things last}} under a week'**
  String storeLowSoon(num n);

  /// No description provided for @visitsToday.
  ///
  /// In en, this message translates to:
  /// **'Home visits'**
  String get visitsToday;

  /// No description provided for @visitsOne.
  ///
  /// In en, this message translates to:
  /// **'Home visit'**
  String get visitsOne;

  /// No description provided for @visitsNone.
  ///
  /// In en, this message translates to:
  /// **'No visits today'**
  String get visitsNone;

  /// No description provided for @visitsSeeAsks.
  ///
  /// In en, this message translates to:
  /// **'See requests'**
  String get visitsSeeAsks;

  /// No description provided for @visitsAllDone.
  ///
  /// In en, this message translates to:
  /// **'All homes done'**
  String get visitsAllDone;

  /// No description provided for @visitsSeen.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 home today} other{{n} homes today}}'**
  String visitsSeen(num n);

  /// No description provided for @visitsAfterThat.
  ///
  /// In en, this message translates to:
  /// **'After that'**
  String get visitsAfterThat;

  /// No description provided for @visitsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get visitsDone;

  /// No description provided for @visitsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the visit'**
  String get visitsOpen;

  /// No description provided for @visitsStep.
  ///
  /// In en, this message translates to:
  /// **'{step, select, planned{I am on my way} onWay{I am here} other{}}'**
  String visitsStep(String step);

  /// No description provided for @visitsState.
  ///
  /// In en, this message translates to:
  /// **'{step, select, planned{Not left yet} onWay{On the way} there{At the home} done{Done} other{}}'**
  String visitsState(String step);

  /// No description provided for @visitsDialSay.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}. {done} of {all} homes done'**
  String visitsDialSay(Object name, Object done, Object all);

  /// No description provided for @visitsKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String visitsKm(Object km);

  /// No description provided for @visitsWaySay.
  ///
  /// In en, this message translates to:
  /// **'You to {name}, {km}. {state}'**
  String visitsWaySay(Object name, Object km, Object state);

  /// No description provided for @visitsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get visitsYou;

  /// No description provided for @visitsGone.
  ///
  /// In en, this message translates to:
  /// **'This visit is not here any more'**
  String get visitsGone;

  /// No description provided for @visitsToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get visitsToDo;

  /// No description provided for @visitsUsed.
  ///
  /// In en, this message translates to:
  /// **'What I used'**
  String get visitsUsed;

  /// No description provided for @visitsLast.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get visitsLast;

  /// No description provided for @visitsOpensDoor.
  ///
  /// In en, this message translates to:
  /// **'{who}, opens the door'**
  String visitsOpensDoor(Object who);

  /// No description provided for @visitsDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get visitsDirections;

  /// No description provided for @visitsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get visitsCall;

  /// No description provided for @visitsUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Not safe'**
  String get visitsUnsafe;

  /// No description provided for @visitsLeaveFirst.
  ///
  /// In en, this message translates to:
  /// **'Leave first'**
  String get visitsLeaveFirst;

  /// No description provided for @visitsCall112.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get visitsCall112;

  /// No description provided for @visitsTellContact.
  ///
  /// In en, this message translates to:
  /// **'Tell my contact'**
  String get visitsTellContact;

  /// No description provided for @visitsTellTeam.
  ///
  /// In en, this message translates to:
  /// **'Tell my team'**
  String get visitsTellTeam;

  /// No description provided for @visitsTellWhat.
  ///
  /// In en, this message translates to:
  /// **'They get your name and this address.'**
  String get visitsTellWhat;

  /// No description provided for @visitsContactTold.
  ///
  /// In en, this message translates to:
  /// **'Your contact was told'**
  String get visitsContactTold;

  /// No description provided for @visitsTeamTold.
  ///
  /// In en, this message translates to:
  /// **'Your team was told'**
  String get visitsTeamTold;

  /// No description provided for @visitsTask.
  ///
  /// In en, this message translates to:
  /// **'{work, select, vitals{Vitals} injection{Injection} drip{Drip} dressing{Dressing} sample{Blood sample} check{Doctor visit} other{}}'**
  String visitsTask(String work);

  /// No description provided for @visitsWhyNot.
  ///
  /// In en, this message translates to:
  /// **'Why not?'**
  String get visitsWhyNot;

  /// No description provided for @visitsReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, order{No order from a doctor} refused{Patient said no} unwell{Too unwell} supplies{Something is missing} other{}}'**
  String visitsReason(String why);

  /// No description provided for @visitsLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave it out'**
  String get visitsLeaveOut;

  /// No description provided for @visitsNoOrder.
  ///
  /// In en, this message translates to:
  /// **'Needs an order from a doctor'**
  String get visitsNoOrder;

  /// No description provided for @visitsOffRange.
  ///
  /// In en, this message translates to:
  /// **'Outside the usual range'**
  String get visitsOffRange;

  /// No description provided for @visitsOffWhat.
  ///
  /// In en, this message translates to:
  /// **'Stay until a doctor has answered.'**
  String get visitsOffWhat;

  /// No description provided for @visitsTellDoctor.
  ///
  /// In en, this message translates to:
  /// **'Tell a doctor'**
  String get visitsTellDoctor;

  /// No description provided for @visitsWhoTold.
  ///
  /// In en, this message translates to:
  /// **'Who was told?'**
  String get visitsWhoTold;

  /// No description provided for @visitsTold.
  ///
  /// In en, this message translates to:
  /// **'{who, select, doctor{A doctor} ambulance{112} refused{Patient said no} none{It can wait} other{}}'**
  String visitsTold(String who);

  /// No description provided for @visitsSaid.
  ///
  /// In en, this message translates to:
  /// **'What was said?'**
  String get visitsSaid;

  /// No description provided for @visitsAgain.
  ///
  /// In en, this message translates to:
  /// **'Measure again'**
  String get visitsAgain;

  /// No description provided for @visitsFirstValue.
  ///
  /// In en, this message translates to:
  /// **'First {what}'**
  String visitsFirstValue(Object what);

  /// No description provided for @visitsHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get visitsHow;

  /// No description provided for @visitsHowHint.
  ///
  /// In en, this message translates to:
  /// **'{work, select, drip{500 ml over 4 hours} other{Into the muscle, once}}'**
  String visitsHowHint(String work);

  /// No description provided for @visitsByPhone.
  ///
  /// In en, this message translates to:
  /// **'By phone: {name}'**
  String visitsByPhone(Object name);

  /// No description provided for @visitsCallDoctor.
  ///
  /// In en, this message translates to:
  /// **'Call the doctor'**
  String get visitsCallDoctor;

  /// No description provided for @visitsOrderedBy.
  ///
  /// In en, this message translates to:
  /// **'Ordered by {name}'**
  String visitsOrderedBy(Object name);

  /// No description provided for @visitsRightPerson.
  ///
  /// In en, this message translates to:
  /// **'This is {name}, {age}'**
  String visitsRightPerson(Object name, Object age);

  /// No description provided for @visitsRightStrip.
  ///
  /// In en, this message translates to:
  /// **'Name, strength and expiry match'**
  String get visitsRightStrip;

  /// No description provided for @visitsGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get visitsGiven;

  /// No description provided for @visitsAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask a doctor first'**
  String get visitsAskDoctor;

  /// No description provided for @visitsAskDoctorWhat.
  ///
  /// In en, this message translates to:
  /// **'It opens once a doctor has ordered it.'**
  String get visitsAskDoctorWhat;

  /// No description provided for @visitsStart.
  ///
  /// In en, this message translates to:
  /// **'Write the visit'**
  String get visitsStart;

  /// No description provided for @visitsFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish the visit'**
  String get visitsFinish;

  /// No description provided for @visitsLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing left} other{{n} things left}}'**
  String visitsLeft(num n);

  /// No description provided for @visitsTheySee.
  ///
  /// In en, this message translates to:
  /// **'They know you are coming, not where you are'**
  String get visitsTheySee;

  /// No description provided for @visitsNotPossible.
  ///
  /// In en, this message translates to:
  /// **'Visit not possible'**
  String get visitsNotPossible;

  /// No description provided for @visitsWhyNone.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get visitsWhyNone;

  /// No description provided for @visitsMiss.
  ///
  /// In en, this message translates to:
  /// **'{why, select, away{Nobody at home} refused{Visit not wanted} address{Address not found} other{}}'**
  String visitsMiss(String why);

  /// No description provided for @visitsFee.
  ///
  /// In en, this message translates to:
  /// **'Fee: {sum}'**
  String visitsFee(Object sum);

  /// No description provided for @visitsWay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, upi{Paid by UPI} cash{Paid in cash} later{Pays later} other{}}'**
  String visitsWay(String way);

  /// No description provided for @visitsFinished.
  ///
  /// In en, this message translates to:
  /// **'Visit finished'**
  String get visitsFinished;

  /// No description provided for @visitsAsks.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get visitsAsks;

  /// No description provided for @visitsNoAsks.
  ///
  /// In en, this message translates to:
  /// **'No requests now'**
  String get visitsNoAsks;

  /// No description provided for @visitsPaused.
  ///
  /// In en, this message translates to:
  /// **'New requests are paused'**
  String get visitsPaused;

  /// No description provided for @visitsMoreAsks.
  ///
  /// In en, this message translates to:
  /// **'More requests'**
  String get visitsMoreAsks;

  /// No description provided for @visitsArea.
  ///
  /// In en, this message translates to:
  /// **'Area and hours'**
  String get visitsArea;

  /// No description provided for @visitsWhen.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get visitsWhen;

  /// No description provided for @visitsYouGet.
  ///
  /// In en, this message translates to:
  /// **'You get'**
  String get visitsYouGet;

  /// No description provided for @visitsNoOrderYet.
  ///
  /// In en, this message translates to:
  /// **'No order from a doctor yet. Ask first.'**
  String get visitsNoOrderYet;

  /// No description provided for @visitsNameAfter.
  ///
  /// In en, this message translates to:
  /// **'Name and address come after your yes.'**
  String get visitsNameAfter;

  /// No description provided for @visitsTake.
  ///
  /// In en, this message translates to:
  /// **'Take it'**
  String get visitsTake;

  /// No description provided for @visitsPass.
  ///
  /// In en, this message translates to:
  /// **'Not for me'**
  String get visitsPass;

  /// No description provided for @visitsTaken.
  ///
  /// In en, this message translates to:
  /// **'Added at {time}'**
  String visitsTaken(Object time);

  /// No description provided for @visitsTaking.
  ///
  /// In en, this message translates to:
  /// **'New requests'**
  String get visitsTaking;

  /// No description provided for @visitsKmAround.
  ///
  /// In en, this message translates to:
  /// **'km around'**
  String get visitsKmAround;

  /// No description provided for @visitsHowFar.
  ///
  /// In en, this message translates to:
  /// **'How far you go'**
  String get visitsHowFar;

  /// No description provided for @visitsDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get visitsDays;

  /// No description provided for @visitsWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day, select, d1{Mon} d2{Tue} d3{Wed} d4{Thu} d5{Fri} d6{Sat} other{Sun}}'**
  String visitsWeekday(String day);

  /// No description provided for @visitsHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get visitsHours;

  /// No description provided for @visitsFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String visitsFromTo(Object from, Object to);

  /// No description provided for @visitsFeeEach.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get visitsFeeEach;

  /// No description provided for @visitsFeeLess.
  ///
  /// In en, this message translates to:
  /// **'Lower fee'**
  String get visitsFeeLess;

  /// No description provided for @visitsFeeMore.
  ///
  /// In en, this message translates to:
  /// **'Higher fee'**
  String get visitsFeeMore;

  /// No description provided for @visitsFirst.
  ///
  /// In en, this message translates to:
  /// **'First visit'**
  String get visitsFirst;

  /// No description provided for @visitsLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get visitsLastAt;

  /// No description provided for @visitsHoursWrong.
  ///
  /// In en, this message translates to:
  /// **'The last visit has to be later'**
  String get visitsHoursWrong;

  /// No description provided for @visitsMoney.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get visitsMoney;

  /// No description provided for @visitsNoMoney.
  ///
  /// In en, this message translates to:
  /// **'Nothing earned yet'**
  String get visitsNoMoney;

  /// No description provided for @visitsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get visitsThisMonth;

  /// No description provided for @visitsWeeksSay.
  ///
  /// In en, this message translates to:
  /// **'Week by week: {sums}'**
  String visitsWeeksSay(Object sums);

  /// No description provided for @visitsFourWeeks.
  ///
  /// In en, this message translates to:
  /// **'The last four weeks'**
  String get visitsFourWeeks;

  /// No description provided for @visitsStillDue.
  ///
  /// In en, this message translates to:
  /// **'Still due'**
  String get visitsStillDue;

  /// No description provided for @visitsAsked.
  ///
  /// In en, this message translates to:
  /// **'Reminded'**
  String get visitsAsked;

  /// No description provided for @visitsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Today} =1{Yesterday} other{{n} days ago}}'**
  String visitsDaysAgo(num n);

  /// No description provided for @visitsReminded.
  ///
  /// In en, this message translates to:
  /// **'{name} was reminded'**
  String visitsReminded(Object name);

  /// No description provided for @visitsBoard.
  ///
  /// In en, this message translates to:
  /// **'Home visits'**
  String get visitsBoard;

  /// No description provided for @visitsWhoGoes.
  ///
  /// In en, this message translates to:
  /// **'Who goes?'**
  String get visitsWhoGoes;

  /// No description provided for @visitsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No homes left} =1{1 home left} other{{n} homes left}}'**
  String visitsCount(num n);

  /// No description provided for @visitsGivenTo.
  ///
  /// In en, this message translates to:
  /// **'{name} has it now'**
  String visitsGivenTo(Object name);

  /// No description provided for @visitsAllGiven.
  ///
  /// In en, this message translates to:
  /// **'Every visit has somebody'**
  String get visitsAllGiven;

  /// No description provided for @visitsNobodyYet.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get visitsNobodyYet;

  /// No description provided for @visitsGive.
  ///
  /// In en, this message translates to:
  /// **'Give to'**
  String get visitsGive;

  /// No description provided for @visitsGiveSay.
  ///
  /// In en, this message translates to:
  /// **'Give the visit of {name} to somebody'**
  String visitsGiveSay(Object name);

  /// No description provided for @visitsTeam.
  ///
  /// In en, this message translates to:
  /// **'On the road'**
  String get visitsTeam;

  /// No description provided for @visitsWound.
  ///
  /// In en, this message translates to:
  /// **'How does the wound look?'**
  String get visitsWound;

  /// No description provided for @visitsWoundDone.
  ///
  /// In en, this message translates to:
  /// **'Dressing is done'**
  String get visitsWoundDone;

  /// No description provided for @visitsWoundSizeAsk.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get visitsWoundSizeAsk;

  /// No description provided for @visitsWoundSize.
  ///
  /// In en, this message translates to:
  /// **'{size, select, smaller{Smaller} same{Same size} bigger{Bigger} first{First time} other{}}'**
  String visitsWoundSize(String size);

  /// No description provided for @visitsWoundLook.
  ///
  /// In en, this message translates to:
  /// **'How it looks'**
  String get visitsWoundLook;

  /// No description provided for @visitsWoundState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, clean{Clean and dry} wet{Wet} red{Red around it} smells{Smells} other{}}'**
  String visitsWoundState(String state);

  /// No description provided for @visitsWoundWorse.
  ///
  /// In en, this message translates to:
  /// **'Tell the doctor before you leave.'**
  String get visitsWoundWorse;

  /// No description provided for @visitsWoundOwn.
  ///
  /// In en, this message translates to:
  /// **'Anything else you see'**
  String get visitsWoundOwn;

  /// No description provided for @visitsPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture of the wound'**
  String get visitsPicture;

  /// No description provided for @visitsPictureTaken.
  ///
  /// In en, this message translates to:
  /// **'Picture taken.'**
  String get visitsPictureTaken;

  /// No description provided for @visitsPictureSure.
  ///
  /// In en, this message translates to:
  /// **'Does the patient say yes to a picture?'**
  String get visitsPictureSure;

  /// No description provided for @visitsPictureWhat.
  ///
  /// In en, this message translates to:
  /// **'Only the wound, never the face. It stays in the record, not on your phone.'**
  String get visitsPictureWhat;

  /// No description provided for @visitsPictureYes.
  ///
  /// In en, this message translates to:
  /// **'They say yes'**
  String get visitsPictureYes;

  /// No description provided for @visitsPeople.
  ///
  /// In en, this message translates to:
  /// **'My patients'**
  String get visitsPeople;

  /// No description provided for @visitsNoPeople.
  ///
  /// In en, this message translates to:
  /// **'No patients yet'**
  String get visitsNoPeople;

  /// No description provided for @visitsAddPatient.
  ///
  /// In en, this message translates to:
  /// **'Add a patient'**
  String get visitsAddPatient;

  /// No description provided for @visitsNextAt.
  ///
  /// In en, this message translates to:
  /// **'Next visit {day}, {time}'**
  String visitsNextAt(Object day, Object time);

  /// No description provided for @visitsBefore.
  ///
  /// In en, this message translates to:
  /// **'What was done'**
  String get visitsBefore;

  /// No description provided for @visitsNoneBefore.
  ///
  /// In en, this message translates to:
  /// **'No visit yet'**
  String get visitsNoneBefore;

  /// No description provided for @visitsPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan a visit'**
  String get visitsPlan;

  /// No description provided for @visitsWhy.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get visitsWhy;

  /// No description provided for @visitsStreet.
  ///
  /// In en, this message translates to:
  /// **'House and street'**
  String get visitsStreet;

  /// No description provided for @visitsAreaOf.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get visitsAreaOf;

  /// No description provided for @visitsAllergyAsk.
  ///
  /// In en, this message translates to:
  /// **'Allergies, if any'**
  String get visitsAllergyAsk;

  /// No description provided for @visitsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please fill this in'**
  String get visitsNeeded;

  /// No description provided for @visitsTheyPaid.
  ///
  /// In en, this message translates to:
  /// **'They paid'**
  String get visitsTheyPaid;

  /// No description provided for @visitsPaidNoted.
  ///
  /// In en, this message translates to:
  /// **'{name} has paid'**
  String visitsPaidNoted(Object name);

  /// No description provided for @visitsNew.
  ///
  /// In en, this message translates to:
  /// **'Add a visit'**
  String get visitsNew;

  /// No description provided for @visitsWhatFor.
  ///
  /// In en, this message translates to:
  /// **'What for?'**
  String get visitsWhatFor;

  /// No description provided for @visitsOrderedWhat.
  ///
  /// In en, this message translates to:
  /// **'The nurse asks for the paper at the door'**
  String get visitsOrderedWhat;

  /// No description provided for @visitsNeedsOrder.
  ///
  /// In en, this message translates to:
  /// **'This needs the order of a doctor'**
  String get visitsNeedsOrder;

  /// No description provided for @visitsWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get visitsWhere;

  /// No description provided for @visitsWhereNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write where to go'**
  String get visitsWhereNeeded;

  /// No description provided for @visitsNewWhen.
  ///
  /// In en, this message translates to:
  /// **'Time today'**
  String get visitsNewWhen;

  /// No description provided for @visitsChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get visitsChooseTime;

  /// No description provided for @visitsWriteDown.
  ///
  /// In en, this message translates to:
  /// **'Write it down'**
  String get visitsWriteDown;

  /// No description provided for @visitsWritten.
  ///
  /// In en, this message translates to:
  /// **'It is on the board. Give it to somebody.'**
  String get visitsWritten;

  /// No description provided for @visitsWhoOrdered.
  ///
  /// In en, this message translates to:
  /// **'Which doctor ordered it?'**
  String get visitsWhoOrdered;

  /// No description provided for @walkIn.
  ///
  /// In en, this message translates to:
  /// **'Walk-in'**
  String get walkIn;

  /// No description provided for @thePatient.
  ///
  /// In en, this message translates to:
  /// **'the patient'**
  String get thePatient;

  /// No description provided for @thePatientFirst.
  ///
  /// In en, this message translates to:
  /// **'The patient'**
  String get thePatientFirst;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, female{female} male{male} other{other}}'**
  String sex(String sex);

  /// No description provided for @agoNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get agoNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String agoMinutes(int n);

  /// No description provided for @hoursShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hoursShort;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesShort;

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour ago} other{{n} hours ago}}'**
  String agoHours(int n);

  /// No description provided for @dayNumber.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String dayNumber(int n);

  /// No description provided for @allergyTo.
  ///
  /// In en, this message translates to:
  /// **'{names} allergy'**
  String allergyTo(String names);

  /// No description provided for @allergyNone.
  ///
  /// In en, this message translates to:
  /// **'No known allergies'**
  String get allergyNone;

  /// No description provided for @allergyNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Allergies not recorded'**
  String get allergyNotAsked;

  /// No description provided for @prescribedUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, tablet{{n, plural, =1{tablet} other{tablets}}} capsule{{n, plural, =1{capsule} other{capsules}}} lozenge{{n, plural, =1{lozenge} other{lozenges}}} suppository{{n, plural, =1{suppository} other{suppositories}}} patch{{n, plural, =1{patch} other{patches}}} drop{{n, plural, =1{drop} other{drops}}} puff{{n, plural, =1{puff} other{puffs}}} spray{{n, plural, =1{spray} other{sprays}}} ml{ml} g{g} unit{{n, plural, =1{unit} other{units}}} dose{{n, plural, =1{dose} other{doses}}} other{{unit}}}'**
  String prescribedUnit(String unit, num n);

  /// No description provided for @prescribedFood.
  ///
  /// In en, this message translates to:
  /// **'{food, select, beforeFood{Before food} withFood{With food} afterFood{After food} other{{food}}}'**
  String prescribedFood(String food);

  /// No description provided for @dayPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, morning{Morning} midday{Midday} evening{Evening} night{Night} other{{part}}}'**
  String dayPart(String part);

  /// No description provided for @forDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String forDays(int n);

  /// No description provided for @goesOn.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get goesOn;

  /// No description provided for @symptom.
  ///
  /// In en, this message translates to:
  /// **'{symptom, select, dizzy{Dizzy} shakyOrSweaty{Shaky or sweaty} nausea{Nausea} vomiting{Vomiting} skippedDose{Skipped a dose} fever{Fever} other{{symptom}}}'**
  String symptom(String symptom);

  /// No description provided for @feeling.
  ///
  /// In en, this message translates to:
  /// **'{feeling, select, better{Better} same{Same} worse{Worse} other{{feeling}}}'**
  String feeling(String feeling);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @notYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYet;

  /// No description provided for @sayTabInbox.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Follow-ups, 1 reply needs you} other{Follow-ups, {n} replies need you}}'**
  String sayTabInbox(int n);

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @roleName.
  ///
  /// In en, this message translates to:
  /// **'{role, select, doctor{Doctor} clinicDoctor{Clinic doctor} consultant{Hospital doctor} homeDoctor{Home-visit doctor} desk{Front desk} hospitalDesk{Hospital reception} owner{Owner} hospitalOwner{Hospital owner} waitingRoom{Waiting room} nurse{Ward nurse} clinicNurse{Clinic nurse} ownNurse{Private nurse} homeNurse{Home nurse} lab{Lab} pathologist{Pathologist} scan{Scan room} pharmacy{Pharmacy} billing{Billing} store{Store} hospital{Hospital manager} headOffice{Head office} console{EMD console} patientPages{Patient pages} other{Sign in}}'**
  String roleName(String role);

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'{app, select, owner{EMD Owner} reception{EMD Reception} doctor{EMD Doctor} nurse{EMD Nurse} other{EMD Clinic}}'**
  String appName(String app);

  /// No description provided for @placeOfWork.
  ///
  /// In en, this message translates to:
  /// **'{role, select, doctor{My own practice} clinicDoctor{Small clinic} consultant{Hospital} homeDoctor{At home} ownNurse{On my own} clinicNurse{Small clinic} nurse{Hospital} homeNurse{Home-care team} desk{Clinic} hospitalDesk{Hospital} owner{Clinic} hospitalOwner{Hospital} headOffice{Several branches} pathologist{Lab reports} scan{Scans} lab{Lab} billing{Billing} pharmacy{Pharmacy} hospital{Hospital manager} store{Store} other{}}'**
  String placeOfWork(String role);

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @callVerb.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callVerb;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @continueOn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueOn;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @printing.
  ///
  /// In en, this message translates to:
  /// **'Sent to the printer'**
  String get printing;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHere;

  /// No description provided for @allDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get allDone;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @refuse.
  ///
  /// In en, this message translates to:
  /// **'Say no'**
  String get refuse;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remind;

  /// No description provided for @bedState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, taken{In use} free{Free} cleaning{Being cleaned} held{Held} leaving{Leaving} bad{Needs a person} other{}}'**
  String bedState(String state);

  /// No description provided for @reasonWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get reasonWhy;

  /// No description provided for @reasonOwn.
  ///
  /// In en, this message translates to:
  /// **'In your words'**
  String get reasonOwn;

  /// No description provided for @vitalPressure.
  ///
  /// In en, this message translates to:
  /// **'BP'**
  String get vitalPressure;

  /// No description provided for @vitalSlip.
  ///
  /// In en, this message translates to:
  /// **'Is that right? Type it again.'**
  String get vitalSlip;

  /// No description provided for @vitalOff.
  ///
  /// In en, this message translates to:
  /// **'Outside the usual range'**
  String get vitalOff;

  /// No description provided for @vitalOverAge.
  ///
  /// In en, this message translates to:
  /// **'Past the limit for this age'**
  String get vitalOverAge;

  /// No description provided for @vitalName.
  ///
  /// In en, this message translates to:
  /// **'{name, select, oxygen{Oxygen} pulse{Pulse} breaths{Breaths a minute} heat{Temperature} upper{Upper BP} lower{Lower BP} sugar{Sugar} weight{Weight} height{Height} other{}}'**
  String vitalName(String name);

  /// No description provided for @lineAmount.
  ///
  /// In en, this message translates to:
  /// **'How much each time'**
  String get lineAmount;

  /// No description provided for @lineAmountNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, such as 1 or 0.5'**
  String get lineAmountNeeded;

  /// No description provided for @lineAnythingElse.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get lineAnythingElse;

  /// No description provided for @lineDays.
  ///
  /// In en, this message translates to:
  /// **'For how many days'**
  String get lineDays;

  /// No description provided for @lineDaysNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter for how long'**
  String get lineDaysNeeded;

  /// No description provided for @lineFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get lineFood;

  /// No description provided for @lineGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Goes on without an end'**
  String get lineGoesOn;

  /// No description provided for @lineGoesOnNote.
  ///
  /// In en, this message translates to:
  /// **'Until you stop it'**
  String get lineGoesOnNote;

  /// No description provided for @lineMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get lineMedicine;

  /// No description provided for @lineNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the name'**
  String get lineNameNeeded;

  /// No description provided for @lineStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get lineStrength;

  /// No description provided for @lineStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Such as 500 mg'**
  String get lineStrengthHint;

  /// No description provided for @lineStrengthNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the strength'**
  String get lineStrengthNeeded;

  /// No description provided for @lineTimesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose when, or write it under Anything else'**
  String get lineTimesNeeded;

  /// No description provided for @lineUnit.
  ///
  /// In en, this message translates to:
  /// **'Of what'**
  String get lineUnit;

  /// No description provided for @lineUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Tablet, ml, drops'**
  String get lineUnitHint;

  /// No description provided for @lineUnitNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose tablet, ml or another'**
  String get lineUnitNeeded;

  /// No description provided for @lineWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get lineWhen;

  /// No description provided for @allergyNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a medicine, or choose None known'**
  String get allergyNeeded;

  /// No description provided for @allergyAsk.
  ///
  /// In en, this message translates to:
  /// **'Is {name} allergic to a medicine?'**
  String allergyAsk(Object name);

  /// No description provided for @allergyMoreThanOne.
  ///
  /// In en, this message translates to:
  /// **'More than one? Put a comma between them.'**
  String get allergyMoreThanOne;

  /// No description provided for @allergyNoneKnown.
  ///
  /// In en, this message translates to:
  /// **'None known'**
  String get allergyNoneKnown;

  /// No description provided for @lineRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get lineRemove;

  /// No description provided for @allergyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the allergy to {names}?'**
  String allergyRemove(Object names);

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @forMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String forMinutes(Object n);

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'{who, select, mother{mother} father{father} other{relative}}'**
  String relation(String who);

  /// No description provided for @reportRange.
  ///
  /// In en, this message translates to:
  /// **'{lo} to {hi}'**
  String reportRange(Object lo, Object hi);

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get personName;

  /// No description provided for @personNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write the name'**
  String get personNameNeeded;

  /// No description provided for @personPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get personPhone;

  /// No description provided for @personPhoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'10 digits are needed'**
  String get personPhoneNeeded;

  /// No description provided for @personAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get personAge;

  /// No description provided for @personAgeNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write the age in years'**
  String get personAgeNeeded;

  /// No description provided for @personSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get personSex;

  /// No description provided for @personSexOf.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, female{Female} male{Male} other{Other}}'**
  String personSexOf(String sex);

  /// No description provided for @personSexNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get personSexNeeded;

  /// No description provided for @personGuardian.
  ///
  /// In en, this message translates to:
  /// **'Mother, father or guardian'**
  String get personGuardian;

  /// No description provided for @personGuardianNeeded.
  ///
  /// In en, this message translates to:
  /// **'A child needs a grown-up'**
  String get personGuardianNeeded;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get notices;

  /// No description provided for @noticesNew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new notice} other{{n} new notices}}'**
  String noticesNew(num n);

  /// No description provided for @vitalRange.
  ///
  /// In en, this message translates to:
  /// **'Usual range: {lo} to {hi}'**
  String vitalRange(Object lo, Object hi);

  /// No description provided for @orderKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, medicine{Medicine} drip{Drip} test{Test} care{Care} other{}}'**
  String orderKind(String kind);

  /// No description provided for @orderWay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, mouth{By mouth} drip{Into the drip} injection{Injection} nebuliser{Nebuliser} skin{On the skin} other{}}'**
  String orderWay(String way);

  /// No description provided for @orderNeeded.
  ///
  /// In en, this message translates to:
  /// **'only for: {why}'**
  String orderNeeded(Object why);

  /// No description provided for @orderPerDay.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{once a day} other{{n} times a day}}'**
  String orderPerDay(num n);

  /// No description provided for @orderHeld.
  ///
  /// In en, this message translates to:
  /// **'Held: {why}'**
  String orderHeld(Object why);

  /// No description provided for @orderStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped: {why}'**
  String orderStopped(Object why);

  /// No description provided for @orderByPhone.
  ///
  /// In en, this message translates to:
  /// **'By phone'**
  String get orderByPhone;

  /// No description provided for @orderNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed'**
  String get orderNotSigned;

  /// No description provided for @orderPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Order by phone'**
  String get orderPhoneTitle;

  /// No description provided for @orderNew.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get orderNew;

  /// No description provided for @orderBed.
  ///
  /// In en, this message translates to:
  /// **'Bed {no}'**
  String orderBed(Object no);

  /// No description provided for @orderWriteDown.
  ///
  /// In en, this message translates to:
  /// **'Write it down'**
  String get orderWriteDown;

  /// No description provided for @orderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the order'**
  String get orderAdd;

  /// No description provided for @orderWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get orderWhat;

  /// No description provided for @orderWhatHint.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, medicine{Such as Paracetamol} drip{Such as normal saline} test{Such as chest X-ray} care{Such as dressing} other{}}'**
  String orderWhatHint(String kind);

  /// No description provided for @orderWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get orderWhen;

  /// No description provided for @orderWhenHint.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, test{Today} other{Every morning}}'**
  String orderWhenHint(String kind);

  /// No description provided for @orderTwice.
  ///
  /// In en, this message translates to:
  /// **'{name} is ordered already'**
  String orderTwice(Object name);

  /// No description provided for @orderAddAnyway.
  ///
  /// In en, this message translates to:
  /// **'Add it as well'**
  String get orderAddAnyway;

  /// No description provided for @orderAllergyHit.
  ///
  /// In en, this message translates to:
  /// **'{allergy} allergy: this belongs to it'**
  String orderAllergyHit(Object allergy);

  /// No description provided for @orderAskAllergy.
  ///
  /// In en, this message translates to:
  /// **'Ask now'**
  String get orderAskAllergy;

  /// No description provided for @orderNotOnList.
  ///
  /// In en, this message translates to:
  /// **'Not checked: {names}'**
  String orderNotOnList(Object names);

  /// No description provided for @orderNotByPhone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be ordered by phone.'**
  String get orderNotByPhone;

  /// No description provided for @orderWhyAnyway.
  ///
  /// In en, this message translates to:
  /// **'Why give it anyway?'**
  String get orderWhyAnyway;

  /// No description provided for @orderWhyAnywayHint.
  ///
  /// In en, this message translates to:
  /// **'The ward reads this'**
  String get orderWhyAnywayHint;

  /// No description provided for @orderInSpite.
  ///
  /// In en, this message translates to:
  /// **'Given all the same: {why}'**
  String orderInSpite(Object why);

  /// No description provided for @orderDose.
  ///
  /// In en, this message translates to:
  /// **'Dose'**
  String get orderDose;

  /// No description provided for @orderRate.
  ///
  /// In en, this message translates to:
  /// **'How fast, ml/h'**
  String get orderRate;

  /// No description provided for @orderWayAsk.
  ///
  /// In en, this message translates to:
  /// **'Which way'**
  String get orderWayAsk;

  /// No description provided for @orderOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get orderOften;

  /// No description provided for @orderOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get orderOnce;

  /// No description provided for @orderIfNeeded.
  ///
  /// In en, this message translates to:
  /// **'Only when needed'**
  String get orderIfNeeded;

  /// No description provided for @orderNeededFor.
  ///
  /// In en, this message translates to:
  /// **'When is it needed?'**
  String get orderNeededFor;

  /// No description provided for @orderNeededHint.
  ///
  /// In en, this message translates to:
  /// **'Such as pain'**
  String get orderNeededHint;

  /// No description provided for @orderDays.
  ///
  /// In en, this message translates to:
  /// **'For how many days'**
  String get orderDays;

  /// No description provided for @orderDaysHint.
  ///
  /// In en, this message translates to:
  /// **'Empty: until it is stopped'**
  String get orderDaysHint;

  /// No description provided for @orderWhoSaid.
  ///
  /// In en, this message translates to:
  /// **'Who said it'**
  String get orderWhoSaid;

  /// No description provided for @orderReadBack.
  ///
  /// In en, this message translates to:
  /// **'I read it back and they said yes'**
  String get orderReadBack;

  /// No description provided for @admitTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs a bed'**
  String get admitTitle;

  /// No description provided for @admitMove.
  ///
  /// In en, this message translates to:
  /// **'To another ward'**
  String get admitMove;

  /// No description provided for @admitAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask for the bed'**
  String get admitAsk;

  /// No description provided for @admitAsked.
  ///
  /// In en, this message translates to:
  /// **'The front desk has it'**
  String get admitAsked;

  /// No description provided for @admitWard.
  ///
  /// In en, this message translates to:
  /// **'Which ward'**
  String get admitWard;

  /// No description provided for @admitWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get admitWhy;

  /// No description provided for @admitNow.
  ///
  /// In en, this message translates to:
  /// **'Right now'**
  String get admitNow;

  /// No description provided for @admitOxygen.
  ///
  /// In en, this message translates to:
  /// **'Needs oxygen'**
  String get admitOxygen;

  /// No description provided for @chart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get chart;

  /// No description provided for @chartPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, results{Results} medicines{Medicines} fluids{Fluids} notes{Notes} other{}}'**
  String chartPart(String part);

  /// No description provided for @chartNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results yet'**
  String get chartNoResults;

  /// No description provided for @chartNoDoses.
  ///
  /// In en, this message translates to:
  /// **'Nothing was given yet'**
  String get chartNoDoses;

  /// No description provided for @chartNoNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get chartNoNotes;

  /// No description provided for @chartDose.
  ///
  /// In en, this message translates to:
  /// **'{end, select, open{Due} given{Given} held{Held} refused{Refused} other{}}'**
  String chartDose(String end);

  /// No description provided for @chartAddNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get chartAddNote;

  /// No description provided for @chartNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get chartNote;

  /// No description provided for @checkShift.
  ///
  /// In en, this message translates to:
  /// **'Check of the shift'**
  String get checkShift;

  /// No description provided for @checkNoPain.
  ///
  /// In en, this message translates to:
  /// **'No pain'**
  String get checkNoPain;

  /// No description provided for @checkFall.
  ///
  /// In en, this message translates to:
  /// **'{q, select, fell{Fell this year} walks{Needs help to walk} confused{Confused} other{}}'**
  String checkFall(String q);

  /// No description provided for @checkPain.
  ///
  /// In en, this message translates to:
  /// **'Pain {n} of 10'**
  String checkPain(Object n);

  /// No description provided for @checkSore.
  ///
  /// In en, this message translates to:
  /// **'Sore skin: {where}'**
  String checkSore(Object where);

  /// No description provided for @chartNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What is new?'**
  String get chartNoteHint;

  /// No description provided for @fluidsToday.
  ///
  /// In en, this message translates to:
  /// **'Today, in minus out'**
  String get fluidsToday;

  /// No description provided for @fluidsIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get fluidsIn;

  /// No description provided for @fluidsOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get fluidsOut;

  /// No description provided for @fluidsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to the chart'**
  String get fluidsAdd;

  /// No description provided for @fluidKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, drink{Drink} drip{Drip} urine{Urine} vomit{Vomit} drain{Drain} other{}}'**
  String fluidKind(String kind);

  /// No description provided for @onCallTonight.
  ///
  /// In en, this message translates to:
  /// **'On call tonight'**
  String get onCallTonight;

  /// No description provided for @onCallRings.
  ///
  /// In en, this message translates to:
  /// **'Calling {name}'**
  String onCallRings(Object name);

  /// No description provided for @operationNew.
  ///
  /// In en, this message translates to:
  /// **'Plan an operation'**
  String get operationNew;

  /// No description provided for @operationMove.
  ///
  /// In en, this message translates to:
  /// **'Another time'**
  String get operationMove;

  /// No description provided for @operationWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get operationWho;

  /// No description provided for @operationWhoHint.
  ///
  /// In en, this message translates to:
  /// **'Somebody on the ward'**
  String get operationWhoHint;

  /// No description provided for @operationWhat.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get operationWhat;

  /// No description provided for @operationWhatHint.
  ///
  /// In en, this message translates to:
  /// **'Such as hernia, left side'**
  String get operationWhatHint;

  /// No description provided for @operationLong.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get operationLong;

  /// No description provided for @operationWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get operationWhen;

  /// No description provided for @operationWhenHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get operationWhenHint;

  /// No description provided for @operationPast.
  ///
  /// In en, this message translates to:
  /// **'This time is over'**
  String get operationPast;

  /// No description provided for @operationTaken.
  ///
  /// In en, this message translates to:
  /// **'{what} needs the room at {time}'**
  String operationTaken(Object what, Object time);

  /// No description provided for @operationRoomAsk.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get operationRoomAsk;

  /// No description provided for @operationRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {n}'**
  String operationRoom(Object n);

  /// No description provided for @operationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel it'**
  String get operationCancel;

  /// No description provided for @operationCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Why is it cancelled?'**
  String get operationCancelAsk;

  /// No description provided for @operationCancelWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, ill{Patient has a fever} no{Patient says no} room{No room or team} other{}}'**
  String operationCancelWhy(String why);

  /// No description provided for @operationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. The ward knows.'**
  String get operationCancelled;

  /// No description provided for @wentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get wentWrong;

  /// No description provided for @incidentKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, fall{A fall} medicine{Wrong medicine} needle{Needle injury} device{A machine} other{Something else}}'**
  String incidentKind(String kind);

  /// No description provided for @incidentHurt.
  ///
  /// In en, this message translates to:
  /// **'{hurt, select, no{Nobody} little{A little} badly{Badly} other{}}'**
  String incidentHurt(String hurt);

  /// No description provided for @shiftName.
  ///
  /// In en, this message translates to:
  /// **'{shift, select, morning{Morning} evening{Evening} night{Night} other{}}'**
  String shiftName(String shift);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @rupeesWord.
  ///
  /// In en, this message translates to:
  /// **'Rupees'**
  String get rupeesWord;

  /// No description provided for @spendAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an expense'**
  String get spendAdd;

  /// No description provided for @spendFromDrawer.
  ///
  /// In en, this message translates to:
  /// **'Paid from the drawer'**
  String get spendFromDrawer;

  /// No description provided for @spendWhat.
  ///
  /// In en, this message translates to:
  /// **'For what'**
  String get spendWhat;

  /// No description provided for @spentOn.
  ///
  /// In en, this message translates to:
  /// **'{on, select, pay{Pay of the staff} supplies{Medicines, supplies} rent{Rent} power{Electricity} repair{Repair} small{Small things} other{}}'**
  String spentOn(String on);

  /// No description provided for @whoPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get whoPhone;

  /// No description provided for @whoIsIt.
  ///
  /// In en, this message translates to:
  /// **'Who is it?'**
  String get whoIsIt;

  /// No description provided for @whoNeverHere.
  ///
  /// In en, this message translates to:
  /// **'First time here'**
  String get whoNeverHere;

  /// No description provided for @whoLastHere.
  ///
  /// In en, this message translates to:
  /// **'Last here {day}'**
  String whoLastHere(Object day);

  /// No description provided for @whoNew.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get whoNew;

  /// No description provided for @whoScanAbha.
  ///
  /// In en, this message translates to:
  /// **'Scan ABHA'**
  String get whoScanAbha;

  /// No description provided for @whoTwice.
  ///
  /// In en, this message translates to:
  /// **'Maybe twice in the list'**
  String get whoTwice;

  /// No description provided for @whoTwiceWhat.
  ///
  /// In en, this message translates to:
  /// **'{name}, same age, other phone'**
  String whoTwiceWhat(Object name);

  /// No description provided for @whoCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get whoCompare;

  /// No description provided for @whoSame.
  ///
  /// In en, this message translates to:
  /// **'The same person?'**
  String get whoSame;

  /// No description provided for @whoAskMerge.
  ///
  /// In en, this message translates to:
  /// **'Ask the doctor to join them'**
  String get whoAskMerge;

  /// No description provided for @whoMergeAsked.
  ///
  /// In en, this message translates to:
  /// **'The doctor will decide'**
  String get whoMergeAsked;

  /// No description provided for @whoTwoPeople.
  ///
  /// In en, this message translates to:
  /// **'Two people'**
  String get whoTwoPeople;

  /// No description provided for @whoName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get whoName;

  /// No description provided for @whoAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get whoAge;

  /// No description provided for @whoFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get whoFile;

  /// No description provided for @payWay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, upi{UPI} cash{Cash} card{Card} bank{Bank} other{}}'**
  String payWay(String way);

  /// No description provided for @payHow.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get payHow;

  /// No description provided for @payQr.
  ///
  /// In en, this message translates to:
  /// **'UPI code for {sum}'**
  String payQr(Object sum);

  /// No description provided for @payGiven.
  ///
  /// In en, this message translates to:
  /// **'Given'**
  String get payGiven;

  /// No description provided for @payChange.
  ///
  /// In en, this message translates to:
  /// **'Give back'**
  String get payChange;

  /// No description provided for @payWayWhat.
  ///
  /// In en, this message translates to:
  /// **'Turns to paid when the bank confirms.'**
  String get payWayWhat;

  /// No description provided for @payHave.
  ///
  /// In en, this message translates to:
  /// **'I have {sum}'**
  String payHave(Object sum);

  /// No description provided for @payPretend.
  ///
  /// In en, this message translates to:
  /// **'Pretend it is paid'**
  String get payPretend;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @discountNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get discountNone;

  /// No description provided for @discountOwner.
  ///
  /// In en, this message translates to:
  /// **'The owner says yes first'**
  String get discountOwner;

  /// No description provided for @discountOf.
  ///
  /// In en, this message translates to:
  /// **'Discount, {n}%'**
  String discountOf(Object n);

  /// No description provided for @backTitle.
  ///
  /// In en, this message translates to:
  /// **'Give money back'**
  String get backTitle;

  /// No description provided for @backAsked.
  ///
  /// In en, this message translates to:
  /// **'The owner has the question'**
  String get backAsked;

  /// No description provided for @pricePick.
  ///
  /// In en, this message translates to:
  /// **'Price list'**
  String get pricePick;

  /// No description provided for @pricePickHint.
  ///
  /// In en, this message translates to:
  /// **'Test, visit or care'**
  String get pricePickHint;

  /// No description provided for @pricePickNone.
  ///
  /// In en, this message translates to:
  /// **'Not on the price list'**
  String get pricePickNone;

  /// No description provided for @backHow.
  ///
  /// In en, this message translates to:
  /// **'How much'**
  String get backHow;

  /// No description provided for @backPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, all{All} half{Half} other{Other}}'**
  String backPart(String part);

  /// No description provided for @backTooMuch.
  ///
  /// In en, this message translates to:
  /// **'Only {sum} was paid'**
  String backTooMuch(Object sum);

  /// No description provided for @backReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, notSeen{Did not see the doctor} twice{Paid twice} wrong{Wrong amount} other{Other}}'**
  String backReason(String why);

  /// No description provided for @backAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask the owner'**
  String get backAsk;

  /// No description provided for @backOwner.
  ///
  /// In en, this message translates to:
  /// **'The owner says yes first'**
  String get backOwner;

  /// No description provided for @backWaits.
  ///
  /// In en, this message translates to:
  /// **'Waits for the owner'**
  String get backWaits;

  /// No description provided for @backWent.
  ///
  /// In en, this message translates to:
  /// **'Went back'**
  String get backWent;

  /// No description provided for @discountWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, poor{Cannot pay all of it} staff{Works here} often{Comes often} other{}}'**
  String discountWhy(String why);

  /// No description provided for @tillEnd.
  ///
  /// In en, this message translates to:
  /// **'Day end'**
  String get tillEnd;

  /// No description provided for @tillOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open it again'**
  String get tillOpenAgain;

  /// No description provided for @tillClosed.
  ///
  /// In en, this message translates to:
  /// **'The day is closed'**
  String get tillClosed;

  /// No description provided for @tillTaken.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get tillTaken;

  /// No description provided for @tillToClear.
  ///
  /// In en, this message translates to:
  /// **'To clear'**
  String get tillToClear;

  /// No description provided for @tillDrawer.
  ///
  /// In en, this message translates to:
  /// **'Cash in the drawer'**
  String get tillDrawer;

  /// No description provided for @tillCountFirst.
  ///
  /// In en, this message translates to:
  /// **'Count it'**
  String get tillCountFirst;

  /// No description provided for @tillRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get tillRight;

  /// No description provided for @tillList.
  ///
  /// In en, this message translates to:
  /// **'The list says {sum}'**
  String tillList(Object sum);

  /// No description provided for @tillGap.
  ///
  /// In en, this message translates to:
  /// **'{sum} {way, select, more{too much} less{short} other{}}'**
  String tillGap(Object sum, String way);

  /// No description provided for @tillWhyGap.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get tillWhyGap;

  /// No description provided for @tillGapReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, change{Wrong change} expense{Tea or supplies} unknown{Not known} other{}}'**
  String tillGapReason(String why);

  /// No description provided for @tillLoose.
  ///
  /// In en, this message translates to:
  /// **'UPI {sum}'**
  String tillLoose(Object sum);

  /// No description provided for @tillNoBill.
  ///
  /// In en, this message translates to:
  /// **'Belongs to no bill'**
  String get tillNoBill;

  /// No description provided for @tillLooseWhat.
  ///
  /// In en, this message translates to:
  /// **'{time}, the name ends in {name}'**
  String tillLooseWhat(Object time, Object name);

  /// No description provided for @tillClose.
  ///
  /// In en, this message translates to:
  /// **'Close the day'**
  String get tillClose;

  /// No description provided for @tillItIs.
  ///
  /// In en, this message translates to:
  /// **'It is {sum}'**
  String tillItIs(Object sum);

  /// No description provided for @tillNoFit.
  ///
  /// In en, this message translates to:
  /// **'No open bill has this sum'**
  String get tillNoFit;

  /// No description provided for @tillLinked.
  ///
  /// In en, this message translates to:
  /// **'It belongs to {name} now'**
  String tillLinked(Object name);

  /// No description provided for @tillDue.
  ///
  /// In en, this message translates to:
  /// **'Still due'**
  String get tillDue;

  /// No description provided for @tillPassOn.
  ///
  /// In en, this message translates to:
  /// **'Hand over the drawer'**
  String get tillPassOn;

  /// No description provided for @tillPassTo.
  ///
  /// In en, this message translates to:
  /// **'Who takes over'**
  String get tillPassTo;

  /// No description provided for @tillPassBoth.
  ///
  /// In en, this message translates to:
  /// **'We both counted it'**
  String get tillPassBoth;

  /// No description provided for @tillPassed.
  ///
  /// In en, this message translates to:
  /// **'{name} has the drawer now'**
  String tillPassed(Object name);

  /// No description provided for @tillPassLast.
  ///
  /// In en, this message translates to:
  /// **'{name} took it at {time} with {sum}'**
  String tillPassLast(Object name, Object time, Object sum);

  /// No description provided for @operationBy.
  ///
  /// In en, this message translates to:
  /// **'Who operates'**
  String get operationBy;

  /// No description provided for @fileChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get fileChoose;

  /// No description provided for @fileKinds.
  ///
  /// In en, this message translates to:
  /// **'{kinds}, up to {mb} MB'**
  String fileKinds(String kinds, int mb);

  /// No description provided for @fileSending.
  ///
  /// In en, this message translates to:
  /// **'{n}% sent'**
  String fileSending(int n);

  /// No description provided for @fileAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get fileAdded;

  /// No description provided for @fileOffline.
  ///
  /// In en, this message translates to:
  /// **'Not sent. No internet.'**
  String get fileOffline;

  /// No description provided for @fileFault.
  ///
  /// In en, this message translates to:
  /// **'Not sent. That did not work.'**
  String get fileFault;

  /// No description provided for @fileWrongKind.
  ///
  /// In en, this message translates to:
  /// **'Only {kinds}'**
  String fileWrongKind(String kinds);

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Larger than {mb} MB'**
  String fileTooLarge(int mb);

  /// No description provided for @fileTakeOut.
  ///
  /// In en, this message translates to:
  /// **'Take out {name}'**
  String fileTakeOut(String name);

  /// No description provided for @fileOneOnly.
  ///
  /// In en, this message translates to:
  /// **'One file at a time'**
  String get fileOneOnly;

  /// No description provided for @passkeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it you?'**
  String get passkeyTitle;

  /// No description provided for @passkeyUse.
  ///
  /// In en, this message translates to:
  /// **'Use the passkey'**
  String get passkeyUse;

  /// No description provided for @logWhere.
  ///
  /// In en, this message translates to:
  /// **'{where, select, computer{Computer} other{Phone}}'**
  String logWhere(String where);

  /// No description provided for @logSaid.
  ///
  /// In en, this message translates to:
  /// **'{yes, select, yes{Said yes} other{Said no}}, {what}'**
  String logSaid(String yes, Object what);

  /// No description provided for @logPrice.
  ///
  /// In en, this message translates to:
  /// **'New price, {name}, {price}'**
  String logPrice(Object name, Object price);

  /// No description provided for @logPriceOff.
  ///
  /// In en, this message translates to:
  /// **'{name} is off the price list'**
  String logPriceOff(Object name);

  /// No description provided for @logRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String logRemoved(Object name);

  /// No description provided for @logInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited {name}'**
  String logInvited(Object name);

  /// No description provided for @logHeld.
  ///
  /// In en, this message translates to:
  /// **'Stopped the sign-in of {name}'**
  String logHeld(Object name);

  /// No description provided for @logLetIn.
  ///
  /// In en, this message translates to:
  /// **'Let {name} sign in again'**
  String logLetIn(Object name);

  /// No description provided for @logJob.
  ///
  /// In en, this message translates to:
  /// **'{name}, new job, {job}'**
  String logJob(Object name, Object job);

  /// No description provided for @logHours.
  ///
  /// In en, this message translates to:
  /// **'New hours for {name}'**
  String logHours(Object name);

  /// No description provided for @logRights.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 right} other{{n} rights}} changed'**
  String logRights(num n);

  /// No description provided for @logExport.
  ///
  /// In en, this message translates to:
  /// **'Asked for all data as files'**
  String get logExport;

  /// No description provided for @logLookEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended the look of EMD'**
  String get logLookEnded;

  /// No description provided for @logMachineOff.
  ///
  /// In en, this message translates to:
  /// **'{name} is out of use'**
  String logMachineOff(Object name);

  /// No description provided for @logMachineOn.
  ///
  /// In en, this message translates to:
  /// **'{name} is in use again'**
  String logMachineOn(Object name);

  /// No description provided for @logMachineCheck.
  ///
  /// In en, this message translates to:
  /// **'{name}, {result}, {by}'**
  String logMachineCheck(Object name, Object result, Object by);

  /// No description provided for @logOrder.
  ///
  /// In en, this message translates to:
  /// **'Ordered for {sum}, {from}'**
  String logOrder(Object sum, Object from);

  /// No description provided for @wardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a ward'**
  String get wardAdd;

  /// No description provided for @wardWhich.
  ///
  /// In en, this message translates to:
  /// **'Where are the new beds?'**
  String get wardWhich;

  /// No description provided for @wardNew.
  ///
  /// In en, this message translates to:
  /// **'New ward'**
  String get wardNew;

  /// No description provided for @wardName.
  ///
  /// In en, this message translates to:
  /// **'Name of the ward'**
  String get wardName;

  /// No description provided for @wardTwice.
  ///
  /// In en, this message translates to:
  /// **'This ward is there already'**
  String get wardTwice;

  /// No description provided for @wardBeds.
  ///
  /// In en, this message translates to:
  /// **'Beds'**
  String get wardBeds;

  /// No description provided for @wardLess.
  ///
  /// In en, this message translates to:
  /// **'Fewer beds'**
  String get wardLess;

  /// No description provided for @wardMore.
  ///
  /// In en, this message translates to:
  /// **'More beds'**
  String get wardMore;

  /// No description provided for @wardFirst.
  ///
  /// In en, this message translates to:
  /// **'Number of the first bed'**
  String get wardFirst;

  /// No description provided for @wardTaken.
  ///
  /// In en, this message translates to:
  /// **'Bed {no} is there already'**
  String wardTaken(Object no);

  /// No description provided for @wardRange.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 bed} other{{n} beds}}, {from} to {to}'**
  String wardRange(num n, Object from, Object to);

  /// No description provided for @wardAdded.
  ///
  /// In en, this message translates to:
  /// **'{name}, {n, plural, =1{1 bed} other{{n} beds}} more'**
  String wardAdded(Object name, num n);

  /// No description provided for @logWard.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new bed} other{{n} new beds}} in {name}'**
  String logWard(num n, Object name);

  /// No description provided for @logRule.
  ///
  /// In en, this message translates to:
  /// **'{rule}: asked for {value}'**
  String logRule(Object rule, Object value);

  /// No description provided for @logSite.
  ///
  /// In en, this message translates to:
  /// **'{on, select, yes{Web page on} other{Web page off}}'**
  String logSite(String on);

  /// No description provided for @logDaysOff.
  ///
  /// In en, this message translates to:
  /// **'Days off for {name}'**
  String logDaysOff(Object name);

  /// No description provided for @notSent.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 thing waits for the internet} other{{n} things wait for the internet}}'**
  String notSent(num n);

  /// No description provided for @sentAll.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent'**
  String get sentAll;

  /// No description provided for @payNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'UPI and card need the internet'**
  String get payNeedsInternet;

  /// No description provided for @reportNotAnswered.
  ///
  /// In en, this message translates to:
  /// **'{name} {value}, not answered yet'**
  String reportNotAnswered(Object name, Object value);

  /// No description provided for @reportAnswer.
  ///
  /// In en, this message translates to:
  /// **'Act'**
  String get reportAnswer;

  /// No description provided for @personKnown.
  ///
  /// In en, this message translates to:
  /// **'Same person, or family?'**
  String get personKnown;

  /// No description provided for @personElse.
  ///
  /// In en, this message translates to:
  /// **'Somebody else'**
  String get personElse;

  /// No description provided for @seenToday.
  ///
  /// In en, this message translates to:
  /// **'Seen today'**
  String get seenToday;

  /// No description provided for @checkNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Name not known, not checked'**
  String get checkNotKnown;

  /// No description provided for @checkInside.
  ///
  /// In en, this message translates to:
  /// **'What is inside?'**
  String get checkInside;

  /// No description provided for @checkInsideHint.
  ///
  /// In en, this message translates to:
  /// **'amoxicillin'**
  String get checkInsideHint;

  /// No description provided for @checkTooMuch.
  ///
  /// In en, this message translates to:
  /// **'{day} a day, the most is {most}'**
  String checkTooMuch(Object day, Object most);

  /// No description provided for @checkPerKg.
  ///
  /// In en, this message translates to:
  /// **'{day} for each kg a day'**
  String checkPerKg(Object day);

  /// No description provided for @checkPerKgMost.
  ///
  /// In en, this message translates to:
  /// **'{day} for each kg a day, the most is {most}'**
  String checkPerKgMost(Object day, Object most);

  /// No description provided for @checkHigh.
  ///
  /// In en, this message translates to:
  /// **'Too much in a day'**
  String get checkHigh;

  /// No description provided for @checkHighAsk.
  ///
  /// In en, this message translates to:
  /// **'Why this much {medicine}?'**
  String checkHighAsk(Object medicine);

  /// No description provided for @checkHighWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, short{For a few days only} specialist{A specialist asked for it} other{Took it before without harm}}'**
  String checkHighWhy(String why);

  /// No description provided for @checkGive.
  ///
  /// In en, this message translates to:
  /// **'Give it all the same'**
  String get checkGive;

  /// No description provided for @checkDayDose.
  ///
  /// In en, this message translates to:
  /// **'Highest dose in a day'**
  String get checkDayDose;

  /// No description provided for @checkInsideOf.
  ///
  /// In en, this message translates to:
  /// **'What is inside {name}?'**
  String checkInsideOf(Object name);

  /// No description provided for @checkIt.
  ///
  /// In en, this message translates to:
  /// **'Check it'**
  String get checkIt;

  /// No description provided for @checkGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on, not checked'**
  String get checkGoOn;

  /// No description provided for @checkTwice.
  ///
  /// In en, this message translates to:
  /// **'{name} is on it twice'**
  String checkTwice(Object name);

  /// No description provided for @checkKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get checkKeepBoth;

  /// No description provided for @checkNot.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get checkNot;

  /// No description provided for @checkClashes.
  ///
  /// In en, this message translates to:
  /// **'clashes between medicines'**
  String get checkClashes;

  /// No description provided for @checkDoseOf.
  ///
  /// In en, this message translates to:
  /// **'dose of {names}'**
  String checkDoseOf(Object names);

  /// No description provided for @orderUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get orderUnit;

  /// No description provided for @orderUnitName.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, units{units} puffs{puffs} other{{unit}}}'**
  String orderUnitName(String unit);

  /// No description provided for @orderTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get orderTakeBack;
}

class _AppWordsDelegate extends LocalizationsDelegate<AppWords> {
  const _AppWordsDelegate();

  @override
  Future<AppWords> load(Locale locale) {
    return SynchronousFuture<AppWords>(lookupAppWords(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppWordsDelegate old) => false;
}

AppWords lookupAppWords(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppWordsEn();
    case 'hi':
      return AppWordsHi();
  }

  throw FlutterError(
    'AppWords.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
