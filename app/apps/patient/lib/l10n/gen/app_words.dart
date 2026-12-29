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

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get tabRecords;

  /// No description provided for @tabSos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get tabSos;

  /// No description provided for @tabDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get tabDoctors;

  /// No description provided for @tabYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tabYou;

  /// No description provided for @sayTabSos.
  ///
  /// In en, this message translates to:
  /// **'SOS, emergency help'**
  String get sayTabSos;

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

  /// No description provided for @abhaTitle.
  ///
  /// In en, this message translates to:
  /// **'ABHA'**
  String get abhaTitle;

  /// No description provided for @abhaCreateOrLink.
  ///
  /// In en, this message translates to:
  /// **'Create or link ABHA'**
  String get abhaCreateOrLink;

  /// No description provided for @abhaNone.
  ///
  /// In en, this message translates to:
  /// **'No ABHA yet'**
  String get abhaNone;

  /// No description provided for @abhaNoneDo.
  ///
  /// In en, this message translates to:
  /// **'Create one or link yours first.'**
  String get abhaNoneDo;

  /// No description provided for @abhaOneId.
  ///
  /// In en, this message translates to:
  /// **'Your one health ID'**
  String get abhaOneId;

  /// No description provided for @abhaMeans.
  ///
  /// In en, this message translates to:
  /// **'Ayushman Bharat Health Account'**
  String get abhaMeans;

  /// No description provided for @abhaWhyTogether.
  ///
  /// In en, this message translates to:
  /// **'Records together'**
  String get abhaWhyTogether;

  /// No description provided for @abhaWhyScan.
  ///
  /// In en, this message translates to:
  /// **'Check in by scan'**
  String get abhaWhyScan;

  /// No description provided for @abhaWhyAsked.
  ///
  /// In en, this message translates to:
  /// **'Shared with consent'**
  String get abhaWhyAsked;

  /// No description provided for @abhaWhat.
  ///
  /// In en, this message translates to:
  /// **'What it does'**
  String get abhaWhat;

  /// No description provided for @abhaWhatRecords.
  ///
  /// In en, this message translates to:
  /// **'Brings in records from ABDM hospitals and labs'**
  String get abhaWhatRecords;

  /// No description provided for @abhaWhatScan.
  ///
  /// In en, this message translates to:
  /// **'Checks you in at the counter with a scan'**
  String get abhaWhatScan;

  /// No description provided for @abhaWhatShared.
  ///
  /// In en, this message translates to:
  /// **'Shares only what you agree to'**
  String get abhaWhatShared;

  /// No description provided for @abhaFree.
  ///
  /// In en, this message translates to:
  /// **'Free, from the National Health Authority'**
  String get abhaFree;

  /// No description provided for @abhaCardOf.
  ///
  /// In en, this message translates to:
  /// **'ABHA card of {name}, number ending in {last}, address {address}'**
  String abhaCardOf(String name, String last, String address);

  /// No description provided for @abhaCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get abhaCheckIn;

  /// No description provided for @abhaCheckInSay.
  ///
  /// In en, this message translates to:
  /// **'Check in at a counter with a scan'**
  String get abhaCheckInSay;

  /// No description provided for @abhaLinkedRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get abhaLinkedRecords;

  /// No description provided for @abhaLinkedRecordsSay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Records, none linked yet} =1{Records, 1 linked} other{Records, {count} linked}}'**
  String abhaLinkedRecordsSay(int count);

  /// No description provided for @abhaAsks.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get abhaAsks;

  /// No description provided for @abhaAsksWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String abhaAsksWaiting(int count);

  /// No description provided for @abhaAsksSay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Consent, who can see your records} =1{Consent, 1 request waits for your answer} other{Consent, {count} requests wait for your answer}}'**
  String abhaAsksSay(int count);

  /// No description provided for @abhaPlaces.
  ///
  /// In en, this message translates to:
  /// **'Hospitals'**
  String get abhaPlaces;

  /// No description provided for @abhaPlacesSay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Hospitals and labs, none linked yet} other{Hospitals and labs, {count} linked}}'**
  String abhaPlacesSay(int count);

  /// No description provided for @abhaChildren.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get abhaChildren;

  /// No description provided for @abhaUrgentAccess.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get abhaUrgentAccess;

  /// No description provided for @abhaProfile.
  ///
  /// In en, this message translates to:
  /// **'ABHA profile'**
  String get abhaProfile;

  /// No description provided for @abhaHelpline.
  ///
  /// In en, this message translates to:
  /// **'ABDM helpline'**
  String get abhaHelpline;

  /// No description provided for @abhaPaused.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA is paused on ABDM. Nothing new links or is shared.'**
  String get abhaPaused;

  /// No description provided for @abhaWake.
  ///
  /// In en, this message translates to:
  /// **'Make it active'**
  String get abhaWake;

  /// No description provided for @abhaCardTitle.
  ///
  /// In en, this message translates to:
  /// **'ABHA card'**
  String get abhaCardTitle;

  /// No description provided for @abhaCode.
  ///
  /// In en, this message translates to:
  /// **'QR code of your ABHA card'**
  String get abhaCode;

  /// No description provided for @abhaShowNumber.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show number} other{Show numbers}}'**
  String abhaShowNumber(int count);

  /// No description provided for @abhaHideNumber.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Hide number} other{Hide numbers}}'**
  String abhaHideNumber(int count);

  /// No description provided for @abhaNumberSay.
  ///
  /// In en, this message translates to:
  /// **'ABHA number {number}'**
  String abhaNumberSay(String number);

  /// No description provided for @abhaNumberEnds.
  ///
  /// In en, this message translates to:
  /// **'ABHA number ending in {last}'**
  String abhaNumberEnds(String last);

  /// No description provided for @abhaBornOn.
  ///
  /// In en, this message translates to:
  /// **'Born {day}'**
  String abhaBornOn(String day);

  /// No description provided for @abhaGender.
  ///
  /// In en, this message translates to:
  /// **'{who, select, female{Female} male{Male} other{Other}}'**
  String abhaGender(String who);

  /// No description provided for @abhaChecked.
  ///
  /// In en, this message translates to:
  /// **'{how, select, aadhaar{Checked with Aadhaar} drivingLicence{Checked with licence} pan{Checked with PAN} none{Identity not checked} other{Identity checked}}'**
  String abhaChecked(String how);

  /// No description provided for @abhaDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get abhaDetails;

  /// No description provided for @abhaCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get abhaCreated;

  /// No description provided for @abhaCreatedWith.
  ///
  /// In en, this message translates to:
  /// **'Created with'**
  String get abhaCreatedWith;

  /// No description provided for @abhaProof.
  ///
  /// In en, this message translates to:
  /// **'{how, select, aadhaar{Aadhaar} mobile{Mobile number} drivingLicence{Driving licence} pan{PAN card} other{Other}}'**
  String abhaProof(String how);

  /// No description provided for @abhaBrighten.
  ///
  /// In en, this message translates to:
  /// **'Brighten the screen'**
  String get abhaBrighten;

  /// No description provided for @abhaDim.
  ///
  /// In en, this message translates to:
  /// **'Brightness as before'**
  String get abhaDim;

  /// No description provided for @abhaDownload.
  ///
  /// In en, this message translates to:
  /// **'Download the card'**
  String get abhaDownload;

  /// No description provided for @abhaCardUse.
  ///
  /// In en, this message translates to:
  /// **'Counters scan it to register you or link records'**
  String get abhaCardUse;

  /// No description provided for @abhaCreate.
  ///
  /// In en, this message translates to:
  /// **'Create ABHA'**
  String get abhaCreate;

  /// No description provided for @abhaLink.
  ///
  /// In en, this message translates to:
  /// **'Link ABHA'**
  String get abhaLink;

  /// No description provided for @abhaStep.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {all}'**
  String abhaStep(int at, int all);

  /// No description provided for @abhaHow.
  ///
  /// In en, this message translates to:
  /// **'How should we check it is you?'**
  String get abhaHow;

  /// No description provided for @abhaIsFree.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA is free.'**
  String get abhaIsFree;

  /// No description provided for @abhaWaySay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, aadhaar{Aadhaar, a code goes to its mobile} mobile{Mobile number, a code goes to it} drivingLicence{Driving licence, a code goes to its mobile} pan{PAN card, a code goes to its mobile} other{Other}}'**
  String abhaWaySay(String way);

  /// No description provided for @abhaHaveOne.
  ///
  /// In en, this message translates to:
  /// **'I already have an ABHA'**
  String get abhaHaveOne;

  /// No description provided for @abhaAsk.
  ///
  /// In en, this message translates to:
  /// **'{way, select, aadhaar{Enter your Aadhaar number} mobile{Enter your mobile number} drivingLicence{Enter your licence number} pan{Enter your PAN} other{Link the ABHA you have}}'**
  String abhaAsk(String way);

  /// No description provided for @abhaAskWhy.
  ///
  /// In en, this message translates to:
  /// **'{way, select, mobile{We send a code to it. Your identity is not checked.} abhaNumber{We send a code to its registered mobile.} abhaAddress{We send a code to its registered mobile.} other{We send a code to its linked mobile.}}'**
  String abhaAskWhy(String way);

  /// No description provided for @abhaFieldName.
  ///
  /// In en, this message translates to:
  /// **'{way, select, aadhaar{Aadhaar number, 12 digits} mobile{Mobile number} drivingLicence{Licence number} pan{PAN} abhaNumber{ABHA number, 14 digits} other{ABHA address}}'**
  String abhaFieldName(String way);

  /// No description provided for @abhaIdWrong.
  ///
  /// In en, this message translates to:
  /// **'{way, select, aadhaar{Aadhaar has 12 digits.} mobile{Enter the full mobile number, 10 digits.} drivingLicence{Enter the full number, like KA01 2019 0000000.} pan{A PAN looks like ABCDE1234F.} abhaNumber{An ABHA number has 14 digits.} other{An ABHA address looks like name@abdm.}}'**
  String abhaIdWrong(String way);

  /// No description provided for @abhaLinkBy.
  ///
  /// In en, this message translates to:
  /// **'Link with'**
  String get abhaLinkBy;

  /// No description provided for @abhaNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get abhaNumber;

  /// No description provided for @abhaAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get abhaAddress;

  /// No description provided for @abhaAgree.
  ///
  /// In en, this message translates to:
  /// **'I consent to ABDM verification'**
  String get abhaAgree;

  /// No description provided for @abhaAgreeNote.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, link{The National Health Authority may verify my identity to link my ABHA} mobile{The National Health Authority may verify my identity to change my mobile} other{The National Health Authority may verify my identity to create my ABHA}}'**
  String abhaAgreeNote(String goal);

  /// No description provided for @abhaTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the consent first'**
  String get abhaTickFirst;

  /// No description provided for @abhaSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get abhaSendCode;

  /// No description provided for @abhaSending.
  ///
  /// In en, this message translates to:
  /// **'Sending the code'**
  String get abhaSending;

  /// No description provided for @abhaNotFound.
  ///
  /// In en, this message translates to:
  /// **'ABDM does not know this one'**
  String get abhaNotFound;

  /// No description provided for @abhaNoMobile.
  ///
  /// In en, this message translates to:
  /// **'No mobile is linked to it. Try another way'**
  String get abhaNoMobile;

  /// No description provided for @abhaLinkedAlready.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA is linked already'**
  String get abhaLinkedAlready;

  /// No description provided for @abhaCheckOver.
  ///
  /// In en, this message translates to:
  /// **'This check is over. Start again'**
  String get abhaCheckOver;

  /// No description provided for @abhaNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in until the code is right'**
  String get abhaNotSignedIn;

  /// No description provided for @abhaNothingLinked.
  ///
  /// In en, this message translates to:
  /// **'Nothing is linked until the code is right'**
  String get abhaNothingLinked;

  /// No description provided for @abhaChooseAddress.
  ///
  /// In en, this message translates to:
  /// **'Choose your ABHA address'**
  String get abhaChooseAddress;

  /// No description provided for @abhaChooseAddressWhy.
  ///
  /// In en, this message translates to:
  /// **'Like an email address for your records.'**
  String get abhaChooseAddressWhy;

  /// No description provided for @abhaAddressField.
  ///
  /// In en, this message translates to:
  /// **'ABHA address, the part before @abdm'**
  String get abhaAddressField;

  /// No description provided for @abhaAddressOffers.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get abhaAddressOffers;

  /// No description provided for @abhaAddressFree.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get abhaAddressFree;

  /// No description provided for @abhaAddressLooking.
  ///
  /// In en, this message translates to:
  /// **'Checking if it is free'**
  String get abhaAddressLooking;

  /// No description provided for @abhaAddressUnknown.
  ///
  /// In en, this message translates to:
  /// **'We could not check if it is free'**
  String get abhaAddressUnknown;

  /// No description provided for @abhaAddressTaken.
  ///
  /// In en, this message translates to:
  /// **'Someone has this one. Try another.'**
  String get abhaAddressTaken;

  /// No description provided for @abhaAddressShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 3 letters or numbers.'**
  String get abhaAddressShort;

  /// No description provided for @abhaAddressWrong.
  ///
  /// In en, this message translates to:
  /// **'Use only letters, numbers and dots'**
  String get abhaAddressWrong;

  /// No description provided for @abhaSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get abhaSaving;

  /// No description provided for @abhaIsLinked.
  ///
  /// In en, this message translates to:
  /// **'ABHA linked'**
  String get abhaIsLinked;

  /// No description provided for @abhaIsCreated.
  ///
  /// In en, this message translates to:
  /// **'ABHA created'**
  String get abhaIsCreated;

  /// No description provided for @abhaFoundYours.
  ///
  /// In en, this message translates to:
  /// **'You had one already. This is it.'**
  String get abhaFoundYours;

  /// No description provided for @abhaNowLinks.
  ///
  /// In en, this message translates to:
  /// **'New records can now link to it.'**
  String get abhaNowLinks;

  /// No description provided for @abhaConfirmDetails.
  ///
  /// In en, this message translates to:
  /// **'Confirm your details'**
  String get abhaConfirmDetails;

  /// No description provided for @abhaSeeCard.
  ///
  /// In en, this message translates to:
  /// **'View ABHA card'**
  String get abhaSeeCard;

  /// No description provided for @abhaGoToHub.
  ///
  /// In en, this message translates to:
  /// **'Go to ABHA'**
  String get abhaGoToHub;

  /// No description provided for @abhaMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get abhaMore;

  /// No description provided for @abhaMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get abhaMobile;

  /// No description provided for @abhaMobileSay.
  ///
  /// In en, this message translates to:
  /// **'Mobile {number}, change it'**
  String abhaMobileSay(String number);

  /// No description provided for @abhaMobileEnds.
  ///
  /// In en, this message translates to:
  /// **'Mobile ending in {last}, change it'**
  String abhaMobileEnds(String last);

  /// No description provided for @abhaLinkNew.
  ///
  /// In en, this message translates to:
  /// **'Link new records'**
  String get abhaLinkNew;

  /// No description provided for @abhaLinkNewSub.
  ///
  /// In en, this message translates to:
  /// **'Sharing needs consent'**
  String get abhaLinkNewSub;

  /// No description provided for @abhaLinkNewSay.
  ///
  /// In en, this message translates to:
  /// **'Link new records automatically, from linked hospitals and labs only'**
  String get abhaLinkNewSay;

  /// No description provided for @abhaLinkNewWhy.
  ///
  /// In en, this message translates to:
  /// **'New records link by themselves from linked hospitals and labs only. Sharing one still needs your consent.'**
  String get abhaLinkNewWhy;

  /// No description provided for @abhaBorn.
  ///
  /// In en, this message translates to:
  /// **'Born'**
  String get abhaBorn;

  /// No description provided for @abhaGenderName.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get abhaGenderName;

  /// No description provided for @abhaState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get abhaState;

  /// No description provided for @abhaChangeMobile.
  ///
  /// In en, this message translates to:
  /// **'Change your mobile'**
  String get abhaChangeMobile;

  /// No description provided for @abhaChangeMobileWhy.
  ///
  /// In en, this message translates to:
  /// **'A code goes to the new number.'**
  String get abhaChangeMobileWhy;

  /// No description provided for @abhaNewMobile.
  ///
  /// In en, this message translates to:
  /// **'New mobile number'**
  String get abhaNewMobile;

  /// No description provided for @abhaMobileChanged.
  ///
  /// In en, this message translates to:
  /// **'Mobile changed'**
  String get abhaMobileChanged;

  /// No description provided for @abhaSwitchAddress.
  ///
  /// In en, this message translates to:
  /// **'Switch ABHA address'**
  String get abhaSwitchAddress;

  /// No description provided for @abhaSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get abhaSwitch;

  /// No description provided for @abhaSwitched.
  ///
  /// In en, this message translates to:
  /// **'ABHA address switched'**
  String get abhaSwitched;

  /// No description provided for @abhaLeave.
  ///
  /// In en, this message translates to:
  /// **'Unlink or delete'**
  String get abhaLeave;

  /// No description provided for @abhaLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlink or delete ABHA'**
  String get abhaLeaveTitle;

  /// No description provided for @abhaUnlinkHere.
  ///
  /// In en, this message translates to:
  /// **'Unlink from this app'**
  String get abhaUnlinkHere;

  /// No description provided for @abhaUnlinkHereSub.
  ///
  /// In en, this message translates to:
  /// **'You keep your ABHA'**
  String get abhaUnlinkHereSub;

  /// No description provided for @abhaDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate ABHA'**
  String get abhaDeactivate;

  /// No description provided for @abhaDeactivateSub.
  ///
  /// In en, this message translates to:
  /// **'Hidden for a time. On the ABDM site'**
  String get abhaDeactivateSub;

  /// No description provided for @abhaDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete ABHA'**
  String get abhaDelete;

  /// No description provided for @abhaDeleteSub.
  ///
  /// In en, this message translates to:
  /// **'Permanent. On the ABDM site'**
  String get abhaDeleteSub;

  /// No description provided for @abhaKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it as it is'**
  String get abhaKeep;

  /// No description provided for @abhaUnlinkSure.
  ///
  /// In en, this message translates to:
  /// **'Unlink your ABHA from this app?'**
  String get abhaUnlinkSure;

  /// No description provided for @abhaUnlinkKeep.
  ///
  /// In en, this message translates to:
  /// **'You keep your ABHA'**
  String get abhaUnlinkKeep;

  /// No description provided for @abhaUnlinkStops.
  ///
  /// In en, this message translates to:
  /// **'No new records come in'**
  String get abhaUnlinkStops;

  /// No description provided for @abhaUnlinkGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Consents you gave go on'**
  String get abhaUnlinkGoesOn;

  /// No description provided for @abhaUnlink.
  ///
  /// In en, this message translates to:
  /// **'Unlink'**
  String get abhaUnlink;

  /// No description provided for @abhaUnlinked.
  ///
  /// In en, this message translates to:
  /// **'ABHA unlinked'**
  String get abhaUnlinked;

  /// No description provided for @abhaStateName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, AN{Andaman and Nicobar Islands} AP{Andhra Pradesh} AR{Arunachal Pradesh} AS{Assam} BR{Bihar} CH{Chandigarh} CG{Chhattisgarh} DH{Dadra, Nagar Haveli, Daman and Diu} DL{Delhi} GA{Goa} GJ{Gujarat} HR{Haryana} HP{Himachal Pradesh} JK{Jammu and Kashmir} JH{Jharkhand} KA{Karnataka} KL{Kerala} LA{Ladakh} LD{Lakshadweep} MP{Madhya Pradesh} MH{Maharashtra} MN{Manipur} ML{Meghalaya} MZ{Mizoram} NL{Nagaland} OD{Odisha} PY{Puducherry} PB{Punjab} RJ{Rajasthan} SK{Sikkim} TN{Tamil Nadu} TS{Telangana} TR{Tripura} UP{Uttar Pradesh} UK{Uttarakhand} WB{West Bengal} CT{Chhattisgarh} OR{Odisha} TG{Telangana} UT{Uttarakhand} other{{code}}}'**
  String abhaStateName(String code);

  /// No description provided for @abhaConsentShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get abhaConsentShow;

  /// No description provided for @abhaConsentRequests.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Requests} other{Requests {n}}}'**
  String abhaConsentRequests(int n);

  /// No description provided for @abhaConsentActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get abhaConsentActive;

  /// No description provided for @abhaConsentHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get abhaConsentHistory;

  /// No description provided for @abhaConsentUntilYes.
  ///
  /// In en, this message translates to:
  /// **'They see nothing until you approve'**
  String get abhaConsentUntilYes;

  /// No description provided for @abhaConsentTheySee.
  ///
  /// In en, this message translates to:
  /// **'They can see some records'**
  String get abhaConsentTheySee;

  /// No description provided for @abhaConsentNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests waiting'**
  String get abhaConsentNoRequests;

  /// No description provided for @abhaConsentSeeActive.
  ///
  /// In en, this message translates to:
  /// **'See who has access'**
  String get abhaConsentSeeActive;

  /// No description provided for @abhaConsentNoOne.
  ///
  /// In en, this message translates to:
  /// **'No one has access'**
  String get abhaConsentNoOne;

  /// No description provided for @abhaConsentSeeRequests.
  ///
  /// In en, this message translates to:
  /// **'See requests'**
  String get abhaConsentSeeRequests;

  /// No description provided for @abhaConsentNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get abhaConsentNoHistory;

  /// No description provided for @abhaConsentHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Just now} other{{n} h ago}}'**
  String abhaConsentHoursAgo(int n);

  /// No description provided for @abhaConsentEndsIn.
  ///
  /// In en, this message translates to:
  /// **'Ends in {time}'**
  String abhaConsentEndsIn(String time);

  /// No description provided for @abhaConsentOver.
  ///
  /// In en, this message translates to:
  /// **'{outcome, select, denied{Denied} stopped{Stopped} other{Ended}}'**
  String abhaConsentOver(String outcome);

  /// No description provided for @abhaConsentPurpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get abhaConsentPurpose;

  /// No description provided for @abhaConsentWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get abhaConsentWho;

  /// No description provided for @abhaConsentRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get abhaConsentRecords;

  /// No description provided for @abhaConsentLinkFirst.
  ///
  /// In en, this message translates to:
  /// **'Link your ABHA first'**
  String get abhaConsentLinkFirst;

  /// No description provided for @abhaConsentLink.
  ///
  /// In en, this message translates to:
  /// **'Open ABHA'**
  String get abhaConsentLink;

  /// No description provided for @abhaConsentRequest.
  ///
  /// In en, this message translates to:
  /// **'Consent request'**
  String get abhaConsentRequest;

  /// No description provided for @abhaConsentShare.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, careManagement{Share for your ongoing care?} breakTheGlass{Share for emergency treatment?} publicHealth{Share for public health reporting?} healthcarePayment{Share for your insurance claim?} diseaseResearch{Share for medical research?} other{Share at your own request?}}'**
  String abhaConsentShare(String purpose);

  /// No description provided for @abhaConsentOnlyTicked.
  ///
  /// In en, this message translates to:
  /// **'Only what you tick is shared'**
  String get abhaConsentOnlyTicked;

  /// No description provided for @abhaConsentViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get abhaConsentViewOnly;

  /// No description provided for @abhaConsentSayDates.
  ///
  /// In en, this message translates to:
  /// **'Records dated {dates}. Change the dates'**
  String abhaConsentSayDates(String dates);

  /// No description provided for @abhaConsentSayDays.
  ///
  /// In en, this message translates to:
  /// **'View only for {time}, then it ends by itself. Change how long'**
  String abhaConsentSayDays(String time);

  /// No description provided for @abhaConsentReportThis.
  ///
  /// In en, this message translates to:
  /// **'Report this'**
  String get abhaConsentReportThis;

  /// No description provided for @abhaConsentLater.
  ///
  /// In en, this message translates to:
  /// **'Decide later'**
  String get abhaConsentLater;

  /// No description provided for @abhaConsentDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get abhaConsentDetails;

  /// No description provided for @abhaConsentAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get abhaConsentAccess;

  /// No description provided for @abhaConsentNoDownload.
  ///
  /// In en, this message translates to:
  /// **'View only, no download'**
  String get abhaConsentNoDownload;

  /// No description provided for @abhaConsentCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get abhaConsentCheck;

  /// No description provided for @abhaConsentInRegister.
  ///
  /// In en, this message translates to:
  /// **'National Medical Register, last checked {day}'**
  String abhaConsentInRegister(String day);

  /// No description provided for @abhaConsentInFacilities.
  ///
  /// In en, this message translates to:
  /// **'ABDM Health Facility Registry, last checked {day}'**
  String abhaConsentInFacilities(String day);

  /// No description provided for @abhaConsentYourAddress.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA address'**
  String get abhaConsentYourAddress;

  /// No description provided for @abhaConsentRegistration.
  ///
  /// In en, this message translates to:
  /// **'Medical registration'**
  String get abhaConsentRegistration;

  /// No description provided for @abhaConsentFacilityId.
  ///
  /// In en, this message translates to:
  /// **'HFR facility ID'**
  String get abhaConsentFacilityId;

  /// No description provided for @abhaConsentClaim.
  ///
  /// In en, this message translates to:
  /// **'Claim number'**
  String get abhaConsentClaim;

  /// No description provided for @abhaConsentType.
  ///
  /// In en, this message translates to:
  /// **'Requester type'**
  String get abhaConsentType;

  /// No description provided for @abhaConsentInformationUser.
  ///
  /// In en, this message translates to:
  /// **'Health Information User'**
  String get abhaConsentInformationUser;

  /// No description provided for @abhaConsentManager.
  ///
  /// In en, this message translates to:
  /// **'Managed by'**
  String get abhaConsentManager;

  /// No description provided for @abhaConsentSeeRawRequest.
  ///
  /// In en, this message translates to:
  /// **'See the raw request'**
  String get abhaConsentSeeRawRequest;

  /// No description provided for @abhaConsentSeeRaw.
  ///
  /// In en, this message translates to:
  /// **'See the raw consent'**
  String get abhaConsentSeeRaw;

  /// No description provided for @abhaConsentDeny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get abhaConsentDeny;

  /// No description provided for @abhaConsentApproveFor.
  ///
  /// In en, this message translates to:
  /// **'Approve for {time}'**
  String abhaConsentApproveFor(String time);

  /// No description provided for @abhaConsentSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get abhaConsentSending;

  /// No description provided for @abhaConsentRecallLater.
  ///
  /// In en, this message translates to:
  /// **'If you stop later, what was seen or saved can’t be taken back.'**
  String get abhaConsentRecallLater;

  /// No description provided for @abhaConsentRecall.
  ///
  /// In en, this message translates to:
  /// **'What was seen or saved can’t be taken back.'**
  String get abhaConsentRecall;

  /// No description provided for @abhaConsentPickOne.
  ///
  /// In en, this message translates to:
  /// **'To approve, pick at least one'**
  String get abhaConsentPickOne;

  /// No description provided for @abhaConsentGiven.
  ///
  /// In en, this message translates to:
  /// **'Consent given'**
  String get abhaConsentGiven;

  /// No description provided for @abhaConsentReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get abhaConsentReceipt;

  /// No description provided for @abhaConsentDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied. Nothing was shared'**
  String get abhaConsentDenied;

  /// No description provided for @abhaConsentOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Nothing was changed'**
  String get abhaConsentOffline;

  /// No description provided for @abhaConsentUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. It may have gone through'**
  String get abhaConsentUnsure;

  /// No description provided for @abhaConsentNotDone.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Nothing was changed'**
  String get abhaConsentNotDone;

  /// No description provided for @abhaConsentRequestGone.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available'**
  String get abhaConsentRequestGone;

  /// No description provided for @abhaConsentSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See your consents'**
  String get abhaConsentSeeAll;

  /// No description provided for @abhaConsentWhichDates.
  ///
  /// In en, this message translates to:
  /// **'Records from when?'**
  String get abhaConsentWhichDates;

  /// No description provided for @abhaConsentAsked.
  ///
  /// In en, this message translates to:
  /// **'They asked for {what}.'**
  String abhaConsentAsked(String what);

  /// No description provided for @abhaConsentAskedTime.
  ///
  /// In en, this message translates to:
  /// **'They asked for {time}. It ends by itself.'**
  String abhaConsentAskedTime(String time);

  /// No description provided for @abhaConsentFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get abhaConsentFrom;

  /// No description provided for @abhaConsentTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get abhaConsentTo;

  /// No description provided for @abhaConsentDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get abhaConsentDone;

  /// No description provided for @abhaConsentHowLong.
  ///
  /// In en, this message translates to:
  /// **'Access for how long?'**
  String get abhaConsentHowLong;

  /// No description provided for @abhaConsentUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {day}'**
  String abhaConsentUntil(String day);

  /// No description provided for @abhaConsentOpened.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Opened once, {day}} other{Opened {n} times, last {day}}}'**
  String abhaConsentOpened(int n, String day);

  /// No description provided for @abhaConsentNotOpened.
  ///
  /// In en, this message translates to:
  /// **'Not opened yet'**
  String get abhaConsentNotOpened;

  /// No description provided for @abhaConsentOpenedSome.
  ///
  /// In en, this message translates to:
  /// **'Records opened'**
  String get abhaConsentOpenedSome;

  /// No description provided for @abhaConsentYouGave.
  ///
  /// In en, this message translates to:
  /// **'You gave consent'**
  String get abhaConsentYouGave;

  /// No description provided for @abhaConsentId.
  ///
  /// In en, this message translates to:
  /// **'Consent ID'**
  String get abhaConsentId;

  /// No description provided for @abhaConsentEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get abhaConsentEnds;

  /// No description provided for @abhaConsentSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get abhaConsentSignature;

  /// No description provided for @abhaConsentSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed, HIE-CM'**
  String get abhaConsentSigned;

  /// No description provided for @abhaConsentUnsigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get abhaConsentUnsigned;

  /// No description provided for @abhaConsentStop.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get abhaConsentStop;

  /// No description provided for @abhaConsentStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get abhaConsentStopping;

  /// No description provided for @abhaConsentStopSure.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing?'**
  String get abhaConsentStopSure;

  /// No description provided for @abhaConsentStopsNow.
  ///
  /// In en, this message translates to:
  /// **'This consent ends at once.'**
  String get abhaConsentStopsNow;

  /// No description provided for @abhaConsentKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep sharing'**
  String get abhaConsentKeep;

  /// No description provided for @abhaConsentStopYes.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get abhaConsentStopYes;

  /// No description provided for @abhaConsentSayCloses.
  ///
  /// In en, this message translates to:
  /// **'The way to {who} closes'**
  String abhaConsentSayCloses(String who);

  /// No description provided for @abhaConsentStopped.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped'**
  String get abhaConsentStopped;

  /// No description provided for @abhaConsentStopOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Sharing was not stopped'**
  String get abhaConsentStopOffline;

  /// No description provided for @abhaConsentStopUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Sharing may still be on'**
  String get abhaConsentStopUnsure;

  /// No description provided for @abhaConsentStopFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Sharing goes on'**
  String get abhaConsentStopFailed;

  /// No description provided for @abhaConsentInactive.
  ///
  /// In en, this message translates to:
  /// **'This consent is no longer active'**
  String get abhaConsentInactive;

  /// No description provided for @abhaConsentReportRequest.
  ///
  /// In en, this message translates to:
  /// **'Report this request'**
  String get abhaConsentReportRequest;

  /// No description provided for @abhaConsentReportMisuse.
  ///
  /// In en, this message translates to:
  /// **'Report misuse'**
  String get abhaConsentReportMisuse;

  /// No description provided for @abhaConsentReportOpen.
  ///
  /// In en, this message translates to:
  /// **'We look into it. Nothing is shared until you approve.'**
  String get abhaConsentReportOpen;

  /// No description provided for @abhaConsentReportRuns.
  ///
  /// In en, this message translates to:
  /// **'We look into it. Sharing goes on until you stop it.'**
  String get abhaConsentReportRuns;

  /// No description provided for @abhaConsentReportWhat.
  ///
  /// In en, this message translates to:
  /// **'What looks wrong?'**
  String get abhaConsentReportWhat;

  /// No description provided for @abhaConsentReportHelp.
  ///
  /// In en, this message translates to:
  /// **'You can leave this empty'**
  String get abhaConsentReportHelp;

  /// No description provided for @abhaConsentReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get abhaConsentReportSend;

  /// No description provided for @abhaConsentReported.
  ///
  /// In en, this message translates to:
  /// **'Reported. Your number is {reference}'**
  String abhaConsentReported(String reference);

  /// No description provided for @abhaConsentReportChat.
  ///
  /// In en, this message translates to:
  /// **'Chat with us'**
  String get abhaConsentReportChat;

  /// No description provided for @abhaConsentReportOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. The report was not sent'**
  String get abhaConsentReportOffline;

  /// No description provided for @abhaConsentReportUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. The report may have been sent'**
  String get abhaConsentReportUnsure;

  /// No description provided for @abhaConsentReportFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. The report was not sent'**
  String get abhaConsentReportFailed;

  /// No description provided for @abhaEmergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get abhaEmergencyTitle;

  /// No description provided for @abhaEmergencyClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get abhaEmergencyClosed;

  /// No description provided for @abhaEmergencyClosedSub.
  ///
  /// In en, this message translates to:
  /// **'No doctor or hospital can ask for your records in an emergency.'**
  String get abhaEmergencyClosedSub;

  /// No description provided for @abhaEmergencyOpen.
  ///
  /// In en, this message translates to:
  /// **'Open on request'**
  String get abhaEmergencyOpen;

  /// No description provided for @abhaEmergencyOpenSub.
  ///
  /// In en, this message translates to:
  /// **'Nothing is shared until a verified doctor or hospital asks.'**
  String get abhaEmergencyOpenSub;

  /// No description provided for @abhaEmergencyAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow emergency requests'**
  String get abhaEmergencyAllow;

  /// No description provided for @abhaEmergencyLength.
  ///
  /// In en, this message translates to:
  /// **'{length, select, oneDay{24 hours} sevenDays{7 days} other{Pick a date}}'**
  String abhaEmergencyLength(String length);

  /// No description provided for @abhaEmergencyLasts.
  ///
  /// In en, this message translates to:
  /// **'Each lasts {time}'**
  String abhaEmergencyLasts(String time);

  /// No description provided for @abhaEmergencyUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {when}'**
  String abhaEmergencyUntil(String when);

  /// No description provided for @abhaEmergencyCanRead.
  ///
  /// In en, this message translates to:
  /// **'They can read only'**
  String get abhaEmergencyCanRead;

  /// No description provided for @abhaEmergencyIfAllowed.
  ///
  /// In en, this message translates to:
  /// **'If allowed, they can read only'**
  String get abhaEmergencyIfAllowed;

  /// No description provided for @abhaEmergencyNotThese.
  ///
  /// In en, this message translates to:
  /// **'No reports or prescriptions'**
  String get abhaEmergencyNotThese;

  /// No description provided for @abhaEmergencyTold.
  ///
  /// In en, this message translates to:
  /// **'You are always told, and it is logged.'**
  String get abhaEmergencyTold;

  /// No description provided for @abhaEmergencyAlwaysTold.
  ///
  /// In en, this message translates to:
  /// **'You are always told.'**
  String get abhaEmergencyAlwaysTold;

  /// No description provided for @abhaEmergencyChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get abhaEmergencyChanges;

  /// No description provided for @abhaEmergencyNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes yet'**
  String get abhaEmergencyNoChanges;

  /// No description provided for @abhaEmergencyChange.
  ///
  /// In en, this message translates to:
  /// **'{change, select, turnedOn{Turned on} turnedOff{Turned off} other{Ended by itself}}'**
  String abhaEmergencyChange(String change);

  /// No description provided for @abhaEmergencySayHistory.
  ///
  /// In en, this message translates to:
  /// **'Consent history'**
  String get abhaEmergencySayHistory;

  /// No description provided for @abhaEmergencyAsk.
  ///
  /// In en, this message translates to:
  /// **'Turn on emergency access?'**
  String get abhaEmergencyAsk;

  /// No description provided for @abhaEmergencyEach.
  ///
  /// In en, this message translates to:
  /// **'Each request lasts'**
  String get abhaEmergencyEach;

  /// No description provided for @abhaEmergencyEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get abhaEmergencyEnds;

  /// No description provided for @abhaEmergencyPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and a time'**
  String get abhaEmergencyPick;

  /// No description provided for @abhaEmergencyWhichDay.
  ///
  /// In en, this message translates to:
  /// **'Which day?'**
  String get abhaEmergencyWhichDay;

  /// No description provided for @abhaEmergencyWhichTime.
  ///
  /// In en, this message translates to:
  /// **'What time?'**
  String get abhaEmergencyWhichTime;

  /// No description provided for @abhaEmergencyFuture.
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future.'**
  String get abhaEmergencyFuture;

  /// No description provided for @abhaEmergencyUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock phone and turn on'**
  String get abhaEmergencyUnlock;

  /// No description provided for @abhaEmergencyTurningOn.
  ///
  /// In en, this message translates to:
  /// **'Turning on…'**
  String get abhaEmergencyTurningOn;

  /// No description provided for @abhaEmergencyLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave it off'**
  String get abhaEmergencyLeave;

  /// No description provided for @abhaEmergencyLocked.
  ///
  /// In en, this message translates to:
  /// **'Your phone was not unlocked. Emergency access stays off.'**
  String get abhaEmergencyLocked;

  /// No description provided for @abhaEmergencyOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Emergency access stays off.'**
  String get abhaEmergencyOffline;

  /// No description provided for @abhaEmergencyUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. It may be on, so check the switch.'**
  String get abhaEmergencyUnsure;

  /// No description provided for @abhaEmergencyFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Emergency access stays off.'**
  String get abhaEmergencyFailed;

  /// No description provided for @abhaEmergencyIsOn.
  ///
  /// In en, this message translates to:
  /// **'Emergency access is on'**
  String get abhaEmergencyIsOn;

  /// No description provided for @abhaEmergencyIsOff.
  ///
  /// In en, this message translates to:
  /// **'Emergency access is off'**
  String get abhaEmergencyIsOff;

  /// No description provided for @abhaEmergencyStillOnOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Emergency access is still on'**
  String get abhaEmergencyStillOnOffline;

  /// No description provided for @abhaEmergencyMaybeOn.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Emergency access may still be on'**
  String get abhaEmergencyMaybeOn;

  /// No description provided for @abhaEmergencyStillOn.
  ///
  /// In en, this message translates to:
  /// **'That did not work. Emergency access is still on'**
  String get abhaEmergencyStillOn;

  /// No description provided for @abhaLinkedRecordsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh records'**
  String get abhaLinkedRecordsRefresh;

  /// No description provided for @abhaLinkedRecordsFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching from ABDM…'**
  String get abhaLinkedRecordsFetching;

  /// No description provided for @abhaLinkedRecordsNew.
  ///
  /// In en, this message translates to:
  /// **'New this week'**
  String get abhaLinkedRecordsNew;

  /// No description provided for @abhaLinkedRecordsEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get abhaLinkedRecordsEarlier;

  /// No description provided for @abhaLinkedRecordsAll.
  ///
  /// In en, this message translates to:
  /// **'All records'**
  String get abhaLinkedRecordsAll;

  /// No description provided for @abhaLinkedRecordsVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get abhaLinkedRecordsVisit;

  /// No description provided for @abhaLinkedRecordsFrom.
  ///
  /// In en, this message translates to:
  /// **'Where these come from'**
  String get abhaLinkedRecordsFrom;

  /// No description provided for @abhaLinkedRecordsFromSub.
  ///
  /// In en, this message translates to:
  /// **'Fetched over ABDM. The hospital or lab keeps the original.'**
  String get abhaLinkedRecordsFromSub;

  /// No description provided for @abhaLinkedRecordsLink.
  ///
  /// In en, this message translates to:
  /// **'Link a hospital or lab'**
  String get abhaLinkedRecordsLink;

  /// No description provided for @abhaLinkedRecordsNone.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get abhaLinkedRecordsNone;

  /// No description provided for @abhaLinkedRecordsNoneSub.
  ///
  /// In en, this message translates to:
  /// **'Link a hospital or lab to bring them here.'**
  String get abhaLinkedRecordsNoneSub;

  /// No description provided for @abhaLinkedRecordsDone.
  ///
  /// In en, this message translates to:
  /// **'Your records are up to date'**
  String get abhaLinkedRecordsDone;

  /// No description provided for @abhaLinkedRecordsOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Your saved records are here'**
  String get abhaLinkedRecordsOffline;

  /// No description provided for @abhaLinkedRecordsAbdm.
  ///
  /// In en, this message translates to:
  /// **'ABDM did not answer. Try again later'**
  String get abhaLinkedRecordsAbdm;

  /// No description provided for @abhaLinkedRecordsFacility.
  ///
  /// In en, this message translates to:
  /// **'A hospital or lab did not answer. Try again later'**
  String get abhaLinkedRecordsFacility;

  /// No description provided for @abhaLinkedRecordsNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Link a hospital or lab first'**
  String get abhaLinkedRecordsNotLinked;

  /// No description provided for @abhaLinkedRecordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Linked records'**
  String get abhaLinkedRecordsTitle;

  /// No description provided for @abhaFacilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospitals and labs'**
  String get abhaFacilitiesTitle;

  /// No description provided for @abhaFacilitiesNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing is linked'**
  String get abhaFacilitiesNone;

  /// No description provided for @abhaFacilitiesNoneSub.
  ///
  /// In en, this message translates to:
  /// **'Link one to bring its records here.'**
  String get abhaFacilitiesNoneSub;

  /// No description provided for @abhaFacilitiesSay.
  ///
  /// In en, this message translates to:
  /// **'{records, plural, =1{1 record} other{{records} records}} from {places, plural, =1{1 hospital or lab} other{{places} hospitals and labs}}'**
  String abhaFacilitiesSay(int records, int places);

  /// No description provided for @abhaFacilitiesRecords.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{record} other{records}}'**
  String abhaFacilitiesRecords(int n);

  /// No description provided for @abhaFacilitiesWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for their answer'**
  String get abhaFacilitiesWaiting;

  /// No description provided for @abhaFacilitiesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get abhaFacilitiesUpdated;

  /// No description provided for @abhaFacilitiesNever.
  ///
  /// In en, this message translates to:
  /// **'Nothing sent yet'**
  String get abhaFacilitiesNever;

  /// No description provided for @abhaFacilitiesSee.
  ///
  /// In en, this message translates to:
  /// **'See records'**
  String get abhaFacilitiesSee;

  /// No description provided for @abhaFacilitiesUnlinkSure.
  ///
  /// In en, this message translates to:
  /// **'Unlink {name}?'**
  String abhaFacilitiesUnlinkSure(String name);

  /// No description provided for @abhaFacilitiesStay.
  ///
  /// In en, this message translates to:
  /// **'Records already here stay'**
  String get abhaFacilitiesStay;

  /// No description provided for @abhaFacilitiesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it linked'**
  String get abhaFacilitiesKeep;

  /// No description provided for @abhaFacilitiesUnlinked.
  ///
  /// In en, this message translates to:
  /// **'{name} unlinked'**
  String abhaFacilitiesUnlinked(String name);

  /// No description provided for @abhaFacilitiesAsked.
  ///
  /// In en, this message translates to:
  /// **'Link request sent to {name}'**
  String abhaFacilitiesAsked(String name);

  /// No description provided for @abhaFacilitiesAlready.
  ///
  /// In en, this message translates to:
  /// **'It is linked already'**
  String get abhaFacilitiesAlready;

  /// No description provided for @abhaFacilitiesAddAll.
  ///
  /// In en, this message translates to:
  /// **'Add every place you visit.'**
  String get abhaFacilitiesAddAll;

  /// No description provided for @abhaFacilitiesScan.
  ///
  /// In en, this message translates to:
  /// **'Scan their QR code'**
  String get abhaFacilitiesScan;

  /// No description provided for @abhaFacilitiesNoneNear.
  ///
  /// In en, this message translates to:
  /// **'We found none near you.'**
  String get abhaFacilitiesNoneNear;

  /// No description provided for @abhaFacilitiesLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get abhaFacilitiesLink;

  /// No description provided for @abhaFacilityKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, hospital{Hospital} clinic{Clinic} diagnosticLab{Lab} pharmacy{Pharmacy} other{Government health centre}}'**
  String abhaFacilityKind(String kind);

  /// No description provided for @abhaScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get abhaScanTitle;

  /// No description provided for @abhaScanSub.
  ///
  /// In en, this message translates to:
  /// **'Scan and share'**
  String get abhaScanSub;

  /// No description provided for @abhaScanLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get abhaScanLight;

  /// No description provided for @abhaScanView.
  ///
  /// In en, this message translates to:
  /// **'Camera view'**
  String get abhaScanView;

  /// No description provided for @abhaScanPoint.
  ///
  /// In en, this message translates to:
  /// **'Point at the ABHA QR code'**
  String get abhaScanPoint;

  /// No description provided for @abhaScanWhere.
  ///
  /// In en, this message translates to:
  /// **'At a registration desk, pharmacy or lab'**
  String get abhaScanWhere;

  /// No description provided for @abhaScanNeedsCamera.
  ///
  /// In en, this message translates to:
  /// **'It reads the QR code at the counter.'**
  String get abhaScanNeedsCamera;

  /// No description provided for @abhaScanShowCard.
  ///
  /// In en, this message translates to:
  /// **'Show your card instead'**
  String get abhaScanShowCard;

  /// No description provided for @abhaScanSaySharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing your ABHA profile with {name}'**
  String abhaScanSaySharing(String name);

  /// No description provided for @abhaScanGetting.
  ///
  /// In en, this message translates to:
  /// **'Getting your token'**
  String get abhaScanGetting;

  /// No description provided for @abhaScanOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get abhaScanOffline;

  /// No description provided for @abhaScanNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing was shared.'**
  String get abhaScanNothing;

  /// No description provided for @abhaScanUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came'**
  String get abhaScanUnsure;

  /// No description provided for @abhaScanUnsureSub.
  ///
  /// In en, this message translates to:
  /// **'Your profile may have been shared. You never get two tokens.'**
  String get abhaScanUnsureSub;

  /// No description provided for @abhaScanNotCounter.
  ///
  /// In en, this message translates to:
  /// **'This is not an ABHA counter code'**
  String get abhaScanNotCounter;

  /// No description provided for @abhaScanClosed.
  ///
  /// In en, this message translates to:
  /// **'This counter is closed'**
  String get abhaScanClosed;

  /// No description provided for @abhaScanFailed.
  ///
  /// In en, this message translates to:
  /// **'That did not work'**
  String get abhaScanFailed;

  /// No description provided for @abhaScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get abhaScanAgain;

  /// No description provided for @abhaScanShare.
  ///
  /// In en, this message translates to:
  /// **'Share your ABHA profile?'**
  String get abhaScanShare;

  /// No description provided for @abhaScanWhy.
  ///
  /// In en, this message translates to:
  /// **'To register you for {what}. No medical records.'**
  String abhaScanWhy(String what);

  /// No description provided for @abhaScanYes.
  ///
  /// In en, this message translates to:
  /// **'Share and get a token'**
  String get abhaScanYes;

  /// No description provided for @abhaScanSayBefore.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA profile goes to {name}. Nothing is shared yet'**
  String abhaScanSayBefore(String name);

  /// No description provided for @abhaScanPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, abhaNumber{ABHA number} abhaAddress{ABHA address} gender{Gender} birthDate{Born} mobile{Mobile} other{Name}}'**
  String abhaScanPart(String part);

  /// No description provided for @abhaScanDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get abhaScanDone;

  /// No description provided for @abhaScanSeeRecords.
  ///
  /// In en, this message translates to:
  /// **'See linked records'**
  String get abhaScanSeeRecords;

  /// No description provided for @abhaScanSayToken.
  ///
  /// In en, this message translates to:
  /// **'Your token is {token}, {ahead, plural, =0{you are next} =1{1 person is before you} other{{ahead} people are before you}}'**
  String abhaScanSayToken(String token, int ahead);

  /// No description provided for @abhaScanToken.
  ///
  /// In en, this message translates to:
  /// **'Your token'**
  String get abhaScanToken;

  /// No description provided for @abhaScanGo.
  ///
  /// In en, this message translates to:
  /// **'Go to counter {counter} when it shows'**
  String abhaScanGo(String counter);

  /// No description provided for @abhaScanGoNow.
  ///
  /// In en, this message translates to:
  /// **'You are next at counter {counter}'**
  String abhaScanGoNow(String counter);

  /// No description provided for @abhaScanAhead.
  ///
  /// In en, this message translates to:
  /// **'Before you'**
  String get abhaScanAhead;

  /// No description provided for @abhaScanMinutes.
  ///
  /// In en, this message translates to:
  /// **'About {n} min'**
  String abhaScanMinutes(int n);

  /// No description provided for @abhaScanWait.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get abhaScanWait;

  /// No description provided for @abhaScanLinks.
  ///
  /// In en, this message translates to:
  /// **'Today’s prescription and lab reports will link to your ABHA.'**
  String get abhaScanLinks;

  /// No description provided for @abhaChildUnder.
  ///
  /// In en, this message translates to:
  /// **'Under 18'**
  String get abhaChildUnder;

  /// No description provided for @abhaChildNone.
  ///
  /// In en, this message translates to:
  /// **'No child added yet'**
  String get abhaChildNone;

  /// No description provided for @abhaChildNoneSub.
  ///
  /// In en, this message translates to:
  /// **'Add one with a birth certificate.'**
  String get abhaChildNoneSub;

  /// No description provided for @abhaChildAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get abhaChildAdd;

  /// No description provided for @abhaChildCreate.
  ///
  /// In en, this message translates to:
  /// **'Create ABHA for {name}'**
  String abhaChildCreate(String name);

  /// No description provided for @abhaChildTheirs.
  ///
  /// In en, this message translates to:
  /// **'At 18 the ABHA becomes theirs.'**
  String get abhaChildTheirs;

  /// No description provided for @abhaChildTheirsIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{At 18 the ABHA becomes theirs, in 1 year.} other{At 18 the ABHA becomes theirs, in {n} years.}}'**
  String abhaChildTheirsIn(int n);

  /// No description provided for @abhaChildOnly.
  ///
  /// In en, this message translates to:
  /// **'Only for their verified parent or legal guardian.'**
  String get abhaChildOnly;

  /// No description provided for @abhaChildRelation.
  ///
  /// In en, this message translates to:
  /// **'{relation, select, daughter{Daughter} son{Son} other{Ward}}'**
  String abhaChildRelation(String relation);

  /// No description provided for @abhaChildWho.
  ///
  /// In en, this message translates to:
  /// **'{relation, select, daughter{Daughter} son{Son} other{Ward}}, {age, plural, =0{under 1} other{{age}}}'**
  String abhaChildWho(String relation, int age);

  /// No description provided for @abhaChildState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, checkingPaper{Checking the paper} paperRefused{Paper not accepted} other{}}'**
  String abhaChildState(String state);

  /// No description provided for @abhaChildLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year until 18} other{{n} years until 18}}'**
  String abhaChildLeft(int n);

  /// No description provided for @abhaChildSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. ABDM checks the paper first'**
  String get abhaChildSent;

  /// No description provided for @abhaChildGrown.
  ///
  /// In en, this message translates to:
  /// **'Only for children under 18'**
  String get abhaChildGrown;

  /// No description provided for @abhaChildCheckYou.
  ///
  /// In en, this message translates to:
  /// **'Your own ABHA needs an identity check first'**
  String get abhaChildCheckYou;

  /// No description provided for @abhaChildWrongPaper.
  ///
  /// In en, this message translates to:
  /// **'For a newborn only a birth certificate counts'**
  String get abhaChildWrongPaper;

  /// No description provided for @abhaChildHasOne.
  ///
  /// In en, this message translates to:
  /// **'This child has an ABHA already'**
  String get abhaChildHasOne;

  /// No description provided for @abhaChildPapers.
  ///
  /// In en, this message translates to:
  /// **'You need one of these papers'**
  String get abhaChildPapers;

  /// No description provided for @abhaChildCertificate.
  ///
  /// In en, this message translates to:
  /// **'Birth certificate'**
  String get abhaChildCertificate;

  /// No description provided for @abhaChildCertificateSub.
  ///
  /// In en, this message translates to:
  /// **'It has to name you'**
  String get abhaChildCertificateSub;

  /// No description provided for @abhaChildCourt.
  ///
  /// In en, this message translates to:
  /// **'Court order'**
  String get abhaChildCourt;

  /// No description provided for @abhaChildCourtSub.
  ///
  /// In en, this message translates to:
  /// **'Not for a newborn'**
  String get abhaChildCourtSub;

  /// No description provided for @abhaChildAdults.
  ///
  /// In en, this message translates to:
  /// **'Adults create their own ABHA and can share records with you.'**
  String get abhaChildAdults;

  /// No description provided for @abhaChildNext.
  ///
  /// In en, this message translates to:
  /// **'Next, the paper'**
  String get abhaChildNext;

  /// No description provided for @abhaChildName.
  ///
  /// In en, this message translates to:
  /// **'Name on the birth certificate'**
  String get abhaChildName;

  /// No description provided for @abhaChildNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the name'**
  String get abhaChildNameMissing;

  /// No description provided for @abhaChildYour.
  ///
  /// In en, this message translates to:
  /// **'This child is your'**
  String get abhaChildYour;

  /// No description provided for @abhaChildMissing.
  ///
  /// In en, this message translates to:
  /// **'Fill in the birth date and both choices.'**
  String get abhaChildMissing;

  /// No description provided for @briefTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning brief'**
  String get briefTitle;

  /// No description provided for @briefGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get briefGoodMorning;

  /// No description provided for @briefSlept.
  ///
  /// In en, this message translates to:
  /// **'slept'**
  String get briefSlept;

  /// No description provided for @briefSaySlept.
  ///
  /// In en, this message translates to:
  /// **'You slept {time}. No goal set'**
  String briefSaySlept(String time);

  /// No description provided for @briefSaySleptOf.
  ///
  /// In en, this message translates to:
  /// **'You slept {time}, your goal is {goal}'**
  String briefSaySleptOf(String time, String goal);

  /// No description provided for @briefMore.
  ///
  /// In en, this message translates to:
  /// **'{n} more'**
  String briefMore(int n);

  /// No description provided for @briefMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n} medicines'**
  String briefMedicines(int n);

  /// No description provided for @briefNotMarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get briefNotMarked;

  /// No description provided for @briefMessages.
  ///
  /// In en, this message translates to:
  /// **'{n} new messages'**
  String briefMessages(int n);

  /// No description provided for @briefDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day late} other{{n} days late}}'**
  String briefDaysLate(int n);

  /// No description provided for @briefMonthsLate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month late} other{{n} months late}}'**
  String briefMonthsLate(int n);

  /// No description provided for @briefStudy.
  ///
  /// In en, this message translates to:
  /// **'1 new study'**
  String get briefStudy;

  /// No description provided for @briefNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing due this morning'**
  String get briefNothing;

  /// No description provided for @briefCut.
  ///
  /// In en, this message translates to:
  /// **'Medicines and messages missing'**
  String get briefCut;

  /// No description provided for @briefQuestions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 quick question} other{{n} quick questions}}'**
  String briefQuestions(int n);

  /// No description provided for @briefChange.
  ///
  /// In en, this message translates to:
  /// **'Change your answers'**
  String get briefChange;

  /// No description provided for @briefAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick questions'**
  String get briefAskTitle;

  /// No description provided for @briefQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {all}'**
  String briefQuestionOf(int n, int all);

  /// No description provided for @briefAsk.
  ///
  /// In en, this message translates to:
  /// **'{id, select, sleepSaid{How did you sleep?} energy{How is your energy?} mood{How is your mood?} stress{Do you feel stressed?} appetite{How is your appetite?} pain{Any pain?} dizzy{Any dizziness?} headache{Any headache?} other{How are you?}}'**
  String briefAsk(String id);

  /// No description provided for @briefNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get briefNext;

  /// No description provided for @briefSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get briefSave;

  /// No description provided for @briefSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get briefSkip;

  /// No description provided for @briefSaved.
  ///
  /// In en, this message translates to:
  /// **'Answers saved on this phone'**
  String get briefSaved;

  /// No description provided for @briefNoneSaved.
  ///
  /// In en, this message translates to:
  /// **'No answer saved'**
  String get briefNoneSaved;

  /// No description provided for @briefNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions chosen'**
  String get briefNoQuestions;

  /// No description provided for @briefPlan.
  ///
  /// In en, this message translates to:
  /// **'What to track'**
  String get briefPlan;

  /// No description provided for @briefToMeasure.
  ///
  /// In en, this message translates to:
  /// **'{n} to measure'**
  String briefToMeasure(int n);

  /// No description provided for @briefNoMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages missing'**
  String get briefNoMessages;

  /// No description provided for @clinicCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Code from your clinic'**
  String get clinicCodeTitle;

  /// No description provided for @clinicFromClinic.
  ///
  /// In en, this message translates to:
  /// **'Bring your prescription here'**
  String get clinicFromClinic;

  /// No description provided for @clinicWhere.
  ///
  /// In en, this message translates to:
  /// **'The code is on your paper, or on the screen at the clinic.'**
  String get clinicWhere;

  /// No description provided for @clinicScan.
  ///
  /// In en, this message translates to:
  /// **'Scan the code'**
  String get clinicScan;

  /// No description provided for @clinicTypeIt.
  ///
  /// In en, this message translates to:
  /// **'Or type it'**
  String get clinicTypeIt;

  /// No description provided for @clinicGoOn.
  ///
  /// In en, this message translates to:
  /// **'Go on'**
  String get clinicGoOn;

  /// No description provided for @clinicNoCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera. You can type the code.'**
  String get clinicNoCamera;

  /// No description provided for @clinicOtherCode.
  ///
  /// In en, this message translates to:
  /// **'This is not the code of a clinic.'**
  String get clinicOtherCode;

  /// No description provided for @clinicVisitOf.
  ///
  /// In en, this message translates to:
  /// **'Your visit of {day}'**
  String clinicVisitOf(Object day);

  /// No description provided for @clinicFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get clinicFor;

  /// No description provided for @clinicPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get clinicPrescription;

  /// No description provided for @clinicTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get clinicTests;

  /// No description provided for @clinicNextVisit.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get clinicNextVisit;

  /// No description provided for @clinicSees.
  ///
  /// In en, this message translates to:
  /// **'The clinic sees that you have it.'**
  String get clinicSees;

  /// No description provided for @clinicTake.
  ///
  /// In en, this message translates to:
  /// **'Put it into my records'**
  String get clinicTake;

  /// No description provided for @clinicTaking.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get clinicTaking;

  /// No description provided for @clinicTaken.
  ///
  /// In en, this message translates to:
  /// **'It is in your records now'**
  String get clinicTaken;

  /// No description provided for @clinicNotYours.
  ///
  /// In en, this message translates to:
  /// **'This code is for somebody else'**
  String get clinicNotYours;

  /// No description provided for @clinicNotYoursWhy.
  ///
  /// In en, this message translates to:
  /// **'Name or year of birth differ from yours. Ask the clinic to check.'**
  String get clinicNotYoursWhy;

  /// No description provided for @clinicCodeOver.
  ///
  /// In en, this message translates to:
  /// **'This code does not work'**
  String get clinicCodeOver;

  /// No description provided for @clinicCodeOverWhy.
  ///
  /// In en, this message translates to:
  /// **'It was used, is too old, or has a typing mistake. The clinic can make a new one.'**
  String get clinicCodeOverWhy;

  /// No description provided for @clinicTryOther.
  ///
  /// In en, this message translates to:
  /// **'Try another code'**
  String get clinicTryOther;

  /// No description provided for @doctorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get doctorsTitle;

  /// No description provided for @doctorsYourVisits.
  ///
  /// In en, this message translates to:
  /// **'Your appointments'**
  String get doctorsYourVisits;

  /// No description provided for @doctorsSearch.
  ///
  /// In en, this message translates to:
  /// **'Doctor or condition'**
  String get doctorsSearch;

  /// No description provided for @doctorsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get doctorsAll;

  /// No description provided for @doctorsAllSpecialities.
  ///
  /// In en, this message translates to:
  /// **'All specialities'**
  String get doctorsAllSpecialities;

  /// No description provided for @doctorsSayBoth.
  ///
  /// In en, this message translates to:
  /// **'{word}, {name}'**
  String doctorsSayBoth(String word, String name);

  /// No description provided for @doctorsSoonest.
  ///
  /// In en, this message translates to:
  /// **'Available soonest'**
  String get doctorsSoonest;

  /// No description provided for @doctorsAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String doctorsAllOf(int n);

  /// No description provided for @doctorsSayAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {n} doctors'**
  String doctorsSayAllOf(int n);

  /// No description provided for @doctorsNoneSoon.
  ///
  /// In en, this message translates to:
  /// **'No one is available this week'**
  String get doctorsNoneSoon;

  /// No description provided for @doctorsFromRecords.
  ///
  /// In en, this message translates to:
  /// **'From your records'**
  String get doctorsFromRecords;

  /// No description provided for @doctorsTestDue.
  ///
  /// In en, this message translates to:
  /// **'{what} is due'**
  String doctorsTestDue(String what);

  /// No description provided for @doctorsFollowUpDue.
  ///
  /// In en, this message translates to:
  /// **'{what} follow-up due'**
  String doctorsFollowUpDue(String what);

  /// No description provided for @doctorsSaySuggestion.
  ///
  /// In en, this message translates to:
  /// **'{why}. See doctors: {speciality}'**
  String doctorsSaySuggestion(String why, String speciality);

  /// No description provided for @doctorsSayRing.
  ///
  /// In en, this message translates to:
  /// **'{name}, {speciality}, {fee}, {when}'**
  String doctorsSayRing(String name, String speciality, String fee, String when);

  /// No description provided for @doctorsNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No open times'**
  String get doctorsNoTimes;

  /// No description provided for @doctorsYearsWork.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year} other{{n} years}}'**
  String doctorsYearsWork(int n);

  /// No description provided for @doctorsAllDoctors.
  ///
  /// In en, this message translates to:
  /// **'All doctors'**
  String get doctorsAllDoctors;

  /// No description provided for @doctorsFound.
  ///
  /// In en, this message translates to:
  /// **'{n} found'**
  String doctorsFound(int n);

  /// No description provided for @doctorsFoundWith.
  ///
  /// In en, this message translates to:
  /// **'{n} found, {filters}'**
  String doctorsFoundWith(int n, String filters);

  /// No description provided for @doctorsFilterCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 filter} other{{n} filters}}'**
  String doctorsFilterCount(int n);

  /// No description provided for @doctorsFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get doctorsFilters;

  /// No description provided for @doctorsFiltersOn.
  ///
  /// In en, this message translates to:
  /// **'Filters, {n} on'**
  String doctorsFiltersOn(int n);

  /// No description provided for @doctorsSort.
  ///
  /// In en, this message translates to:
  /// **'{by, select, bestMatch{Best match} soonestFree{Available soonest} nearest{Nearest} lowestFee{Low fee} mostExperience{Experience} other{{by}}}'**
  String doctorsSort(String by);

  /// No description provided for @doctorsSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get doctorsSortBy;

  /// No description provided for @doctorsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get doctorsNoMatch;

  /// No description provided for @doctorsNoMatchWhy.
  ///
  /// In en, this message translates to:
  /// **'Try a higher fee or fewer filters.'**
  String get doctorsNoMatchWhy;

  /// No description provided for @doctorsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get doctorsClearFilters;

  /// No description provided for @doctorsLastResults.
  ///
  /// In en, this message translates to:
  /// **'Not loaded. Your last results, without the new filters'**
  String get doctorsLastResults;

  /// No description provided for @doctorsFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding doctors…'**
  String get doctorsFinding;

  /// No description provided for @doctorsMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get doctorsMore;

  /// No description provided for @doctorsNoHome.
  ///
  /// In en, this message translates to:
  /// **'Where do you live?'**
  String get doctorsNoHome;

  /// No description provided for @doctorsNoHomeWhy.
  ///
  /// In en, this message translates to:
  /// **'Add your home address to see who is near.'**
  String get doctorsNoHomeWhy;

  /// No description provided for @doctorsOpenDetails.
  ///
  /// In en, this message translates to:
  /// **'Add address'**
  String get doctorsOpenDetails;

  /// No description provided for @doctorsWay.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, any{Any} video{Video} voice{Voice} inPerson{In person} other{{kind}}}'**
  String doctorsWay(String kind);

  /// No description provided for @doctorsSayWay.
  ///
  /// In en, this message translates to:
  /// **'{way} visit'**
  String doctorsSayWay(String way);

  /// No description provided for @doctorsFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get doctorsFee;

  /// No description provided for @doctorsUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String doctorsUpTo(String amount);

  /// No description provided for @doctorsAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get doctorsAny;

  /// No description provided for @doctorsAvailableToday.
  ///
  /// In en, this message translates to:
  /// **'Available today'**
  String get doctorsAvailableToday;

  /// No description provided for @doctorsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get doctorsToday;

  /// No description provided for @doctorsVerifiedOnly.
  ///
  /// In en, this message translates to:
  /// **'Verified only'**
  String get doctorsVerifiedOnly;

  /// No description provided for @doctorsSayVerifiedOnly.
  ///
  /// In en, this message translates to:
  /// **'Verified only, found in the register of their council'**
  String get doctorsSayVerifiedOnly;

  /// No description provided for @doctorsMoreFilters.
  ///
  /// In en, this message translates to:
  /// **'More filters'**
  String get doctorsMoreFilters;

  /// No description provided for @doctorsMoreFiltersOn.
  ///
  /// In en, this message translates to:
  /// **'More filters, {n} on'**
  String doctorsMoreFiltersOn(int n);

  /// No description provided for @doctorsExperience.
  ///
  /// In en, this message translates to:
  /// **'Experience'**
  String get doctorsExperience;

  /// No description provided for @doctorsYearsOrMore.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year or more} other{{n} years or more}}'**
  String doctorsYearsOrMore(int n);

  /// No description provided for @doctorsGender.
  ///
  /// In en, this message translates to:
  /// **'{who, select, any{Anyone} female{Women} male{Men} other{{who}}}'**
  String doctorsGender(String who);

  /// No description provided for @doctorsSayGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get doctorsSayGender;

  /// No description provided for @doctorsQualification.
  ///
  /// In en, this message translates to:
  /// **'Qualification'**
  String get doctorsQualification;

  /// No description provided for @doctorsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get doctorsLanguage;

  /// No description provided for @doctorsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get doctorsClear;

  /// No description provided for @doctorsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get doctorsShow;

  /// No description provided for @doctorsShowCount.
  ///
  /// In en, this message translates to:
  /// **'Show {n}'**
  String doctorsShowCount(int n);

  /// No description provided for @doctorsSpecialities.
  ///
  /// In en, this message translates to:
  /// **'Specialities'**
  String get doctorsSpecialities;

  /// No description provided for @doctorsSearchSpecialities.
  ///
  /// In en, this message translates to:
  /// **'Search {n} specialities'**
  String doctorsSearchSpecialities(int n);

  /// No description provided for @doctorsSearchMore.
  ///
  /// In en, this message translates to:
  /// **'doctor specialist problem disease'**
  String get doctorsSearchMore;

  /// No description provided for @doctorsMostBooked.
  ///
  /// In en, this message translates to:
  /// **'Most booked'**
  String get doctorsMostBooked;

  /// No description provided for @doctorsOthers.
  ///
  /// In en, this message translates to:
  /// **'All others'**
  String get doctorsOthers;

  /// No description provided for @doctorsNotDoctor.
  ///
  /// In en, this message translates to:
  /// **'Not a doctor'**
  String get doctorsNotDoctor;

  /// No description provided for @doctorsEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency, SOS'**
  String get doctorsEmergency;

  /// No description provided for @doctorsNoSpeciality.
  ///
  /// In en, this message translates to:
  /// **'No speciality matches'**
  String get doctorsNoSpeciality;

  /// No description provided for @doctorsNoSpecialityWhy.
  ///
  /// In en, this message translates to:
  /// **'Try a part of the body, such as skin.'**
  String get doctorsNoSpecialityWhy;

  /// No description provided for @doctorsSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all doctors'**
  String get doctorsSearchAll;

  /// No description provided for @doctorsAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'{n} available today'**
  String doctorsAvailableCount(int n);

  /// No description provided for @doctorsNoneToday.
  ///
  /// In en, this message translates to:
  /// **'No one is available today'**
  String get doctorsNoneToday;

  /// No description provided for @doctorsNoneTodayWhy.
  ///
  /// In en, this message translates to:
  /// **'You can still book a time later.'**
  String get doctorsNoneTodayWhy;

  /// No description provided for @doctorsShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all {n}'**
  String doctorsShowAll(int n);

  /// No description provided for @doctorsSave.
  ///
  /// In en, this message translates to:
  /// **'Save this doctor'**
  String get doctorsSave;

  /// No description provided for @doctorsUnsave.
  ///
  /// In en, this message translates to:
  /// **'Saved. Tap to remove'**
  String get doctorsUnsave;

  /// No description provided for @doctorsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get doctorsSaved;

  /// No description provided for @doctorsRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from saved'**
  String get doctorsRemoved;

  /// No description provided for @doctorsInClinic.
  ///
  /// In en, this message translates to:
  /// **'In clinic'**
  String get doctorsInClinic;

  /// No description provided for @doctorsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes'**
  String doctorsMinutes(int n);

  /// No description provided for @doctorsRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered, {number}'**
  String doctorsRegistered(String number);

  /// No description provided for @doctorsChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {day}'**
  String doctorsChecked(String day);

  /// No description provided for @doctorsNotVerifiedWhy.
  ///
  /// In en, this message translates to:
  /// **'Booking opens once their council confirms them.'**
  String get doctorsNotVerifiedWhy;

  /// No description provided for @doctorsAbout.
  ///
  /// In en, this message translates to:
  /// **'About and training'**
  String get doctorsAbout;

  /// No description provided for @doctorsDegree.
  ///
  /// In en, this message translates to:
  /// **'Degree'**
  String get doctorsDegree;

  /// No description provided for @doctorsCollege.
  ///
  /// In en, this message translates to:
  /// **'College'**
  String get doctorsCollege;

  /// No description provided for @doctorsCouncil.
  ///
  /// In en, this message translates to:
  /// **'Council'**
  String get doctorsCouncil;

  /// No description provided for @doctorsHpr.
  ///
  /// In en, this message translates to:
  /// **'HPR ID'**
  String get doctorsHpr;

  /// No description provided for @doctorsFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get doctorsFocus;

  /// No description provided for @doctorsSpeaks.
  ///
  /// In en, this message translates to:
  /// **'Speaks'**
  String get doctorsSpeaks;

  /// No description provided for @doctorsBook.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get doctorsBook;

  /// No description provided for @doctorsNotOpen.
  ///
  /// In en, this message translates to:
  /// **'Not open for booking'**
  String get doctorsNotOpen;

  /// No description provided for @doctorsMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String doctorsMessage(String name);

  /// No description provided for @doctorsMain.
  ///
  /// In en, this message translates to:
  /// **'My doctor'**
  String get doctorsMain;

  /// No description provided for @doctorsMainNow.
  ///
  /// In en, this message translates to:
  /// **'Your doctor now'**
  String get doctorsMainNow;

  /// No description provided for @doctorsMainWhy.
  ///
  /// In en, this message translates to:
  /// **'First when you book or share records.'**
  String get doctorsMainWhy;

  /// No description provided for @doctorsMainSearch.
  ///
  /// In en, this message translates to:
  /// **'Name or speciality'**
  String get doctorsMainSearch;

  /// No description provided for @doctorsPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a doctor first'**
  String get doctorsPickFirst;

  /// No description provided for @doctorsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose {name}'**
  String doctorsChoose(String name);

  /// No description provided for @doctorsChosen.
  ///
  /// In en, this message translates to:
  /// **'{name} is your doctor now. Nothing was shared'**
  String doctorsChosen(Object name);

  /// No description provided for @doctorsShorter.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter name.'**
  String get doctorsShorter;

  /// No description provided for @doctorsClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get doctorsClearSearch;

  /// No description provided for @doctorsReplyBy.
  ///
  /// In en, this message translates to:
  /// **'Aims to reply by {when}'**
  String doctorsReplyBy(String when);

  /// No description provided for @doctorsReplyTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Aims to reply tomorrow, {time}'**
  String doctorsReplyTomorrow(String time);

  /// No description provided for @doctorsAnswers.
  ///
  /// In en, this message translates to:
  /// **'Replies {days}, {from} to {to}.'**
  String doctorsAnswers(String days, String from, String to);

  /// No description provided for @doctorsEveryDay.
  ///
  /// In en, this message translates to:
  /// **'every day'**
  String get doctorsEveryDay;

  /// No description provided for @doctorsDaysTo.
  ///
  /// In en, this message translates to:
  /// **'{first} to {last}'**
  String doctorsDaysTo(String first, String last);

  /// No description provided for @doctorsUrgent.
  ///
  /// In en, this message translates to:
  /// **'Book an urgent video'**
  String get doctorsUrgent;

  /// No description provided for @doctorsBookVideo.
  ///
  /// In en, this message translates to:
  /// **'Book a video visit'**
  String get doctorsBookVideo;

  /// No description provided for @doctorsBackToCall.
  ///
  /// In en, this message translates to:
  /// **'Back to the call'**
  String get doctorsBackToCall;

  /// No description provided for @doctorsNoMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get doctorsNoMessages;

  /// No description provided for @doctorsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get doctorsYou;

  /// No description provided for @doctorsSending.
  ///
  /// In en, this message translates to:
  /// **'sending…'**
  String get doctorsSending;

  /// No description provided for @doctorsSent.
  ///
  /// In en, this message translates to:
  /// **'sent'**
  String get doctorsSent;

  /// No description provided for @doctorsRead.
  ///
  /// In en, this message translates to:
  /// **'read'**
  String get doctorsRead;

  /// No description provided for @doctorsNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get doctorsNotSent;

  /// No description provided for @doctorsNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed as sent'**
  String get doctorsNotConfirmed;

  /// No description provided for @doctorsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get doctorsRemove;

  /// No description provided for @doctorsStillOffline.
  ///
  /// In en, this message translates to:
  /// **'Still offline. Your message is kept here'**
  String get doctorsStillOffline;

  /// No description provided for @doctorsDoNotWait.
  ///
  /// In en, this message translates to:
  /// **'Chest pain, breathless, heavy bleeding? Do not wait.'**
  String get doctorsDoNotWait;

  /// No description provided for @doctorsOpenSos.
  ///
  /// In en, this message translates to:
  /// **'Open SOS'**
  String get doctorsOpenSos;

  /// No description provided for @doctorsYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get doctorsYourMessage;

  /// No description provided for @doctorsSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get doctorsSend;

  /// No description provided for @doctorsAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add a photo, record or PDF'**
  String get doctorsAddFile;

  /// No description provided for @doctorsSendFile.
  ///
  /// In en, this message translates to:
  /// **'Send a file'**
  String get doctorsSendFile;

  /// No description provided for @doctorsSendFileWhy.
  ///
  /// In en, this message translates to:
  /// **'A photo or PDF goes to {name} at once. Nothing else is shared.'**
  String doctorsSendFileWhy(String name);

  /// No description provided for @doctorsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get doctorsPhoto;

  /// No description provided for @doctorsRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get doctorsRecord;

  /// No description provided for @doctorsPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get doctorsPdf;

  /// No description provided for @doctorsSayPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo, JPG or PNG, up to {size}'**
  String doctorsSayPhoto(String size);

  /// No description provided for @doctorsSayPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF, up to {pages} pages and {size}'**
  String doctorsSayPdf(int pages, String size);

  /// No description provided for @doctorsViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get doctorsViewOnly;

  /// No description provided for @doctorsTooBig.
  ///
  /// In en, this message translates to:
  /// **'Too big. The limit is {size}.'**
  String doctorsTooBig(String size);

  /// No description provided for @doctorsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Too long. The limit is {pages} pages.'**
  String doctorsTooLong(int pages);

  /// No description provided for @doctorsWrongType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG or PDF.'**
  String get doctorsWrongType;

  /// No description provided for @doctorsSendRecordWhy.
  ///
  /// In en, this message translates to:
  /// **'{name} can look at it, not download it.'**
  String doctorsSendRecordWhy(String name);

  /// No description provided for @doctorsOpenFor.
  ///
  /// In en, this message translates to:
  /// **'Open for'**
  String get doctorsOpenFor;

  /// No description provided for @doctorsHours.
  ///
  /// In en, this message translates to:
  /// **'{n} hours'**
  String doctorsHours(int n);

  /// No description provided for @doctorsDaysOpen.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String doctorsDaysOpen(int n);

  /// No description provided for @doctorsOpenUntil.
  ///
  /// In en, this message translates to:
  /// **'Open until {when}. You can\'\'t end it earlier.'**
  String doctorsOpenUntil(String when);

  /// No description provided for @doctorsSendThis.
  ///
  /// In en, this message translates to:
  /// **'Send {title}'**
  String doctorsSendThis(String title);

  /// No description provided for @doctorsSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {name}'**
  String doctorsSendTo(String name);

  /// No description provided for @doctorsSayWayTo.
  ///
  /// In en, this message translates to:
  /// **'{title} goes from you to {name}. Nothing is sent yet.'**
  String doctorsSayWayTo(String title, String name);

  /// No description provided for @doctorsPickRecord.
  ///
  /// In en, this message translates to:
  /// **'Pick a record'**
  String get doctorsPickRecord;

  /// No description provided for @doctorsNoRecords.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get doctorsNoRecords;

  /// No description provided for @doctorsRecordOver.
  ///
  /// In en, this message translates to:
  /// **'No longer open'**
  String get doctorsRecordOver;

  /// No description provided for @doctorsNoChatWhy.
  ///
  /// In en, this message translates to:
  /// **'You can write once their council confirms them.'**
  String get doctorsNoChatWhy;

  /// No description provided for @doctorsRecordOpen.
  ///
  /// In en, this message translates to:
  /// **'View only until {when}'**
  String doctorsRecordOpen(String when);

  /// No description provided for @doctorsWeekday.
  ///
  /// In en, this message translates to:
  /// **'{day, select, monday{Mon} tuesday{Tue} wednesday{Wed} thursday{Thu} friday{Fri} saturday{Sat} sunday{Sun} other{{day}}}'**
  String doctorsWeekday(String day);

  /// No description provided for @doctorsLanguageName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, en{English} hi{Hindi} kn{Kannada} ta{Tamil} te{Telugu} gu{Gujarati} ml{Malayalam} mr{Marathi} bn{Bengali} pa{Punjabi} ur{Urdu} or{Odia} as{Assamese} other{{code}}}'**
  String doctorsLanguageName(String code);

  /// No description provided for @doctorsYearsWorking.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Year of work} other{Years of work}}'**
  String doctorsYearsWorking(num n);

  /// No description provided for @doctorsFromHome.
  ///
  /// In en, this message translates to:
  /// **'From home'**
  String get doctorsFromHome;

  /// No description provided for @doctorsCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get doctorsCity;

  /// No description provided for @doctorsAllCities.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get doctorsAllCities;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get emergencyTitle;

  /// No description provided for @emergencyPast.
  ///
  /// In en, this message translates to:
  /// **'Past requests'**
  String get emergencyPast;

  /// No description provided for @emergencyHold.
  ///
  /// In en, this message translates to:
  /// **'Hold 3 seconds'**
  String get emergencyHold;

  /// No description provided for @emergencyLetGo.
  ///
  /// In en, this message translates to:
  /// **'Let go to cancel'**
  String get emergencyLetGo;

  /// No description provided for @emergencySaySos.
  ///
  /// In en, this message translates to:
  /// **'SOS, hold 3 seconds. Ask for emergency help'**
  String get emergencySaySos;

  /// No description provided for @emergencyNotHelp.
  ///
  /// In en, this message translates to:
  /// **'No help is confirmed until a service answers.'**
  String get emergencyNotHelp;

  /// No description provided for @emergencyOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline, an SOS cannot be sent.'**
  String get emergencyOffline;

  /// No description provided for @emergencyCallAndSay.
  ///
  /// In en, this message translates to:
  /// **'Call 112 and say where you are.'**
  String get emergencyCallAndSay;

  /// No description provided for @emergencyCall112.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get emergencyCall112;

  /// No description provided for @emergencyMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Medical ID'**
  String get emergencyMedicalId;

  /// No description provided for @emergencySayMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Medical ID, blood group {blood}, {n, plural, =0{no allergies recorded} =1{1 allergy} other{{n} allergies}}'**
  String emergencySayMedicalId(String blood, int n);

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get emergencyContacts;

  /// No description provided for @emergencySaved.
  ///
  /// In en, this message translates to:
  /// **'{n} saved'**
  String emergencySaved(int n);

  /// No description provided for @emergencyLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get emergencyLocation;

  /// No description provided for @emergencyPlace.
  ///
  /// In en, this message translates to:
  /// **'{place, select, on{On} notChecked{Not checked} offInPrivacy{Off in Privacy} refused{Blocked} other{Not checked}}'**
  String emergencyPlace(String place);

  /// No description provided for @emergencyPlaceNotSent.
  ///
  /// In en, this message translates to:
  /// **'{state}, not sent'**
  String emergencyPlaceNotSent(String state);

  /// No description provided for @emergencyPlaceKey.
  ///
  /// In en, this message translates to:
  /// **'{place, select, on{On, share now} notChecked{Not checked} offInPrivacy{Off in Privacy} refused{Blocked, not sent} other{Not checked}}'**
  String emergencyPlaceKey(String place);

  /// No description provided for @emergencySharedUntil.
  ///
  /// In en, this message translates to:
  /// **'Shared until {time}'**
  String emergencySharedUntil(String time);

  /// No description provided for @emergencyNumbers.
  ///
  /// In en, this message translates to:
  /// **'Ambulance 108, patient transport 102.'**
  String get emergencyNumbers;

  /// No description provided for @emergencyDemo.
  ///
  /// In en, this message translates to:
  /// **'This demo sends nothing.'**
  String get emergencyDemo;

  /// No description provided for @emergencyOpenFrom.
  ///
  /// In en, this message translates to:
  /// **'Your SOS from {time} is open'**
  String emergencyOpenFrom(String time);

  /// No description provided for @emergencyFailedFrom.
  ///
  /// In en, this message translates to:
  /// **'Your SOS from {time} was not sent'**
  String emergencyFailedFrom(String time);

  /// No description provided for @emergencyShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get emergencyShow;

  /// No description provided for @emergencyShowIt.
  ///
  /// In en, this message translates to:
  /// **'Show it'**
  String get emergencyShowIt;

  /// No description provided for @emergencyAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for emergency help?'**
  String get emergencyAskTitle;

  /// No description provided for @emergencyAskSub.
  ///
  /// In en, this message translates to:
  /// **'No help is confirmed until a service answers. Call 112 if you need it now.'**
  String get emergencyAskSub;

  /// No description provided for @emergencySend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get emergencySend;

  /// No description provided for @emergencyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get emergencyYou;

  /// No description provided for @emergencyService.
  ///
  /// In en, this message translates to:
  /// **'Emergency service'**
  String get emergencyService;

  /// No description provided for @emergencySayNothingSent.
  ///
  /// In en, this message translates to:
  /// **'From you to the emergency service. Nothing is sent yet'**
  String get emergencySayNothingSent;

  /// No description provided for @emergencyStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Your SOS is still open'**
  String get emergencyStillOpen;

  /// No description provided for @emergencyStillOpenSub.
  ///
  /// In en, this message translates to:
  /// **'It started {time}. A new one does not close it.'**
  String emergencyStillOpenSub(String time);

  /// No description provided for @emergencyAnother.
  ///
  /// In en, this message translates to:
  /// **'Send a new one'**
  String get emergencyAnother;

  /// No description provided for @emergencyYours.
  ///
  /// In en, this message translates to:
  /// **'Your SOS'**
  String get emergencyYours;

  /// No description provided for @emergencyPhase.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, sending{Sending your request} waiting{No answer yet} answered{A service answered} notSent{Request not sent} offline{Request not sent} unsure{No reply came} other{This request is over}}'**
  String emergencyPhase(String phase);

  /// No description provided for @emergencyPhaseSub.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, sending{Nothing is confirmed.} waiting{No help is confirmed.} answered{Nobody is confirmed to have left for you.} notSent{Nobody is on the way.} offline{You are offline. Nobody is on the way.} unsure{We do not know if it was sent.} other{You find it in Past requests.}}'**
  String emergencyPhaseSub(String phase);

  /// No description provided for @emergencyDoNotWait.
  ///
  /// In en, this message translates to:
  /// **'{where, select, known{Do not wait, call 112.} other{Do not wait, call 112 and say where you are.}}'**
  String emergencyDoNotWait(String where);

  /// No description provided for @emergencyJustCall.
  ///
  /// In en, this message translates to:
  /// **'{where, select, known{Call 112.} other{Call 112 and say where you are.}}'**
  String emergencyJustCall(String where);

  /// No description provided for @emergencyTheirEstimate.
  ///
  /// In en, this message translates to:
  /// **'Their estimate, not live. Nobody is confirmed to have left.'**
  String get emergencyTheirEstimate;

  /// No description provided for @emergencyTheyLackIt.
  ///
  /// In en, this message translates to:
  /// **'They do not have your location, so call 112 and say where you are.'**
  String get emergencyTheyLackIt;

  /// No description provided for @emergencyWaiting.
  ///
  /// In en, this message translates to:
  /// **'waiting'**
  String get emergencyWaiting;

  /// No description provided for @emergencySayWaiting.
  ///
  /// In en, this message translates to:
  /// **'Sent, waiting for an answer'**
  String get emergencySayWaiting;

  /// No description provided for @emergencyTheySay.
  ///
  /// In en, this message translates to:
  /// **'min, they say'**
  String get emergencyTheySay;

  /// No description provided for @emergencySayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{They say 1 minute} other{They say {n} minutes}}'**
  String emergencySayMinutes(int n);

  /// No description provided for @emergencyNoCrew.
  ///
  /// In en, this message translates to:
  /// **'No crew yet'**
  String get emergencyNoCrew;

  /// No description provided for @emergencyNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get emergencyNotConfirmed;

  /// No description provided for @emergencySayTold.
  ///
  /// In en, this message translates to:
  /// **'Your {who}, {told}'**
  String emergencySayTold(String who, String told);

  /// No description provided for @emergencyReached.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} reached'**
  String emergencyReached(int n, int all);

  /// No description provided for @emergencyMayBeOld.
  ///
  /// In en, this message translates to:
  /// **'Offline, this may be old'**
  String get emergencyMayBeOld;

  /// No description provided for @emergencyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get emergencyCancel;

  /// No description provided for @emergencySendSms.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get emergencySendSms;

  /// No description provided for @emergencySaySms.
  ///
  /// In en, this message translates to:
  /// **'Send an SMS to your contacts'**
  String get emergencySaySms;

  /// No description provided for @emergencySms.
  ///
  /// In en, this message translates to:
  /// **'I need help. Please call me now.'**
  String get emergencySms;

  /// No description provided for @emergencySmsPlace.
  ///
  /// In en, this message translates to:
  /// **'My location: {place}'**
  String emergencySmsPlace(String place);

  /// No description provided for @emergencySayCallContacts.
  ///
  /// In en, this message translates to:
  /// **'Call your contacts'**
  String get emergencySayCallContacts;

  /// No description provided for @emergencyNone.
  ///
  /// In en, this message translates to:
  /// **'No SOS is open'**
  String get emergencyNone;

  /// No description provided for @emergencyDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get emergencyDetails;

  /// No description provided for @emergencyAttempt.
  ///
  /// In en, this message translates to:
  /// **'Attempt'**
  String get emergencyAttempt;

  /// No description provided for @emergencyAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get emergencyAnswered;

  /// No description provided for @emergencyCase.
  ///
  /// In en, this message translates to:
  /// **'Case'**
  String get emergencyCase;

  /// No description provided for @emergencyCrew.
  ///
  /// In en, this message translates to:
  /// **'Crew'**
  String get emergencyCrew;

  /// No description provided for @emergencyLevel.
  ///
  /// In en, this message translates to:
  /// **'{level, select, firstResponder{first responder} patientTransport{patient transport} basicLifeSupport{basic life support} advancedLifeSupport{advanced life support} other{{level}}}'**
  String emergencyLevel(String level);

  /// No description provided for @emergencyConfirmedAt.
  ///
  /// In en, this message translates to:
  /// **'confirmed {time}'**
  String emergencyConfirmedAt(String time);

  /// No description provided for @emergencyConnection.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get emergencyConnection;

  /// No description provided for @emergencyConnectionIs.
  ///
  /// In en, this message translates to:
  /// **'{state, select, online{Online} offline{Offline} lost{Offline now, sent while online} dropped{Dropped while sending} other{{state}}}'**
  String emergencyConnectionIs(String state);

  /// No description provided for @emergencySent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get emergencySent;

  /// No description provided for @emergencyTheyAccepted.
  ///
  /// In en, this message translates to:
  /// **'They accepted'**
  String get emergencyTheyAccepted;

  /// No description provided for @emergencyTriedToSend.
  ///
  /// In en, this message translates to:
  /// **'Tried to send'**
  String get emergencyTriedToSend;

  /// No description provided for @emergencyGoesWithIt.
  ///
  /// In en, this message translates to:
  /// **'Goes with it'**
  String get emergencyGoesWithIt;

  /// No description provided for @emergencyItem.
  ///
  /// In en, this message translates to:
  /// **'{item, select, location{Location} medicalId{Medical ID} contactList{Contact list} abhaFacts{ABHA facts} other{{item}}}'**
  String emergencyItem(String item);

  /// No description provided for @emergencyNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing'**
  String get emergencyNothing;

  /// No description provided for @emergencyTrial.
  ///
  /// In en, this message translates to:
  /// **'Demo controls'**
  String get emergencyTrial;

  /// No description provided for @emergencyTrialWhy.
  ///
  /// In en, this message translates to:
  /// **'No emergency service is connected. Pick the answer to simulate.'**
  String get emergencyTrialWhy;

  /// No description provided for @emergencyTrialAnswer.
  ///
  /// In en, this message translates to:
  /// **'{answer, select, waiting{No answer} answered{A service answers} notSent{Sending fails} offline{No connection} other{{answer}}}'**
  String emergencyTrialAnswer(String answer);

  /// No description provided for @emergencyTrialSub.
  ///
  /// In en, this message translates to:
  /// **'{answer, select, waiting{The usual case here} answered{A pretend control room accepts} notSent{Delivery is not confirmed} offline{Nothing leaves the phone} other{{answer}}}'**
  String emergencyTrialSub(String answer);

  /// No description provided for @emergencyTrialCrew.
  ///
  /// In en, this message translates to:
  /// **'The answer names a crew'**
  String get emergencyTrialCrew;

  /// No description provided for @emergencyCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get emergencyCancelTitle;

  /// No description provided for @emergencyCallGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Any 112 call stays open'**
  String get emergencyCallGoesOn;

  /// No description provided for @emergencyWhoHasIt.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, answered{A service has answered} notSent{No service has it} offline{No service has it} unsure{A service may have it} other{No service has answered}}'**
  String emergencyWhoHasIt(String phase);

  /// No description provided for @emergencyCallsNobodyOff.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nobody{This does not stop a 112 call} other{This does not stop 112 or a service}}'**
  String emergencyCallsNobodyOff(String who);

  /// No description provided for @emergencyTell112.
  ///
  /// In en, this message translates to:
  /// **'If you called 112, tell them yourself.'**
  String get emergencyTell112;

  /// No description provided for @emergencyTellThem.
  ///
  /// In en, this message translates to:
  /// **'A service may still come, so tell them.'**
  String get emergencyTellThem;

  /// No description provided for @emergencyCancelAndKeep.
  ///
  /// In en, this message translates to:
  /// **'Cancel and keep a record'**
  String get emergencyCancelAndKeep;

  /// No description provided for @emergencyCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get emergencyCancelling;

  /// No description provided for @emergencyNotCancelled.
  ///
  /// In en, this message translates to:
  /// **'Not cancelled'**
  String get emergencyNotCancelled;

  /// No description provided for @emergencyNotCancelledSub.
  ///
  /// In en, this message translates to:
  /// **'The request is still open. Try again or call 112.'**
  String get emergencyNotCancelledSub;

  /// No description provided for @emergencyKeepOpen.
  ///
  /// In en, this message translates to:
  /// **'Keep the request open'**
  String get emergencyKeepOpen;

  /// No description provided for @emergencyCancelledAnswered.
  ///
  /// In en, this message translates to:
  /// **'Cancelled here. Tell the service yourself'**
  String get emergencyCancelledAnswered;

  /// No description provided for @emergencyCancelledUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. No help was confirmed'**
  String get emergencyCancelledUnanswered;

  /// No description provided for @emergencyShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your location'**
  String get emergencyShareTitle;

  /// No description provided for @emergencyShareSub.
  ///
  /// In en, this message translates to:
  /// **'No emergency service is told.'**
  String get emergencyShareSub;

  /// No description provided for @emergencyShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get emergencyShareWith;

  /// No description provided for @emergencyHowLong.
  ///
  /// In en, this message translates to:
  /// **'For how long'**
  String get emergencyHowLong;

  /// No description provided for @emergencyHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String emergencyHours(int n);

  /// No description provided for @emergencyShareUntil.
  ///
  /// In en, this message translates to:
  /// **'Share until {time}'**
  String emergencyShareUntil(String time);

  /// No description provided for @emergencySharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing…'**
  String get emergencySharing;

  /// No description provided for @emergencyNoPlace.
  ///
  /// In en, this message translates to:
  /// **'We could not find where you are'**
  String get emergencyNoPlace;

  /// No description provided for @emergencySharedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your location is shared'**
  String get emergencySharedTitle;

  /// No description provided for @emergencyTheySeeUntil.
  ///
  /// In en, this message translates to:
  /// **'They can see it until {time}.'**
  String emergencyTheySeeUntil(String time);

  /// No description provided for @emergencyStopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get emergencyStopSharing;

  /// No description provided for @emergencyShareStopped.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped'**
  String get emergencyShareStopped;

  /// No description provided for @emergencyContactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get emergencyContactsTitle;

  /// No description provided for @emergencyCalledFirst.
  ///
  /// In en, this message translates to:
  /// **'{relation}, called first'**
  String emergencyCalledFirst(String relation);

  /// No description provided for @emergencySayFirst.
  ///
  /// In en, this message translates to:
  /// **'{name}, {relation}, called first. Change or remove'**
  String emergencySayFirst(String name, String relation);

  /// No description provided for @emergencyCallPerson.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String emergencyCallPerson(String name);

  /// No description provided for @emergencySayCallPerson.
  ///
  /// In en, this message translates to:
  /// **'Call {name}, {phone}'**
  String emergencySayCallPerson(String name, String phone);

  /// No description provided for @emergencyThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get emergencyThen;

  /// No description provided for @emergencyGoesWithSos.
  ///
  /// In en, this message translates to:
  /// **'This list goes with every SOS.'**
  String get emergencyGoesWithSos;

  /// No description provided for @emergencyAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get emergencyAddContact;

  /// No description provided for @emergencyNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts saved'**
  String get emergencyNoContacts;

  /// No description provided for @emergencyNoContactsSub.
  ///
  /// In en, this message translates to:
  /// **'Add someone who should know in an emergency.'**
  String get emergencyNoContactsSub;

  /// No description provided for @emergencyChangeContact.
  ///
  /// In en, this message translates to:
  /// **'Change a contact'**
  String get emergencyChangeContact;

  /// No description provided for @emergencyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get emergencyName;

  /// No description provided for @emergencyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get emergencyNameHint;

  /// No description provided for @emergencyPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get emergencyPhone;

  /// No description provided for @emergencyByText.
  ///
  /// In en, this message translates to:
  /// **'Tell them that you chose them. {demo}'**
  String emergencyByText(Object demo);

  /// No description provided for @emergencyNameWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter their name'**
  String get emergencyNameWrong;

  /// No description provided for @emergencyPhoneShort.
  ///
  /// In en, this message translates to:
  /// **'Enter the full number'**
  String get emergencyPhoneShort;

  /// No description provided for @emergencyPhoneDigits.
  ///
  /// In en, this message translates to:
  /// **'Use digits only'**
  String get emergencyPhoneDigits;

  /// No description provided for @emergencySaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get emergencySaving;

  /// No description provided for @emergencyGone.
  ///
  /// In en, this message translates to:
  /// **'This contact is no longer saved'**
  String get emergencyGone;

  /// No description provided for @emergencyTheyAre.
  ///
  /// In en, this message translates to:
  /// **'They are your'**
  String get emergencyTheyAre;

  /// No description provided for @emergencyCallFirst.
  ///
  /// In en, this message translates to:
  /// **'Call them first'**
  String get emergencyCallFirst;

  /// No description provided for @emergencyInsteadOf.
  ///
  /// In en, this message translates to:
  /// **'Instead of {name}'**
  String emergencyInsteadOf(String name);

  /// No description provided for @emergencyTheyGet.
  ///
  /// In en, this message translates to:
  /// **'In an SOS they get'**
  String get emergencyTheyGet;

  /// No description provided for @emergencyGetPlace.
  ///
  /// In en, this message translates to:
  /// **'Your live location'**
  String get emergencyGetPlace;

  /// No description provided for @emergencyGetSms.
  ///
  /// In en, this message translates to:
  /// **'A message'**
  String get emergencyGetSms;

  /// No description provided for @emergencyGetUntil.
  ///
  /// In en, this message translates to:
  /// **'Until the SOS ends'**
  String get emergencyGetUntil;

  /// No description provided for @emergencySaveContact.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get emergencySaveContact;

  /// No description provided for @emergencyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get emergencyRemove;

  /// No description provided for @emergencyRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String emergencyRemoveTitle(String name);

  /// No description provided for @emergencyRemoveSub.
  ///
  /// In en, this message translates to:
  /// **'They are no longer told when you send an SOS.'**
  String get emergencyRemoveSub;

  /// No description provided for @emergencyContactAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String emergencyContactAdded(String name);

  /// No description provided for @emergencyContactSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String emergencyContactSaved(String name);

  /// No description provided for @emergencyContactRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String emergencyContactRemoved(String name);

  /// No description provided for @emergencyLastContact.
  ///
  /// In en, this message translates to:
  /// **'Keep at least one contact'**
  String get emergencyLastContact;

  /// No description provided for @emergencyEditMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Edit Medical ID'**
  String get emergencyEditMedicalId;

  /// No description provided for @emergencyAllergicTo.
  ///
  /// In en, this message translates to:
  /// **'Allergic to {list}'**
  String emergencyAllergicTo(String list);

  /// No description provided for @emergencyNoAllergies.
  ///
  /// In en, this message translates to:
  /// **'No allergies recorded'**
  String get emergencyNoAllergies;

  /// No description provided for @emergencyNoConditions.
  ///
  /// In en, this message translates to:
  /// **'No conditions recorded'**
  String get emergencyNoConditions;

  /// No description provided for @emergencyCountOf.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{{n, plural, =0{No allergies} =1{1 allergy} other{{n} allergies}}} conditions{{n, plural, =0{No conditions} =1{1 condition} other{{n} conditions}}} medicines{{n, plural, =0{No medicines} =1{1 medicine} other{{n} medicines}}} other{{n, plural, =0{No contacts} =1{1 contact} other{{n} contacts}}}}'**
  String emergencyCountOf(String part, int n);

  /// No description provided for @emergencyNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'{part, select, medicines{Medicines did not load} other{Contacts did not load}}'**
  String emergencyNotLoaded(String part);

  /// No description provided for @emergencyHeight.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get emergencyHeight;

  /// No description provided for @emergencyWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get emergencyWeight;

  /// No description provided for @emergencyCm.
  ///
  /// In en, this message translates to:
  /// **'{amount} cm'**
  String emergencyCm(String amount);

  /// No description provided for @emergencyKg.
  ///
  /// In en, this message translates to:
  /// **'{amount} kg'**
  String emergencyKg(String amount);

  /// No description provided for @emergencySex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get emergencySex;

  /// No description provided for @emergencyCallHead.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get emergencyCallHead;

  /// No description provided for @emergencyAll.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String emergencyAll(int n);

  /// No description provided for @emergencySayAllContacts.
  ///
  /// In en, this message translates to:
  /// **'All {n} contacts'**
  String emergencySayAllContacts(int n);

  /// No description provided for @emergencyShown.
  ///
  /// In en, this message translates to:
  /// **'Shown in an SOS'**
  String get emergencyShown;

  /// No description provided for @emergencyShownSub.
  ///
  /// In en, this message translates to:
  /// **'What responders can read'**
  String get emergencyShownSub;

  /// No description provided for @emergencyShownAll.
  ///
  /// In en, this message translates to:
  /// **'All of it'**
  String get emergencyShownAll;

  /// No description provided for @emergencyShownNot.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{Not your allergies} conditions{Not your conditions} medicines{Not your medicines} other{Not your contacts}}'**
  String emergencyShownNot(String part);

  /// No description provided for @emergencyShownHidden.
  ///
  /// In en, this message translates to:
  /// **'{n} parts hidden'**
  String emergencyShownHidden(int n);

  /// No description provided for @emergencyHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get emergencyHidden;

  /// No description provided for @emergencySayShow.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{Show allergies in an SOS} conditions{Show conditions in an SOS} medicines{Show medicines in an SOS} other{Show contacts in an SOS}}'**
  String emergencySayShow(String part);

  /// No description provided for @emergencyAbhaCard.
  ///
  /// In en, this message translates to:
  /// **'ABHA card'**
  String get emergencyAbhaCard;

  /// No description provided for @emergencyAbhaEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends in {end}'**
  String emergencyAbhaEnds(String end);

  /// No description provided for @emergencyLinkAbha.
  ///
  /// In en, this message translates to:
  /// **'Link ABHA'**
  String get emergencyLinkAbha;

  /// No description provided for @emergencyAbhaNone.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get emergencyAbhaNone;

  /// No description provided for @emergencyAccess.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get emergencyAccess;

  /// No description provided for @emergencyAccessSub.
  ///
  /// In en, this message translates to:
  /// **'For doctors'**
  String get emergencyAccessSub;

  /// No description provided for @emergencyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get emergencyDone;

  /// No description provided for @emergencyRely.
  ///
  /// In en, this message translates to:
  /// **'Shared in every SOS and emergency access. Keep it exact.'**
  String get emergencyRely;

  /// No description provided for @emergencyBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get emergencyBlood;

  /// No description provided for @emergencySayBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood group {group}'**
  String emergencySayBlood(String group);

  /// No description provided for @emergencyNoBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood group not recorded'**
  String get emergencyNoBlood;

  /// No description provided for @emergencyListTitle.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{Allergies} other{Conditions}}'**
  String emergencyListTitle(String part);

  /// No description provided for @emergencyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get emergencyAdd;

  /// No description provided for @emergencySayAdd.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{Add an allergy} other{Add a condition}}'**
  String emergencySayAdd(String part);

  /// No description provided for @emergencyExample.
  ///
  /// In en, this message translates to:
  /// **'{part, select, allergies{For example Penicillin} other{For example Asthma}}'**
  String emergencyExample(String part);

  /// No description provided for @emergencySayRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String emergencySayRemove(String name);

  /// No description provided for @emergencyNoneRecorded.
  ///
  /// In en, this message translates to:
  /// **'None recorded'**
  String get emergencyNoneRecorded;

  /// No description provided for @emergencyFromList.
  ///
  /// In en, this message translates to:
  /// **'From your medicine list'**
  String get emergencyFromList;

  /// No description provided for @emergencySaveMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Save Medical ID'**
  String get emergencySaveMedicalId;

  /// No description provided for @emergencyMedicalSaved.
  ///
  /// In en, this message translates to:
  /// **'Medical ID saved'**
  String get emergencyMedicalSaved;

  /// No description provided for @emergencyHeightHint.
  ///
  /// In en, this message translates to:
  /// **'In cm'**
  String get emergencyHeightHint;

  /// No description provided for @emergencyWeightHint.
  ///
  /// In en, this message translates to:
  /// **'In kg'**
  String get emergencyWeightHint;

  /// No description provided for @emergencyBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {least} and {most}'**
  String emergencyBetween(String least, String most);

  /// No description provided for @emergencyLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your changes?'**
  String get emergencyLeaveTitle;

  /// No description provided for @emergencyLeaveSub.
  ///
  /// In en, this message translates to:
  /// **'They are not saved yet.'**
  String get emergencyLeaveSub;

  /// No description provided for @emergencyLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving'**
  String get emergencyLeave;

  /// No description provided for @emergencyTried.
  ///
  /// In en, this message translates to:
  /// **'Tried in this demo'**
  String get emergencyTried;

  /// No description provided for @emergencySamples.
  ///
  /// In en, this message translates to:
  /// **'Samples'**
  String get emergencySamples;

  /// No description provided for @emergencyKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, sos{SOS request} sosAnswered{SOS response} test{Test alert} other{Location share}}'**
  String emergencyKind(String kind);

  /// No description provided for @emergencyState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, sending{Sending} waiting{No answer yet} answered{Answered, still open} notSent{Not sent} sharing{Sharing now} cancelled{Cancelled} other{Ended}}'**
  String emergencyState(String state);

  /// No description provided for @emergencyMadeUp.
  ///
  /// In en, this message translates to:
  /// **'These are made-up samples. None of this happened.'**
  String get emergencyMadeUp;

  /// No description provided for @emergencyRunTest.
  ///
  /// In en, this message translates to:
  /// **'Run a test alert'**
  String get emergencyRunTest;

  /// No description provided for @emergencyNobodyIsTold.
  ///
  /// In en, this message translates to:
  /// **'Nobody is told'**
  String get emergencyNobodyIsTold;

  /// No description provided for @emergencyTestSaved.
  ///
  /// In en, this message translates to:
  /// **'Test saved. Nobody was told'**
  String get emergencyTestSaved;

  /// No description provided for @emergencyNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No past requests'**
  String get emergencyNoRequests;

  /// No description provided for @emergencyNoRequestsSub.
  ///
  /// In en, this message translates to:
  /// **'Every SOS and every test is kept here.'**
  String get emergencyNoRequestsSub;

  /// No description provided for @emergencyUnknown.
  ///
  /// In en, this message translates to:
  /// **'This request was not found'**
  String get emergencyUnknown;

  /// No description provided for @emergencyTestDone.
  ///
  /// In en, this message translates to:
  /// **'Nobody was told'**
  String get emergencyTestDone;

  /// No description provided for @emergencyTestWords.
  ///
  /// In en, this message translates to:
  /// **'A test sends no message and no call.'**
  String get emergencyTestWords;

  /// No description provided for @emergencySharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {names}'**
  String emergencySharedWith(String names);

  /// No description provided for @emergencySharedTo.
  ///
  /// In en, this message translates to:
  /// **'Until {time}.'**
  String emergencySharedTo(String time);

  /// No description provided for @emergencyOutcomeNotSent.
  ///
  /// In en, this message translates to:
  /// **'No service has it. Nobody is on the way.'**
  String get emergencyOutcomeNotSent;

  /// No description provided for @emergencyEndAnswered.
  ///
  /// In en, this message translates to:
  /// **'You cancelled after an answer'**
  String get emergencyEndAnswered;

  /// No description provided for @emergencyOutcomeAnswered.
  ///
  /// In en, this message translates to:
  /// **'That does not call off a service that accepted.'**
  String get emergencyOutcomeAnswered;

  /// No description provided for @emergencyEndWaiting.
  ///
  /// In en, this message translates to:
  /// **'You cancelled before any answer'**
  String get emergencyEndWaiting;

  /// No description provided for @emergencyOutcomeWaiting.
  ///
  /// In en, this message translates to:
  /// **'No service had answered.'**
  String get emergencyOutcomeWaiting;

  /// No description provided for @emergencyOutcomeNoService.
  ///
  /// In en, this message translates to:
  /// **'Not delivered, then you cancelled.'**
  String get emergencyOutcomeNoService;

  /// No description provided for @emergencyEndSending.
  ///
  /// In en, this message translates to:
  /// **'You cancelled it'**
  String get emergencyEndSending;

  /// No description provided for @emergencyOutcomeSending.
  ///
  /// In en, this message translates to:
  /// **'We do not know if it was sent.'**
  String get emergencyOutcomeSending;

  /// No description provided for @emergencyTakenTo.
  ///
  /// In en, this message translates to:
  /// **'Taken to {place}'**
  String emergencyTakenTo(String place);

  /// No description provided for @emergencyEnded.
  ///
  /// In en, this message translates to:
  /// **'This SOS is over'**
  String get emergencyEnded;

  /// No description provided for @emergencyStillOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Still open'**
  String get emergencyStillOpenTitle;

  /// No description provided for @emergencyOutcomeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open it to see what is known now.'**
  String get emergencyOutcomeOpen;

  /// No description provided for @emergencyOpenIt.
  ///
  /// In en, this message translates to:
  /// **'Open your SOS'**
  String get emergencyOpenIt;

  /// No description provided for @emergencySampleNote.
  ///
  /// In en, this message translates to:
  /// **'A simulated sample, not a real emergency.'**
  String get emergencySampleNote;

  /// No description provided for @emergencyTriedNote.
  ///
  /// In en, this message translates to:
  /// **'Tried in this demo. Nobody was reached.'**
  String get emergencyTriedNote;

  /// No description provided for @emergencyStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get emergencyStatus;

  /// No description provided for @emergencyWho.
  ///
  /// In en, this message translates to:
  /// **'Who answered'**
  String get emergencyWho;

  /// No description provided for @emergencyShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get emergencyShared;

  /// No description provided for @emergencyNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get emergencyNobody;

  /// No description provided for @emergencyNoData.
  ///
  /// In en, this message translates to:
  /// **'No data was actually shared.'**
  String get emergencyNoData;

  /// No description provided for @emergencyMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get emergencyMore;

  /// No description provided for @emergencyShareReport.
  ///
  /// In en, this message translates to:
  /// **'Share a report'**
  String get emergencyShareReport;

  /// No description provided for @emergencyReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get emergencyReportIssue;

  /// No description provided for @emergencyUntil.
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String emergencyUntil(String time);

  /// No description provided for @emergencyEvent.
  ///
  /// In en, this message translates to:
  /// **'{event, select, started{SOS started} triedAgain{Tried again} delivered{Delivered to the service} deliveryFailed{Not delivered} answered{{name} answered} crewNamed{Crew named, {name}} contactsTold{Contacts told} abhaAccessGranted{ABHA emergency access, {name}} crewArrived{Crew arrived, {name}} admitted{Admitted, {name}} discharged{Discharged} closedByService{Closed by the service} cancelled{Cancelled here by you} sharingStarted{Sharing started} sharingStopped{Sharing stopped} sharingExpired{Sharing time was over} testStarted{Test started} testFinished{Nothing was sent} other{{name}}}'**
  String emergencyEvent(String event, String name);

  /// No description provided for @emergencyStep.
  ///
  /// In en, this message translates to:
  /// **'{event, select, answered{Service answered} crewNamed{Crew named} abhaAccessGranted{Records opened} crewArrived{Crew arrived} admitted{Admitted} other{}}'**
  String emergencyStep(String event);

  /// No description provided for @emergencyKeepsTrying.
  ///
  /// In en, this message translates to:
  /// **'Keeps trying'**
  String get emergencyKeepsTrying;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familyTitle;

  /// No description provided for @familySharedWithYou.
  ///
  /// In en, this message translates to:
  /// **'Shared with you'**
  String get familySharedWithYou;

  /// No description provided for @familyNoRequest.
  ///
  /// In en, this message translates to:
  /// **'No active request'**
  String get familyNoRequest;

  /// No description provided for @familyConsentOver.
  ///
  /// In en, this message translates to:
  /// **'Consent ended'**
  String get familyConsentOver;

  /// No description provided for @familyLeft.
  ///
  /// In en, this message translates to:
  /// **'{number} {unit} left'**
  String familyLeft(String number, String unit);

  /// No description provided for @familyUnitLeft.
  ///
  /// In en, this message translates to:
  /// **'{unit} left'**
  String familyUnitLeft(String unit);

  /// No description provided for @familyDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day} other{days}}'**
  String familyDays(int n);

  /// No description provided for @familyHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{hour} other{hours}}'**
  String familyHours(int n);

  /// No description provided for @familyMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{minute} other{minutes}}'**
  String familyMinutes(int n);

  /// No description provided for @familyNamedYou.
  ///
  /// In en, this message translates to:
  /// **'{name} named you as nominee'**
  String familyNamedYou(String name);

  /// No description provided for @familySayWouldGo.
  ///
  /// In en, this message translates to:
  /// **'{name}’s records would go to a verified hospital, never to you'**
  String familySayWouldGo(String name);

  /// No description provided for @familyOnlyIf.
  ///
  /// In en, this message translates to:
  /// **'Only if {name} can’t answer in a serious emergency'**
  String familyOnlyIf(String name);

  /// No description provided for @familyYouApprove.
  ///
  /// In en, this message translates to:
  /// **'You approve the hospital that treats them'**
  String get familyYouApprove;

  /// No description provided for @familyNeverSee.
  ///
  /// In en, this message translates to:
  /// **'You never get or see the records'**
  String get familyNeverSee;

  /// No description provided for @familyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get familyYou;

  /// No description provided for @familySayShares.
  ///
  /// In en, this message translates to:
  /// **'{name} lets you look at their records, nothing more'**
  String familySayShares(String name);

  /// No description provided for @familyLookOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get familyLookOnly;

  /// No description provided for @familyCanEnd.
  ///
  /// In en, this message translates to:
  /// **'{name} can end this any time'**
  String familyCanEnd(String name);

  /// No description provided for @familyUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {day}'**
  String familyUntil(String day);

  /// No description provided for @familySayLeft.
  ///
  /// In en, this message translates to:
  /// **'{number} {unit} left. Ends {when}'**
  String familySayLeft(String number, String unit, String when);

  /// No description provided for @familyRecords.
  ///
  /// In en, this message translates to:
  /// **'Health records'**
  String get familyRecords;

  /// No description provided for @familyMedicineList.
  ///
  /// In en, this message translates to:
  /// **'Medicine list'**
  String get familyMedicineList;

  /// No description provided for @familyMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get familyMedicines;

  /// No description provided for @familyDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get familyDetails;

  /// No description provided for @familySharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by'**
  String get familySharedBy;

  /// No description provided for @familyIncludes.
  ///
  /// In en, this message translates to:
  /// **'Includes'**
  String get familyIncludes;

  /// No description provided for @familyStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get familyStarted;

  /// No description provided for @familyEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get familyEnds;

  /// No description provided for @familyEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get familyEnded;

  /// No description provided for @familyView.
  ///
  /// In en, this message translates to:
  /// **'View {name}’s records'**
  String familyView(String name);

  /// No description provided for @familyBack.
  ///
  /// In en, this message translates to:
  /// **'Back to your profile'**
  String get familyBack;

  /// No description provided for @familyShareEnded.
  ///
  /// In en, this message translates to:
  /// **'Sharing has ended'**
  String get familyShareEnded;

  /// No description provided for @familyShareEndedWhy.
  ///
  /// In en, this message translates to:
  /// **'You can’t see these records any more.'**
  String get familyShareEndedWhy;

  /// No description provided for @familyRecordsOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s records'**
  String familyRecordsOf(String name);

  /// No description provided for @familyCopyUntil.
  ///
  /// In en, this message translates to:
  /// **'A copy, view only, until {day}'**
  String familyCopyUntil(String day);

  /// No description provided for @familyNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing in it yet'**
  String get familyNothingYet;

  /// No description provided for @familyKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{doctor’s notes} diagnosticReport{test reports} prescription{prescriptions and medicines} dischargeSummary{discharge summaries} immunization{vaccines} invoice{bills} wellness{readings} healthDocument{other papers} other{{kind}}}'**
  String familyKind(String kind);

  /// No description provided for @familyConsent.
  ///
  /// In en, this message translates to:
  /// **'Emergency consent'**
  String get familyConsent;

  /// No description provided for @familyEndsItself.
  ///
  /// In en, this message translates to:
  /// **'Ends by itself {when}'**
  String familyEndsItself(String when);

  /// No description provided for @familySayGoesTo.
  ///
  /// In en, this message translates to:
  /// **'{name}’s records go to {hospital}, not to you'**
  String familySayGoesTo(String name, String hospital);

  /// No description provided for @familyNotYou.
  ///
  /// In en, this message translates to:
  /// **'The hospital sees them, not you'**
  String get familyNotYou;

  /// No description provided for @familyAsNominee.
  ///
  /// In en, this message translates to:
  /// **'You approved it as {name}’s nominee'**
  String familyAsNominee(String name);

  /// No description provided for @familyConsentEnded.
  ///
  /// In en, this message translates to:
  /// **'Emergency consent has ended'**
  String get familyConsentEnded;

  /// No description provided for @familyConsentEndedWhy.
  ///
  /// In en, this message translates to:
  /// **'Ended {when}. Only the hospital had access, never you.'**
  String familyConsentEndedWhy(String when);

  /// No description provided for @familyChecked.
  ///
  /// In en, this message translates to:
  /// **'Verified hospital'**
  String get familyChecked;

  /// No description provided for @familyNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Hospital not verified'**
  String get familyNotChecked;

  /// No description provided for @familyPurpose.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, emergencyCare{Emergency care} other{{purpose}}}'**
  String familyPurpose(String purpose);

  /// No description provided for @familyOpened.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Not opened yet} =1{Opened once} other{Opened {n} times}}'**
  String familyOpened(int n);

  /// No description provided for @familyApproved.
  ///
  /// In en, this message translates to:
  /// **'What you approved'**
  String get familyApproved;

  /// No description provided for @familyPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get familyPatient;

  /// No description provided for @familyApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved by'**
  String get familyApprovedBy;

  /// No description provided for @familyYouNominee.
  ///
  /// In en, this message translates to:
  /// **'You, as nominee'**
  String get familyYouNominee;

  /// No description provided for @familyGoesTo.
  ///
  /// In en, this message translates to:
  /// **'Goes to'**
  String get familyGoesTo;

  /// No description provided for @familyAskedBy.
  ///
  /// In en, this message translates to:
  /// **'Asked by'**
  String get familyAskedBy;

  /// No description provided for @familyFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get familyFor;

  /// No description provided for @familyFact.
  ///
  /// In en, this message translates to:
  /// **'{fact, select, bloodGroup{blood group} allergies{allergies} currentMedicines{current medicines} activeConditions{conditions} emergencySummary{emergency summary} other{{fact}}}'**
  String familyFact(String fact);

  /// No description provided for @familyRecordsFrom.
  ///
  /// In en, this message translates to:
  /// **'Records from'**
  String get familyRecordsFrom;

  /// No description provided for @familyDates.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String familyDates(String from, String to);

  /// No description provided for @familyOpenedName.
  ///
  /// In en, this message translates to:
  /// **'Opened'**
  String get familyOpenedName;

  /// No description provided for @familyOpenedTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Not yet} =1{Once} other{{n} times}}, counted by the hospital'**
  String familyOpenedTimes(int n);

  /// No description provided for @familyLookAfterYou.
  ///
  /// In en, this message translates to:
  /// **'They look after you'**
  String get familyLookAfterYou;

  /// No description provided for @familyInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get familyInvited;

  /// No description provided for @familyAskSomeone.
  ///
  /// In en, this message translates to:
  /// **'Ask someone to look after you'**
  String get familyAskSomeone;

  /// No description provided for @familyAskNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get familyAskNobody;

  /// No description provided for @familyAskWhy.
  ///
  /// In en, this message translates to:
  /// **'A relative can see how your day goes.'**
  String get familyAskWhy;

  /// No description provided for @familyCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String familyCall(String name);

  /// No description provided for @familyAskFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask first. It may be taken.'**
  String get familyAskFirst;

  /// No description provided for @familyNewsSince.
  ///
  /// In en, this message translates to:
  /// **'No news since {time}'**
  String familyNewsSince(String time);

  /// No description provided for @familyAsOf.
  ///
  /// In en, this message translates to:
  /// **'As of {time}'**
  String familyAsOf(String time);

  /// No description provided for @familyMarkedAt.
  ///
  /// In en, this message translates to:
  /// **'Taken {time}'**
  String familyMarkedAt(String time);

  /// No description provided for @familyMarkMissing.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get familyMarkMissing;

  /// No description provided for @familyADose.
  ///
  /// In en, this message translates to:
  /// **'A dose'**
  String get familyADose;

  /// No description provided for @familyLeftOver.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String familyLeftOver(String amount);

  /// No description provided for @familyVideo.
  ///
  /// In en, this message translates to:
  /// **'Video visit'**
  String get familyVideo;

  /// No description provided for @familyYouSee.
  ///
  /// In en, this message translates to:
  /// **'You see'**
  String get familyYouSee;

  /// No description provided for @familyTheySeeYou.
  ///
  /// In en, this message translates to:
  /// **'They see when you look.'**
  String get familyTheySeeYou;

  /// No description provided for @familyLeave.
  ///
  /// In en, this message translates to:
  /// **'Stop looking after {name}'**
  String familyLeave(String name);

  /// No description provided for @familyLeaveWhy.
  ///
  /// In en, this message translates to:
  /// **'{name} is told, so they do not count on you.'**
  String familyLeaveWhy(String name);

  /// No description provided for @familyGone.
  ///
  /// In en, this message translates to:
  /// **'You no longer look after {name}'**
  String familyGone(String name);

  /// No description provided for @familyCareEnded.
  ///
  /// In en, this message translates to:
  /// **'This has ended'**
  String get familyCareEnded;

  /// No description provided for @familyCareEndedWhy.
  ///
  /// In en, this message translates to:
  /// **'They stopped it, or its time is over.'**
  String get familyCareEndedWhy;

  /// No description provided for @familyNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Their phone has sent nothing yet.'**
  String get familyNothingSent;

  /// No description provided for @familyWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get familyWho;

  /// No description provided for @familySomeoneElse.
  ///
  /// In en, this message translates to:
  /// **'Someone else'**
  String get familySomeoneElse;

  /// No description provided for @familyWhatSee.
  ///
  /// In en, this message translates to:
  /// **'What they see'**
  String get familyWhatSee;

  /// No description provided for @familyHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long'**
  String get familyHowLong;

  /// No description provided for @familyLength.
  ///
  /// In en, this message translates to:
  /// **'{length, select, thirtyDays{30 days} sixMonths{6 months} oneYear{1 year} other{{length}}}'**
  String familyLength(String length);

  /// No description provided for @familyName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get familyName;

  /// No description provided for @familyPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get familyPhone;

  /// No description provided for @familyTheyAre.
  ///
  /// In en, this message translates to:
  /// **'They are your'**
  String get familyTheyAre;

  /// No description provided for @familyNameWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter their name'**
  String get familyNameWrong;

  /// No description provided for @familyPhoneWrong.
  ///
  /// In en, this message translates to:
  /// **'Check this number'**
  String get familyPhoneWrong;

  /// No description provided for @familyWillSee.
  ///
  /// In en, this message translates to:
  /// **'{name} will see {items}, until {day}.'**
  String familyWillSee(String name, String items, String day);

  /// No description provided for @familyPickItems.
  ///
  /// In en, this message translates to:
  /// **'Choose what {name} may see.'**
  String familyPickItems(String name);

  /// No description provided for @familyPickThem.
  ///
  /// In en, this message translates to:
  /// **'Choose what they may see.'**
  String get familyPickThem;

  /// No description provided for @familyAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask {name}'**
  String familyAsk(String name);

  /// No description provided for @familyAskThem.
  ///
  /// In en, this message translates to:
  /// **'Ask them'**
  String get familyAskThem;

  /// No description provided for @familyAsking.
  ///
  /// In en, this message translates to:
  /// **'Asking…'**
  String get familyAsking;

  /// No description provided for @familyAlready.
  ///
  /// In en, this message translates to:
  /// **'{name} already looks after you or was asked.'**
  String familyAlready(String name);

  /// No description provided for @familyOwnNumber.
  ///
  /// In en, this message translates to:
  /// **'This is your own number'**
  String get familyOwnNumber;

  /// No description provided for @familySendLink.
  ///
  /// In en, this message translates to:
  /// **'Send {name} the link'**
  String familySendLink(String name);

  /// No description provided for @familySend.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get familySend;

  /// No description provided for @familyOnlyTheirs.
  ///
  /// In en, this message translates to:
  /// **'It only works with their phone number.'**
  String get familyOnlyTheirs;

  /// No description provided for @familyLinkUntil.
  ///
  /// In en, this message translates to:
  /// **'Works until {day}.'**
  String familyLinkUntil(String day);

  /// No description provided for @familyLinkText.
  ///
  /// In en, this message translates to:
  /// **'Please look after me in EaseMyDisease: {link}'**
  String familyLinkText(String link);

  /// No description provided for @familyTakeBack.
  ///
  /// In en, this message translates to:
  /// **'Take it back'**
  String get familyTakeBack;

  /// No description provided for @familyLooksAfterYou.
  ///
  /// In en, this message translates to:
  /// **'{name} looks after you'**
  String familyLooksAfterYou(String name);

  /// No description provided for @familyLastLooked.
  ///
  /// In en, this message translates to:
  /// **'Last looked {when}'**
  String familyLastLooked(String when);

  /// No description provided for @familyNeverLooked.
  ///
  /// In en, this message translates to:
  /// **'Has not looked yet'**
  String get familyNeverLooked;

  /// No description provided for @familySeesNow.
  ///
  /// In en, this message translates to:
  /// **'{name} sees'**
  String familySeesNow(String name);

  /// No description provided for @familyAsTheySee.
  ///
  /// In en, this message translates to:
  /// **'See what {name} sees'**
  String familyAsTheySee(String name);

  /// No description provided for @familyTheirPage.
  ///
  /// In en, this message translates to:
  /// **'What {name} sees now'**
  String familyTheirPage(String name);

  /// No description provided for @familyLastOne.
  ///
  /// In en, this message translates to:
  /// **'To show nothing, stop it below.'**
  String get familyLastOne;

  /// No description provided for @familyStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get familyStop;

  /// No description provided for @familyStopAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop {name} now?'**
  String familyStopAsk(String name);

  /// No description provided for @familyStopWhy.
  ///
  /// In en, this message translates to:
  /// **'What they saw before stays known to them.'**
  String get familyStopWhy;

  /// No description provided for @familyStopped.
  ///
  /// In en, this message translates to:
  /// **'{name} sees nothing any more'**
  String familyStopped(String name);

  /// No description provided for @familyLonger.
  ///
  /// In en, this message translates to:
  /// **'Change how long'**
  String get familyLonger;

  /// No description provided for @familyInvite.
  ///
  /// In en, this message translates to:
  /// **'{name} asks you to look after them'**
  String familyInvite(String name);

  /// No description provided for @familyYouWouldSee.
  ///
  /// In en, this message translates to:
  /// **'You will see'**
  String get familyYouWouldSee;

  /// No description provided for @familyNotInName.
  ///
  /// In en, this message translates to:
  /// **'You cannot book, order or pay for them.'**
  String get familyNotInName;

  /// No description provided for @familyAccept.
  ///
  /// In en, this message translates to:
  /// **'Look after {name}'**
  String familyAccept(String name);

  /// No description provided for @familyDecline.
  ///
  /// In en, this message translates to:
  /// **'No, thank you'**
  String get familyDecline;

  /// No description provided for @familyDeclined.
  ///
  /// In en, this message translates to:
  /// **'{name} is told that you said no'**
  String familyDeclined(String name);

  /// No description provided for @familyInviteOver.
  ///
  /// In en, this message translates to:
  /// **'This invitation is over'**
  String get familyInviteOver;

  /// No description provided for @familyInviteOverWhy.
  ///
  /// In en, this message translates to:
  /// **'It was used, taken back or is too old. Ask for a new one.'**
  String get familyInviteOverWhy;

  /// No description provided for @familyInviteOther.
  ///
  /// In en, this message translates to:
  /// **'This is for another number'**
  String get familyInviteOther;

  /// No description provided for @familyInviteOtherWhy.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the number it was sent for.'**
  String get familyInviteOtherWhy;

  /// No description provided for @familySayAsk.
  ///
  /// In en, this message translates to:
  /// **'You ask {name} to look after you'**
  String familySayAsk(String name);

  /// No description provided for @familySayAsks.
  ///
  /// In en, this message translates to:
  /// **'{name} lets you see their day'**
  String familySayAsks(String name);

  /// No description provided for @familyAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Look after me'**
  String get familyAskTitle;

  /// No description provided for @familyCovers.
  ///
  /// In en, this message translates to:
  /// **'{what} Nothing is shown before they accept.'**
  String familyCovers(String what);

  /// No description provided for @familyYouHelp.
  ///
  /// In en, this message translates to:
  /// **'People you help'**
  String get familyYouHelp;

  /// No description provided for @familyRecordsUntil.
  ///
  /// In en, this message translates to:
  /// **'Records, until {day}'**
  String familyRecordsUntil(String day);

  /// No description provided for @familyEmergencyLeft.
  ///
  /// In en, this message translates to:
  /// **'Emergency, {number} {unit} left'**
  String familyEmergencyLeft(String number, String unit);

  /// No description provided for @familyNomineeOf.
  ///
  /// In en, this message translates to:
  /// **'Nominee for {name}'**
  String familyNomineeOf(String name);

  /// No description provided for @familyChildAbha.
  ///
  /// In en, this message translates to:
  /// **'ABHA for your children'**
  String get familyChildAbha;

  /// No description provided for @familyDayOf.
  ///
  /// In en, this message translates to:
  /// **'{name}’s day'**
  String familyDayOf(String name);

  /// No description provided for @familyNowYours.
  ///
  /// In en, this message translates to:
  /// **'You look after {name} now'**
  String familyNowYours(String name);

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @helpSearch.
  ///
  /// In en, this message translates to:
  /// **'Search all answers'**
  String get helpSearch;

  /// No description provided for @helpTopicName.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, medicines{Medicines} records{Records and ABHA} visits{Visits and payments} sos{How SOS works} other{Account and privacy}}'**
  String helpTopicName(String topic);

  /// No description provided for @helpEmergency.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, call 112. A request is not help until a service answers.'**
  String get helpEmergency;

  /// No description provided for @helpCall112.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get helpCall112;

  /// No description provided for @helpNone.
  ///
  /// In en, this message translates to:
  /// **'No answers here yet'**
  String get helpNone;

  /// No description provided for @helpNoneWhy.
  ///
  /// In en, this message translates to:
  /// **'Chat with us instead.'**
  String get helpNoneWhy;

  /// No description provided for @helpNotFound.
  ///
  /// In en, this message translates to:
  /// **'No answer found'**
  String get helpNotFound;

  /// No description provided for @helpNotFoundWhy.
  ///
  /// In en, this message translates to:
  /// **'Try another word, or chat with us.'**
  String get helpNotFoundWhy;

  /// No description provided for @helpClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get helpClear;

  /// No description provided for @helpReachUs.
  ///
  /// In en, this message translates to:
  /// **'Or talk to us'**
  String get helpReachUs;

  /// No description provided for @helpAskCall.
  ///
  /// In en, this message translates to:
  /// **'Ask for a call'**
  String get helpAskCall;

  /// No description provided for @helpSayAskCall.
  ///
  /// In en, this message translates to:
  /// **'Ask for a call, on the number in your account'**
  String get helpSayAskCall;

  /// No description provided for @helpAbdm.
  ///
  /// In en, this message translates to:
  /// **'ABDM helpline'**
  String get helpAbdm;

  /// No description provided for @helpAbdmFree.
  ///
  /// In en, this message translates to:
  /// **'14477, free'**
  String get helpAbdmFree;

  /// No description provided for @helpSayAbdm.
  ///
  /// In en, this message translates to:
  /// **'ABDM helpline, 14477, free, for ABHA and KYC problems'**
  String get helpSayAbdm;

  /// No description provided for @helpComplaint.
  ///
  /// In en, this message translates to:
  /// **'Make a complaint'**
  String get helpComplaint;

  /// No description provided for @helpDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String helpDays(int n);

  /// No description provided for @helpSayComplaint.
  ///
  /// In en, this message translates to:
  /// **'Make a complaint to the Grievance Officer, answered within {n} days'**
  String helpSayComplaint(int n);

  /// No description provided for @helpChat.
  ///
  /// In en, this message translates to:
  /// **'Chat with us'**
  String get helpChat;

  /// No description provided for @helpCallAsked.
  ///
  /// In en, this message translates to:
  /// **'We will call the number ending {end}'**
  String helpCallAsked(String end);

  /// No description provided for @helpCallAlready.
  ///
  /// In en, this message translates to:
  /// **'You already asked. We will call you.'**
  String get helpCallAlready;

  /// No description provided for @helpNoPhone.
  ///
  /// In en, this message translates to:
  /// **'Add your number in Your details first'**
  String get helpNoPhone;

  /// No description provided for @helpCare.
  ///
  /// In en, this message translates to:
  /// **'EMD Care'**
  String get helpCare;

  /// No description provided for @helpHello.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}.'**
  String helpHello(String name);

  /// No description provided for @helpHelloAny.
  ///
  /// In en, this message translates to:
  /// **'Hi.'**
  String get helpHelloAny;

  /// No description provided for @helpAbout.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, sos{Is this about an SOS?} records{Is this about your records?} visit{Is this about your visit?} payment{Is this about your payment?} order{Is this about your order?} recordAccess{Is this about who opened your records?} consentRequest{Is this about a consent request?} other{What happened?}}'**
  String helpAbout(String topic);

  /// No description provided for @helpTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get helpTopics;

  /// No description provided for @helpTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, sos{SOS and emergencies} records{Records and ABHA} visit{A visit} payment{A payment} order{A medicine order} recordAccess{Someone opened your records} consentRequest{A consent request} other{Something else}}'**
  String helpTopic(String topic);

  /// No description provided for @helpAutomatic.
  ///
  /// In en, this message translates to:
  /// **'{time}, automatic answer'**
  String helpAutomatic(String time);

  /// No description provided for @helpYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get helpYou;

  /// No description provided for @helpMessage.
  ///
  /// In en, this message translates to:
  /// **'Your message'**
  String get helpMessage;

  /// No description provided for @helpSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get helpSend;

  /// No description provided for @helpSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get helpSending;

  /// No description provided for @helpAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a file'**
  String get helpAttach;

  /// No description provided for @helpTooLong.
  ///
  /// In en, this message translates to:
  /// **'That is too long. Send it in parts.'**
  String get helpTooLong;

  /// No description provided for @helpAsk.
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get helpAsk;

  /// No description provided for @helpAnswers.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 answer} other{{n} answers}}'**
  String helpAnswers(int n);

  /// No description provided for @homeMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeMorning;

  /// No description provided for @homeAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeAfternoon;

  /// No description provided for @homeEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeEvening;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeNewNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {n} new'**
  String homeNewNotifications(int n);

  /// No description provided for @homeDosesToday.
  ///
  /// In en, this message translates to:
  /// **'Doses today'**
  String get homeDosesToday;

  /// No description provided for @homeTake.
  ///
  /// In en, this message translates to:
  /// **'Take'**
  String get homeTake;

  /// No description provided for @homeDoseDue.
  ///
  /// In en, this message translates to:
  /// **'{strength}, due {time}'**
  String homeDoseDue(String strength, String time);

  /// No description provided for @homeSayTake.
  ///
  /// In en, this message translates to:
  /// **'Take {medicine} {strength}, due {time}'**
  String homeSayTake(String medicine, String strength, String time);

  /// No description provided for @homeSayTakeLate.
  ///
  /// In en, this message translates to:
  /// **'Take {medicine} {strength}, overdue since {time}'**
  String homeSayTakeLate(String medicine, String strength, String time);

  /// No description provided for @homeUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get homeUpToDate;

  /// No description provided for @homeAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done today'**
  String get homeAllDone;

  /// No description provided for @homeNextDose.
  ///
  /// In en, this message translates to:
  /// **'{medicine} at {time}'**
  String homeNextDose(String medicine, String time);

  /// No description provided for @homeNoAmount.
  ///
  /// In en, this message translates to:
  /// **'No dose recorded, ask your prescriber'**
  String get homeNoAmount;

  /// No description provided for @homeAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get homeAddMedicine;

  /// No description provided for @homeAllMedicines.
  ///
  /// In en, this message translates to:
  /// **'All medicines'**
  String get homeAllMedicines;

  /// No description provided for @homeDoseTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken {time}'**
  String homeDoseTaken(String time);

  /// No description provided for @homeDoseLate.
  ///
  /// In en, this message translates to:
  /// **'Late, {time}'**
  String homeDoseLate(String time);

  /// No description provided for @homeDoseLater.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String homeDoseLater(String time);

  /// No description provided for @homeReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get homeReadAll;

  /// No description provided for @homeAllRead.
  ///
  /// In en, this message translates to:
  /// **'All marked as read'**
  String get homeAllRead;

  /// No description provided for @homeNoNews.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get homeNoNews;

  /// No description provided for @homeNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get homeNew;

  /// No description provided for @homeEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get homeEarlier;

  /// No description provided for @homeNewsLow.
  ///
  /// In en, this message translates to:
  /// **'{medicine} running low'**
  String homeNewsLow(String medicine);

  /// No description provided for @homeConsentEnds.
  ///
  /// In en, this message translates to:
  /// **'Consent ends {day}'**
  String homeConsentEnds(String day);

  /// No description provided for @homeActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get homeActivity;

  /// No description provided for @homeNoActivity.
  ///
  /// In en, this message translates to:
  /// **'Nothing happened yet'**
  String get homeNoActivity;

  /// No description provided for @homeWhoSaw.
  ///
  /// In en, this message translates to:
  /// **'Who saw your records'**
  String get homeWhoSaw;

  /// No description provided for @homeEventAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String homeEventAdded(String name);

  /// No description provided for @homeEventFetched.
  ///
  /// In en, this message translates to:
  /// **'{name} fetched'**
  String homeEventFetched(String name);

  /// No description provided for @homeEventShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with {who}'**
  String homeEventShared(String who);

  /// No description provided for @homeEventRefill.
  ///
  /// In en, this message translates to:
  /// **'{medicine} refill'**
  String homeEventRefill(String medicine);

  /// No description provided for @homeEventVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit confirmed'**
  String get homeEventVisit;

  /// No description provided for @homeEventTest.
  ///
  /// In en, this message translates to:
  /// **'SOS test'**
  String get homeEventTest;

  /// No description provided for @homeEventSynced.
  ///
  /// In en, this message translates to:
  /// **'Records updated'**
  String get homeEventSynced;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get homeSearch;

  /// No description provided for @homeSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Records, doctors, medicines'**
  String get homeSearchAll;

  /// No description provided for @homeSearchRecords.
  ///
  /// In en, this message translates to:
  /// **'Search your records'**
  String get homeSearchRecords;

  /// No description provided for @homeSearchDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctor or speciality'**
  String get homeSearchDoctors;

  /// No description provided for @homeSearchMedicines.
  ///
  /// In en, this message translates to:
  /// **'Name of a medicine'**
  String get homeSearchMedicines;

  /// No description provided for @homeRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get homeRecent;

  /// No description provided for @homeForget.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get homeForget;

  /// No description provided for @homeNothingFor.
  ///
  /// In en, this message translates to:
  /// **'Nothing for “{text}”'**
  String homeNothingFor(String text);

  /// No description provided for @homeCheckSpelling.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling, or try another name.'**
  String get homeCheckSpelling;

  /// No description provided for @homeSearchEverywhere.
  ///
  /// In en, this message translates to:
  /// **'Search everywhere'**
  String get homeSearchEverywhere;

  /// No description provided for @homeAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String homeAllOf(int n);

  /// No description provided for @homeKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, record{Records} doctor{Doctors} medicine{Medicines} speciality{Specialities} bodyPart{Body map} other{{kind}}}'**
  String homeKind(String kind);

  /// No description provided for @homeInApp.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get homeInApp;

  /// No description provided for @homeBodyMap.
  ///
  /// In en, this message translates to:
  /// **'Body map'**
  String get homeBodyMap;

  /// No description provided for @homeAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get homeAddRecord;

  /// No description provided for @homeSayAddRecord.
  ///
  /// In en, this message translates to:
  /// **'Add a record'**
  String get homeSayAddRecord;

  /// No description provided for @homeCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get homeCheckIn;

  /// No description provided for @homeSayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in at a counter'**
  String get homeSayCheckIn;

  /// No description provided for @homeDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get homeDoctors;

  /// No description provided for @homeMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get homeMedicines;

  /// No description provided for @homeMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get homeMealPlan;

  /// No description provided for @homeNotTaking.
  ///
  /// In en, this message translates to:
  /// **'Not taking now'**
  String get homeNotTaking;

  /// No description provided for @homeEventReadings.
  ///
  /// In en, this message translates to:
  /// **'{n} readings added'**
  String homeEventReadings(int n);

  /// No description provided for @homeHealth.
  ///
  /// In en, this message translates to:
  /// **'Your health'**
  String get homeHealth;

  /// No description provided for @homeDoseLateAt.
  ///
  /// In en, this message translates to:
  /// **'{strength}, late, {time}'**
  String homeDoseLateAt(String strength, String time);

  /// No description provided for @homeLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String homeLeft(String amount);

  /// No description provided for @homeBrief.
  ///
  /// In en, this message translates to:
  /// **'Morning brief'**
  String get homeBrief;

  /// No description provided for @homeEventVisitOn.
  ///
  /// In en, this message translates to:
  /// **'Visit on {day} confirmed'**
  String homeEventVisitOn(String day);

  /// No description provided for @homePhotoOfRx.
  ///
  /// In en, this message translates to:
  /// **'Photo of a prescription'**
  String get homePhotoOfRx;

  /// No description provided for @homeNoDosesToday.
  ///
  /// In en, this message translates to:
  /// **'No doses today'**
  String get homeNoDosesToday;

  /// No description provided for @homeTodaysRx.
  ///
  /// In en, this message translates to:
  /// **'Today’s prescription'**
  String get homeTodaysRx;

  /// No description provided for @homeOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpen;

  /// No description provided for @homeNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get homeNext;

  /// No description provided for @homeNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get homeNotNow;

  /// No description provided for @homeStepContact.
  ///
  /// In en, this message translates to:
  /// **'Add an emergency contact'**
  String get homeStepContact;

  /// No description provided for @homeStepContactWhy.
  ///
  /// In en, this message translates to:
  /// **'Told when you press SOS'**
  String get homeStepContactWhy;

  /// No description provided for @homeStepMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Fill in your Medical ID'**
  String get homeStepMedicalId;

  /// No description provided for @homeStepMedicalIdWhy.
  ///
  /// In en, this message translates to:
  /// **'For whoever helps you'**
  String get homeStepMedicalIdWhy;

  /// No description provided for @homeRxMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine} other{{n} medicines}}'**
  String homeRxMedicines(int n);

  /// No description provided for @homeClinicCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code from my clinic'**
  String get homeClinicCode;

  /// No description provided for @insuranceTitle.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get insuranceTitle;

  /// No description provided for @insuranceAmount.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, lakh{{n} lakh} crore{{n} crore} other{{n}}}'**
  String insuranceAmount(String unit, String n);

  /// No description provided for @insuranceLeft.
  ///
  /// In en, this message translates to:
  /// **'of {cover} left'**
  String insuranceLeft(String cover);

  /// No description provided for @insuranceSayLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {cover} cover left'**
  String insuranceSayLeft(String left, String cover);

  /// No description provided for @insuranceUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} used, renews {day}'**
  String insuranceUsed(String used, String day);

  /// No description provided for @insuranceEnded.
  ///
  /// In en, this message translates to:
  /// **'This policy ended on {day}'**
  String insuranceEnded(String day);

  /// No description provided for @insuranceEndedDo.
  ///
  /// In en, this message translates to:
  /// **'Ask your insurer to renew it.'**
  String get insuranceEndedDo;

  /// No description provided for @insurancePolicy.
  ///
  /// In en, this message translates to:
  /// **'Policy'**
  String get insurancePolicy;

  /// No description provided for @insuranceNone.
  ///
  /// In en, this message translates to:
  /// **'No insurance here yet'**
  String get insuranceNone;

  /// No description provided for @insuranceNoneDo.
  ///
  /// In en, this message translates to:
  /// **'Our team can help you add it.'**
  String get insuranceNoneDo;

  /// No description provided for @insuranceAskUs.
  ///
  /// In en, this message translates to:
  /// **'Chat with us'**
  String get insuranceAskUs;

  /// No description provided for @insuranceClaims.
  ///
  /// In en, this message translates to:
  /// **'Claims'**
  String get insuranceClaims;

  /// No description provided for @insuranceNeedYou.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 needs you} other{{n} need you}}'**
  String insuranceNeedYou(int n);

  /// No description provided for @insuranceThisYear.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None this year} other{{n} this year}}'**
  String insuranceThisYear(int n);

  /// No description provided for @insuranceMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines without a hospital stay'**
  String get insuranceMedicines;

  /// No description provided for @insuranceCashless.
  ///
  /// In en, this message translates to:
  /// **'Cashless at'**
  String get insuranceCashless;

  /// No description provided for @insuranceAll.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String insuranceAll(int n);

  /// No description provided for @insuranceShowCard.
  ///
  /// In en, this message translates to:
  /// **'Show your card'**
  String get insuranceShowCard;

  /// No description provided for @insuranceMember.
  ///
  /// In en, this message translates to:
  /// **'Member number'**
  String get insuranceMember;

  /// No description provided for @insuranceGroup.
  ///
  /// In en, this message translates to:
  /// **'Group {number}'**
  String insuranceGroup(String number);

  /// No description provided for @insuranceDownload.
  ///
  /// In en, this message translates to:
  /// **'Download card'**
  String get insuranceDownload;

  /// No description provided for @insuranceClaimed.
  ///
  /// In en, this message translates to:
  /// **'{sum} this year'**
  String insuranceClaimed(String sum);

  /// No description provided for @insuranceStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, inReview{In review} documentsNeeded{Action needed} approved{Approved, not paid yet} settled{Paid} rejected{Refused} other{{status}}}'**
  String insuranceStatus(String status);

  /// No description provided for @insuranceNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount not known yet'**
  String get insuranceNoAmount;

  /// No description provided for @insuranceAsked.
  ///
  /// In en, this message translates to:
  /// **'{document, select, prescription{The insurer asks for the prescription} bill{The insurer asks for the bill} dischargeSummary{The insurer asks for the discharge summary} testReport{The insurer asks for the test report} other{The insurer asks for a document}}'**
  String insuranceAsked(String document);

  /// No description provided for @insuranceStepDone.
  ///
  /// In en, this message translates to:
  /// **'{step, select, preApprovalRequested{Approval asked for} submitted{Claim sent} documentsAsked{Insurer asked for a document} documentsSent{Document sent} documentsVerified{Documents checked} payoutReviewed{Payment checked} approved{Approved by the insurer} rejected{Refused by the insurer} settled{Paid} other{{step}}}'**
  String insuranceStepDone(String step);

  /// No description provided for @insuranceStepOpen.
  ///
  /// In en, this message translates to:
  /// **'{step, select, documentsSent{Waiting for your document} documentsVerified{Insurer is checking the documents} payoutReviewed{Insurer is checking the payment} approved{Waiting for the insurer to approve} settled{Waiting for the payment} other{Waiting for the insurer}}'**
  String insuranceStepOpen(String step);

  /// No description provided for @insuranceNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get insuranceNow;

  /// No description provided for @insuranceStands.
  ///
  /// In en, this message translates to:
  /// **'Where it stands'**
  String get insuranceStands;

  /// No description provided for @insuranceSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps and details'**
  String get insuranceSteps;

  /// No description provided for @insuranceReference.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get insuranceReference;

  /// No description provided for @insuranceKindOf.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get insuranceKindOf;

  /// No description provided for @insuranceKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, cashless{Cashless} reimbursement{Pay back} outpatient{Visit without a stay} other{{kind}}}'**
  String insuranceKind(String kind);

  /// No description provided for @insuranceStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get insuranceStarted;

  /// No description provided for @insuranceVia.
  ///
  /// In en, this message translates to:
  /// **'Sent through'**
  String get insuranceVia;

  /// No description provided for @insuranceRoute.
  ///
  /// In en, this message translates to:
  /// **'{route, select, nhcx{NHCX, the national claims exchange} other{The insurer}}'**
  String insuranceRoute(String route);

  /// No description provided for @insuranceUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload the document'**
  String get insuranceUpload;

  /// No description provided for @insuranceStart.
  ///
  /// In en, this message translates to:
  /// **'Start a claim'**
  String get insuranceStart;

  /// No description provided for @insuranceNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing needed from you'**
  String get insuranceNothing;

  /// No description provided for @insuranceNoClaims.
  ///
  /// In en, this message translates to:
  /// **'No claims yet'**
  String get insuranceNoClaims;

  /// No description provided for @insurancePaid.
  ///
  /// In en, this message translates to:
  /// **'Have you paid already?'**
  String get insurancePaid;

  /// No description provided for @insuranceNotPaid.
  ///
  /// In en, this message translates to:
  /// **'No, ask for cashless'**
  String get insuranceNotPaid;

  /// No description provided for @insuranceNotPaidSub.
  ///
  /// In en, this message translates to:
  /// **'Before a planned stay'**
  String get insuranceNotPaidSub;

  /// No description provided for @insurancePayBack.
  ///
  /// In en, this message translates to:
  /// **'Yes, pay me back'**
  String get insurancePayBack;

  /// No description provided for @insurancePayBackSub.
  ///
  /// In en, this message translates to:
  /// **'Upload the bills you paid'**
  String get insurancePayBackSub;

  /// No description provided for @insuranceDocument.
  ///
  /// In en, this message translates to:
  /// **'{document, select, prescription{Send the prescription} bill{Send the bill} dischargeSummary{Send the discharge summary} testReport{Send the test report} other{Send the document}}'**
  String insuranceDocument(String document);

  /// No description provided for @insuranceOnlyThis.
  ///
  /// In en, this message translates to:
  /// **'{insurer} gets this one file, for this claim only.'**
  String insuranceOnlyThis(String insurer);

  /// No description provided for @insuranceOnlyBills.
  ///
  /// In en, this message translates to:
  /// **'{insurer} gets these bills and facts, nothing else.'**
  String insuranceOnlyBills(String insurer);

  /// No description provided for @insuranceOnlyPlan.
  ///
  /// In en, this message translates to:
  /// **'{insurer} and the hospital get these facts, nothing else.'**
  String insuranceOnlyPlan(String insurer);

  /// No description provided for @insuranceInsurer.
  ///
  /// In en, this message translates to:
  /// **'Your insurer'**
  String get insuranceInsurer;

  /// No description provided for @insuranceSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {insurer}'**
  String insuranceSendTo(String insurer);

  /// No description provided for @insuranceSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get insuranceSending;

  /// No description provided for @insuranceSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {insurer}'**
  String insuranceSent(String insurer);

  /// No description provided for @insuranceAskCashless.
  ///
  /// In en, this message translates to:
  /// **'Ask for cashless'**
  String get insuranceAskCashless;

  /// No description provided for @insuranceHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get insuranceHospital;

  /// No description provided for @insuranceChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get insuranceChoose;

  /// No description provided for @insuranceTreatment.
  ///
  /// In en, this message translates to:
  /// **'Treatment'**
  String get insuranceTreatment;

  /// No description provided for @insuranceTreatmentHint.
  ///
  /// In en, this message translates to:
  /// **'As your doctor calls it'**
  String get insuranceTreatmentHint;

  /// No description provided for @insuranceFirstDay.
  ///
  /// In en, this message translates to:
  /// **'First day of the stay'**
  String get insuranceFirstDay;

  /// No description provided for @insuranceMissing.
  ///
  /// In en, this message translates to:
  /// **'{what, select, hospital{Choose the hospital} treatment{Write the treatment} day{Choose the day} title{Write what it was for} provider{Write who you paid} amount{Write the total in rupees} other{Add at least one bill}}'**
  String insuranceMissing(String what);

  /// No description provided for @insuranceGetBack.
  ///
  /// In en, this message translates to:
  /// **'Get your money back'**
  String get insuranceGetBack;

  /// No description provided for @insuranceFor.
  ///
  /// In en, this message translates to:
  /// **'What it was for'**
  String get insuranceFor;

  /// No description provided for @insuranceForHint.
  ///
  /// In en, this message translates to:
  /// **'Lab tests'**
  String get insuranceForHint;

  /// No description provided for @insurancePaidTo.
  ///
  /// In en, this message translates to:
  /// **'Who you paid'**
  String get insurancePaidTo;

  /// No description provided for @insuranceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total of the bills in ₹'**
  String get insuranceTotal;

  /// No description provided for @insuranceAddBill.
  ///
  /// In en, this message translates to:
  /// **'Add a bill'**
  String get insuranceAddBill;

  /// No description provided for @insuranceAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add the document'**
  String get insuranceAddFile;

  /// No description provided for @insuranceRefused.
  ///
  /// In en, this message translates to:
  /// **'{code, select, policy_not_active{This policy is not in force} already_requested{You already asked for this hospital and day} hospital_not_cashless{This hospital is not cashless any more} day_passed{This day has passed} bill_already_claimed{This bill is in another claim} claim_closed{This claim is closed} document_not_asked{The insurer already has this document} other{Check what you filled in}}'**
  String insuranceRefused(String code);

  /// No description provided for @insuranceMedicinesPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid for'**
  String get insuranceMedicinesPaid;

  /// No description provided for @insuranceMedicinesNot.
  ///
  /// In en, this message translates to:
  /// **'Not paid for'**
  String get insuranceMedicinesNot;

  /// No description provided for @medicinesTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicinesTitle;

  /// No description provided for @medicinesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get medicinesAdd;

  /// No description provided for @medicinesNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get medicinesNow;

  /// No description provided for @medicinesPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get medicinesPast;

  /// No description provided for @medicinesPastTitle.
  ///
  /// In en, this message translates to:
  /// **'Past medicines'**
  String get medicinesPastTitle;

  /// No description provided for @medicinesNone.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet'**
  String get medicinesNone;

  /// No description provided for @medicinesOrder.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Order 1 refill} other{Order {n} refills}}'**
  String medicinesOrder(int n);

  /// No description provided for @medicinesPharmacy.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get medicinesPharmacy;

  /// No description provided for @medicinesWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days, {share}% taken'**
  String medicinesWeek(int share);

  /// No description provided for @medicinesSayWeek.
  ///
  /// In en, this message translates to:
  /// **'Doses taken each day: {days}'**
  String medicinesSayWeek(String days);

  /// No description provided for @medicinesPapers.
  ///
  /// In en, this message translates to:
  /// **'Papers'**
  String get medicinesPapers;

  /// No description provided for @medicinesPapersNone.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get medicinesPapersNone;

  /// No description provided for @medicinesPapersSaved.
  ///
  /// In en, this message translates to:
  /// **'{n} saved'**
  String medicinesPapersSaved(int n);

  /// No description provided for @medicinesSayPapers.
  ///
  /// In en, this message translates to:
  /// **'Prescriptions on paper, {saved}'**
  String medicinesSayPapers(String saved);

  /// No description provided for @medicinesLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String medicinesLeft(String amount);

  /// No description provided for @medicinesNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'None left'**
  String get medicinesNoneLeft;

  /// No description provided for @medicinesLow.
  ///
  /// In en, this message translates to:
  /// **'Running low'**
  String get medicinesLow;

  /// No description provided for @medicinesSayOf.
  ///
  /// In en, this message translates to:
  /// **'{left} of {amount} left'**
  String medicinesSayOf(String left, String amount);

  /// No description provided for @medicinesOne.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicinesOne;

  /// No description provided for @medicinesGone.
  ///
  /// In en, this message translates to:
  /// **'This medicine is not in your list'**
  String get medicinesGone;

  /// No description provided for @medicinesAll.
  ///
  /// In en, this message translates to:
  /// **'All medicines'**
  String get medicinesAll;

  /// No description provided for @medicinesMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get medicinesMore;

  /// No description provided for @medicinesFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get medicinesFinished;

  /// No description provided for @medicinesCourseOver.
  ///
  /// In en, this message translates to:
  /// **'The course ended on {day}'**
  String medicinesCourseOver(String day);

  /// No description provided for @medicinesCourseLater.
  ///
  /// In en, this message translates to:
  /// **'Starts on {day}'**
  String medicinesCourseLater(String day);

  /// No description provided for @medicinesADay.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, tablet{Tablets a day} capsule{Capsules a day} lozenge{Lozenges a day} suppository{Suppositories a day} patch{Patches a day} drop{Drops a day} puff{Puffs a day} spray{Sprays a day} ml{mL a day} g{g a day} unit{Units a day} other{Doses a day}}'**
  String medicinesADay(String unit);

  /// No description provided for @medicinesNoAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount not recorded'**
  String get medicinesNoAmount;

  /// No description provided for @medicinesEachTime.
  ///
  /// In en, this message translates to:
  /// **'{amount} each time'**
  String medicinesEachTime(String amount);

  /// No description provided for @medicinesAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String medicinesAnd(String first, String last);

  /// No description provided for @medicinesAsNeeded.
  ///
  /// In en, this message translates to:
  /// **'As needed'**
  String get medicinesAsNeeded;

  /// No description provided for @medicinesOnceADay.
  ///
  /// In en, this message translates to:
  /// **'Once a day'**
  String get medicinesOnceADay;

  /// No description provided for @medicinesEveryHours.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every hour} other{Every {n} hours}}'**
  String medicinesEveryHours(int n);

  /// No description provided for @medicinesEveryMinutes.
  ///
  /// In en, this message translates to:
  /// **'Every {n} minutes'**
  String medicinesEveryMinutes(int n);

  /// No description provided for @medicinesKeepOn.
  ///
  /// In en, this message translates to:
  /// **'on for {time}'**
  String medicinesKeepOn(String time);

  /// No description provided for @medicinesHoursLong.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hour} other{{n} hours}}'**
  String medicinesHoursLong(int n);

  /// No description provided for @medicinesMinutesLong.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 minute} other{{n} minutes}}'**
  String medicinesMinutesLong(int n);

  /// No description provided for @medicinesNoSchedule.
  ///
  /// In en, this message translates to:
  /// **'No times recorded'**
  String get medicinesNoSchedule;

  /// No description provided for @medicinesReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get medicinesReminders;

  /// No description provided for @medicinesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get medicinesOff;

  /// No description provided for @medicinesOn.
  ///
  /// In en, this message translates to:
  /// **'{n} on'**
  String medicinesOn(int n);

  /// No description provided for @medicinesAlert.
  ///
  /// In en, this message translates to:
  /// **'Refill alert'**
  String get medicinesAlert;

  /// No description provided for @medicinesAt.
  ///
  /// In en, this message translates to:
  /// **'At {amount}'**
  String medicinesAt(String amount);

  /// No description provided for @medicinesSayAlert.
  ///
  /// In en, this message translates to:
  /// **'Refill alert at {amount} left'**
  String medicinesSayAlert(String amount);

  /// No description provided for @medicinesTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get medicinesTaken;

  /// No description provided for @medicinesTakenOf.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {all}'**
  String medicinesTakenOf(int taken, int all);

  /// No description provided for @medicinesSayTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken, {taken} of {all} doses in the last 14 days'**
  String medicinesSayTaken(int taken, int all);

  /// No description provided for @medicinesRefills.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No refills left, ask for more} =1{1 refill left} other{{n} refills left}}'**
  String medicinesRefills(int n);

  /// No description provided for @medicinesPrescribed.
  ///
  /// In en, this message translates to:
  /// **'Prescribed it'**
  String get medicinesPrescribed;

  /// No description provided for @medicinesLogDose.
  ///
  /// In en, this message translates to:
  /// **'Log a dose'**
  String get medicinesLogDose;

  /// No description provided for @medicinesOrderOne.
  ///
  /// In en, this message translates to:
  /// **'Order refill'**
  String get medicinesOrderOne;

  /// No description provided for @medicinesDoseSaved.
  ///
  /// In en, this message translates to:
  /// **'Dose saved, {left}'**
  String medicinesDoseSaved(String left);

  /// No description provided for @medicinesDoseLast.
  ///
  /// In en, this message translates to:
  /// **'Dose saved. That was the last one'**
  String get medicinesDoseLast;

  /// No description provided for @medicinesDoseCount.
  ///
  /// In en, this message translates to:
  /// **'Dose saved. Now correct your count'**
  String get medicinesDoseCount;

  /// No description provided for @medicinesUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get medicinesUndo;

  /// No description provided for @medicinesCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the count'**
  String get medicinesCorrect;

  /// No description provided for @medicinesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get medicinesEdit;

  /// No description provided for @medicinesFinish.
  ///
  /// In en, this message translates to:
  /// **'Mark as finished'**
  String get medicinesFinish;

  /// No description provided for @medicinesAgain.
  ///
  /// In en, this message translates to:
  /// **'Take it again'**
  String get medicinesAgain;

  /// No description provided for @medicinesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get medicinesDelete;

  /// No description provided for @medicinesMovedPast.
  ///
  /// In en, this message translates to:
  /// **'{medicine} moved to past medicines'**
  String medicinesMovedPast(String medicine);

  /// No description provided for @medicinesMovedNow.
  ///
  /// In en, this message translates to:
  /// **'{silent, select, true{{medicine} is back. Its reminders are off} other{{medicine} is back in your list}}'**
  String medicinesMovedNow(String medicine, String silent);

  /// No description provided for @medicinesDeleteAsk.
  ///
  /// In en, this message translates to:
  /// **'Delete {medicine}?'**
  String medicinesDeleteAsk(String medicine);

  /// No description provided for @medicinesDeleteSub.
  ///
  /// In en, this message translates to:
  /// **'Only stopping? Mark it as finished instead.'**
  String get medicinesDeleteSub;

  /// No description provided for @medicinesCountToo.
  ///
  /// In en, this message translates to:
  /// **'Count and doses are deleted'**
  String get medicinesCountToo;

  /// No description provided for @medicinesRemindersToo.
  ///
  /// In en, this message translates to:
  /// **'Reminders stop'**
  String get medicinesRemindersToo;

  /// No description provided for @medicinesDeleted.
  ///
  /// In en, this message translates to:
  /// **'{medicine} deleted'**
  String medicinesDeleted(String medicine);

  /// No description provided for @medicinesHowManyLeft.
  ///
  /// In en, this message translates to:
  /// **'How many are left?'**
  String get medicinesHowManyLeft;

  /// No description provided for @medicinesTellMe.
  ///
  /// In en, this message translates to:
  /// **'Tell me when this many are left'**
  String get medicinesTellMe;

  /// No description provided for @medicinesLess.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get medicinesLess;

  /// No description provided for @medicinesMoreOf.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get medicinesMoreOf;

  /// No description provided for @medicinesSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get medicinesSave;

  /// No description provided for @medicinesCountSet.
  ///
  /// In en, this message translates to:
  /// **'Count set to {amount}'**
  String medicinesCountSet(String amount);

  /// No description provided for @medicinesAlertSet.
  ///
  /// In en, this message translates to:
  /// **'Alert set at {amount}'**
  String medicinesAlertSet(String amount);

  /// No description provided for @medicinesTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {all} doses taken'**
  String medicinesTakenTitle(int taken, int all);

  /// No description provided for @medicinesLast14.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Last 14 days} other{Last 14 days, {n} missed}}'**
  String medicinesLast14(int n);

  /// No description provided for @medicinesSpan.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String medicinesSpan(String from, String to);

  /// No description provided for @medicinesAllTaken.
  ///
  /// In en, this message translates to:
  /// **'All taken'**
  String get medicinesAllTaken;

  /// No description provided for @medicinesNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get medicinesNotStarted;

  /// No description provided for @medicinesMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed on {days}'**
  String medicinesMissed(String days);

  /// No description provided for @medicinesMissedSome.
  ///
  /// In en, this message translates to:
  /// **'{day} ({n} of {all})'**
  String medicinesMissedSome(String day, int n, int all);

  /// No description provided for @medicinesNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet'**
  String get medicinesNoReminders;

  /// No description provided for @medicinesAddTime.
  ///
  /// In en, this message translates to:
  /// **'Add a time'**
  String get medicinesAddTime;

  /// No description provided for @medicinesAllReminders.
  ///
  /// In en, this message translates to:
  /// **'All reminders'**
  String get medicinesAllReminders;

  /// No description provided for @medicinesReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get medicinesReminder;

  /// No description provided for @medicinesSayReminder.
  ///
  /// In en, this message translates to:
  /// **'{name} reminder'**
  String medicinesSayReminder(String name);

  /// No description provided for @medicinesDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get medicinesDone;

  /// No description provided for @medicinesRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get medicinesRemove;

  /// No description provided for @medicinesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get medicinesName;

  /// No description provided for @medicinesTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get medicinesTime;

  /// No description provided for @medicinesDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get medicinesDays;

  /// No description provided for @medicinesPickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day'**
  String get medicinesPickDay;

  /// No description provided for @medicinesWeekdays.
  ///
  /// In en, this message translates to:
  /// **'weekdays'**
  String get medicinesWeekdays;

  /// No description provided for @medicinesWeekend.
  ///
  /// In en, this message translates to:
  /// **'weekend'**
  String get medicinesWeekend;

  /// No description provided for @medicinesCantRing.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so nothing would ring'**
  String get medicinesCantRing;

  /// No description provided for @medicinesSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get medicinesSettings;

  /// No description provided for @medicinesSaveShare.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, biosimilar{Biosimilar, save {share}%} other{Generic, save {share}%}}'**
  String medicinesSaveShare(String kind, int share);

  /// No description provided for @medicinesGenericInUse.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, biosimilar{Biosimilar for your next refill} other{Generic for your next refill}}'**
  String medicinesGenericInUse(String kind);

  /// No description provided for @medicinesSwitchedBack.
  ///
  /// In en, this message translates to:
  /// **'Your next refill is what is prescribed'**
  String get medicinesSwitchedBack;

  /// No description provided for @medicinesDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get medicinesDetails;

  /// No description provided for @medicinesIngredient.
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get medicinesIngredient;

  /// No description provided for @medicinesFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get medicinesFood;

  /// No description provided for @medicinesAnyFood.
  ///
  /// In en, this message translates to:
  /// **'With or without food'**
  String get medicinesAnyFood;

  /// No description provided for @medicinesLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get medicinesLength;

  /// No description provided for @medicinesNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get medicinesNotes;

  /// No description provided for @medicinesBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by'**
  String get medicinesBy;

  /// No description provided for @medicinesDaysLong.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String medicinesDaysLong(int n);

  /// No description provided for @medicinesOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get medicinesOngoing;

  /// No description provided for @medicinesFrom.
  ///
  /// In en, this message translates to:
  /// **'From {day}'**
  String medicinesFrom(String day);

  /// No description provided for @medicinesLengthFrom.
  ///
  /// In en, this message translates to:
  /// **'{length}, from {day}'**
  String medicinesLengthFrom(String length, String day);

  /// No description provided for @medicinesStep.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {all}'**
  String medicinesStep(int at, int all);

  /// No description provided for @medicinesHowStrong.
  ///
  /// In en, this message translates to:
  /// **'How strong is it?'**
  String get medicinesHowStrong;

  /// No description provided for @medicinesHowMuch.
  ///
  /// In en, this message translates to:
  /// **'How much each time?'**
  String get medicinesHowMuch;

  /// No description provided for @medicinesWhen.
  ///
  /// In en, this message translates to:
  /// **'When do you take it?'**
  String get medicinesWhen;

  /// No description provided for @medicinesRight.
  ///
  /// In en, this message translates to:
  /// **'Is this right?'**
  String get medicinesRight;

  /// No description provided for @medicinesNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get medicinesNext;

  /// No description provided for @medicinesAdded.
  ///
  /// In en, this message translates to:
  /// **'{medicine} added'**
  String medicinesAdded(String medicine);

  /// No description provided for @medicinesAddedSilent.
  ///
  /// In en, this message translates to:
  /// **'{medicine} added. Its reminders are off'**
  String medicinesAddedSilent(String medicine);

  /// No description provided for @medicinesChanged.
  ///
  /// In en, this message translates to:
  /// **'{medicine} saved'**
  String medicinesChanged(String medicine);

  /// No description provided for @medicinesClash.
  ///
  /// In en, this message translates to:
  /// **'You are allergic to {allergy}'**
  String medicinesClash(String allergy);

  /// No description provided for @medicinesClashDo.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor or pharmacist first.'**
  String get medicinesClashDo;

  /// No description provided for @medicinesPackName.
  ///
  /// In en, this message translates to:
  /// **'Name on the pack'**
  String get medicinesPackName;

  /// No description provided for @medicinesPackNameEg.
  ///
  /// In en, this message translates to:
  /// **'Such as Paracetamol'**
  String get medicinesPackNameEg;

  /// No description provided for @medicinesNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the medicine name'**
  String get medicinesNameMissing;

  /// No description provided for @medicinesWhatForm.
  ///
  /// In en, this message translates to:
  /// **'What form is it?'**
  String get medicinesWhatForm;

  /// No description provided for @medicinesFormMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick a form'**
  String get medicinesFormMissing;

  /// No description provided for @medicinesSayForms.
  ///
  /// In en, this message translates to:
  /// **'More, all {n} forms'**
  String medicinesSayForms(int n);

  /// No description provided for @medicinesAllForms.
  ///
  /// In en, this message translates to:
  /// **'All forms'**
  String get medicinesAllForms;

  /// No description provided for @medicinesFindForm.
  ///
  /// In en, this message translates to:
  /// **'Patch, spray, drip'**
  String get medicinesFindForm;

  /// No description provided for @medicinesNoForm.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches {text}. Try tablet, spray or patch.'**
  String medicinesNoForm(String text);

  /// No description provided for @medicinesFormGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, swallowed{Swallowed} openings{Nose, eyes, ears and more} skin{On the skin} breathed{Breathed in} needle{By needle} other{{group}}}'**
  String medicinesFormGroup(String group);

  /// No description provided for @medicinesPackStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength on the pack'**
  String get medicinesPackStrength;

  /// No description provided for @medicinesSuchAs.
  ///
  /// In en, this message translates to:
  /// **'Such as {example}'**
  String medicinesSuchAs(String example);

  /// No description provided for @medicinesStrengthWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter number and unit, such as {example}'**
  String medicinesStrengthWrong(String example);

  /// No description provided for @medicinesIngredientIf.
  ///
  /// In en, this message translates to:
  /// **'Active ingredient, if you know it'**
  String get medicinesIngredientIf;

  /// No description provided for @medicinesIngredientEg.
  ///
  /// In en, this message translates to:
  /// **'Such as Paracetamol'**
  String get medicinesIngredientEg;

  /// No description provided for @medicinesChecked.
  ///
  /// In en, this message translates to:
  /// **'Names are checked against your allergies'**
  String get medicinesChecked;

  /// No description provided for @medicinesNoAllergies.
  ///
  /// In en, this message translates to:
  /// **'You have no allergies recorded'**
  String get medicinesNoAllergies;

  /// No description provided for @medicinesNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked against your allergies'**
  String get medicinesNotChecked;

  /// No description provided for @medicinesByIf.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by, if anyone'**
  String get medicinesByIf;

  /// No description provided for @medicinesByEg.
  ///
  /// In en, this message translates to:
  /// **'Doctor’s name'**
  String get medicinesByEg;

  /// No description provided for @medicinesAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount in {unit}'**
  String medicinesAmount(String unit);

  /// No description provided for @medicinesAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'As your prescriber or the pack says'**
  String get medicinesAmountHelp;

  /// No description provided for @medicinesAmountWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter a number above 0'**
  String get medicinesAmountWrong;

  /// No description provided for @medicinesUnit.
  ///
  /// In en, this message translates to:
  /// **'Counted in'**
  String get medicinesUnit;

  /// No description provided for @medicinesHowTaken.
  ///
  /// In en, this message translates to:
  /// **'How is it taken?'**
  String get medicinesHowTaken;

  /// No description provided for @medicinesHowMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick how it is taken'**
  String get medicinesHowMissing;

  /// No description provided for @medicinesWhichSide.
  ///
  /// In en, this message translates to:
  /// **'{route, select, otic{Which ear?} other{Which eye?}}'**
  String medicinesWhichSide(String route);

  /// No description provided for @medicinesForEach.
  ///
  /// In en, this message translates to:
  /// **'{route, select, otic{For each ear} other{For each eye}}'**
  String medicinesForEach(String route);

  /// No description provided for @medicinesSideMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get medicinesSideMissing;

  /// No description provided for @medicinesDontKnow.
  ///
  /// In en, this message translates to:
  /// **'I don’t know'**
  String get medicinesDontKnow;

  /// No description provided for @medicinesDontKnowNote.
  ///
  /// In en, this message translates to:
  /// **'Then you can’t log a dose yet'**
  String get medicinesDontKnowNote;

  /// No description provided for @medicinesHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get medicinesHowOften;

  /// No description provided for @medicinesByTimes.
  ///
  /// In en, this message translates to:
  /// **'Times of day'**
  String get medicinesByTimes;

  /// No description provided for @medicinesByClock.
  ///
  /// In en, this message translates to:
  /// **'By the clock'**
  String get medicinesByClock;

  /// No description provided for @medicinesTimesMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one time of day'**
  String get medicinesTimesMissing;

  /// No description provided for @medicinesTimes.
  ///
  /// In en, this message translates to:
  /// **'Times'**
  String get medicinesTimes;

  /// No description provided for @medicinesDayNight.
  ///
  /// In en, this message translates to:
  /// **'day and night'**
  String get medicinesDayNight;

  /// No description provided for @medicinesHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get medicinesHours;

  /// No description provided for @medicinesMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get medicinesMinutes;

  /// No description provided for @medicinesMin.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get medicinesMin;

  /// No description provided for @medicinesNoFixed.
  ///
  /// In en, this message translates to:
  /// **'No fixed times'**
  String get medicinesNoFixed;

  /// No description provided for @medicinesNoFixedDo.
  ///
  /// In en, this message translates to:
  /// **'Log each dose. We count what is left.'**
  String get medicinesNoFixedDo;

  /// No description provided for @medicinesFoodAsk.
  ///
  /// In en, this message translates to:
  /// **'With food?'**
  String get medicinesFoodAsk;

  /// No description provided for @medicinesHowLong.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get medicinesHowLong;

  /// No description provided for @medicinesFirstDay.
  ///
  /// In en, this message translates to:
  /// **'First day'**
  String get medicinesFirstDay;

  /// No description provided for @medicinesNotesIf.
  ///
  /// In en, this message translates to:
  /// **'Notes, if any'**
  String get medicinesNotesIf;

  /// No description provided for @medicinesNotesEg.
  ///
  /// In en, this message translates to:
  /// **'Such as with a full glass of water'**
  String get medicinesNotesEg;

  /// No description provided for @medicinesHave.
  ///
  /// In en, this message translates to:
  /// **'You have'**
  String get medicinesHave;

  /// No description provided for @medicinesAlertAt.
  ///
  /// In en, this message translates to:
  /// **'Alert at'**
  String get medicinesAlertAt;

  /// No description provided for @medicinesYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get medicinesYou;

  /// No description provided for @medicinesSayWay.
  ///
  /// In en, this message translates to:
  /// **'Your health details would go to {who}. {partner}. Nothing is shared yet'**
  String medicinesSayWay(String who, String partner);

  /// No description provided for @medicinesShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with {who}?'**
  String medicinesShareWith(String who);

  /// No description provided for @medicinesPartner.
  ///
  /// In en, this message translates to:
  /// **'{linked, select, true{Free partner app, linked} other{Free partner app}}'**
  String medicinesPartner(String linked);

  /// No description provided for @medicinesConditions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No conditions} =1{1 condition} other{{n} conditions}}'**
  String medicinesConditions(int n);

  /// No description provided for @medicinesMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No medicines} =1{1 medicine} other{{n} medicines}}'**
  String medicinesMedicines(int n);

  /// No description provided for @medicinesOnlyNames.
  ///
  /// In en, this message translates to:
  /// **'{who} would see these names.'**
  String medicinesOnlyNames(String who);

  /// No description provided for @medicinesUntil.
  ///
  /// In en, this message translates to:
  /// **'{who} can collect them for {time}, and keeps what it has.'**
  String medicinesUntil(String who, String time);

  /// No description provided for @medicinesAllergiesNot.
  ///
  /// In en, this message translates to:
  /// **'Allergies are not sent. Tell {who}.'**
  String medicinesAllergiesNot(String who);

  /// No description provided for @medicinesAgree.
  ///
  /// In en, this message translates to:
  /// **'Share these, for meal plans that match'**
  String get medicinesAgree;

  /// No description provided for @medicinesEveryTime.
  ///
  /// In en, this message translates to:
  /// **'We ask every time'**
  String get medicinesEveryTime;

  /// No description provided for @medicinesShareOpen.
  ///
  /// In en, this message translates to:
  /// **'Share and open'**
  String get medicinesShareOpen;

  /// No description provided for @medicinesTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick this box first'**
  String get medicinesTickFirst;

  /// No description provided for @medicinesSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing…'**
  String get medicinesSharing;

  /// No description provided for @medicinesNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get medicinesNotNow;

  /// No description provided for @medicinesShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with {who} until {time}'**
  String medicinesShared(String who, String time);

  /// No description provided for @medicinesNotShared.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Nothing was shared'**
  String get medicinesNotShared;

  /// No description provided for @medicinesNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer yet. Press again, it shares only once'**
  String get medicinesNoAnswer;

  /// No description provided for @medicinesListChanged.
  ///
  /// In en, this message translates to:
  /// **'Your details have changed. Check them again'**
  String get medicinesListChanged;

  /// No description provided for @medicinesPartnerAway.
  ///
  /// In en, this message translates to:
  /// **'{who} can’t be reached. Nothing was shared'**
  String medicinesPartnerAway(String who);

  /// No description provided for @medicinesNothingToShare.
  ///
  /// In en, this message translates to:
  /// **'Nothing to share yet'**
  String get medicinesNothingToShare;

  /// No description provided for @medicinesNothingToShareDo.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine first. Then a meal plan can match it.'**
  String get medicinesNothingToShareDo;

  /// No description provided for @medicinesOnWay.
  ///
  /// In en, this message translates to:
  /// **'On its way'**
  String get medicinesOnWay;

  /// No description provided for @medicinesTakenToday.
  ///
  /// In en, this message translates to:
  /// **'taken today'**
  String get medicinesTakenToday;

  /// No description provided for @pharmacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get pharmacyTitle;

  /// No description provided for @pharmacyOrders.
  ///
  /// In en, this message translates to:
  /// **'Your orders'**
  String get pharmacyOrders;

  /// No description provided for @pharmacyNoMedicines.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet'**
  String get pharmacyNoMedicines;

  /// No description provided for @pharmacyAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get pharmacyAddMedicine;

  /// No description provided for @pharmacyNoneLeft.
  ///
  /// In en, this message translates to:
  /// **'None left'**
  String get pharmacyNoneLeft;

  /// No description provided for @pharmacyLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left'**
  String pharmacyLeft(String amount);

  /// No description provided for @pharmacyDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day left} other{{n} days left}}'**
  String pharmacyDaysLeft(int n);

  /// No description provided for @pharmacyRunsOutFirst.
  ///
  /// In en, this message translates to:
  /// **'{medicine} runs out first, {left}'**
  String pharmacyRunsOutFirst(String medicine, String left);

  /// No description provided for @pharmacyNext.
  ///
  /// In en, this message translates to:
  /// **'Next to run out'**
  String get pharmacyNext;

  /// No description provided for @pharmacyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pharmacyAll;

  /// No description provided for @pharmacySayAll.
  ///
  /// In en, this message translates to:
  /// **'All medicines'**
  String get pharmacySayAll;

  /// No description provided for @pharmacySayRefill.
  ///
  /// In en, this message translates to:
  /// **'{medicine}, {left}. Order a refill'**
  String pharmacySayRefill(String medicine, String left);

  /// No description provided for @pharmacyOrderDue.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Order 1 refill} other{Order {n} refills}}'**
  String pharmacyOrderDue(int n);

  /// No description provided for @pharmacyChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose refills'**
  String get pharmacyChoose;

  /// No description provided for @pharmacyUpload.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get pharmacyUpload;

  /// No description provided for @pharmacySayUpload.
  ///
  /// In en, this message translates to:
  /// **'Prescription, upload it'**
  String get pharmacySayUpload;

  /// No description provided for @pharmacySearch.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get pharmacySearch;

  /// No description provided for @pharmacySaySearch.
  ///
  /// In en, this message translates to:
  /// **'Medicines, search all'**
  String get pharmacySaySearch;

  /// No description provided for @pharmacyNear.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get pharmacyNear;

  /// No description provided for @pharmacySayNear.
  ///
  /// In en, this message translates to:
  /// **'Near you, pharmacies'**
  String get pharmacySayNear;

  /// No description provided for @pharmacyChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked by a pharmacist'**
  String get pharmacyChecked;

  /// No description provided for @pharmacyCheckedWhy.
  ///
  /// In en, this message translates to:
  /// **'Your prescriptions go with the order. A registered pharmacist checks them before dispatch. Sold by licensed pharmacies.'**
  String get pharmacyCheckedWhy;

  /// No description provided for @pharmacyFromHome.
  ///
  /// In en, this message translates to:
  /// **'Distance from your home'**
  String get pharmacyFromHome;

  /// No description provided for @pharmacyFromHere.
  ///
  /// In en, this message translates to:
  /// **'Distance from where you are'**
  String get pharmacyFromHere;

  /// No description provided for @pharmacyUseHere.
  ///
  /// In en, this message translates to:
  /// **'Use your location'**
  String get pharmacyUseHere;

  /// No description provided for @pharmacyLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off for this app'**
  String get pharmacyLocationOff;

  /// No description provided for @pharmacyOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get pharmacyOpenMap;

  /// No description provided for @pharmacyOnMap.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get pharmacyOnMap;

  /// No description provided for @pharmacyNoPlace.
  ///
  /// In en, this message translates to:
  /// **'Where should we look?'**
  String get pharmacyNoPlace;

  /// No description provided for @pharmacyNoPlaceWhy.
  ///
  /// In en, this message translates to:
  /// **'We don\'\'t have your home address yet.'**
  String get pharmacyNoPlaceWhy;

  /// No description provided for @pharmacyNoneNear.
  ///
  /// In en, this message translates to:
  /// **'No pharmacy near you'**
  String get pharmacyNoneNear;

  /// No description provided for @pharmacyKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String pharmacyKm(String km);

  /// No description provided for @pharmacyUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, min{min} h{h} km{km} other{{unit}}}'**
  String pharmacyUnit(String unit);

  /// No description provided for @pharmacyRefills.
  ///
  /// In en, this message translates to:
  /// **'Your refills'**
  String get pharmacyRefills;

  /// No description provided for @pharmacyStep.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of 3'**
  String pharmacyStep(int n);

  /// No description provided for @pharmacyPackOf.
  ///
  /// In en, this message translates to:
  /// **'pack of {n}'**
  String pharmacyPackOf(int n);

  /// No description provided for @pharmacySayNeedsRx.
  ///
  /// In en, this message translates to:
  /// **'needs a prescription'**
  String get pharmacySayNeedsRx;

  /// No description provided for @pharmacyAlreadyComing.
  ///
  /// In en, this message translates to:
  /// **'Already on its way'**
  String get pharmacyAlreadyComing;

  /// No description provided for @pharmacySignRx.
  ///
  /// In en, this message translates to:
  /// **'Prescription goes along'**
  String get pharmacySignRx;

  /// No description provided for @pharmacySignPack.
  ///
  /// In en, this message translates to:
  /// **'One pack each'**
  String get pharmacySignPack;

  /// No description provided for @pharmacySignCheck.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist checks'**
  String get pharmacySignCheck;

  /// No description provided for @pharmacyMore.
  ///
  /// In en, this message translates to:
  /// **'Order more medicines'**
  String get pharmacyMore;

  /// No description provided for @pharmacyNotDue.
  ///
  /// In en, this message translates to:
  /// **'Not due yet'**
  String get pharmacyNotDue;

  /// No description provided for @pharmacyDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pharmacyDone;

  /// No description provided for @pharmacyWhichRx.
  ///
  /// In en, this message translates to:
  /// **'Which need a prescription'**
  String get pharmacyWhichRx;

  /// No description provided for @pharmacyOnFile.
  ///
  /// In en, this message translates to:
  /// **'{names}. The one on file goes with the order.'**
  String pharmacyOnFile(String names);

  /// No description provided for @pharmacyChooseShop.
  ///
  /// In en, this message translates to:
  /// **'Choose a pharmacy, {amount}'**
  String pharmacyChooseShop(String amount);

  /// No description provided for @pharmacyPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick a medicine first'**
  String get pharmacyPickFirst;

  /// No description provided for @pharmacyNothingToOrder.
  ///
  /// In en, this message translates to:
  /// **'Nothing to refill'**
  String get pharmacyNothingToOrder;

  /// No description provided for @pharmacyNothingToOrderWhy.
  ///
  /// In en, this message translates to:
  /// **'Medicines you take now show here.'**
  String get pharmacyNothingToOrderWhy;

  /// No description provided for @pharmacyPaper.
  ///
  /// In en, this message translates to:
  /// **'Add the prescription'**
  String get pharmacyPaper;

  /// No description provided for @pharmacyPaperFor.
  ///
  /// In en, this message translates to:
  /// **'For {names}'**
  String pharmacyPaperFor(String names);

  /// No description provided for @pharmacyPaperAdded.
  ///
  /// In en, this message translates to:
  /// **'Prescription added'**
  String get pharmacyPaperAdded;

  /// No description provided for @pharmacyPaperFirst.
  ///
  /// In en, this message translates to:
  /// **'Add the prescription first'**
  String get pharmacyPaperFirst;

  /// No description provided for @pharmacyPaperWho.
  ///
  /// In en, this message translates to:
  /// **'Only the pharmacy you order from gets it.'**
  String get pharmacyPaperWho;

  /// No description provided for @pharmacyTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get pharmacyTakePhoto;

  /// No description provided for @pharmacyPicture.
  ///
  /// In en, this message translates to:
  /// **'Picture'**
  String get pharmacyPicture;

  /// No description provided for @pharmacyFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get pharmacyFile;

  /// No description provided for @pharmacyCameraOff.
  ///
  /// In en, this message translates to:
  /// **'The camera is off for this app'**
  String get pharmacyCameraOff;

  /// No description provided for @pharmacyUploading.
  ///
  /// In en, this message translates to:
  /// **'Sending your prescription'**
  String get pharmacyUploading;

  /// No description provided for @pharmacyFileBig.
  ///
  /// In en, this message translates to:
  /// **'That file is over 10 MB'**
  String get pharmacyFileBig;

  /// No description provided for @pharmacyFileKind.
  ///
  /// In en, this message translates to:
  /// **'Use a photo or a PDF'**
  String get pharmacyFileKind;

  /// No description provided for @pharmacyGenerics.
  ///
  /// In en, this message translates to:
  /// **'Cheaper generics'**
  String get pharmacyGenerics;

  /// No description provided for @pharmacyGenericsNote.
  ///
  /// In en, this message translates to:
  /// **'None replaces yours without an approval record.'**
  String get pharmacyGenericsNote;

  /// No description provided for @pharmacyGenericFor.
  ///
  /// In en, this message translates to:
  /// **'For {medicine}, {amount}'**
  String pharmacyGenericFor(String medicine, String amount);

  /// No description provided for @pharmacyBiosimilarFor.
  ///
  /// In en, this message translates to:
  /// **'Biosimilar for {medicine}, {amount}'**
  String pharmacyBiosimilarFor(String medicine, String amount);

  /// No description provided for @pharmacyBackTo.
  ///
  /// In en, this message translates to:
  /// **'Back to {medicine}'**
  String pharmacyBackTo(String medicine);

  /// No description provided for @pharmacyAsPrescribed.
  ///
  /// In en, this message translates to:
  /// **'As prescribed'**
  String get pharmacyAsPrescribed;

  /// No description provided for @pharmacySwitched.
  ///
  /// In en, this message translates to:
  /// **'Next time you get {medicine}'**
  String pharmacySwitched(String medicine);

  /// No description provided for @pharmacyNoGenerics.
  ///
  /// In en, this message translates to:
  /// **'No cheaper version found'**
  String get pharmacyNoGenerics;

  /// No description provided for @pharmacyHowSwitch.
  ///
  /// In en, this message translates to:
  /// **'How switching works'**
  String get pharmacyHowSwitch;

  /// No description provided for @pharmacyHowSame.
  ///
  /// In en, this message translates to:
  /// **'A generic should have the same ingredient, strength and form, at a lower price.'**
  String get pharmacyHowSame;

  /// No description provided for @pharmacyHowRecord.
  ///
  /// In en, this message translates to:
  /// **'We switch only with an approval record: who, number, date and source.'**
  String get pharmacyHowRecord;

  /// No description provided for @pharmacyHowCheck.
  ///
  /// In en, this message translates to:
  /// **'A pharmacist checks every switch before dispatch.'**
  String get pharmacyHowCheck;

  /// No description provided for @pharmacyHowDoctor.
  ///
  /// In en, this message translates to:
  /// **'Your doctor is told, and your prescription history shows it.'**
  String get pharmacyHowDoctor;

  /// No description provided for @pharmacyWhich.
  ///
  /// In en, this message translates to:
  /// **'Which pharmacy?'**
  String get pharmacyWhich;

  /// No description provided for @pharmacyHowGet.
  ///
  /// In en, this message translates to:
  /// **'How you get it'**
  String get pharmacyHowGet;

  /// No description provided for @pharmacyBring.
  ///
  /// In en, this message translates to:
  /// **'Bring it'**
  String get pharmacyBring;

  /// No description provided for @pharmacyCollect.
  ///
  /// In en, this message translates to:
  /// **'I collect it'**
  String get pharmacyCollect;

  /// No description provided for @pharmacyFastest.
  ///
  /// In en, this message translates to:
  /// **'Fastest'**
  String get pharmacyFastest;

  /// No description provided for @pharmacyNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get pharmacyNearest;

  /// No description provided for @pharmacyLowest.
  ///
  /// In en, this message translates to:
  /// **'lowest'**
  String get pharmacyLowest;

  /// No description provided for @pharmacySoldOut.
  ///
  /// In en, this message translates to:
  /// **'Not all in stock'**
  String get pharmacySoldOut;

  /// No description provided for @pharmacyAway.
  ///
  /// In en, this message translates to:
  /// **'away'**
  String get pharmacyAway;

  /// No description provided for @pharmacyReadyIn.
  ///
  /// In en, this message translates to:
  /// **'ready in about'**
  String get pharmacyReadyIn;

  /// No description provided for @pharmacyRated.
  ///
  /// In en, this message translates to:
  /// **'rated'**
  String get pharmacyRated;

  /// No description provided for @pharmacyInStock.
  ///
  /// In en, this message translates to:
  /// **'In stock'**
  String get pharmacyInStock;

  /// No description provided for @pharmacyAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{just now} =1{a minute ago} other{{n} min ago}}'**
  String pharmacyAgo(int n);

  /// No description provided for @pharmacyOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get pharmacyOnline;

  /// No description provided for @pharmacyDeliveryOnly.
  ///
  /// In en, this message translates to:
  /// **'delivery only'**
  String get pharmacyDeliveryOnly;

  /// No description provided for @pharmacyAlwaysOpen.
  ///
  /// In en, this message translates to:
  /// **'open day and night'**
  String get pharmacyAlwaysOpen;

  /// No description provided for @pharmacyToPayment.
  ///
  /// In en, this message translates to:
  /// **'Go to payment, {amount}'**
  String pharmacyToPayment(String amount);

  /// No description provided for @pharmacyNoShop.
  ///
  /// In en, this message translates to:
  /// **'No pharmacy has these now'**
  String get pharmacyNoShop;

  /// No description provided for @pharmacyNoShopWhy.
  ///
  /// In en, this message translates to:
  /// **'Choose fewer medicines, or try again later.'**
  String get pharmacyNoShopWhy;

  /// No description provided for @pharmacyNoCollect.
  ///
  /// In en, this message translates to:
  /// **'Nobody has these to collect'**
  String get pharmacyNoCollect;

  /// No description provided for @pharmacyNotForSale.
  ///
  /// In en, this message translates to:
  /// **'One of these can\'\'t be ordered'**
  String get pharmacyNotForSale;

  /// No description provided for @pharmacyChangeList.
  ///
  /// In en, this message translates to:
  /// **'Change the list'**
  String get pharmacyChangeList;

  /// No description provided for @pharmacyChooseAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose a pharmacy'**
  String get pharmacyChooseAnother;

  /// No description provided for @pharmacyPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get pharmacyPayment;

  /// No description provided for @pharmacyToShop.
  ///
  /// In en, this message translates to:
  /// **'To {pharmacy}'**
  String pharmacyToShop(String pharmacy);

  /// No description provided for @pharmacyFee.
  ///
  /// In en, this message translates to:
  /// **'{amount} delivery'**
  String pharmacyFee(String amount);

  /// No description provided for @pharmacyFreeDelivery.
  ///
  /// In en, this message translates to:
  /// **'Free delivery'**
  String get pharmacyFreeDelivery;

  /// No description provided for @pharmacyInsuranceOff.
  ///
  /// In en, this message translates to:
  /// **'less {amount} insurance'**
  String pharmacyInsuranceOff(String amount);

  /// No description provided for @pharmacyCollectCode.
  ///
  /// In en, this message translates to:
  /// **'Collect with your code'**
  String get pharmacyCollectCode;

  /// No description provided for @pharmacyPlace.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, home{Home} office{Office} other{Other place}}'**
  String pharmacyPlace(String kind);

  /// No description provided for @pharmacyNoAddress.
  ///
  /// In en, this message translates to:
  /// **'No address yet'**
  String get pharmacyNoAddress;

  /// No description provided for @pharmacyNoAddressWhy.
  ///
  /// In en, this message translates to:
  /// **'Add it in your account'**
  String get pharmacyNoAddressWhy;

  /// No description provided for @pharmacySoon.
  ///
  /// In en, this message translates to:
  /// **'{day}, in about {time}'**
  String pharmacySoon(String day, String time);

  /// No description provided for @pharmacyWindow.
  ///
  /// In en, this message translates to:
  /// **'{day}, {from} to {to}'**
  String pharmacyWindow(String day, String from, String to);

  /// No description provided for @pharmacyMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 medicine} other{{n} medicines}}'**
  String pharmacyMedicines(int n);

  /// No description provided for @pharmacySayPayWay.
  ///
  /// In en, this message translates to:
  /// **'{way}. Change how you pay'**
  String pharmacySayPayWay(String way);

  /// No description provided for @pharmacyBill.
  ///
  /// In en, this message translates to:
  /// **'The bill'**
  String get pharmacyBill;

  /// No description provided for @pharmacyBillMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get pharmacyBillMedicines;

  /// No description provided for @pharmacyBillDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get pharmacyBillDelivery;

  /// No description provided for @pharmacyFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get pharmacyFree;

  /// No description provided for @pharmacyBillBenefit.
  ///
  /// In en, this message translates to:
  /// **'{insurer} benefit, {share}%'**
  String pharmacyBillBenefit(String insurer, int share);

  /// No description provided for @pharmacyBillTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get pharmacyBillTotal;

  /// No description provided for @pharmacyMrp.
  ///
  /// In en, this message translates to:
  /// **'No price is above MRP. All taxes are in it.'**
  String get pharmacyMrp;

  /// No description provided for @pharmacyGenericsSave.
  ///
  /// In en, this message translates to:
  /// **'Generics save you {amount}. The pharmacist checks each switch before dispatch.'**
  String pharmacyGenericsSave(String amount);

  /// No description provided for @pharmacySeller.
  ///
  /// In en, this message translates to:
  /// **'Who sells this'**
  String get pharmacySeller;

  /// No description provided for @pharmacySoldBy.
  ///
  /// In en, this message translates to:
  /// **'Sold and sent by'**
  String get pharmacySoldBy;

  /// No description provided for @pharmacyLicence.
  ///
  /// In en, this message translates to:
  /// **'Drug licence'**
  String get pharmacyLicence;

  /// No description provided for @pharmacyLicenceMissing.
  ///
  /// In en, this message translates to:
  /// **'Number to come from the pharmacy'**
  String get pharmacyLicenceMissing;

  /// No description provided for @pharmacyPharmacist.
  ///
  /// In en, this message translates to:
  /// **'Pharmacist'**
  String get pharmacyPharmacist;

  /// No description provided for @pharmacyPharmacistMissing.
  ///
  /// In en, this message translates to:
  /// **'Name and registration to come'**
  String get pharmacyPharmacistMissing;

  /// No description provided for @pharmacySellerNote.
  ///
  /// In en, this message translates to:
  /// **'A pharmacist checks the order before dispatch. No Schedule X or NDPS medicines.'**
  String get pharmacySellerNote;

  /// No description provided for @pharmacySees.
  ///
  /// In en, this message translates to:
  /// **'{pharmacy} can see your prescription until {day}.'**
  String pharmacySees(String pharmacy, String day);

  /// No description provided for @pharmacyPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String pharmacyPay(String amount);

  /// No description provided for @pharmacyPayCash.
  ///
  /// In en, this message translates to:
  /// **'Order, pay {amount} on delivery'**
  String pharmacyPayCash(String amount);

  /// No description provided for @pharmacyTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again, {amount}'**
  String pharmacyTryAgain(String amount);

  /// No description provided for @pharmacyDeliverTo.
  ///
  /// In en, this message translates to:
  /// **'Deliver to'**
  String get pharmacyDeliverTo;

  /// No description provided for @pharmacyWhen.
  ///
  /// In en, this message translates to:
  /// **'When should it come?'**
  String get pharmacyWhen;

  /// No description provided for @pharmacyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get pharmacyChange;

  /// No description provided for @pharmacyGeneric.
  ///
  /// In en, this message translates to:
  /// **'generic'**
  String get pharmacyGeneric;

  /// No description provided for @pharmacyPlacing.
  ///
  /// In en, this message translates to:
  /// **'Placing your order'**
  String get pharmacyPlacing;

  /// No description provided for @pharmacyOneMoment.
  ///
  /// In en, this message translates to:
  /// **'One moment'**
  String get pharmacyOneMoment;

  /// No description provided for @pharmacyNotOrdered.
  ///
  /// In en, this message translates to:
  /// **'Nothing was ordered'**
  String get pharmacyNotOrdered;

  /// No description provided for @pharmacyRefused.
  ///
  /// In en, this message translates to:
  /// **'{code, select, quote_expired{Our prices were too old. Check the new total, then pay.} slot_gone{That time is gone. Choose another one.} out_of_stock{A medicine just ran out there. Choose another pharmacy.} address_not_served{They don\'\'t deliver there. Choose another address.} prescription_needed{A prescription is missing. Add it to your refills.} method_not_offered{You can\'\'t pay that way here. Choose another way.} order_expired{It took too long. Check the new total, then pay.} other{Check your order, then try again.}}'**
  String pharmacyRefused(String code);

  /// No description provided for @pharmacyNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get pharmacyNoAnswer;

  /// No description provided for @pharmacyNoAnswerWhy.
  ///
  /// In en, this message translates to:
  /// **'We can\'\'t say yet if your order arrived. Check again, it is only sent once.'**
  String get pharmacyNoAnswerWhy;

  /// No description provided for @pharmacyOfflineWhy.
  ///
  /// In en, this message translates to:
  /// **'Try again when you are back. The same order is only sent once.'**
  String get pharmacyOfflineWhy;

  /// No description provided for @pharmacyCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get pharmacyCheckAgain;

  /// No description provided for @pharmacyPlaced.
  ///
  /// In en, this message translates to:
  /// **'Order placed'**
  String get pharmacyPlaced;

  /// No description provided for @pharmacyIsChecking.
  ///
  /// In en, this message translates to:
  /// **'{pharmacy} is checking your prescription.'**
  String pharmacyIsChecking(String pharmacy);

  /// No description provided for @pharmacyIsPacking.
  ///
  /// In en, this message translates to:
  /// **'{pharmacy} is packing it.'**
  String pharmacyIsPacking(String pharmacy);

  /// No description provided for @pharmacyComesTo.
  ///
  /// In en, this message translates to:
  /// **'{when}, to {place}.'**
  String pharmacyComesTo(String when, String place);

  /// No description provided for @pharmacyWeTell.
  ///
  /// In en, this message translates to:
  /// **'We tell you when it is ready.'**
  String get pharmacyWeTell;

  /// No description provided for @pharmacyPaid.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get pharmacyPaid;

  /// No description provided for @pharmacyDueAtDoor.
  ///
  /// In en, this message translates to:
  /// **'due on delivery'**
  String get pharmacyDueAtDoor;

  /// No description provided for @pharmacyCountMedicines.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{medicine} other{medicines}}'**
  String pharmacyCountMedicines(int n);

  /// No description provided for @pharmacyNumberIs.
  ///
  /// In en, this message translates to:
  /// **'order'**
  String get pharmacyNumberIs;

  /// No description provided for @pharmacyTrack.
  ///
  /// In en, this message translates to:
  /// **'Track the order'**
  String get pharmacyTrack;

  /// No description provided for @pharmacyGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get pharmacyGoHome;

  /// No description provided for @pharmacyState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, awaitingPayment{Not paid yet} checkingPrescription{Checking your prescription} packing{Packing your order} outForDelivery{On its way} readyToCollect{Ready to collect} delivered{Delivered} collected{Collected} cancelled{Cancelled} other{{state}}}'**
  String pharmacyState(String state);

  /// No description provided for @pharmacyExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected around {time}'**
  String pharmacyExpected(String time);

  /// No description provided for @pharmacyReadyAround.
  ///
  /// In en, this message translates to:
  /// **'Ready around {time}'**
  String pharmacyReadyAround(String time);

  /// No description provided for @pharmacyPlannedFor.
  ///
  /// In en, this message translates to:
  /// **'Planned for {when}'**
  String pharmacyPlannedFor(String when);

  /// No description provided for @pharmacyAtCounter.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you at the counter'**
  String get pharmacyAtCounter;

  /// No description provided for @pharmacyNotPaid.
  ///
  /// In en, this message translates to:
  /// **'The pharmacy gets it once it is paid.'**
  String get pharmacyNotPaid;

  /// No description provided for @pharmacyCancelReason.
  ///
  /// In en, this message translates to:
  /// **'{why, select, notPaid{It was not paid in time. Nothing was ordered.} prescriptionRefused{The pharmacist could not accept your prescription.} outOfStock{The pharmacy ran out of a medicine.} byPerson{You cancelled it.} other{The pharmacy could not send it.}}'**
  String pharmacyCancelReason(String why);

  /// No description provided for @pharmacySentBack.
  ///
  /// In en, this message translates to:
  /// **'{amount} was sent back to you.'**
  String pharmacySentBack(String amount);

  /// No description provided for @pharmacyEstimatedTime.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get pharmacyEstimatedTime;

  /// No description provided for @pharmacyLater.
  ///
  /// In en, this message translates to:
  /// **'Later than expected'**
  String get pharmacyLater;

  /// No description provided for @pharmacyEstimate.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate'**
  String get pharmacyEstimate;

  /// No description provided for @pharmacySayPath.
  ///
  /// In en, this message translates to:
  /// **'Where your order stands'**
  String get pharmacySayPath;

  /// No description provided for @pharmacyStation.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, placed{Order placed} prescriptionChecked{Prescription checked} packed{Packed} outForDelivery{Out for delivery} delivered{Delivered} readyToCollect{Ready to collect} collected{Collected} other{{kind}}}'**
  String pharmacyStation(String kind);

  /// No description provided for @pharmacyStationNow.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, placed{Not paid yet} prescriptionChecked{Checking the prescription} packed{Packing} outForDelivery{On its way} readyToCollect{Ready to collect} other{{kind}}}'**
  String pharmacyStationNow(String kind);

  /// No description provided for @pharmacyAbout.
  ///
  /// In en, this message translates to:
  /// **'About {time}'**
  String pharmacyAbout(String time);

  /// No description provided for @pharmacyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get pharmacyYou;

  /// No description provided for @pharmacyVehicle.
  ///
  /// In en, this message translates to:
  /// **'{vehicle, select, motorbike{Motorbike} bicycle{Bicycle} car{Car} other{{vehicle}}}'**
  String pharmacyVehicle(String vehicle);

  /// No description provided for @pharmacyCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String pharmacyCall(String name);

  /// No description provided for @pharmacyCode.
  ///
  /// In en, this message translates to:
  /// **'Your code'**
  String get pharmacyCode;

  /// No description provided for @pharmacyCodeDoor.
  ///
  /// In en, this message translates to:
  /// **'Give it at the door'**
  String get pharmacyCodeDoor;

  /// No description provided for @pharmacyCodeCounter.
  ///
  /// In en, this message translates to:
  /// **'Show it at the counter'**
  String get pharmacyCodeCounter;

  /// No description provided for @pharmacyEveryStep.
  ///
  /// In en, this message translates to:
  /// **'Every step'**
  String get pharmacyEveryStep;

  /// No description provided for @pharmacyHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get pharmacyHelp;

  /// No description provided for @pharmacyInvoice.
  ///
  /// In en, this message translates to:
  /// **'Get the invoice'**
  String get pharmacyInvoice;

  /// No description provided for @pharmacyInvoiceLater.
  ///
  /// In en, this message translates to:
  /// **'The invoice comes once it is packed'**
  String get pharmacyInvoiceLater;

  /// No description provided for @pharmacyOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String pharmacyOrderNumber(String number);

  /// No description provided for @pharmacyAgain.
  ///
  /// In en, this message translates to:
  /// **'Order again'**
  String get pharmacyAgain;

  /// No description provided for @pharmacyNotFound.
  ///
  /// In en, this message translates to:
  /// **'We can\'\'t find this order'**
  String get pharmacyNotFound;

  /// No description provided for @pharmacyEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get pharmacyEarlier;

  /// No description provided for @pharmacyNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get pharmacyNoOrders;

  /// No description provided for @pharmacyNoOrdersWhy.
  ///
  /// In en, this message translates to:
  /// **'Your refills will show up here.'**
  String get pharmacyNoOrdersWhy;

  /// No description provided for @pharmacyOrderMore.
  ///
  /// In en, this message translates to:
  /// **'Order refills'**
  String get pharmacyOrderMore;

  /// No description provided for @pharmacyCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order'**
  String get pharmacyCancel;

  /// No description provided for @pharmacyCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get pharmacyCancelAsk;

  /// No description provided for @pharmacyCancelSub.
  ///
  /// In en, this message translates to:
  /// **'It is free. What you paid comes back.'**
  String get pharmacyCancelSub;

  /// No description provided for @pharmacyCancelLate.
  ///
  /// In en, this message translates to:
  /// **'It has left the pharmacy. You can refuse it at the door.'**
  String get pharmacyCancelLate;

  /// No description provided for @pharmacyCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get pharmacyCancelKeep;

  /// No description provided for @privacyArtefactBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get privacyArtefactBack;

  /// No description provided for @privacyArtefactLogged.
  ///
  /// In en, this message translates to:
  /// **'Every view logged'**
  String get privacyArtefactLogged;

  /// No description provided for @privacyArtefactStop.
  ///
  /// In en, this message translates to:
  /// **'Stop any time'**
  String get privacyArtefactStop;

  /// No description provided for @privacyArtefactSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get privacyArtefactSigned;

  /// No description provided for @privacyArtefactUnsigned.
  ///
  /// In en, this message translates to:
  /// **'Not signed yet'**
  String get privacyArtefactUnsigned;

  /// No description provided for @privacyArtefactDevelopers.
  ///
  /// In en, this message translates to:
  /// **'For developers'**
  String get privacyArtefactDevelopers;

  /// No description provided for @privacyArtefactRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw record'**
  String get privacyArtefactRaw;

  /// No description provided for @privacyArtefactFrom.
  ///
  /// In en, this message translates to:
  /// **'FHIR R4, from the ABDM consent manager'**
  String get privacyArtefactFrom;

  /// No description provided for @privacyArtefactCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get privacyArtefactCopy;

  /// No description provided for @privacyArtefactDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get privacyArtefactDownload;

  /// No description provided for @privacyArtefactCopied.
  ///
  /// In en, this message translates to:
  /// **'Raw record copied'**
  String get privacyArtefactCopied;

  /// No description provided for @privacyArtefactNotCopied.
  ///
  /// In en, this message translates to:
  /// **'Could not copy. Select the text instead'**
  String get privacyArtefactNotCopied;

  /// No description provided for @privacyArtefactVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify it with the HIE-CM public key.'**
  String get privacyArtefactVerify;

  /// No description provided for @privacyArtefactNoSignature.
  ///
  /// In en, this message translates to:
  /// **'Unsigned. The signature is added when you approve.'**
  String get privacyArtefactNoSignature;

  /// No description provided for @privacyKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{Visits} diagnosticReport{Tests} prescription{Medicines} dischargeSummary{Hospital stays} immunization{Vaccines} invoice{Bills} wellness{Wellness} healthDocument{Papers} other{{kind}}}'**
  String privacyKind(String kind);

  /// No description provided for @privacyLeft.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, hour{{n, plural, =0{Ends soon} =1{1 hour left} other{{n} hours left}}} day{{n, plural, =1{1 day left} other{{n} days left}}} other{{n, plural, =1{1 month left} other{{n} months left}}}}'**
  String privacyLeft(String unit, int n);

  /// No description provided for @privacyEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {day}'**
  String privacyEnds(String day);

  /// No description provided for @privacyWhoSaw.
  ///
  /// In en, this message translates to:
  /// **'Who looked'**
  String get privacyWhoSaw;

  /// No description provided for @privacyRights.
  ///
  /// In en, this message translates to:
  /// **'Your data rights'**
  String get privacyRights;

  /// No description provided for @privacyComplain.
  ///
  /// In en, this message translates to:
  /// **'Make a complaint'**
  String get privacyComplain;

  /// No description provided for @privacyNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get privacyNotNow;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyCanSee.
  ///
  /// In en, this message translates to:
  /// **'Can see your records'**
  String get privacyCanSee;

  /// No description provided for @privacySayViewer.
  ///
  /// In en, this message translates to:
  /// **'{name} can see some of your records, {left}'**
  String privacySayViewer(String name, String left);

  /// No description provided for @privacyNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody can open your records'**
  String get privacyNobody;

  /// No description provided for @privacyYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privacyYourData;

  /// No description provided for @privacyYourRights.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get privacyYourRights;

  /// No description provided for @privacySayYourRights.
  ///
  /// In en, this message translates to:
  /// **'Your rights: see, correct, erase, complain'**
  String get privacySayYourRights;

  /// No description provided for @privacyExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get privacyExport;

  /// No description provided for @privacySayExport.
  ///
  /// In en, this message translates to:
  /// **'Export all data, as PDF and FHIR'**
  String get privacySayExport;

  /// No description provided for @privacyStopAll.
  ///
  /// In en, this message translates to:
  /// **'Stop all sharing'**
  String get privacyStopAll;

  /// No description provided for @privacyStopAllAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop all sharing?'**
  String get privacyStopAllAsk;

  /// No description provided for @privacyStopAllStays.
  ///
  /// In en, this message translates to:
  /// **'Emergency access stays as you set it.'**
  String get privacyStopAllStays;

  /// No description provided for @privacyStopAllEnds.
  ///
  /// In en, this message translates to:
  /// **'Every share, consent and AI access ends now'**
  String get privacyStopAllEnds;

  /// No description provided for @privacyStopAllSeen.
  ///
  /// In en, this message translates to:
  /// **'What was seen or saved stays'**
  String get privacyStopAllSeen;

  /// No description provided for @privacyStopAllNext.
  ///
  /// In en, this message translates to:
  /// **'Next visits may ask again'**
  String get privacyStopAllNext;

  /// No description provided for @privacyStopAllDo.
  ///
  /// In en, this message translates to:
  /// **'Stop all'**
  String get privacyStopAllDo;

  /// No description provided for @privacyStopAllDone.
  ///
  /// In en, this message translates to:
  /// **'All shares and consents ended'**
  String get privacyStopAllDone;

  /// No description provided for @privacyStopAllNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing was shared'**
  String get privacyStopAllNone;

  /// No description provided for @privacyReceipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get privacyReceipt;

  /// No description provided for @privacyUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Check it, then try again'**
  String get privacyUnsure;

  /// No description provided for @privacyStopShareAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing with {name}?'**
  String privacyStopShareAsk(String name);

  /// No description provided for @privacyStopShareWhat.
  ///
  /// In en, this message translates to:
  /// **'{kinds}. Ends {day}.'**
  String privacyStopShareWhat(String kinds, String day);

  /// No description provided for @privacyStopShare.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get privacyStopShare;

  /// No description provided for @privacyStopShareDone.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer open them'**
  String privacyStopShareDone(String name);

  /// No description provided for @privacySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get privacySettings;

  /// No description provided for @privacyAssistants.
  ///
  /// In en, this message translates to:
  /// **'AI assistants'**
  String get privacyAssistants;

  /// No description provided for @privacyAssistantsOn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None} other{{n} on}}'**
  String privacyAssistantsOn(int n);

  /// No description provided for @privacySwitch.
  ///
  /// In en, this message translates to:
  /// **'{which, select, lock{Face or fingerprint lock} location{Location in SOS} usage{Usage data} other{Anonymous research}}'**
  String privacySwitch(String which);

  /// No description provided for @privacySwitchMeans.
  ///
  /// In en, this message translates to:
  /// **'{which, select, lock{Needed to open the app.} location{Sent only during an active SOS. Without it, say where you are.} usage{Counts how the app is used. Never holds health data.} other{Trends without your identity. Kept up to 24 months, deleted within 30 days of leaving.}}'**
  String privacySwitchMeans(String which);

  /// No description provided for @privacyDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get privacyDetails;

  /// No description provided for @privacyServers.
  ///
  /// In en, this message translates to:
  /// **'This phone reads your reports. Sharing, export and a backup use our servers.'**
  String get privacyServers;

  /// No description provided for @privacyResearchAsk.
  ///
  /// In en, this message translates to:
  /// **'Join anonymous research?'**
  String get privacyResearchAsk;

  /// No description provided for @privacyResearchSub.
  ///
  /// In en, this message translates to:
  /// **'Only trends, with your identity removed.'**
  String get privacyResearchSub;

  /// No description provided for @privacyResearchNames.
  ///
  /// In en, this message translates to:
  /// **'No name, contacts or documents'**
  String get privacyResearchNames;

  /// No description provided for @privacyResearchKept.
  ///
  /// In en, this message translates to:
  /// **'Kept up to 24 months'**
  String get privacyResearchKept;

  /// No description provided for @privacyResearchGone.
  ///
  /// In en, this message translates to:
  /// **'Deleted within 30 days of leaving'**
  String get privacyResearchGone;

  /// No description provided for @privacyResearchJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get privacyResearchJoin;

  /// No description provided for @privacySignOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out other devices'**
  String get privacySignOutOthers;

  /// No description provided for @privacySignOutAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign out other devices?'**
  String get privacySignOutAsk;

  /// No description provided for @privacySignOutStays.
  ///
  /// In en, this message translates to:
  /// **'This phone stays signed in.'**
  String get privacySignOutStays;

  /// No description provided for @privacySignOutLast.
  ///
  /// In en, this message translates to:
  /// **'Last used {day}'**
  String privacySignOutLast(String day);

  /// No description provided for @privacySignOutNone.
  ///
  /// In en, this message translates to:
  /// **'No other device is signed in'**
  String get privacySignOutNone;

  /// No description provided for @privacySignOutDo.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get privacySignOutDo;

  /// No description provided for @privacySignOutDone.
  ///
  /// In en, this message translates to:
  /// **'Signed out of all other devices'**
  String get privacySignOutDone;

  /// No description provided for @privacyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get privacyDelete;

  /// No description provided for @privacyDeleteAlso.
  ///
  /// In en, this message translates to:
  /// **'Also ends the use of your health data'**
  String get privacyDeleteAlso;

  /// No description provided for @privacyLogNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody has opened your records'**
  String get privacyLogNone;

  /// No description provided for @privacyLogYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get privacyLogYou;

  /// No description provided for @privacyLogExported.
  ///
  /// In en, this message translates to:
  /// **'Exported a copy'**
  String get privacyLogExported;

  /// No description provided for @privacyLogEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency access'**
  String get privacyLogEmergency;

  /// No description provided for @privacyLogReported.
  ///
  /// In en, this message translates to:
  /// **'{what}, reported'**
  String privacyLogReported(String what);

  /// No description provided for @privacyLogUnknown.
  ///
  /// In en, this message translates to:
  /// **'Someone you don’t know? Tap to report.'**
  String get privacyLogUnknown;

  /// No description provided for @privacyLogManage.
  ///
  /// In en, this message translates to:
  /// **'Manage consents'**
  String get privacyLogManage;

  /// No description provided for @privacyLogAllowedBy.
  ///
  /// In en, this message translates to:
  /// **'Allowed by'**
  String get privacyLogAllowedBy;

  /// No description provided for @privacyLogBasis.
  ///
  /// In en, this message translates to:
  /// **'{basis, select, consent{Your consent} emergency{Emergency access} other{You}}'**
  String privacyLogBasis(String basis);

  /// No description provided for @privacyLogAccessNow.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get privacyLogAccessNow;

  /// No description provided for @privacyLogEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {day}'**
  String privacyLogEndedOn(String day);

  /// No description provided for @privacyLogEndedEarly.
  ///
  /// In en, this message translates to:
  /// **'Ended early'**
  String get privacyLogEndedEarly;

  /// No description provided for @privacyLogGlass.
  ///
  /// In en, this message translates to:
  /// **'Also called Break the Glass.'**
  String get privacyLogGlass;

  /// No description provided for @privacyLogReportWhy.
  ///
  /// In en, this message translates to:
  /// **'Don’t know them? Report it, we look into it.'**
  String get privacyLogReportWhy;

  /// No description provided for @privacyLogReportedOn.
  ///
  /// In en, this message translates to:
  /// **'You reported this {day}. We look into it.'**
  String privacyLogReportedOn(String day);

  /// No description provided for @privacyLogStillOpen.
  ///
  /// In en, this message translates to:
  /// **'Reporting does not end their access.'**
  String get privacyLogStillOpen;

  /// No description provided for @privacyLogNotYou.
  ///
  /// In en, this message translates to:
  /// **'Was this not you? Tell us.'**
  String get privacyLogNotYou;

  /// No description provided for @privacyLogReport.
  ///
  /// In en, this message translates to:
  /// **'Report this'**
  String get privacyLogReport;

  /// No description provided for @privacyLogReportDone.
  ///
  /// In en, this message translates to:
  /// **'Reported. We look into it'**
  String get privacyLogReportDone;

  /// No description provided for @privacyLogAccess.
  ///
  /// In en, this message translates to:
  /// **'See their access'**
  String get privacyLogAccess;

  /// No description provided for @privacyLogWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get privacyLogWrite;

  /// No description provided for @privacyRules.
  ///
  /// In en, this message translates to:
  /// **'Laws and rules'**
  String get privacyRules;

  /// No description provided for @privacyRulesNot.
  ///
  /// In en, this message translates to:
  /// **'The list we work to, not a certificate'**
  String get privacyRulesNot;

  /// No description provided for @privacyRuleTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, privacy{Privacy} records{Records} care{Care} other{Security}}'**
  String privacyRuleTopic(String topic);

  /// No description provided for @privacyRuleName.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{DPDP Act 2023} abdm{ABDM} fhir{HL7 FHIR R4} telemedicine{Telemedicine} pharmacy{Pharmacy rules} consumer{Consumer rules} nhcx{NHCX} cert{IT Act and CERT-In} other{WCAG 2.1 AA}}'**
  String privacyRuleName(String rule);

  /// No description provided for @privacyRuleFull.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{Digital Personal Data Protection Act} abdm{Ayushman Bharat Digital Mission} fhir{Fast Healthcare Interoperability Resources} telemedicine{Telemedicine Practice Guidelines, India} pharmacy{Drugs and Cosmetics Act, Schedules H and H1} consumer{Consumer Protection (E-Commerce) Rules, 2020} nhcx{National Health Claims Exchange} cert{Information Technology Act, 2000, and CERT-In Directions, 2022} other{Web Content Accessibility Guidelines, and India’s IS 17802}}'**
  String privacyRuleFull(String rule);

  /// No description provided for @privacyRuleSay.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{India} abdm{India’s record network} fhir{Shared file format} telemedicine{Online visits} pharmacy{Selling medicines} consumer{Prices and refunds} nhcx{Insurance claims} cert{Cyber attacks} other{Usable by everyone}}'**
  String privacyRuleSay(String rule);

  /// No description provided for @privacyRuleWhat.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{India’s data protection law.} abdm{It links your records to one ABHA number. They are shared only with your consent.} fhir{The common format for health records. ABDM uses it too.} telemedicine{India’s rules for seeing a doctor online.} pharmacy{Who may sell medicines, and which need a prescription.} consumer{India’s rules for anyone who sells online.} nhcx{India’s shared system for sending claims to insurers.} cert{India’s law on keeping digital data safe.} other{Apps that people with disabilities can use.}}'**
  String privacyRuleWhat(String rule);

  /// No description provided for @privacyRuleAsks.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{A plain notice first\nWithdrawing as easy as agreeing\nWays to see, correct and erase\nSomeone you name to act for you\nLeaks told to you and the Data Protection Board\nA parent’s verified consent under 18} abdm{ABHA created, linked and checked\nEach record linked to its visit\nRecords fetched only with consent} fhir{Records other systems can read\nA copy you can take elsewhere} telemedicine{A registered doctor, with name, degree and number\nYour age and identity checked first\nYour consent before any recording\nNo Schedule X or narcotic drugs\nAdvice from a doctor, never from AI} pharmacy{Sale only by licensed pharmacies\nA pharmacist’s check on every order\nA prescription for Schedule H and H1\nGenerics only from licensed makers} consumer{Full price with taxes before you pay\nThe seller’s name and refund terms\nComplaints confirmed in 48 hours\nComplaints settled within a month} nhcx{Claims sent in one standard form\nCashless approval without paper\nClaim status from the insurer} cert{Attacks reported within 6 hours\nLogs kept in India for 180 days\nA yearly security audit from outside} other{Enough contrast to read every word\nNames for screen readers to speak\nText that can grow and still fit}}'**
  String privacyRuleAsks(String rule);

  /// No description provided for @privacyRuleDo.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{Use your data rights} abdm{Open ABHA} fhir{Export your data} telemedicine{Find a doctor} pharmacy{Open pharmacy} consumer{Make a complaint} other{See your claims}}'**
  String privacyRuleDo(String rule);

  /// No description provided for @privacyRuleAsksFor.
  ///
  /// In en, this message translates to:
  /// **'It asks for'**
  String get privacyRuleAsksFor;

  /// No description provided for @privacyRuleNoProof.
  ///
  /// In en, this message translates to:
  /// **'Not a certificate.'**
  String get privacyRuleNoProof;

  /// No description provided for @privacyRuleConsent.
  ///
  /// In en, this message translates to:
  /// **'See a consent record'**
  String get privacyRuleConsent;

  /// No description provided for @privacyYouCan.
  ///
  /// In en, this message translates to:
  /// **'What you can do'**
  String get privacyYouCan;

  /// No description provided for @privacyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and terms'**
  String get privacyNoticeTitle;

  /// No description provided for @privacyNoticeWhich.
  ///
  /// In en, this message translates to:
  /// **'Which text'**
  String get privacyNoticeWhich;

  /// No description provided for @privacyNoticeTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get privacyNoticeTerms;

  /// No description provided for @privacyNoticeNever.
  ///
  /// In en, this message translates to:
  /// **'Never sold. No ads.'**
  String get privacyNoticeNever;

  /// No description provided for @privacyNoticePart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, what{What we collect} who{Who receives it} other{How long we keep it}}'**
  String privacyNoticePart(String part);

  /// No description provided for @privacyNoticeWord.
  ///
  /// In en, this message translates to:
  /// **'{data, select, identity{Identity} health{Health} abha{ABHA} visits{Visits} orders{Orders} payments{Payments} location{Location} other{Device}}'**
  String privacyNoticeWord(String data);

  /// No description provided for @privacyNoticeName.
  ///
  /// In en, this message translates to:
  /// **'{data, select, identity{Identity and contact} health{Health records} abha{ABHA details} visits{Consultations} orders{Medicine orders} payments{Payments and insurance} location{Location} other{Device and security logs}}'**
  String privacyNoticeName(String data);

  /// No description provided for @privacyNoticeWhy.
  ///
  /// In en, this message translates to:
  /// **'{data, select, identity{Create your account and reach you} health{Store them and show only who you choose} abha{Fetch records over ABDM, with consent} visits{Run online visits. Recording needs a separate consent.} orders{Shared with the pharmacy you pick} payments{Take payment and file claims} location{Only during SOS or a nearby search} other{Keep your account secure. Kept 1 year.}}'**
  String privacyNoticeWhy(String data);

  /// No description provided for @privacyNoticeItems.
  ///
  /// In en, this message translates to:
  /// **'{data, select, identity{Name, date of birth, sex, mobile, email, address} health{Reports, prescriptions, allergies and conditions you add or link. Readings only if you share them.} abha{ABHA number and address, linked hospitals and labs, consent records} visits{Bookings, chat, consultation notes, e-prescriptions} orders{Prescriptions, items, delivery address} payments{Payment references, never card or UPI PINs. Policy details, claims.} location{Your position while an SOS is active or you search nearby} other{Device model, app version, IP address, access logs}}'**
  String privacyNoticeItems(String data);

  /// No description provided for @privacyNoticeTo.
  ///
  /// In en, this message translates to:
  /// **'{who, select, care{Doctors, pharmacies, insurer} abdm{Hospitals and labs} contacts{Emergency contacts} assistants{AI assistants} other{Processors}}'**
  String privacyNoticeTo(String who);

  /// No description provided for @privacyNoticeToWhen.
  ///
  /// In en, this message translates to:
  /// **'{who, select, care{Only what the task needs} abdm{Only under your ABDM consent} contacts{During an SOS you start} assistants{Only what you pick, for 7 days} other{Cloud, email and payments, for us}}'**
  String privacyNoticeToWhen(String who);

  /// No description provided for @privacyNoticeKept.
  ///
  /// In en, this message translates to:
  /// **'{what, select, vault{Your records} visits{Consultations} invoices{Invoices} other{Security logs}}'**
  String privacyNoticeKept(String what);

  /// No description provided for @privacyNoticeKeptFor.
  ///
  /// In en, this message translates to:
  /// **'{what, select, vault{Until you delete them} visits{3 years} invoices{As tax law requires} other{1 year}}'**
  String privacyNoticeKeptFor(String what);

  /// No description provided for @privacyNoticeChoices.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacyNoticeChoices;

  /// No description provided for @privacyNoticeWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw a consent'**
  String get privacyNoticeWithdraw;

  /// No description provided for @privacyNoticeAgain.
  ///
  /// In en, this message translates to:
  /// **'We ask again before any new use.'**
  String get privacyNoticeAgain;

  /// No description provided for @privacyNoticeVersion.
  ///
  /// In en, this message translates to:
  /// **'Notice {version}, DPDP Act, 2023'**
  String privacyNoticeVersion(String version);

  /// No description provided for @privacyNoticeSayVersion.
  ///
  /// In en, this message translates to:
  /// **'Read the full notice, version {version}, DPDP Act, 2023'**
  String privacyNoticeSayVersion(String version);

  /// No description provided for @privacyTermsNoSos.
  ///
  /// In en, this message translates to:
  /// **'Not an emergency service'**
  String get privacyTermsNoSos;

  /// No description provided for @privacyTermsName.
  ///
  /// In en, this message translates to:
  /// **'{term, select, doctors{Doctors are independent} pharmacies{Sold by licensed pharmacies} diagnosis{The app makes no diagnosis} fees{Fees show before you pay} other{18 or older}}'**
  String privacyTermsName(String term);

  /// No description provided for @privacyTermsSay.
  ///
  /// In en, this message translates to:
  /// **'{term, select, doctors{Registered. An online visit can’t replace a physical exam.} pharmacies{Some medicines need a prescription.} diagnosis{Ask a doctor before you act on a value.} fees{Fees and refunds are both shown before you pay.} other{A parent or guardian manages a child’s account.}}'**
  String privacyTermsSay(String term);

  /// No description provided for @privacyTermsLaw.
  ///
  /// In en, this message translates to:
  /// **'Governed by the laws of India'**
  String get privacyTermsLaw;

  /// No description provided for @privacyTermsFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full terms'**
  String get privacyTermsFull;

  /// No description provided for @privacyRightsFree.
  ///
  /// In en, this message translates to:
  /// **'Free. It never affects your care.'**
  String get privacyRightsFree;

  /// No description provided for @privacyRightsComing.
  ///
  /// In en, this message translates to:
  /// **'On its way by'**
  String get privacyRightsComing;

  /// No description provided for @privacyRightsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get privacyRightsReady;

  /// No description provided for @privacyRequestKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, summary{Data summary} download{Data export} other{Correction}}'**
  String privacyRequestKind(String kind);

  /// No description provided for @privacyRequestRef.
  ///
  /// In en, this message translates to:
  /// **'Ref {reference}'**
  String privacyRequestRef(String reference);

  /// No description provided for @privacyRequestSay.
  ///
  /// In en, this message translates to:
  /// **'{kind}, due by {day}, reference {reference}'**
  String privacyRequestSay(String kind, String day, String reference);

  /// No description provided for @privacyRequestFiles.
  ///
  /// In en, this message translates to:
  /// **'Tap a file to open it.'**
  String get privacyRequestFiles;

  /// No description provided for @privacyRequestAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get privacyRequestAnswered;

  /// No description provided for @privacySee.
  ///
  /// In en, this message translates to:
  /// **'See'**
  String get privacySee;

  /// No description provided for @privacySeeWhat.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get privacySeeWhat;

  /// No description provided for @privacySaySee.
  ///
  /// In en, this message translates to:
  /// **'See your data: what we hold and who receives it'**
  String get privacySaySee;

  /// No description provided for @privacyDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get privacyDownload;

  /// No description provided for @privacyDownloadIn.
  ///
  /// In en, this message translates to:
  /// **'In 2 days'**
  String get privacyDownloadIn;

  /// No description provided for @privacySayDownload.
  ///
  /// In en, this message translates to:
  /// **'Download your data, in 2 days, as PDF and FHIR R4'**
  String get privacySayDownload;

  /// No description provided for @privacyCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get privacyCorrect;

  /// No description provided for @privacyCorrectWhat.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get privacyCorrectWhat;

  /// No description provided for @privacyWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get privacyWithdraw;

  /// No description provided for @privacyWithdrawWhat.
  ///
  /// In en, this message translates to:
  /// **'A consent'**
  String get privacyWithdrawWhat;

  /// No description provided for @privacyNominee.
  ///
  /// In en, this message translates to:
  /// **'Nominee'**
  String get privacyNominee;

  /// No description provided for @privacyNomineeNone.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get privacyNomineeNone;

  /// No description provided for @privacySayNominee.
  ///
  /// In en, this message translates to:
  /// **'Nominee: {name}. Acts only if you die or can’t'**
  String privacySayNominee(String name);

  /// No description provided for @privacyErase.
  ///
  /// In en, this message translates to:
  /// **'Erase'**
  String get privacyErase;

  /// No description provided for @privacyEraseWhat.
  ///
  /// In en, this message translates to:
  /// **'For good'**
  String get privacyEraseWhat;

  /// No description provided for @privacySayErase.
  ///
  /// In en, this message translates to:
  /// **'Erase your data, for good. Closes your account'**
  String get privacySayErase;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyNotice;

  /// No description provided for @privacyAnswerIn.
  ///
  /// In en, this message translates to:
  /// **'Answer within {n} days'**
  String privacyAnswerIn(int n);

  /// No description provided for @privacyHeldTitle.
  ///
  /// In en, this message translates to:
  /// **'What we hold about you'**
  String get privacyHeldTitle;

  /// No description provided for @privacyHeldRecords.
  ///
  /// In en, this message translates to:
  /// **'records'**
  String get privacyHeldRecords;

  /// No description provided for @privacyHeldMedicines.
  ///
  /// In en, this message translates to:
  /// **'medicines'**
  String get privacyHeldMedicines;

  /// No description provided for @privacyHeldConsents.
  ///
  /// In en, this message translates to:
  /// **'ABHA consents'**
  String get privacyHeldConsents;

  /// No description provided for @privacyHeldProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get privacyHeldProfile;

  /// No description provided for @privacyHeldFact.
  ///
  /// In en, this message translates to:
  /// **'{fact, select, name{Name} birthDate{Date of birth} sex{Sex} mobile{Mobile} email{Email} other{Address}}'**
  String privacyHeldFact(String fact);

  /// No description provided for @privacyHeldAbha.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 hospital or lab linked} other{{n} hospitals and labs linked}}'**
  String privacyHeldAbha(int n);

  /// No description provided for @privacyHeldNoAbha.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get privacyHeldNoAbha;

  /// No description provided for @privacyHeldShared.
  ///
  /// In en, this message translates to:
  /// **'Shared with'**
  String get privacyHeldShared;

  /// No description provided for @privacyHeldNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody now'**
  String get privacyHeldNobody;

  /// No description provided for @privacyHeldProcessors.
  ///
  /// In en, this message translates to:
  /// **'Processors'**
  String get privacyHeldProcessors;

  /// No description provided for @privacyHeldPhone.
  ///
  /// In en, this message translates to:
  /// **'Readings and doses stay on this phone, unless you share them.'**
  String get privacyHeldPhone;

  /// No description provided for @privacyHeldCopy.
  ///
  /// In en, this message translates to:
  /// **'Send me the full copy'**
  String get privacyHeldCopy;

  /// No description provided for @privacyNomineeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a nominee'**
  String get privacyNomineeTitle;

  /// No description provided for @privacyNomineeWhat.
  ///
  /// In en, this message translates to:
  /// **'Uses your data rights if you die or can’t act. Change it any time.'**
  String get privacyNomineeWhat;

  /// No description provided for @privacyNomineeNever.
  ///
  /// In en, this message translates to:
  /// **'Never sees your records now.'**
  String get privacyNomineeNever;

  /// No description provided for @privacyNomineeChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose {name}'**
  String privacyNomineeChoose(String name);

  /// No description provided for @privacyNomineePick.
  ///
  /// In en, this message translates to:
  /// **'Pick one of your contacts'**
  String get privacyNomineePick;

  /// No description provided for @privacyNomineeIs.
  ///
  /// In en, this message translates to:
  /// **'{name} is your nominee'**
  String privacyNomineeIs(String name);

  /// No description provided for @privacyNomineeSet.
  ///
  /// In en, this message translates to:
  /// **'{name} is now your nominee'**
  String privacyNomineeSet(String name);

  /// No description provided for @privacyNomineeRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove nominee'**
  String get privacyNomineeRemove;

  /// No description provided for @privacyNomineeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Nominee removed'**
  String get privacyNomineeRemoved;

  /// No description provided for @privacyNomineeNoContacts.
  ///
  /// In en, this message translates to:
  /// **'Add an emergency contact first'**
  String get privacyNomineeNoContacts;

  /// No description provided for @privacyNomineeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a contact'**
  String get privacyNomineeAdd;

  /// No description provided for @privacyRelation.
  ///
  /// In en, this message translates to:
  /// **'{relation, select, spouse{Husband or wife} parent{Parent} sibling{Brother or sister} child{Child} friend{Friend} doctor{Doctor} other{Neighbour}}'**
  String privacyRelation(String relation);

  /// No description provided for @privacyCorrectTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct your data'**
  String get privacyCorrectTitle;

  /// No description provided for @privacyCorrectNow.
  ///
  /// In en, this message translates to:
  /// **'Name, phone, address'**
  String get privacyCorrectNow;

  /// No description provided for @privacyCorrectAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Change it yourself'**
  String get privacyCorrectAtOnce;

  /// No description provided for @privacyCorrectElse.
  ///
  /// In en, this message translates to:
  /// **'Something else, such as a record'**
  String get privacyCorrectElse;

  /// No description provided for @privacyCorrectHint.
  ///
  /// In en, this message translates to:
  /// **'What is wrong, and what is right?'**
  String get privacyCorrectHint;

  /// No description provided for @privacyCorrectMissing.
  ///
  /// In en, this message translates to:
  /// **'Write what is wrong'**
  String get privacyCorrectMissing;

  /// No description provided for @privacyTooLong.
  ///
  /// In en, this message translates to:
  /// **'Up to 2,000 letters'**
  String get privacyTooLong;

  /// No description provided for @privacyCorrectSend.
  ///
  /// In en, this message translates to:
  /// **'Ask to correct it'**
  String get privacyCorrectSend;

  /// No description provided for @privacyCorrectSent.
  ///
  /// In en, this message translates to:
  /// **'Asked. Answer by {day}'**
  String privacyCorrectSent(String day);

  /// No description provided for @privacySending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get privacySending;

  /// No description provided for @privacyComplainYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get privacyComplainYou;

  /// No description provided for @privacyOfficer.
  ///
  /// In en, this message translates to:
  /// **'Grievance Officer'**
  String get privacyOfficer;

  /// No description provided for @privacyOfficerNone.
  ///
  /// In en, this message translates to:
  /// **'To be added'**
  String get privacyOfficerNone;

  /// No description provided for @privacySayOfficer.
  ///
  /// In en, this message translates to:
  /// **'You write to our Grievance Officer in India: {name}'**
  String privacySayOfficer(String name);

  /// No description provided for @privacyComplainFirst.
  ///
  /// In en, this message translates to:
  /// **'Write to us first'**
  String get privacyComplainFirst;

  /// No description provided for @privacyComplainCare.
  ///
  /// In en, this message translates to:
  /// **'It never affects your care.'**
  String get privacyComplainCare;

  /// No description provided for @privacyLatest.
  ///
  /// In en, this message translates to:
  /// **'At the latest'**
  String get privacyLatest;

  /// No description provided for @privacyLatestHours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get privacyLatestHours;

  /// No description provided for @privacyLatestDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get privacyLatestDays;

  /// No description provided for @privacyLatestWhat.
  ///
  /// In en, this message translates to:
  /// **'{what, select, confirmed{Confirmed} resolved{Resolved} other{Data requests}}'**
  String privacyLatestWhat(String what);

  /// No description provided for @privacySayLatest.
  ///
  /// In en, this message translates to:
  /// **'{what} within {n} {unit}'**
  String privacySayLatest(String what, int n, String unit);

  /// No description provided for @privacyComplaints.
  ///
  /// In en, this message translates to:
  /// **'Your complaints'**
  String get privacyComplaints;

  /// No description provided for @privacyComplaintState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, sent{Sent, not confirmed yet} confirmed{Confirmed, answer by {day}} other{Answered}}'**
  String privacyComplaintState(String state, String day);

  /// No description provided for @privacyNotResolved.
  ///
  /// In en, this message translates to:
  /// **'Not resolved?'**
  String get privacyNotResolved;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'{body, select, board{Data Protection Board} abdm{ABDM grievance portal} council{State Medical Council or NMC} drugs{State Drugs Control} insurance{IRDAI Bima Bharosa} other{National Consumer Helpline}}'**
  String privacyBody(String body);

  /// No description provided for @privacyBodyFor.
  ///
  /// In en, this message translates to:
  /// **'{body, select, board{Use of your data} abdm{ABHA and consents} council{A doctor} drugs{A pharmacy or medicine} insurance{An insurance claim} other{Orders and refunds}}'**
  String privacyBodyFor(String body);

  /// No description provided for @privacyCallNumber.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String privacyCallNumber(String number);

  /// No description provided for @privacyOfficerAlso.
  ///
  /// In en, this message translates to:
  /// **'The Grievance Officer also answers for data protection.'**
  String get privacyOfficerAlso;

  /// No description provided for @privacyComplainWrite.
  ///
  /// In en, this message translates to:
  /// **'Write your complaint'**
  String get privacyComplainWrite;

  /// No description provided for @privacyComplainSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to write'**
  String get privacyComplainSignIn;

  /// No description provided for @privacyOfficerReach.
  ///
  /// In en, this message translates to:
  /// **'How to reach the Grievance Officer'**
  String get privacyOfficerReach;

  /// No description provided for @privacyOfficerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get privacyOfficerName;

  /// No description provided for @privacyOfficerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get privacyOfficerEmail;

  /// No description provided for @privacyOfficerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get privacyOfficerPhone;

  /// No description provided for @privacyOfficerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get privacyOfficerAddress;

  /// No description provided for @privacyOfficerWrite.
  ///
  /// In en, this message translates to:
  /// **'Write an email'**
  String get privacyOfficerWrite;

  /// No description provided for @privacyOfficerCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get privacyOfficerCall;

  /// No description provided for @privacyOfficerMissing.
  ///
  /// In en, this message translates to:
  /// **'Nobody is named yet. Your complaint in the app still counts.'**
  String get privacyOfficerMissing;

  /// No description provided for @privacyComplainAbout.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get privacyComplainAbout;

  /// No description provided for @privacyComplainTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, dataUse{Your data} abha{ABHA} doctor{A doctor} pharmacy{Pharmacy} insuranceClaim{Insurance} payment{Payment} other{Something else}}'**
  String privacyComplainTopic(String topic);

  /// No description provided for @privacyComplainTopicMissing.
  ///
  /// In en, this message translates to:
  /// **'Pick what it is about'**
  String get privacyComplainTopicMissing;

  /// No description provided for @privacyComplainText.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get privacyComplainText;

  /// No description provided for @privacyComplainTextMissing.
  ///
  /// In en, this message translates to:
  /// **'Write what happened'**
  String get privacyComplainTextMissing;

  /// No description provided for @privacyComplainAddFile.
  ///
  /// In en, this message translates to:
  /// **'Add a file'**
  String get privacyComplainAddFile;

  /// No description provided for @privacyComplainSend.
  ///
  /// In en, this message translates to:
  /// **'Send complaint'**
  String get privacyComplainSend;

  /// No description provided for @privacyComplainSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. Reference {reference}'**
  String privacyComplainSent(String reference);

  /// No description provided for @privacyComplaintSent.
  ///
  /// In en, this message translates to:
  /// **'{reference}, sent {day}'**
  String privacyComplaintSent(String reference, String day);

  /// No description provided for @privacyComplaintConfirmBy.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by {day}'**
  String privacyComplaintConfirmBy(String day);

  /// No description provided for @privacyComplaintAnswer.
  ///
  /// In en, this message translates to:
  /// **'Our answer'**
  String get privacyComplaintAnswer;

  /// No description provided for @privacyComplaintNext.
  ///
  /// In en, this message translates to:
  /// **'If we do not solve it'**
  String get privacyComplaintNext;

  /// No description provided for @privacyAiFrom.
  ///
  /// In en, this message translates to:
  /// **'{kinds}'**
  String privacyAiFrom(String kinds);

  /// No description provided for @privacyAiYours.
  ///
  /// In en, this message translates to:
  /// **'Your assistant'**
  String get privacyAiYours;

  /// No description provided for @privacyAiMany.
  ///
  /// In en, this message translates to:
  /// **'{n} assistants'**
  String privacyAiMany(int n);

  /// No description provided for @privacyAiNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get privacyAiNobody;

  /// No description provided for @privacyAiRecord.
  ///
  /// In en, this message translates to:
  /// **'Your records'**
  String get privacyAiRecord;

  /// No description provided for @privacyAiCanRead.
  ///
  /// In en, this message translates to:
  /// **'{who} can read: {kinds}'**
  String privacyAiCanRead(String who, String kinds);

  /// No description provided for @privacyAiNone.
  ///
  /// In en, this message translates to:
  /// **'No assistant can read'**
  String get privacyAiNone;

  /// No description provided for @privacyAiManyRead.
  ///
  /// In en, this message translates to:
  /// **'{n} can read'**
  String privacyAiManyRead(int n);

  /// No description provided for @privacyAiOnlyReads.
  ///
  /// In en, this message translates to:
  /// **'Only reads'**
  String get privacyAiOnlyReads;

  /// No description provided for @privacyAiEndsItself.
  ///
  /// In en, this message translates to:
  /// **'Ends by itself'**
  String get privacyAiEndsItself;

  /// No description provided for @privacyAiSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Ends after 7 days'**
  String get privacyAiSevenDays;

  /// No description provided for @privacyAiLastRead.
  ///
  /// In en, this message translates to:
  /// **'Read {when}'**
  String privacyAiLastRead(String when);

  /// No description provided for @privacyAiNotRead.
  ///
  /// In en, this message translates to:
  /// **'Has read nothing yet'**
  String get privacyAiNotRead;

  /// No description provided for @privacyAiNotBack.
  ///
  /// In en, this message translates to:
  /// **'What it has read cannot be taken back'**
  String get privacyAiNotBack;

  /// No description provided for @privacyAiConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect an assistant'**
  String get privacyAiConnect;

  /// No description provided for @privacyAiWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you to sign in to it'**
  String get privacyAiWaiting;

  /// No description provided for @privacyAiWaitingNothing.
  ///
  /// In en, this message translates to:
  /// **'It can read nothing yet.'**
  String get privacyAiWaitingNothing;

  /// No description provided for @privacyAiOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open the page again'**
  String get privacyAiOpenAgain;

  /// No description provided for @privacyAiRead.
  ///
  /// In en, this message translates to:
  /// **'Can read'**
  String get privacyAiRead;

  /// No description provided for @privacyAiCannot.
  ///
  /// In en, this message translates to:
  /// **'Cannot'**
  String get privacyAiCannot;

  /// No description provided for @privacyAiCannotWhat.
  ///
  /// In en, this message translates to:
  /// **'Sign, pay, share or delete'**
  String get privacyAiCannotWhat;

  /// No description provided for @privacyAiLast.
  ///
  /// In en, this message translates to:
  /// **'Last read'**
  String get privacyAiLast;

  /// No description provided for @privacyAiNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet'**
  String get privacyAiNothing;

  /// No description provided for @privacyAiEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get privacyAiEnds;

  /// No description provided for @privacyAiReads.
  ///
  /// In en, this message translates to:
  /// **'What it read'**
  String get privacyAiReads;

  /// No description provided for @privacyAiAllReads.
  ///
  /// In en, this message translates to:
  /// **'Who saw your records'**
  String get privacyAiAllReads;

  /// No description provided for @privacyAiNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked by us. It is not a doctor.'**
  String get privacyAiNotChecked;

  /// No description provided for @privacyAiStop.
  ///
  /// In en, this message translates to:
  /// **'Stop access'**
  String get privacyAiStop;

  /// No description provided for @privacyAiStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. It can no longer read'**
  String get privacyAiStopped;

  /// No description provided for @privacyAiGone.
  ///
  /// In en, this message translates to:
  /// **'It had already ended'**
  String get privacyAiGone;

  /// No description provided for @privacyAiPick.
  ///
  /// In en, this message translates to:
  /// **'What may it read?'**
  String get privacyAiPick;

  /// No description provided for @privacyAiPickPapers.
  ///
  /// In en, this message translates to:
  /// **'Papers include allergies and mental health notes.'**
  String get privacyAiPickPapers;

  /// No description provided for @privacyAiPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get privacyAiPickFirst;

  /// No description provided for @privacyAiGoOn.
  ///
  /// In en, this message translates to:
  /// **'Agree, pick the assistant'**
  String get privacyAiGoOn;

  /// No description provided for @privacyAiOpens.
  ///
  /// In en, this message translates to:
  /// **'A page opens. There you sign in to it.'**
  String get privacyAiOpens;

  /// No description provided for @privacyAiAdults.
  ///
  /// In en, this message translates to:
  /// **'Only for adults'**
  String get privacyAiAdults;

  /// No description provided for @privacyAiAdultsWhy.
  ///
  /// In en, this message translates to:
  /// **'Under 18, no assistant can be connected.'**
  String get privacyAiAdultsWhy;

  /// No description provided for @privacyAiBorn.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth first'**
  String get privacyAiBorn;

  /// No description provided for @privacyAiBornWhy.
  ///
  /// In en, this message translates to:
  /// **'Assistants are only for adults.'**
  String get privacyAiBornWhy;

  /// No description provided for @privacyAiBornAdd.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get privacyAiBornAdd;

  /// No description provided for @privacyManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get privacyManage;

  /// No description provided for @privacySayManage.
  ///
  /// In en, this message translates to:
  /// **'Manage who can see your records'**
  String get privacySayManage;

  /// No description provided for @privacyAiEvery.
  ///
  /// In en, this message translates to:
  /// **'Every read'**
  String get privacyAiEvery;

  /// No description provided for @privacyAiReadToday.
  ///
  /// In en, this message translates to:
  /// **'Read today, {time}'**
  String privacyAiReadToday(String time);

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileLanguageBoth.
  ///
  /// In en, this message translates to:
  /// **'English or हिन्दी'**
  String get profileLanguageBoth;

  /// No description provided for @profileLanguageSet.
  ///
  /// In en, this message translates to:
  /// **'The app is in English now'**
  String get profileLanguageSet;

  /// No description provided for @profileLanguageHere.
  ///
  /// In en, this message translates to:
  /// **'Changed on this phone only'**
  String get profileLanguageHere;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get profileTitle;

  /// No description provided for @profileSayEdit.
  ///
  /// In en, this message translates to:
  /// **'{name}, number ending {end}. Edit your details'**
  String profileSayEdit(String name, String end);

  /// No description provided for @profileMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Medical ID'**
  String get profileMedicalId;

  /// No description provided for @profileIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Incomplete'**
  String get profileIncomplete;

  /// No description provided for @profileAbha.
  ///
  /// In en, this message translates to:
  /// **'ABHA'**
  String get profileAbha;

  /// No description provided for @profileNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Not linked'**
  String get profileNotLinked;

  /// No description provided for @profileSayAbha.
  ///
  /// In en, this message translates to:
  /// **'ABHA, number ending {end}'**
  String profileSayAbha(String end);

  /// No description provided for @profileContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get profileContacts;

  /// No description provided for @profileContactsOf.
  ///
  /// In en, this message translates to:
  /// **'Contacts, {n}'**
  String profileContactsOf(int n);

  /// No description provided for @profileSayContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts, {n} saved'**
  String profileSayContacts(int n);

  /// No description provided for @profileNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get profileNoneYet;

  /// No description provided for @profileInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get profileInsurance;

  /// No description provided for @profileSayInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance, {insurer}'**
  String profileSayInsurance(String insurer);

  /// No description provided for @profileMainDoctor.
  ///
  /// In en, this message translates to:
  /// **'My doctor'**
  String get profileMainDoctor;

  /// No description provided for @profileSayMainDoctor.
  ///
  /// In en, this message translates to:
  /// **'My doctor, {name}'**
  String profileSayMainDoctor(Object name);

  /// No description provided for @profileNotChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get profileNotChosen;

  /// No description provided for @profileFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get profileFamily;

  /// No description provided for @profileSayFamily.
  ///
  /// In en, this message translates to:
  /// **'Family and sharing'**
  String get profileSayFamily;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profilePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get profilePrivacy;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get profileReminders;

  /// No description provided for @profileDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get profileDevices;

  /// No description provided for @profileSayDevices.
  ///
  /// In en, this message translates to:
  /// **'Devices, where your readings come from'**
  String get profileSayDevices;

  /// No description provided for @profileThisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get profileThisPhone;

  /// No description provided for @profileSayThisPhone.
  ///
  /// In en, this message translates to:
  /// **'This phone, what works on it'**
  String get profileSayThisPhone;

  /// No description provided for @profileLanguageName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileLanguageName;

  /// No description provided for @profileHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get profileHelp;

  /// No description provided for @profileLaws.
  ///
  /// In en, this message translates to:
  /// **'Laws'**
  String get profileLaws;

  /// No description provided for @profileSayLaws.
  ///
  /// In en, this message translates to:
  /// **'Laws and rules we design for'**
  String get profileSayLaws;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSignOutAsk.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get profileSignOutAsk;

  /// No description provided for @profileSignOutSub.
  ///
  /// In en, this message translates to:
  /// **'This deletes what is only on this phone:'**
  String get profileSignOutSub;

  /// No description provided for @profileSignOutReadings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get profileSignOutReadings;

  /// No description provided for @profileSignOutDoses.
  ///
  /// In en, this message translates to:
  /// **'Doses taken'**
  String get profileSignOutDoses;

  /// No description provided for @profileStay.
  ///
  /// In en, this message translates to:
  /// **'Stay signed in'**
  String get profileStay;

  /// No description provided for @profileSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You are signed out'**
  String get profileSignedOut;

  /// No description provided for @profileDetails.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get profileDetails;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileName;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get profilePhone;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileBirthDate;

  /// No description provided for @profileSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get profileSex;

  /// No description provided for @profileSexIs.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, male{Male} female{Female} other{Other}}'**
  String profileSexIs(String sex);

  /// No description provided for @profileNotGiven.
  ///
  /// In en, this message translates to:
  /// **'Not given'**
  String get profileNotGiven;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @profileUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked, so not for signing in yet'**
  String get profileUnchecked;

  /// No description provided for @profileFault.
  ///
  /// In en, this message translates to:
  /// **'{field, select, name{Enter your name} phone{Enter a full phone number} email{Enter a full email address} birthDate{This day is still to come} other{Check this}}'**
  String profileFault(String field);

  /// No description provided for @profileSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSave;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Your details are saved'**
  String get profileSaved;

  /// No description provided for @profileSavedPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved. The new number is not checked.'**
  String get profileSavedPhone;

  /// No description provided for @profileSavedEmail.
  ///
  /// In en, this message translates to:
  /// **'Saved. The new email is not checked.'**
  String get profileSavedEmail;

  /// No description provided for @profileSavedBoth.
  ///
  /// In en, this message translates to:
  /// **'Saved. The new number and email are not checked.'**
  String get profileSavedBoth;

  /// No description provided for @profileLeaveAsk.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get profileLeaveAsk;

  /// No description provided for @profileLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get profileLeave;

  /// No description provided for @profileKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get profileKeepEditing;

  /// No description provided for @profileCare.
  ///
  /// In en, this message translates to:
  /// **'Your care'**
  String get profileCare;

  /// No description provided for @profileSos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get profileSos;

  /// No description provided for @profileAlwaysOn.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get profileAlwaysOn;

  /// No description provided for @profileTestResults.
  ///
  /// In en, this message translates to:
  /// **'Test results'**
  String get profileTestResults;

  /// No description provided for @profileMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get profileMedicines;

  /// No description provided for @profileSayDoses.
  ///
  /// In en, this message translates to:
  /// **'Medicines, dose reminders'**
  String get profileSayDoses;

  /// No description provided for @profileVisits.
  ///
  /// In en, this message translates to:
  /// **'Visits'**
  String get profileVisits;

  /// No description provided for @profileSharedRecords.
  ///
  /// In en, this message translates to:
  /// **'Shared records'**
  String get profileSharedRecords;

  /// No description provided for @profileNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get profileNews;

  /// No description provided for @profileHealthTips.
  ///
  /// In en, this message translates to:
  /// **'Health tips'**
  String get profileHealthTips;

  /// No description provided for @profileProductNews.
  ///
  /// In en, this message translates to:
  /// **'Product news'**
  String get profileProductNews;

  /// No description provided for @profileNoneSet.
  ///
  /// In en, this message translates to:
  /// **'None set'**
  String get profileNoneSet;

  /// No description provided for @profileNoDoseRings.
  ///
  /// In en, this message translates to:
  /// **'No dose rings'**
  String get profileNoDoseRings;

  /// No description provided for @profileSilenceAsk.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Silence your dose reminder?} other{Silence {n} dose reminders?}}'**
  String profileSilenceAsk(int n);

  /// No description provided for @profileSilenceSub.
  ///
  /// In en, this message translates to:
  /// **'This phone will not ring for any dose.'**
  String get profileSilenceSub;

  /// No description provided for @profileSilence.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get profileSilence;

  /// No description provided for @profileKeepRinging.
  ///
  /// In en, this message translates to:
  /// **'Keep them on'**
  String get profileKeepRinging;

  /// No description provided for @profileOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone'**
  String get profileOnlyHere;

  /// No description provided for @profileOnlyHereWhy.
  ///
  /// In en, this message translates to:
  /// **'If you lose it, your readings are gone.'**
  String get profileOnlyHereWhy;

  /// No description provided for @profileSkill.
  ///
  /// In en, this message translates to:
  /// **'{skill, select, trends{Trends and alerts} readReports{Read lab reports} speech{Hindi and English speech} plainWords{Plain words} other{{skill}}}'**
  String profileSkill(String skill);

  /// No description provided for @profileOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get profileOn;

  /// No description provided for @profileOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get profileOff;

  /// No description provided for @profileGet.
  ///
  /// In en, this message translates to:
  /// **'Get'**
  String get profileGet;

  /// No description provided for @profileSayGet.
  ///
  /// In en, this message translates to:
  /// **'Get {what}'**
  String profileSayGet(String what);

  /// No description provided for @profileGetting.
  ///
  /// In en, this message translates to:
  /// **'On its way'**
  String get profileGetting;

  /// No description provided for @profileWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Downloads on Wi-Fi only'**
  String get profileWifiOnly;

  /// No description provided for @profileRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {what}?'**
  String profileRemoveAsk(String what);

  /// No description provided for @profileRemoveSub.
  ///
  /// In en, this message translates to:
  /// **'You can get it again any time.'**
  String get profileRemoveSub;

  /// No description provided for @profileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get profileRemove;

  /// No description provided for @profileIfYes.
  ///
  /// In en, this message translates to:
  /// **'Only if you say yes'**
  String get profileIfYes;

  /// No description provided for @profileBackup.
  ///
  /// In en, this message translates to:
  /// **'Locked backup'**
  String get profileBackup;

  /// No description provided for @profileNoCopy.
  ///
  /// In en, this message translates to:
  /// **'No copy made yet'**
  String get profileNoCopy;

  /// No description provided for @profileBackupAsk.
  ///
  /// In en, this message translates to:
  /// **'Keep a locked backup?'**
  String get profileBackupAsk;

  /// No description provided for @profileBackupSub.
  ///
  /// In en, this message translates to:
  /// **'You can switch it off any time.'**
  String get profileBackupSub;

  /// No description provided for @profileBackupWhat.
  ///
  /// In en, this message translates to:
  /// **'Readings, doses, reminders'**
  String get profileBackupWhat;

  /// No description provided for @profileBackupLeaves.
  ///
  /// In en, this message translates to:
  /// **'A copy leaves this phone'**
  String get profileBackupLeaves;

  /// No description provided for @profileBackupNoShare.
  ///
  /// In en, this message translates to:
  /// **'Not shared with anyone'**
  String get profileBackupNoShare;

  /// No description provided for @profileBackupDo.
  ///
  /// In en, this message translates to:
  /// **'Switch on backup'**
  String get profileBackupDo;

  /// No description provided for @profileNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get profileNotNow;

  /// No description provided for @profileBackupOffAsk.
  ///
  /// In en, this message translates to:
  /// **'Switch off backup?'**
  String get profileBackupOffAsk;

  /// No description provided for @profileBackupOffSub.
  ///
  /// In en, this message translates to:
  /// **'Your readings stay on this phone only.'**
  String get profileBackupOffSub;

  /// No description provided for @profileBackupOff.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get profileBackupOff;

  /// No description provided for @profileBackupIsOff.
  ///
  /// In en, this message translates to:
  /// **'Backup is off'**
  String get profileBackupIsOff;

  /// No description provided for @profileLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get profileLook;

  /// No description provided for @profileSayLook.
  ///
  /// In en, this message translates to:
  /// **'Look, light or dark, and clear edges'**
  String get profileSayLook;

  /// No description provided for @profileLookPhone.
  ///
  /// In en, this message translates to:
  /// **'As phone'**
  String get profileLookPhone;

  /// No description provided for @profileLookLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get profileLookLight;

  /// No description provided for @profileLookDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get profileLookDark;

  /// No description provided for @profileClearEdges.
  ///
  /// In en, this message translates to:
  /// **'Clear edges'**
  String get profileClearEdges;

  /// No description provided for @profileClearEdgesWhy.
  ///
  /// In en, this message translates to:
  /// **'For bright sun'**
  String get profileClearEdgesWhy;

  /// No description provided for @profileNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Without internet'**
  String get profileNoInternet;

  /// No description provided for @profileCopies.
  ///
  /// In en, this message translates to:
  /// **'Keep copies'**
  String get profileCopies;

  /// No description provided for @profileCopiesOf.
  ///
  /// In en, this message translates to:
  /// **'Medicines, visits, records, cards'**
  String get profileCopiesOf;

  /// No description provided for @profileCopiesOff.
  ///
  /// In en, this message translates to:
  /// **'Off, for a shared phone'**
  String get profileCopiesOff;

  /// No description provided for @profileToCheck.
  ///
  /// In en, this message translates to:
  /// **'{n} to check'**
  String profileToCheck(int n);

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @recordsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a record'**
  String get recordsAdd;

  /// No description provided for @recordsLoading.
  ///
  /// In en, this message translates to:
  /// **'Opening your records…'**
  String get recordsLoading;

  /// No description provided for @recordsSearch.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Search 1 record} other{Search {n} records}}'**
  String recordsSearch(int n);

  /// No description provided for @recordsCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 record} other{{n} records}}'**
  String recordsCount(int n);

  /// No description provided for @recordsBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get recordsBody;

  /// No description provided for @recordsSayBody.
  ///
  /// In en, this message translates to:
  /// **'Body, records by body part'**
  String get recordsSayBody;

  /// No description provided for @recordsFromAbha.
  ///
  /// In en, this message translates to:
  /// **'From ABHA'**
  String get recordsFromAbha;

  /// No description provided for @recordsLinkAbha.
  ///
  /// In en, this message translates to:
  /// **'Link ABHA'**
  String get recordsLinkAbha;

  /// No description provided for @recordsSayLinkAbha.
  ///
  /// In en, this message translates to:
  /// **'Link ABHA. It brings in records from other hospitals'**
  String get recordsSayLinkAbha;

  /// No description provided for @recordsNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get recordsNew;

  /// No description provided for @recordsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordsAll;

  /// No description provided for @recordsSayAll.
  ///
  /// In en, this message translates to:
  /// **'All activity'**
  String get recordsSayAll;

  /// No description provided for @recordsInRange.
  ///
  /// In en, this message translates to:
  /// **'All results in range'**
  String get recordsInRange;

  /// No description provided for @recordsSharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with {doctor}'**
  String recordsSharedWith(String doctor);

  /// No description provided for @recordsEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {day}'**
  String recordsEnds(String day);

  /// No description provided for @recordsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get recordsMore;

  /// No description provided for @recordsCounter.
  ///
  /// In en, this message translates to:
  /// **'Check in at a counter'**
  String get recordsCounter;

  /// No description provided for @recordsSynced.
  ///
  /// In en, this message translates to:
  /// **'ABDM, {moment}'**
  String recordsSynced(String moment);

  /// No description provided for @recordsSyncing.
  ///
  /// In en, this message translates to:
  /// **'Updating from ABDM…'**
  String get recordsSyncing;

  /// No description provided for @recordsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get recordsRefresh;

  /// No description provided for @recordsUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get recordsUpToDate;

  /// No description provided for @recordsAbdmSilent.
  ///
  /// In en, this message translates to:
  /// **'ABDM does not answer. Your records are still here'**
  String get recordsAbdmSilent;

  /// No description provided for @recordsFacilitySilent.
  ///
  /// In en, this message translates to:
  /// **'One hospital did not answer. Try again later'**
  String get recordsFacilitySilent;

  /// No description provided for @recordsAbhaOff.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA is not active. Turn it on first'**
  String get recordsAbhaOff;

  /// No description provided for @recordsNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get recordsNone;

  /// No description provided for @recordsNoneWords.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of a paper and save it here.'**
  String get recordsNoneWords;

  /// No description provided for @recordsNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest of each'**
  String get recordsNewest;

  /// No description provided for @recordsSomeFromAbha.
  ///
  /// In en, this message translates to:
  /// **'Some of these came from ABHA'**
  String get recordsSomeFromAbha;

  /// No description provided for @recordsOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Stored only in this app'**
  String get recordsOnlyHere;

  /// No description provided for @recordsMenu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get recordsMenu;

  /// No description provided for @recordsSortAz.
  ///
  /// In en, this message translates to:
  /// **'Sort A to Z'**
  String get recordsSortAz;

  /// No description provided for @recordsSortNew.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get recordsSortNew;

  /// No description provided for @recordsShareAll.
  ///
  /// In en, this message translates to:
  /// **'Share all'**
  String get recordsShareAll;

  /// No description provided for @recordsNeeds.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{needs a look} other{need a look}}'**
  String recordsNeeds(int n);

  /// No description provided for @recordsNeedsOfThese.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{of these {all} needs a look} other{of these {all} need a look}}'**
  String recordsNeedsOfThese(int n, String all);

  /// No description provided for @recordsNeedOf.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 of {all} needs a look} other{{n} of {all} need a look}}'**
  String recordsNeedOf(int n, String all);

  /// No description provided for @recordsLog.
  ///
  /// In en, this message translates to:
  /// **'Log a reading'**
  String get recordsLog;

  /// No description provided for @recordsNoReadings.
  ///
  /// In en, this message translates to:
  /// **'No readings yet'**
  String get recordsNoReadings;

  /// No description provided for @recordsNoReadingsWords.
  ///
  /// In en, this message translates to:
  /// **'Write down a reading, or connect a device.'**
  String get recordsNoReadingsWords;

  /// No description provided for @recordsAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor what it means'**
  String get recordsAskDoctor;

  /// No description provided for @recordsOwn.
  ///
  /// In en, this message translates to:
  /// **'You added this one yourself.'**
  String get recordsOwn;

  /// No description provided for @recordsBlank.
  ///
  /// In en, this message translates to:
  /// **'Blank'**
  String get recordsBlank;

  /// No description provided for @recordsCorrected.
  ///
  /// In en, this message translates to:
  /// **'Corrected by you'**
  String get recordsCorrected;

  /// No description provided for @recordsLeftBlank.
  ///
  /// In en, this message translates to:
  /// **'Left blank by you'**
  String get recordsLeftBlank;

  /// No description provided for @recordsNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get recordsNotChecked;

  /// No description provided for @recordsLabRange.
  ///
  /// In en, this message translates to:
  /// **'Lab range: {range}'**
  String recordsLabRange(String range);

  /// No description provided for @recordsDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get recordsDetails;

  /// No description provided for @recordsReviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by'**
  String get recordsReviewedBy;

  /// No description provided for @recordsReference.
  ///
  /// In en, this message translates to:
  /// **'Lab reference'**
  String get recordsReference;

  /// No description provided for @recordsAlsoOnPaper.
  ///
  /// In en, this message translates to:
  /// **'Also on the paper'**
  String get recordsAlsoOnPaper;

  /// No description provided for @recordsPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get recordsPatient;

  /// No description provided for @recordsNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get recordsNote;

  /// No description provided for @recordsShareDoctor.
  ///
  /// In en, this message translates to:
  /// **'Share with a doctor'**
  String get recordsShareDoctor;

  /// No description provided for @recordsPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get recordsPdf;

  /// No description provided for @recordsSpecialist.
  ///
  /// In en, this message translates to:
  /// **'Talk to a specialist'**
  String get recordsSpecialist;

  /// No description provided for @recordsOriginal.
  ///
  /// In en, this message translates to:
  /// **'Full document'**
  String get recordsOriginal;

  /// No description provided for @recordsNoOriginal.
  ///
  /// In en, this message translates to:
  /// **'No paper was saved for this one'**
  String get recordsNoOriginal;

  /// No description provided for @recordsAlert.
  ///
  /// In en, this message translates to:
  /// **'{alert, select, alert{Alert} other{Caution}}'**
  String recordsAlert(String alert);

  /// No description provided for @recordsShareWhat.
  ///
  /// In en, this message translates to:
  /// **'Share {what}'**
  String recordsShareWhat(String what);

  /// No description provided for @recordsShareNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to share yet'**
  String get recordsShareNothing;

  /// No description provided for @recordsShareNoDoctor.
  ///
  /// In en, this message translates to:
  /// **'No doctor to share with yet'**
  String get recordsShareNoDoctor;

  /// No description provided for @recordsShareNoDoctorWords.
  ///
  /// In en, this message translates to:
  /// **'Book a visit. Then your doctor is listed here.'**
  String get recordsShareNoDoctorWords;

  /// No description provided for @recordsFindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get recordsFindDoctor;

  /// No description provided for @recordsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get recordsYou;

  /// No description provided for @recordsSayWay.
  ///
  /// In en, this message translates to:
  /// **'From you to {doctor}, {speciality}, {hospital}. They can view, not download or change. Nothing is shared yet'**
  String recordsSayWay(String doctor, String speciality, String hospital);

  /// No description provided for @recordsKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{visit note} diagnosticReport{test report} prescription{prescription} dischargeSummary{hospital paper} immunization{vaccine record} invoice{bill} wellness{wellness record} other{health paper}}'**
  String recordsKind(String kind);

  /// No description provided for @recordsAnd.
  ///
  /// In en, this message translates to:
  /// **'{a} and {b}'**
  String recordsAnd(String a, String b);

  /// No description provided for @recordsShareDay.
  ///
  /// In en, this message translates to:
  /// **'Every {kinds} dated {day}'**
  String recordsShareDay(String kinds, String day);

  /// No description provided for @recordsShareDays.
  ///
  /// In en, this message translates to:
  /// **'Every {kinds} dated {from} to {to}'**
  String recordsShareDays(String kinds, String from, String to);

  /// No description provided for @recordsShareUndated.
  ///
  /// In en, this message translates to:
  /// **'A record without a date counts as of today.'**
  String get recordsShareUndated;

  /// No description provided for @recordsShareMind.
  ///
  /// In en, this message translates to:
  /// **'Mental health notes of these days are in it too.'**
  String get recordsShareMind;

  /// No description provided for @recordsShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get recordsShareWith;

  /// No description provided for @recordsAccessEnds.
  ///
  /// In en, this message translates to:
  /// **'Access ends after'**
  String get recordsAccessEnds;

  /// No description provided for @recordsLength.
  ///
  /// In en, this message translates to:
  /// **'{length, select, oneDay{24 hours} sevenDays{7 days} other{30 days}}'**
  String recordsLength(String length);

  /// No description provided for @recordsViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get recordsViewOnly;

  /// No description provided for @recordsStopAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Stop any time'**
  String get recordsStopAnyTime;

  /// No description provided for @recordsShareFor.
  ///
  /// In en, this message translates to:
  /// **'Share for {length}'**
  String recordsShareFor(String length);

  /// No description provided for @recordsSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing…'**
  String get recordsSharing;

  /// No description provided for @recordsShareWarn.
  ///
  /// In en, this message translates to:
  /// **'What was seen cannot be taken back'**
  String get recordsShareWarn;

  /// No description provided for @recordsShared.
  ///
  /// In en, this message translates to:
  /// **'{doctor} can see it for {length}'**
  String recordsShared(String doctor, String length);

  /// No description provided for @recordsView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get recordsView;

  /// No description provided for @recordsShareOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Nothing was shared'**
  String get recordsShareOffline;

  /// No description provided for @recordsShareUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Press again, it is shared only once'**
  String get recordsShareUnsure;

  /// No description provided for @recordsShareNotVerified.
  ///
  /// In en, this message translates to:
  /// **'We could not check this doctor. Nothing was shared'**
  String get recordsShareNotVerified;

  /// No description provided for @recordsCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get recordsCamera;

  /// No description provided for @recordsSayCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera, photograph the paper'**
  String get recordsSayCamera;

  /// No description provided for @recordsPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get recordsPhotos;

  /// No description provided for @recordsFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get recordsFile;

  /// No description provided for @recordsPlace.
  ///
  /// In en, this message translates to:
  /// **'Hospital or lab'**
  String get recordsPlace;

  /// No description provided for @recordsSayPlace.
  ///
  /// In en, this message translates to:
  /// **'Hospital or lab, with your ABHA consent'**
  String get recordsSayPlace;

  /// No description provided for @recordsAppleHealth.
  ///
  /// In en, this message translates to:
  /// **'Apple Health'**
  String get recordsAppleHealth;

  /// No description provided for @recordsHealthConnect.
  ///
  /// In en, this message translates to:
  /// **'Health Connect'**
  String get recordsHealthConnect;

  /// No description provided for @recordsYouCheck.
  ///
  /// In en, this message translates to:
  /// **'You check it before anything is saved.'**
  String get recordsYouCheck;

  /// No description provided for @recordsLimits.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG, HEIC, PDF. Up to 20 pages, 25 MB'**
  String get recordsLimits;

  /// No description provided for @recordsCameraOff.
  ///
  /// In en, this message translates to:
  /// **'The camera is off'**
  String get recordsCameraOff;

  /// No description provided for @recordsCameraWhy.
  ///
  /// In en, this message translates to:
  /// **'It is only for photos of your papers. You check each one before it is saved.'**
  String get recordsCameraWhy;

  /// No description provided for @recordsHealthOff.
  ///
  /// In en, this message translates to:
  /// **'Reading your health data is off'**
  String get recordsHealthOff;

  /// No description provided for @recordsHealthWhy.
  ///
  /// In en, this message translates to:
  /// **'Allow it, and vitals, steps and sleep come in by themselves.'**
  String get recordsHealthWhy;

  /// No description provided for @recordsSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get recordsSettings;

  /// No description provided for @recordsPhotoInstead.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo instead'**
  String get recordsPhotoInstead;

  /// No description provided for @recordsTypeInstead.
  ///
  /// In en, this message translates to:
  /// **'Write readings by hand'**
  String get recordsTypeInstead;

  /// No description provided for @recordsStillOff.
  ///
  /// In en, this message translates to:
  /// **'Still blocked. Allow it in Settings first'**
  String get recordsStillOff;

  /// No description provided for @recordsLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {day}'**
  String recordsLastSync(String day);

  /// No description provided for @recordsNoSync.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get recordsNoSync;

  /// No description provided for @recordsWithConsent.
  ///
  /// In en, this message translates to:
  /// **'Only with your ABHA consent'**
  String get recordsWithConsent;

  /// No description provided for @recordsFindAnother.
  ///
  /// In en, this message translates to:
  /// **'Find another'**
  String get recordsFindAnother;

  /// No description provided for @recordsNoPlace.
  ///
  /// In en, this message translates to:
  /// **'No hospital is linked yet'**
  String get recordsNoPlace;

  /// No description provided for @recordsNoPlaceWords.
  ///
  /// In en, this message translates to:
  /// **'With ABHA, their reports come here by themselves.'**
  String get recordsNoPlaceWords;

  /// No description provided for @recordsUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get recordsUploading;

  /// No description provided for @recordsReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get recordsReading;

  /// No description provided for @recordsStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get recordsStopped;

  /// No description provided for @recordsSayWait.
  ///
  /// In en, this message translates to:
  /// **'{what}, {percent} percent'**
  String recordsSayWait(String what, String percent);

  /// No description provided for @recordsPages.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 page} other{{n} pages}}'**
  String recordsPages(int n);

  /// No description provided for @recordsNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved yet'**
  String get recordsNotSaved;

  /// No description provided for @recordsCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Nothing was saved'**
  String get recordsCancelled;

  /// No description provided for @recordsLeft.
  ///
  /// In en, this message translates to:
  /// **'Nothing was saved'**
  String get recordsLeft;

  /// No description provided for @recordsUploadStopped.
  ///
  /// In en, this message translates to:
  /// **'The upload stopped'**
  String get recordsUploadStopped;

  /// No description provided for @recordsUploadStoppedWords.
  ///
  /// In en, this message translates to:
  /// **'Your file is still on this phone. Trying again never makes a second copy.'**
  String get recordsUploadStoppedWords;

  /// No description provided for @recordsFileRefused.
  ///
  /// In en, this message translates to:
  /// **'We can not take this file'**
  String get recordsFileRefused;

  /// No description provided for @recordsWrongType.
  ///
  /// In en, this message translates to:
  /// **'It has to be a JPG, PNG, HEIC or PDF.'**
  String get recordsWrongType;

  /// No description provided for @recordsTooLarge.
  ///
  /// In en, this message translates to:
  /// **'It is larger than 25 MB.'**
  String get recordsTooLarge;

  /// No description provided for @recordsTooManyPages.
  ///
  /// In en, this message translates to:
  /// **'It has more than 20 pages.'**
  String get recordsTooManyPages;

  /// No description provided for @recordsPickAnother.
  ///
  /// In en, this message translates to:
  /// **'Choose another'**
  String get recordsPickAnother;

  /// No description provided for @recordsUnread.
  ///
  /// In en, this message translates to:
  /// **'We could not read it'**
  String get recordsUnread;

  /// No description provided for @recordsUnreadWords.
  ///
  /// In en, this message translates to:
  /// **'The picture may be unclear. Try again, or take the photo in better light.'**
  String get recordsUnreadWords;

  /// No description provided for @recordsAsPaper.
  ///
  /// In en, this message translates to:
  /// **'Save the original only'**
  String get recordsAsPaper;

  /// No description provided for @recordsAsking.
  ///
  /// In en, this message translates to:
  /// **'Asking {name}'**
  String recordsAsking(String name);

  /// No description provided for @recordsSayFetch.
  ///
  /// In en, this message translates to:
  /// **'From {name} to you. {what}'**
  String recordsSayFetch(String name, String what);

  /// No description provided for @recordsNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'{name} did not answer'**
  String recordsNoAnswer(String name);

  /// No description provided for @recordsNoAnswerWords.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed. Try again later.'**
  String get recordsNoAnswerWords;

  /// No description provided for @recordsCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get recordsCheckTitle;

  /// No description provided for @recordsPleaseCheck.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Please check 1 value} other{Please check {n} values}}'**
  String recordsPleaseCheck(int n);

  /// No description provided for @recordsIsItRight.
  ///
  /// In en, this message translates to:
  /// **'Is this right?'**
  String get recordsIsItRight;

  /// No description provided for @recordsOr.
  ///
  /// In en, this message translates to:
  /// **'{a} or {b}?'**
  String recordsOr(String a, String b);

  /// No description provided for @recordsNotRead.
  ///
  /// In en, this message translates to:
  /// **'Could not be read'**
  String get recordsNotRead;

  /// No description provided for @recordsTwin.
  ///
  /// In en, this message translates to:
  /// **'Already in your records?'**
  String get recordsTwin;

  /// No description provided for @recordsLook.
  ///
  /// In en, this message translates to:
  /// **'Look'**
  String get recordsLook;

  /// No description provided for @recordsTwinSub.
  ///
  /// In en, this message translates to:
  /// **'Saving this one keeps both.'**
  String get recordsTwinSub;

  /// No description provided for @recordsOpenSaved.
  ///
  /// In en, this message translates to:
  /// **'Open the saved one'**
  String get recordsOpenSaved;

  /// No description provided for @recordsKeepBoth.
  ///
  /// In en, this message translates to:
  /// **'Keep both'**
  String get recordsKeepBoth;

  /// No description provided for @recordsReadClearly.
  ///
  /// In en, this message translates to:
  /// **'Read clearly'**
  String get recordsReadClearly;

  /// No description provided for @recordsOnPaper.
  ///
  /// In en, this message translates to:
  /// **'On the paper'**
  String get recordsOnPaper;

  /// No description provided for @recordsCheckedByYou.
  ///
  /// In en, this message translates to:
  /// **'Checked by you'**
  String get recordsCheckedByYou;

  /// No description provided for @recordsSavedWith.
  ///
  /// In en, this message translates to:
  /// **'Saved with it'**
  String get recordsSavedWith;

  /// No description provided for @recordsTheOriginal.
  ///
  /// In en, this message translates to:
  /// **'The original'**
  String get recordsTheOriginal;

  /// No description provided for @recordsUnchanged.
  ///
  /// In en, this message translates to:
  /// **'Kept unchanged'**
  String get recordsUnchanged;

  /// No description provided for @recordsSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get recordsSuggested;

  /// No description provided for @recordsYourChoice.
  ///
  /// In en, this message translates to:
  /// **'Your choice'**
  String get recordsYourChoice;

  /// No description provided for @recordsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose where it belongs'**
  String get recordsChoose;

  /// No description provided for @recordsSaveUnder.
  ///
  /// In en, this message translates to:
  /// **'Save under'**
  String get recordsSaveUnder;

  /// No description provided for @recordsSaveUnderSub.
  ///
  /// In en, this message translates to:
  /// **'This never changes the document'**
  String get recordsSaveUnderSub;

  /// No description provided for @recordsSave.
  ///
  /// In en, this message translates to:
  /// **'Save to your records'**
  String get recordsSave;

  /// No description provided for @recordsSaveOpen.
  ///
  /// In en, this message translates to:
  /// **'Save, {n} not checked'**
  String recordsSaveOpen(String n);

  /// No description provided for @recordsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get recordsSaving;

  /// No description provided for @recordsDraftsNote.
  ///
  /// In en, this message translates to:
  /// **'Unchecked values stay drafts'**
  String get recordsDraftsNote;

  /// No description provided for @recordsFieldKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, title{Type} issuer{Lab or clinic} day{Date} patient{Patient} note{Doctor\'\'s note} other{Value}}'**
  String recordsFieldKind(String kind);

  /// No description provided for @recordsSayPlease.
  ///
  /// In en, this message translates to:
  /// **'{what}. Please check'**
  String recordsSayPlease(String what);

  /// No description provided for @recordsPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String recordsPage(String page);

  /// No description provided for @recordsWhy.
  ///
  /// In en, this message translates to:
  /// **'{why, select, blurry{It is blurry.} handwriting{The writing could not be read.} other{We are not sure.}}'**
  String recordsWhy(String why);

  /// No description provided for @recordsCouldBe.
  ///
  /// In en, this message translates to:
  /// **'It could be {a} or {b}.'**
  String recordsCouldBe(String a, String b);

  /// No description provided for @recordsWeRead.
  ///
  /// In en, this message translates to:
  /// **'We read {value}.'**
  String recordsWeRead(String value);

  /// No description provided for @recordsWhichOne.
  ///
  /// In en, this message translates to:
  /// **'Which one is on the paper?'**
  String get recordsWhichOne;

  /// No description provided for @recordsValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get recordsValue;

  /// No description provided for @recordsValueIn.
  ///
  /// In en, this message translates to:
  /// **'Value in {unit}'**
  String recordsValueIn(String unit);

  /// No description provided for @recordsAsOnPaper.
  ///
  /// In en, this message translates to:
  /// **'Exactly as on the paper. Blank if you cannot read it.'**
  String get recordsAsOnPaper;

  /// No description provided for @recordsCorrect.
  ///
  /// In en, this message translates to:
  /// **'This is correct'**
  String get recordsCorrect;

  /// No description provided for @recordsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Save correction'**
  String get recordsCorrection;

  /// No description provided for @recordsLeaveBlank.
  ///
  /// In en, this message translates to:
  /// **'Leave it blank'**
  String get recordsLeaveBlank;

  /// No description provided for @recordsSeeOriginal.
  ///
  /// In en, this message translates to:
  /// **'See the original'**
  String get recordsSeeOriginal;

  /// No description provided for @recordsNotADay.
  ///
  /// In en, this message translates to:
  /// **'This is not a day. Choose one'**
  String get recordsNotADay;

  /// No description provided for @recordsAhead.
  ///
  /// In en, this message translates to:
  /// **'That day is still to come'**
  String get recordsAhead;

  /// No description provided for @recordsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get recordsDiscard;

  /// No description provided for @recordsDiscardAsk.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get recordsDiscardAsk;

  /// No description provided for @recordsDiscardSub.
  ///
  /// In en, this message translates to:
  /// **'What you checked is lost.'**
  String get recordsDiscardSub;

  /// No description provided for @recordsStay.
  ///
  /// In en, this message translates to:
  /// **'Keep checking'**
  String get recordsStay;

  /// No description provided for @recordsDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Discarded. Nothing was saved'**
  String get recordsDiscarded;

  /// No description provided for @recordsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get recordsSaved;

  /// No description provided for @recordsSavedWhere.
  ///
  /// In en, this message translates to:
  /// **'{title} is in {category}, with the original.'**
  String recordsSavedWhere(String title, String category);

  /// No description provided for @recordsPaperSaved.
  ///
  /// In en, this message translates to:
  /// **'Original saved'**
  String get recordsPaperSaved;

  /// No description provided for @recordsPaperSavedWhere.
  ///
  /// In en, this message translates to:
  /// **'It is in {category} as a document only.'**
  String recordsPaperSavedWhere(String category);

  /// No description provided for @recordsDrafts.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 value is still a draft} other{{n} values are still drafts}}'**
  String recordsDrafts(int n);

  /// No description provided for @recordsCameIn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{{name} has nothing new.} =1{1 new record came in from {name}.} other{{n} new records came in from {name}.}}'**
  String recordsCameIn(int n, String name);

  /// No description provided for @recordsSeeRecord.
  ///
  /// In en, this message translates to:
  /// **'See the record'**
  String get recordsSeeRecord;

  /// No description provided for @recordsSeeRecords.
  ///
  /// In en, this message translates to:
  /// **'See the records'**
  String get recordsSeeRecords;

  /// No description provided for @recordsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get recordsDone;

  /// No description provided for @recordsBodyMap.
  ///
  /// In en, this message translates to:
  /// **'Body map'**
  String get recordsBodyMap;

  /// No description provided for @recordsFigure.
  ///
  /// In en, this message translates to:
  /// **'Body, front view. Choose a part'**
  String get recordsFigure;

  /// No description provided for @recordsAllParts.
  ///
  /// In en, this message translates to:
  /// **'All body parts'**
  String get recordsAllParts;

  /// No description provided for @recordsPartsHint.
  ///
  /// In en, this message translates to:
  /// **'Heart, sleep, cholesterol'**
  String get recordsPartsHint;

  /// No description provided for @recordsWatch.
  ///
  /// In en, this message translates to:
  /// **'Keep an eye on this'**
  String get recordsWatch;

  /// No description provided for @recordsWatchList.
  ///
  /// In en, this message translates to:
  /// **'Keep an eye on'**
  String get recordsWatchList;

  /// No description provided for @recordsNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing stands out'**
  String get recordsNothingFound;

  /// No description provided for @recordsAskAbout.
  ///
  /// In en, this message translates to:
  /// **'Ask a doctor about {values}.'**
  String recordsAskAbout(String values);

  /// No description provided for @recordsRest.
  ///
  /// In en, this message translates to:
  /// **'The rest'**
  String get recordsRest;

  /// No description provided for @recordsAllOf.
  ///
  /// In en, this message translates to:
  /// **'All {n}'**
  String recordsAllOf(String n);

  /// No description provided for @recordsNoPart.
  ///
  /// In en, this message translates to:
  /// **'Nothing for “{typed}”'**
  String recordsNoPart(String typed);

  /// No description provided for @recordsClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get recordsClearSearch;

  /// No description provided for @recordsSayPart.
  ///
  /// In en, this message translates to:
  /// **'{part}, {score} of 100, {state}'**
  String recordsSayPart(String part, String score, String state);

  /// No description provided for @recordsScoresNote.
  ///
  /// In en, this message translates to:
  /// **'Scores come from your labs and papers. They are not a diagnosis. Talk to a doctor before you act on them.'**
  String get recordsScoresNote;

  /// No description provided for @recordsScoreNote.
  ///
  /// In en, this message translates to:
  /// **'The score is not a diagnosis. Ask a doctor before you act on it.'**
  String get recordsScoreNote;

  /// No description provided for @recordsOf100.
  ///
  /// In en, this message translates to:
  /// **'of 100'**
  String get recordsOf100;

  /// No description provided for @recordsBehind.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get recordsBehind;

  /// No description provided for @recordsAllTests.
  ///
  /// In en, this message translates to:
  /// **'All tests'**
  String get recordsAllTests;

  /// No description provided for @recordsTrack.
  ///
  /// In en, this message translates to:
  /// **'Track this'**
  String get recordsTrack;

  /// No description provided for @recordsTrackStop.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get recordsTrackStop;

  /// No description provided for @recordsTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracking {part}'**
  String recordsTracked(String part);

  /// No description provided for @recordsTrackEnded.
  ///
  /// In en, this message translates to:
  /// **'Stopped tracking {part}'**
  String recordsTrackEnded(String part);

  /// No description provided for @recordsShareSummary.
  ///
  /// In en, this message translates to:
  /// **'Share summary'**
  String get recordsShareSummary;

  /// No description provided for @recordsPartSummary.
  ///
  /// In en, this message translates to:
  /// **'{part} summary'**
  String recordsPartSummary(String part);

  /// No description provided for @recordsResults.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 of {all} needs a look} other{{n} of {all} need a look}}'**
  String recordsResults(int n, String all);

  /// No description provided for @recordsCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare it with the paper'**
  String get recordsCompare;

  /// No description provided for @recordsAlsoWatch.
  ///
  /// In en, this message translates to:
  /// **'Also keep an eye on'**
  String get recordsAlsoWatch;

  /// No description provided for @recordsNothingElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else stands out'**
  String get recordsNothingElse;

  /// No description provided for @recordsMoreToCompare.
  ///
  /// In en, this message translates to:
  /// **'{n} more to compare with the paper'**
  String recordsMoreToCompare(int n);

  /// No description provided for @recordsMax.
  ///
  /// In en, this message translates to:
  /// **'max {value}'**
  String recordsMax(String value);

  /// No description provided for @recordsMin.
  ///
  /// In en, this message translates to:
  /// **'min {value}'**
  String recordsMin(String value);

  /// No description provided for @recordsNoParts.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get recordsNoParts;

  /// No description provided for @recordsNoPartsWords.
  ///
  /// In en, this message translates to:
  /// **'It fills from your lab reports.'**
  String get recordsNoPartsWords;

  /// No description provided for @recordsValuesNote.
  ///
  /// In en, this message translates to:
  /// **'From your labs and papers. Not a diagnosis.'**
  String get recordsValuesNote;

  /// No description provided for @recordsAskList.
  ///
  /// In en, this message translates to:
  /// **'Ask a doctor about'**
  String get recordsAskList;

  /// No description provided for @recordsAlsoAsk.
  ///
  /// In en, this message translates to:
  /// **'Also ask about'**
  String get recordsAlsoAsk;

  /// No description provided for @recordsValues.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No values yet} =1{1 value} other{{n} values}}'**
  String recordsValues(int n);

  /// No description provided for @recordsClinicCode.
  ///
  /// In en, this message translates to:
  /// **'Code from a clinic'**
  String get recordsClinicCode;

  /// No description provided for @recordsToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do'**
  String get recordsToDo;

  /// No description provided for @recordsDoctorWrote.
  ///
  /// In en, this message translates to:
  /// **'What the doctor wrote'**
  String get recordsDoctorWrote;

  /// No description provided for @recordsGoToHospital.
  ///
  /// In en, this message translates to:
  /// **'Go to a hospital'**
  String get recordsGoToHospital;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get remindersAdd;

  /// No description provided for @remindersEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get remindersEveryDay;

  /// No description provided for @remindersEach.
  ///
  /// In en, this message translates to:
  /// **'{day}s'**
  String remindersEach(String day);

  /// No description provided for @remindersBrief.
  ///
  /// In en, this message translates to:
  /// **'Morning brief'**
  String get remindersBrief;

  /// No description provided for @remindersWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get remindersWeek;

  /// No description provided for @remindersMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get remindersMedicines;

  /// No description provided for @remindersOwn.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get remindersOwn;

  /// No description provided for @remindersSay.
  ///
  /// In en, this message translates to:
  /// **'{name}, {time}, reminder'**
  String remindersSay(String name, String time);

  /// No description provided for @remindersQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get remindersQuiet;

  /// No description provided for @remindersQuietOn.
  ///
  /// In en, this message translates to:
  /// **'Keep it quiet'**
  String get remindersQuietOn;

  /// No description provided for @remindersStillRing.
  ///
  /// In en, this message translates to:
  /// **'Your own reminders and SOS still ring'**
  String get remindersStillRing;

  /// No description provided for @remindersFromTo.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String remindersFromTo(String from, String to);

  /// No description provided for @remindersFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get remindersFrom;

  /// No description provided for @remindersTo.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get remindersTo;

  /// No description provided for @remindersTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get remindersTime;

  /// No description provided for @remindersDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get remindersDone;

  /// No description provided for @remindersOpenBrief.
  ///
  /// In en, this message translates to:
  /// **'Open the brief'**
  String get remindersOpenBrief;

  /// No description provided for @remindersOpenWeek.
  ///
  /// In en, this message translates to:
  /// **'Open your week'**
  String get remindersOpenWeek;

  /// No description provided for @remindersOpenMeasure.
  ///
  /// In en, this message translates to:
  /// **'See your readings'**
  String get remindersOpenMeasure;

  /// No description provided for @remindersTest.
  ///
  /// In en, this message translates to:
  /// **'Test on this phone'**
  String get remindersTest;

  /// No description provided for @remindersOffline.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get remindersOffline;

  /// No description provided for @remindersTestSoon.
  ///
  /// In en, this message translates to:
  /// **'A test rings in 10 seconds'**
  String get remindersTestSoon;

  /// No description provided for @remindersTestRings.
  ///
  /// In en, this message translates to:
  /// **'Test: your reminders ring'**
  String get remindersTestRings;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get remindersOff;

  /// No description provided for @remindersTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Once a day} other{{n} times a day}}'**
  String remindersTimes(int n);

  /// No description provided for @researchTitle.
  ///
  /// In en, this message translates to:
  /// **'New research'**
  String get researchTitle;

  /// No description provided for @researchTopics.
  ///
  /// In en, this message translates to:
  /// **'Choose topics'**
  String get researchTopics;

  /// No description provided for @researchTopicsStay.
  ///
  /// In en, this message translates to:
  /// **'Your choice stays on this phone.'**
  String get researchTopicsStay;

  /// No description provided for @researchCondition.
  ///
  /// In en, this message translates to:
  /// **'{condition, select, diabetes{Diabetes} bloodPressure{Blood pressure} other{Asthma}}'**
  String researchCondition(String condition);

  /// No description provided for @researchDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get researchDone;

  /// No description provided for @researchOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Matched on this phone. We do not see what you read'**
  String get researchOnPhone;

  /// No description provided for @researchNew.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, other{{n} new for you}}'**
  String researchNew(int n);

  /// No description provided for @researchAllRead.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get researchAllRead;

  /// No description provided for @researchNone.
  ///
  /// In en, this message translates to:
  /// **'No study for you yet'**
  String get researchNone;

  /// No description provided for @researchSample.
  ///
  /// In en, this message translates to:
  /// **'Sample: {title}'**
  String researchSample(String title);

  /// No description provided for @researchSure.
  ///
  /// In en, this message translates to:
  /// **'{strength, select, early{Early signs} moderate{Some evidence} strong{Strong evidence} other{Very strong evidence}}'**
  String researchSure(String strength);

  /// No description provided for @researchSaySure.
  ///
  /// In en, this message translates to:
  /// **'How sure is this? {sure}, {level} of {levels}'**
  String researchSaySure(String sure, int level, int levels);

  /// No description provided for @researchSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety notices'**
  String get researchSafety;

  /// No description provided for @researchNoNotice.
  ///
  /// In en, this message translates to:
  /// **'None for your medicines'**
  String get researchNoNotice;

  /// No description provided for @researchCheckedNow.
  ///
  /// In en, this message translates to:
  /// **'Checked today'**
  String get researchCheckedNow;

  /// No description provided for @researchOpenNotice.
  ///
  /// In en, this message translates to:
  /// **'Open the notice'**
  String get researchOpenNotice;

  /// No description provided for @researchNeverAlone.
  ///
  /// In en, this message translates to:
  /// **'Never change a medicine alone'**
  String get researchNeverAlone;

  /// No description provided for @researchStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get researchStudy;

  /// No description provided for @researchOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the study'**
  String get researchOpen;

  /// No description provided for @researchGone.
  ///
  /// In en, this message translates to:
  /// **'This study is no longer here'**
  String get researchGone;

  /// No description provided for @researchAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask {doctor}'**
  String researchAsk(String doctor);

  /// No description provided for @researchFindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor to ask'**
  String get researchFindDoctor;

  /// No description provided for @researchStudies.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Study} other{Studies}}'**
  String researchStudies(int n);

  /// No description provided for @researchPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get researchPeople;

  /// No description provided for @researchIndia.
  ///
  /// In en, this message translates to:
  /// **'From India'**
  String get researchIndia;

  /// No description provided for @researchOf.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{None} other{{n} of {all}}}'**
  String researchOf(int n, int all);

  /// No description provided for @researchNotKnown.
  ///
  /// In en, this message translates to:
  /// **'Not known'**
  String get researchNotKnown;

  /// No description provided for @researchCheckedBy.
  ///
  /// In en, this message translates to:
  /// **'Checked by'**
  String get researchCheckedBy;

  /// No description provided for @researchCheckedNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get researchCheckedNobody;

  /// No description provided for @researchInIndia.
  ///
  /// In en, this message translates to:
  /// **'In India'**
  String get researchInIndia;

  /// No description provided for @researchNotSold.
  ///
  /// In en, this message translates to:
  /// **'Not sold yet'**
  String get researchNotSold;

  /// No description provided for @researchMore.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get researchMore;

  /// No description provided for @researchWho.
  ///
  /// In en, this message translates to:
  /// **'Who took part'**
  String get researchWho;

  /// No description provided for @researchKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get researchKind;

  /// No description provided for @researchDesign.
  ///
  /// In en, this message translates to:
  /// **'{design, select, review{Many studies together} trial{A trial} other{People were watched}}'**
  String researchDesign(String design);

  /// No description provided for @researchPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get researchPublished;

  /// No description provided for @startApp.
  ///
  /// In en, this message translates to:
  /// **'EaseMyDisease'**
  String get startApp;

  /// No description provided for @startWhat.
  ///
  /// In en, this message translates to:
  /// **'Your health in one place'**
  String get startWhat;

  /// No description provided for @startRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get startRecords;

  /// No description provided for @startDoctors.
  ///
  /// In en, this message translates to:
  /// **'Doctors'**
  String get startDoctors;

  /// No description provided for @startMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get startMedicines;

  /// No description provided for @startSos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get startSos;

  /// No description provided for @startCreate.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get startCreate;

  /// No description provided for @startHaveOne.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get startHaveOne;

  /// No description provided for @startWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get startWelcomeBack;

  /// No description provided for @startAbha.
  ///
  /// In en, this message translates to:
  /// **'ABHA'**
  String get startAbha;

  /// No description provided for @startAbhaWhat.
  ///
  /// In en, this message translates to:
  /// **'One health ID for all your records'**
  String get startAbhaWhat;

  /// No description provided for @startWithAbha.
  ///
  /// In en, this message translates to:
  /// **'Continue with ABHA'**
  String get startWithAbha;

  /// No description provided for @startSayAbha.
  ///
  /// In en, this message translates to:
  /// **'Continue with ABHA, the Ayushman Bharat Health Account'**
  String get startSayAbha;

  /// No description provided for @startWay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, google{Google} apple{Apple} other{Email}}'**
  String startWay(String way);

  /// No description provided for @startSayWay.
  ///
  /// In en, this message translates to:
  /// **'Continue with {way}'**
  String startSayWay(String way);

  /// No description provided for @startTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get startTerms;

  /// No description provided for @startNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get startNotice;

  /// No description provided for @startChooseNext.
  ///
  /// In en, this message translates to:
  /// **'You choose what to agree to next.'**
  String get startChooseNext;

  /// No description provided for @startYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get startYourEmail;

  /// No description provided for @startEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get startEmail;

  /// No description provided for @startEmailHow.
  ///
  /// In en, this message translates to:
  /// **'We send a link, no password needed.'**
  String get startEmailHow;

  /// No description provided for @startEmailWrong.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get startEmailWrong;

  /// No description provided for @startEmailWait.
  ///
  /// In en, this message translates to:
  /// **'Wait a little, then send it again'**
  String get startEmailWait;

  /// No description provided for @startSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get startSendLink;

  /// No description provided for @startSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get startSending;

  /// No description provided for @startOtherWays.
  ///
  /// In en, this message translates to:
  /// **'Other ways to sign in'**
  String get startOtherWays;

  /// No description provided for @startCheckEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get startCheckEmail;

  /// No description provided for @startLinkSent.
  ///
  /// In en, this message translates to:
  /// **'A link is on its way'**
  String get startLinkSent;

  /// No description provided for @startNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not signed in yet'**
  String get startNotYet;

  /// No description provided for @startWorksUntil.
  ///
  /// In en, this message translates to:
  /// **'Works until {time}'**
  String startWorksUntil(String time);

  /// No description provided for @startOnlyLast.
  ///
  /// In en, this message translates to:
  /// **'Only the last link works'**
  String get startOnlyLast;

  /// No description provided for @startSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get startSendAgain;

  /// No description provided for @startSendAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Send again in {time}'**
  String startSendAgainIn(String time);

  /// No description provided for @startLinkAgain.
  ///
  /// In en, this message translates to:
  /// **'A new link is on its way'**
  String get startLinkAgain;

  /// No description provided for @startChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get startChangeEmail;

  /// No description provided for @startPreviewLink.
  ///
  /// In en, this message translates to:
  /// **'No email is sent. This stands in for the link.'**
  String get startPreviewLink;

  /// No description provided for @startOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open the link'**
  String get startOpenLink;

  /// No description provided for @startSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing you in…'**
  String get startSigningIn;

  /// No description provided for @startNotIn.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in'**
  String get startNotIn;

  /// No description provided for @startLinkEnded.
  ///
  /// In en, this message translates to:
  /// **'The link ran out or was used before.'**
  String get startLinkEnded;

  /// No description provided for @startLinkEndedTo.
  ///
  /// In en, this message translates to:
  /// **'The link to {email} ran out or was used before.'**
  String startLinkEndedTo(String email);

  /// No description provided for @startTryOther.
  ///
  /// In en, this message translates to:
  /// **'Try again, or choose another way.'**
  String get startTryOther;

  /// No description provided for @startAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get startAgain;

  /// No description provided for @startConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm your details'**
  String get startConfirm;

  /// No description provided for @startStep.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {all}'**
  String startStep(int at, int all);

  /// No description provided for @startNumber.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number'**
  String get startNumber;

  /// No description provided for @startNameNumber.
  ///
  /// In en, this message translates to:
  /// **'Your name and number'**
  String get startNameNumber;

  /// No description provided for @startNumberWhy.
  ///
  /// In en, this message translates to:
  /// **'To reach you, and for SOS'**
  String get startNumberWhy;

  /// No description provided for @startName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get startName;

  /// No description provided for @startNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get startNameMissing;

  /// No description provided for @startPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get startPhone;

  /// No description provided for @startPhoneMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get startPhoneMissing;

  /// No description provided for @startPhoneTen.
  ///
  /// In en, this message translates to:
  /// **'10 digits, like 98765 43210'**
  String get startPhoneTen;

  /// No description provided for @startPhoneWrong.
  ///
  /// In en, this message translates to:
  /// **'Check the number, digits only'**
  String get startPhoneWrong;

  /// No description provided for @startPhoneChecked.
  ///
  /// In en, this message translates to:
  /// **'Already checked. A new number needs a code.'**
  String get startPhoneChecked;

  /// No description provided for @startEmailFixed.
  ///
  /// In en, this message translates to:
  /// **'Checked, cannot be changed here'**
  String get startEmailFixed;

  /// No description provided for @startNameEmail.
  ///
  /// In en, this message translates to:
  /// **'Your name and email'**
  String get startNameEmail;

  /// No description provided for @startSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get startSave;

  /// No description provided for @startUseNumber.
  ///
  /// In en, this message translates to:
  /// **'Use this number'**
  String get startUseNumber;

  /// No description provided for @startCollect.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get startCollect;

  /// No description provided for @startCollectName.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, identity{Identity} health{Records} location{Location} other{Device}}'**
  String startCollectName(String kind);

  /// No description provided for @startCollectShort.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, identity{To reach you} health{Private until shared} location{SOS or nearby search} other{Security, 1 year}}'**
  String startCollectShort(String kind);

  /// No description provided for @startCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, identity{Identity and contact} health{Health records} location{Location} other{Device and security logs}}'**
  String startCollectTitle(String kind);

  /// No description provided for @startCollectWhy.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, identity{To create your account and reach you} health{To store them and show only who you choose} location{Only during an SOS or a nearby search} other{To keep your account secure. Kept 1 year.}}'**
  String startCollectWhy(String kind);

  /// No description provided for @startCollectItems.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, identity{Name, date of birth, sex, mobile, email, address} health{Reports, prescriptions, allergies and conditions you add or link. Readings only if you share them.} location{Your position while an SOS is active or you search nearby} other{Device model, app version, IP address, access logs}}'**
  String startCollectItems(String kind);

  /// No description provided for @startConsent.
  ///
  /// In en, this message translates to:
  /// **'Your consent'**
  String get startConsent;

  /// No description provided for @startAdult.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older'**
  String get startAdult;

  /// No description provided for @startAdultNote.
  ///
  /// In en, this message translates to:
  /// **'Under 18? A parent or guardian signs up.'**
  String get startAdultNote;

  /// No description provided for @startHealthData.
  ///
  /// In en, this message translates to:
  /// **'I agree to this use of my health data'**
  String get startHealthData;

  /// No description provided for @startHealthDataNote.
  ///
  /// In en, this message translates to:
  /// **'Withdraw any time under Privacy, Delete account.'**
  String get startHealthDataNote;

  /// No description provided for @startTips.
  ///
  /// In en, this message translates to:
  /// **'Health tips, optional'**
  String get startTips;

  /// No description provided for @startTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the first two boxes.'**
  String get startTickFirst;

  /// No description provided for @startFullNotice.
  ///
  /// In en, this message translates to:
  /// **'Full notice'**
  String get startFullNotice;

  /// No description provided for @startTermsShort.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get startTermsShort;

  /// No description provided for @startComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint'**
  String get startComplaint;

  /// No description provided for @startAgreeSend.
  ///
  /// In en, this message translates to:
  /// **'Agree, send code'**
  String get startAgreeSend;

  /// No description provided for @startAgreeFinish.
  ///
  /// In en, this message translates to:
  /// **'Agree and finish'**
  String get startAgreeFinish;

  /// No description provided for @startSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You are signed in'**
  String get startSignedIn;

  /// No description provided for @startEnded.
  ///
  /// In en, this message translates to:
  /// **'This took too long. Please start again.'**
  String get startEnded;

  /// No description provided for @startCheckNumber.
  ///
  /// In en, this message translates to:
  /// **'Check your name and number'**
  String get startCheckNumber;

  /// No description provided for @startComplaintTo.
  ///
  /// In en, this message translates to:
  /// **'Grievance Officer'**
  String get startComplaintTo;

  /// No description provided for @startComplaintDays.
  ///
  /// In en, this message translates to:
  /// **'Answered within {n} days'**
  String startComplaintDays(int n);

  /// No description provided for @startOfficerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get startOfficerName;

  /// No description provided for @startOfficerNone.
  ///
  /// In en, this message translates to:
  /// **'Not named yet'**
  String get startOfficerNone;

  /// No description provided for @startOfficerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get startOfficerAddress;

  /// No description provided for @startAfterSignIn.
  ///
  /// In en, this message translates to:
  /// **'Once signed in, you can send it from Help.'**
  String get startAfterSignIn;

  /// No description provided for @startLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get startLanguage;

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'Your health'**
  String get trackTitle;

  /// No description provided for @trackLog.
  ///
  /// In en, this message translates to:
  /// **'Log a reading'**
  String get trackLog;

  /// No description provided for @trackEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing measured yet'**
  String get trackEmpty;

  /// No description provided for @trackDue.
  ///
  /// In en, this message translates to:
  /// **'Due {day}'**
  String trackDue(String day);

  /// No description provided for @trackWasDue.
  ///
  /// In en, this message translates to:
  /// **'Was due {day}'**
  String trackWasDue(String day);

  /// No description provided for @trackTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get trackTodo;

  /// No description provided for @trackLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String trackLeft(int n);

  /// No description provided for @trackWeek.
  ///
  /// In en, this message translates to:
  /// **'Your week'**
  String get trackWeek;

  /// No description provided for @trackDoctor.
  ///
  /// In en, this message translates to:
  /// **'For your doctor'**
  String get trackDoctor;

  /// No description provided for @trackSources.
  ///
  /// In en, this message translates to:
  /// **'Data sources'**
  String get trackSources;

  /// No description provided for @trackPlan.
  ///
  /// In en, this message translates to:
  /// **'What to track'**
  String get trackPlan;

  /// No description provided for @trackNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked'**
  String get trackNotChecked;

  /// No description provided for @trackDosesLate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 dose late} other{{n} doses late}}'**
  String trackDosesLate(int n);

  /// No description provided for @trackTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, glucose{Glucose} checks{Check-ups} heart{Heart} sleep{Sleep} move{Moving} body{Body} food{Food} mind{Mind} breath{Breathing} medicines{Medicines} labs{Tests} symptoms{Symptoms} cycle{Cycle} other{{topic}}}'**
  String trackTopic(String topic);

  /// No description provided for @trackAddReport.
  ///
  /// In en, this message translates to:
  /// **'Add a lab report'**
  String get trackAddReport;

  /// No description provided for @trackNever.
  ///
  /// In en, this message translates to:
  /// **'Not measured yet'**
  String get trackNever;

  /// No description provided for @trackNotThere.
  ///
  /// In en, this message translates to:
  /// **'This page is not there'**
  String get trackNotThere;

  /// No description provided for @trackNoDoses.
  ///
  /// In en, this message translates to:
  /// **'No doses planned'**
  String get trackNoDoses;

  /// No description provided for @trackDosesTaken.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {all} doses taken'**
  String trackDosesTaken(int taken, int all);

  /// No description provided for @trackDays14.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get trackDays14;

  /// No description provided for @trackShare.
  ///
  /// In en, this message translates to:
  /// **'{n}%'**
  String trackShare(int n);

  /// No description provided for @trackTested.
  ///
  /// In en, this message translates to:
  /// **'Tested {day}'**
  String trackTested(String day);

  /// No description provided for @trackSource.
  ///
  /// In en, this message translates to:
  /// **'{source, select, watch{Watch} phone{This phone} meter{Sugar meter} scale{Weighing scale} cuff{Blood pressure cuff} lab{Lab report} clinic{From a visit} person{Typed by you} other{{source}}}'**
  String trackSource(String source);

  /// No description provided for @trackAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask what to do'**
  String get trackAskDoctor;

  /// No description provided for @trackAskTest.
  ///
  /// In en, this message translates to:
  /// **'Ask about a new test'**
  String get trackAskTest;

  /// No description provided for @trackInARow.
  ///
  /// In en, this message translates to:
  /// **'{n} readings in a row {side, select, above{above target} other{below target}}'**
  String trackInARow(int n, String side);

  /// No description provided for @trackLast.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, days{Last {n} days} nights{Last {n} nights} other{Last {n} readings}}'**
  String trackLast(String kind, int n);

  /// No description provided for @trackSpan.
  ///
  /// In en, this message translates to:
  /// **'from {low} to {high}'**
  String trackSpan(String low, String high);

  /// No description provided for @trackAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get trackAverage;

  /// No description provided for @trackLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get trackLowest;

  /// No description provided for @trackHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get trackHighest;

  /// No description provided for @trackGoalMet.
  ///
  /// In en, this message translates to:
  /// **'Goal met'**
  String get trackGoalMet;

  /// No description provided for @trackOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all}'**
  String trackOf(int n, int all);

  /// No description provided for @trackBmi.
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get trackBmi;

  /// No description provided for @trackSameWeek.
  ///
  /// In en, this message translates to:
  /// **'Same as the week before'**
  String get trackSameWeek;

  /// No description provided for @trackThanWeek.
  ///
  /// In en, this message translates to:
  /// **'{amount} {way, select, more{more} less{less} higher{higher} other{lower}} than the week before'**
  String trackThanWeek(String amount, String way);

  /// No description provided for @trackReadings.
  ///
  /// In en, this message translates to:
  /// **'{shape, select, event{All days} choice{All answers} other{All readings}}'**
  String trackReadings(String shape);

  /// No description provided for @trackBodyMap.
  ///
  /// In en, this message translates to:
  /// **'Body map'**
  String get trackBodyMap;

  /// No description provided for @trackGoalBy.
  ///
  /// In en, this message translates to:
  /// **'Reach it by'**
  String get trackGoalBy;

  /// No description provided for @trackNoDay.
  ///
  /// In en, this message translates to:
  /// **'No day set'**
  String get trackNoDay;

  /// No description provided for @trackLess.
  ///
  /// In en, this message translates to:
  /// **'Less {name}'**
  String trackLess(String name);

  /// No description provided for @trackMore.
  ///
  /// In en, this message translates to:
  /// **'More {name}'**
  String trackMore(String name);

  /// No description provided for @trackGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Goal saved'**
  String get trackGoalSet;

  /// No description provided for @trackMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get trackMealPlan;

  /// No description provided for @trackLogIt.
  ///
  /// In en, this message translates to:
  /// **'{shape, select, event{Add the day} choice{Add an answer} other{Log a reading}}'**
  String trackLogIt(String shape);

  /// No description provided for @trackEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get trackEveryDay;

  /// No description provided for @trackEveryOne.
  ///
  /// In en, this message translates to:
  /// **'{day}s'**
  String trackEveryOne(String day);

  /// No description provided for @trackEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String trackEveryMonths(int n);

  /// No description provided for @trackTellDoctor.
  ///
  /// In en, this message translates to:
  /// **'Off. Please tell {name}.'**
  String trackTellDoctor(String name);

  /// No description provided for @trackFind.
  ///
  /// In en, this message translates to:
  /// **'Find any measure'**
  String get trackFind;

  /// No description provided for @trackNotFound.
  ///
  /// In en, this message translates to:
  /// **'No such measure'**
  String get trackNotFound;

  /// No description provided for @trackAskedFor.
  ///
  /// In en, this message translates to:
  /// **'{name} asked for'**
  String trackAskedFor(String name);

  /// No description provided for @trackOwn.
  ///
  /// In en, this message translates to:
  /// **'You chose'**
  String get trackOwn;

  /// No description provided for @trackAlone.
  ///
  /// In en, this message translates to:
  /// **'By itself'**
  String get trackAlone;

  /// No description provided for @trackReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get trackReminders;

  /// No description provided for @trackSilent.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Not seen for 1 day} other{Not seen for {n} days}}'**
  String trackSilent(int n);

  /// No description provided for @trackMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Just now} other{{n} min ago}}'**
  String trackMinutesAgo(int n);

  /// No description provided for @trackPhoneSettings.
  ///
  /// In en, this message translates to:
  /// **'Phone settings'**
  String get trackPhoneSettings;

  /// No description provided for @trackWakeIt.
  ///
  /// In en, this message translates to:
  /// **'Use it once with this app open.'**
  String get trackWakeIt;

  /// No description provided for @trackAddSource.
  ///
  /// In en, this message translates to:
  /// **'Add a device or a file'**
  String get trackAddSource;

  /// No description provided for @trackAddDevice.
  ///
  /// In en, this message translates to:
  /// **'A watch or fitness app'**
  String get trackAddDevice;

  /// No description provided for @trackAddTyped.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get trackAddTyped;

  /// No description provided for @trackAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get trackAllowed;

  /// No description provided for @trackRefused.
  ///
  /// In en, this message translates to:
  /// **'Health data is not allowed'**
  String get trackRefused;

  /// No description provided for @trackRefusedWhy.
  ///
  /// In en, this message translates to:
  /// **'You can change this in the phone settings.'**
  String get trackRefusedWhy;

  /// No description provided for @trackNoSource.
  ///
  /// In en, this message translates to:
  /// **'Nothing connected yet'**
  String get trackNoSource;

  /// No description provided for @trackLabReports.
  ///
  /// In en, this message translates to:
  /// **'Lab reports'**
  String get trackLabReports;

  /// No description provided for @trackReports.
  ///
  /// In en, this message translates to:
  /// **'{n} added'**
  String trackReports(int n);

  /// No description provided for @trackTwice.
  ///
  /// In en, this message translates to:
  /// **'If two count the same'**
  String get trackTwice;

  /// No description provided for @trackFirst.
  ///
  /// In en, this message translates to:
  /// **'{first} first, then {second}'**
  String trackFirst(String first, String second);

  /// No description provided for @trackWhoFirst.
  ///
  /// In en, this message translates to:
  /// **'{name}: who counts first?'**
  String trackWhoFirst(String name);

  /// No description provided for @trackYearly.
  ///
  /// In en, this message translates to:
  /// **'Once a year'**
  String get trackYearly;

  /// No description provided for @trackBookThe.
  ///
  /// In en, this message translates to:
  /// **'Book the {name}'**
  String trackBookThe(String name);

  /// No description provided for @trackNoSteps.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do'**
  String get trackNoSteps;

  /// No description provided for @trackAllDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get trackAllDone;

  /// No description provided for @trackLate.
  ///
  /// In en, this message translates to:
  /// **'{n} late'**
  String trackLate(int n);

  /// No description provided for @trackDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackDone;

  /// No description provided for @trackDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day late} other{{n} days late}}'**
  String trackDaysLate(int n);

  /// No description provided for @trackBy.
  ///
  /// In en, this message translates to:
  /// **'by {day}'**
  String trackBy(String day);

  /// No description provided for @trackChange.
  ///
  /// In en, this message translates to:
  /// **'{choice, select, walk{Walk after dinner} bed{In bed by 11} other{Busy week}}'**
  String trackChange(String choice);

  /// No description provided for @trackNothingSet.
  ///
  /// In en, this message translates to:
  /// **'Nothing added this time'**
  String get trackNothingSet;

  /// No description provided for @trackChangeSet.
  ///
  /// In en, this message translates to:
  /// **'Added to your to-do list'**
  String get trackChangeSet;

  /// No description provided for @trackSetIt.
  ///
  /// In en, this message translates to:
  /// **'Set it'**
  String get trackSetIt;

  /// No description provided for @trackOneChange.
  ///
  /// In en, this message translates to:
  /// **'One change for next week'**
  String get trackOneChange;

  /// No description provided for @trackDoses.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get trackDoses;

  /// No description provided for @trackAtHome.
  ///
  /// In en, this message translates to:
  /// **'Measured at home, not checked'**
  String get trackAtHome;

  /// No description provided for @trackTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk about'**
  String get trackTalk;

  /// No description provided for @trackLastOn.
  ///
  /// In en, this message translates to:
  /// **'Last {day}'**
  String trackLastOn(String day);

  /// No description provided for @trackChoose.
  ///
  /// In en, this message translates to:
  /// **'What to show'**
  String get trackChoose;

  /// No description provided for @trackChooseIt.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get trackChooseIt;

  /// No description provided for @trackChosen.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trackChosen;

  /// No description provided for @trackShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share this page'**
  String get trackShareTitle;

  /// No description provided for @trackShareIt.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get trackShareIt;

  /// No description provided for @trackShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with {name}'**
  String trackShareWith(String name);

  /// No description provided for @trackCannotShareWith.
  ///
  /// In en, this message translates to:
  /// **'You cannot share with this doctor'**
  String get trackCannotShareWith;

  /// No description provided for @trackPageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show yet'**
  String get trackPageEmpty;

  /// No description provided for @trackWith.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get trackWith;

  /// No description provided for @trackNoDoctor.
  ///
  /// In en, this message translates to:
  /// **'No doctor yet'**
  String get trackNoDoctor;

  /// No description provided for @trackHowLong.
  ///
  /// In en, this message translates to:
  /// **'For how long'**
  String get trackHowLong;

  /// No description provided for @trackDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{24 hours} other{{n} days}}'**
  String trackDays(int n);

  /// No description provided for @trackAs.
  ///
  /// In en, this message translates to:
  /// **'As'**
  String get trackAs;

  /// No description provided for @trackLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get trackLink;

  /// No description provided for @trackPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get trackPdf;

  /// No description provided for @trackEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends {when}'**
  String trackEnds(String when);

  /// No description provided for @trackAlsoShows.
  ///
  /// In en, this message translates to:
  /// **'Also shows your name, age, sex and allergies'**
  String get trackAlsoShows;

  /// No description provided for @trackPdfStays.
  ///
  /// In en, this message translates to:
  /// **'A saved PDF cannot be taken back'**
  String get trackPdfStays;

  /// No description provided for @trackSharedNow.
  ///
  /// In en, this message translates to:
  /// **'Shared now'**
  String get trackSharedNow;

  /// No description provided for @trackUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {when}'**
  String trackUntil(String when);

  /// No description provided for @trackSendLink.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get trackSendLink;

  /// No description provided for @trackSendPdf.
  ///
  /// In en, this message translates to:
  /// **'Send the PDF'**
  String get trackSendPdf;

  /// No description provided for @trackStop.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get trackStop;

  /// No description provided for @trackMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get trackMe;

  /// No description provided for @trackCanOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} can open this page'**
  String trackCanOpen(String name);

  /// No description provided for @trackWhoHasLink.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can read it'**
  String get trackWhoHasLink;

  /// No description provided for @trackStopAsk.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing with {name}?'**
  String trackStopAsk(String name);

  /// No description provided for @trackStopped.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped'**
  String get trackStopped;

  /// No description provided for @trackOnlyThis.
  ///
  /// In en, this message translates to:
  /// **'This page only'**
  String get trackOnlyThis;

  /// No description provided for @trackAim.
  ///
  /// In en, this message translates to:
  /// **'target {aim}'**
  String trackAim(String aim);

  /// No description provided for @trackLooks.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} topics need a look'**
  String trackLooks(int n, int all);

  /// No description provided for @trackToLookAt.
  ///
  /// In en, this message translates to:
  /// **'to look at'**
  String get trackToLookAt;

  /// No description provided for @trackNoLook.
  ///
  /// In en, this message translates to:
  /// **'Nothing to look at'**
  String get trackNoLook;

  /// No description provided for @trackDoctorPage.
  ///
  /// In en, this message translates to:
  /// **'One page for your doctor'**
  String get trackDoctorPage;

  /// No description provided for @trackRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get trackRecords;

  /// No description provided for @trackLateCheck.
  ///
  /// In en, this message translates to:
  /// **'{name} late'**
  String trackLateCheck(String name);

  /// No description provided for @trackLastNight.
  ///
  /// In en, this message translates to:
  /// **'last night'**
  String get trackLastNight;

  /// No description provided for @trackFrom.
  ///
  /// In en, this message translates to:
  /// **'{source, select, watch{From your watch} phone{From this phone} meter{From your meter} scale{From your scale} cuff{From your cuff} lab{From a lab report} clinic{From a visit} person{Typed by you} other{{source}}}'**
  String trackFrom(String source);

  /// No description provided for @trackInWords.
  ///
  /// In en, this message translates to:
  /// **'In words'**
  String get trackInWords;

  /// No description provided for @trackInside.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} inside the target'**
  String trackInside(int n, int all);

  /// No description provided for @trackWrong.
  ///
  /// In en, this message translates to:
  /// **'Press a wrong one to correct it'**
  String get trackWrong;

  /// No description provided for @trackRemoveAsk.
  ///
  /// In en, this message translates to:
  /// **'Remove {value}?'**
  String trackRemoveAsk(String value);

  /// No description provided for @trackYourGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get trackYourGoal;

  /// No description provided for @trackSetGoal.
  ///
  /// In en, this message translates to:
  /// **'Set a goal'**
  String get trackSetGoal;

  /// No description provided for @trackChangeGoal.
  ///
  /// In en, this message translates to:
  /// **'Change your goal'**
  String get trackChangeGoal;

  /// No description provided for @trackRemoveGoal.
  ///
  /// In en, this message translates to:
  /// **'Remove the goal'**
  String get trackRemoveGoal;

  /// No description provided for @trackGoalRemoved.
  ///
  /// In en, this message translates to:
  /// **'Goal removed'**
  String get trackGoalRemoved;

  /// No description provided for @trackDaysAWeek.
  ///
  /// In en, this message translates to:
  /// **'{n} days a week'**
  String trackDaysAWeek(int n);

  /// No description provided for @trackEveryMorning.
  ///
  /// In en, this message translates to:
  /// **'Every morning'**
  String get trackEveryMorning;

  /// No description provided for @trackAdded.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String trackAdded(String name);

  /// No description provided for @trackRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get trackRemind;

  /// No description provided for @trackRemindAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for {time}'**
  String trackRemindAt(String time);

  /// No description provided for @trackBookTest.
  ///
  /// In en, this message translates to:
  /// **'Book the blood test'**
  String get trackBookTest;

  /// No description provided for @trackMonthsLate.
  ///
  /// In en, this message translates to:
  /// **'{n} months late'**
  String trackMonthsLate(int n);

  /// No description provided for @trackSame.
  ///
  /// In en, this message translates to:
  /// **'Same'**
  String get trackSame;

  /// No description provided for @trackADay.
  ///
  /// In en, this message translates to:
  /// **'a day'**
  String get trackADay;

  /// No description provided for @trackAllReadings.
  ///
  /// In en, this message translates to:
  /// **'All your readings'**
  String get trackAllReadings;

  /// No description provided for @trackQuestions.
  ///
  /// In en, this message translates to:
  /// **'3 quick questions'**
  String get trackQuestions;

  /// No description provided for @trackMedicines.
  ///
  /// In en, this message translates to:
  /// **'Your medicines'**
  String get trackMedicines;

  /// No description provided for @visitsBook.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get visitsBook;

  /// No description provided for @visitsMove.
  ///
  /// In en, this message translates to:
  /// **'Move your visit'**
  String get visitsMove;

  /// No description provided for @visitsKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, video{Video} voice{Voice} inPerson{In person} chat{Chat} other{{kind}}}'**
  String visitsKind(String kind);

  /// No description provided for @visitsType.
  ///
  /// In en, this message translates to:
  /// **'Visit type'**
  String get visitsType;

  /// No description provided for @visitsDays.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get visitsDays;

  /// No description provided for @visitsTimes.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get visitsTimes;

  /// No description provided for @visitsDayFull.
  ///
  /// In en, this message translates to:
  /// **'{day}, full'**
  String visitsDayFull(String day);

  /// No description provided for @visitsLength.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, video{{n} minutes by video} voice{{n} minutes by phone} inPerson{{n} minutes at {place}} other{{n} minutes}}'**
  String visitsLength(String kind, Object n, Object place);

  /// No description provided for @visitsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue, {amount}'**
  String visitsContinue(String amount);

  /// No description provided for @visitsSayContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue, {amount}, {when}'**
  String visitsSayContinue(Object amount, Object when);

  /// No description provided for @visitsHolding.
  ///
  /// In en, this message translates to:
  /// **'Keeping your time…'**
  String get visitsHolding;

  /// No description provided for @visitsPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get visitsPickTime;

  /// No description provided for @visitsClash.
  ///
  /// In en, this message translates to:
  /// **'You see {name} then.'**
  String visitsClash(String name);

  /// No description provided for @visitsClashOpen.
  ///
  /// In en, this message translates to:
  /// **'Open that visit'**
  String get visitsClashOpen;

  /// No description provided for @visitsMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to {when}'**
  String visitsMoveTo(String when);

  /// No description provided for @visitsMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving your visit…'**
  String get visitsMoving;

  /// No description provided for @visitsSameTime.
  ///
  /// In en, this message translates to:
  /// **'This is your time now'**
  String get visitsSameTime;

  /// No description provided for @visitsMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {when}'**
  String visitsMoved(String when);

  /// No description provided for @visitsNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times this week'**
  String get visitsNoTimes;

  /// No description provided for @visitsNoTimesWhy.
  ///
  /// In en, this message translates to:
  /// **'Try another visit type or another doctor.'**
  String get visitsNoTimesWhy;

  /// No description provided for @visitsOtherDoctors.
  ///
  /// In en, this message translates to:
  /// **'See other doctors'**
  String get visitsOtherDoctors;

  /// No description provided for @visitsWritten.
  ///
  /// In en, this message translates to:
  /// **'Written reply'**
  String get visitsWritten;

  /// No description provided for @visitsReplyAim.
  ///
  /// In en, this message translates to:
  /// **'Aims for {n} hours'**
  String visitsReplyAim(int n);

  /// No description provided for @visitsDaysTo.
  ///
  /// In en, this message translates to:
  /// **'{first} to {last}'**
  String visitsDaysTo(String first, String last);

  /// No description provided for @visitsNotUrgent.
  ///
  /// In en, this message translates to:
  /// **'Not for urgent problems.'**
  String get visitsNotUrgent;

  /// No description provided for @visitsWhyNot.
  ///
  /// In en, this message translates to:
  /// **'{code, select, slot_taken{That time was just taken. Pick another.} visit_clash{You have another visit at that time.} kind_not_offered{This doctor does not offer that now.} doctor_not_verified{This doctor can not be booked now.} too_late{It is too late to change this visit.} not_upcoming{This visit is over.} other{Not possible now.}}'**
  String visitsWhyNot(String code);

  /// No description provided for @visitsPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get visitsPayment;

  /// No description provided for @visitsNoFixedTime.
  ///
  /// In en, this message translates to:
  /// **'No fixed time'**
  String get visitsNoFixedTime;

  /// No description provided for @visitsAimsToReply.
  ///
  /// In en, this message translates to:
  /// **'Aims to reply within {n} hours'**
  String visitsAimsToReply(int n);

  /// No description provided for @visitsFees.
  ///
  /// In en, this message translates to:
  /// **'Fees and refunds'**
  String get visitsFees;

  /// No description provided for @visitsInsuranceOff.
  ///
  /// In en, this message translates to:
  /// **'{amount} insurance'**
  String visitsInsuranceOff(String amount);

  /// No description provided for @visitsFeeDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get visitsFeeDoctor;

  /// No description provided for @visitsFeeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance pays'**
  String get visitsFeeInsurance;

  /// No description provided for @visitsFeeTotal.
  ///
  /// In en, this message translates to:
  /// **'You pay'**
  String get visitsFeeTotal;

  /// No description provided for @visitsFreeUntil.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel until {n} hours before'**
  String visitsFreeUntil(int n);

  /// No description provided for @visitsFreeUntilAnswer.
  ///
  /// In en, this message translates to:
  /// **'Free to cancel until the doctor answers'**
  String get visitsFreeUntilAnswer;

  /// No description provided for @visitsRefundDays.
  ///
  /// In en, this message translates to:
  /// **'Refund in {from} to {to} days'**
  String visitsRefundDays(int from, int to);

  /// No description provided for @visitsRefundMissed.
  ///
  /// In en, this message translates to:
  /// **'Full refund if the doctor misses it or the call fails'**
  String get visitsRefundMissed;

  /// No description provided for @visitsOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String visitsOrder(String number);

  /// No description provided for @visitsInvoiceAfter.
  ///
  /// In en, this message translates to:
  /// **'You can save the invoice after paying'**
  String get visitsInvoiceAfter;

  /// No description provided for @visitsAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree to a {kind, select, video{video visit} voice{phone visit} chat{chat visit} other{remote visit}} with this registered doctor, {number}. It cannot replace an exam in person.'**
  String visitsAgree(String kind, String number);

  /// No description provided for @visitsAgreePlain.
  ///
  /// In en, this message translates to:
  /// **'I agree to a {kind, select, video{video visit} voice{phone visit} chat{chat visit} other{remote visit}} with this registered doctor. It cannot replace an exam in person.'**
  String visitsAgreePlain(String kind);

  /// No description provided for @visitsAgreeFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick this first'**
  String get visitsAgreeFirst;

  /// No description provided for @visitsPay.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String visitsPay(String amount);

  /// No description provided for @visitsTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again, {amount}'**
  String visitsTryAgain(String amount);

  /// No description provided for @visitsBookAtClinic.
  ///
  /// In en, this message translates to:
  /// **'Book, pay at the clinic'**
  String get visitsBookAtClinic;

  /// No description provided for @visitsPaying.
  ///
  /// In en, this message translates to:
  /// **'Paying {amount}'**
  String visitsPaying(String amount);

  /// No description provided for @visitsBooking.
  ///
  /// In en, this message translates to:
  /// **'Booking your visit'**
  String get visitsBooking;

  /// No description provided for @visitsOneMoment.
  ///
  /// In en, this message translates to:
  /// **'One moment…'**
  String get visitsOneMoment;

  /// No description provided for @visitsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get visitsChecking;

  /// No description provided for @visitsBankSlow.
  ///
  /// In en, this message translates to:
  /// **'The bank is slow, please wait'**
  String get visitsBankSlow;

  /// No description provided for @visitsBankUntil.
  ///
  /// In en, this message translates to:
  /// **'The bank has until {time}'**
  String visitsBankUntil(String time);

  /// No description provided for @visitsMoneyBack.
  ///
  /// In en, this message translates to:
  /// **'Not booked? Money back in {from} to {to} days'**
  String visitsMoneyBack(int from, int to);

  /// No description provided for @visitsStopPaying.
  ///
  /// In en, this message translates to:
  /// **'Cancel this payment'**
  String get visitsStopPaying;

  /// No description provided for @visitsStopped.
  ///
  /// In en, this message translates to:
  /// **'You cancelled the payment.'**
  String get visitsStopped;

  /// No description provided for @visitsNoneArrived.
  ///
  /// In en, this message translates to:
  /// **'No payment arrived.'**
  String get visitsNoneArrived;

  /// No description provided for @visitsGetHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get visitsGetHelp;

  /// No description provided for @visitsHoldOver.
  ///
  /// In en, this message translates to:
  /// **'This time is no longer kept'**
  String get visitsHoldOver;

  /// No description provided for @visitsHoldOverWhy.
  ///
  /// In en, this message translates to:
  /// **'Nothing is booked. Pick a time again.'**
  String get visitsHoldOverWhy;

  /// No description provided for @visitsNoOrder.
  ///
  /// In en, this message translates to:
  /// **'This booking was not found'**
  String get visitsNoOrder;

  /// No description provided for @visitsBooked.
  ///
  /// In en, this message translates to:
  /// **'You are booked'**
  String get visitsBooked;

  /// No description provided for @visitsChatOpen.
  ///
  /// In en, this message translates to:
  /// **'Your chat is open'**
  String get visitsChatOpen;

  /// No description provided for @visitsWriteAny.
  ///
  /// In en, this message translates to:
  /// **'Write whenever you like.'**
  String get visitsWriteAny;

  /// No description provided for @visitsPaid.
  ///
  /// In en, this message translates to:
  /// **'{kind}, paid {amount}'**
  String visitsPaid(String kind, String amount);

  /// No description provided for @visitsPayThere.
  ///
  /// In en, this message translates to:
  /// **'{kind}, pay {amount} there'**
  String visitsPayThere(String kind, String amount);

  /// No description provided for @visitsView.
  ///
  /// In en, this message translates to:
  /// **'View appointment'**
  String get visitsView;

  /// No description provided for @visitsGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get visitsGoHome;

  /// No description provided for @visitsAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get visitsAppointments;

  /// No description provided for @visitsShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get visitsShow;

  /// No description provided for @visitsUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get visitsUpcoming;

  /// No description provided for @visitsPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get visitsPast;

  /// No description provided for @visitsNoneComing.
  ///
  /// In en, this message translates to:
  /// **'No visits coming up'**
  String get visitsNoneComing;

  /// No description provided for @visitsNoneComingWhy.
  ///
  /// In en, this message translates to:
  /// **'A visit you book shows up here.'**
  String get visitsNoneComingWhy;

  /// No description provided for @visitsFindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get visitsFindDoctor;

  /// No description provided for @visitsNoPast.
  ///
  /// In en, this message translates to:
  /// **'No past visits'**
  String get visitsNoPast;

  /// No description provided for @visitsNoPastWhy.
  ///
  /// In en, this message translates to:
  /// **'A visit moves here once it is over.'**
  String get visitsNoPastWhy;

  /// No description provided for @visitsJoin.
  ///
  /// In en, this message translates to:
  /// **'Join the call'**
  String get visitsJoin;

  /// No description provided for @visitsOpenFrom.
  ///
  /// In en, this message translates to:
  /// **'Open from {from} to {until}'**
  String visitsOpenFrom(String from, String until);

  /// No description provided for @visitsDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get visitsDirections;

  /// No description provided for @visitsMessageDoctor.
  ///
  /// In en, this message translates to:
  /// **'Message the doctor'**
  String get visitsMessageDoctor;

  /// No description provided for @visitsMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String visitsMessage(String name);

  /// No description provided for @visitsFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Book a follow-up'**
  String get visitsFollowUp;

  /// No description provided for @visitsBookAgain.
  ///
  /// In en, this message translates to:
  /// **'Book again'**
  String get visitsBookAgain;

  /// No description provided for @visitsNotFound.
  ///
  /// In en, this message translates to:
  /// **'This visit was not found'**
  String get visitsNotFound;

  /// No description provided for @visitsAboutAt.
  ///
  /// In en, this message translates to:
  /// **'{about}, at {place}'**
  String visitsAboutAt(String about, String place);

  /// No description provided for @visitsChatAny.
  ///
  /// In en, this message translates to:
  /// **'No fixed time. Write whenever you like.'**
  String get visitsChatAny;

  /// No description provided for @visitsTest.
  ///
  /// In en, this message translates to:
  /// **'Test the call'**
  String get visitsTest;

  /// No description provided for @visitsCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get visitsCheckIn;

  /// No description provided for @visitsSayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check in with ABHA. Skips the forms at the desk'**
  String get visitsSayCheckIn;

  /// No description provided for @visitsShare.
  ///
  /// In en, this message translates to:
  /// **'Share records'**
  String get visitsShare;

  /// No description provided for @visitsSharedUntil.
  ///
  /// In en, this message translates to:
  /// **'Shared until {day}'**
  String visitsSharedUntil(String day);

  /// No description provided for @visitsSayShared.
  ///
  /// In en, this message translates to:
  /// **'Share records. This doctor sees what you shared until {day}'**
  String visitsSayShared(String day);

  /// No description provided for @visitsChangeKey.
  ///
  /// In en, this message translates to:
  /// **'Move or cancel'**
  String get visitsChangeKey;

  /// No description provided for @visitsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get visitsCancel;

  /// No description provided for @visitsQuiet.
  ///
  /// In en, this message translates to:
  /// **'Quiet place'**
  String get visitsQuiet;

  /// No description provided for @visitsInternet.
  ///
  /// In en, this message translates to:
  /// **'Good internet'**
  String get visitsInternet;

  /// No description provided for @visitsDoctorCalls.
  ///
  /// In en, this message translates to:
  /// **'The doctor calls you'**
  String get visitsDoctorCalls;

  /// No description provided for @visitsMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines at hand'**
  String get visitsMedicines;

  /// No description provided for @visitsSummary.
  ///
  /// In en, this message translates to:
  /// **'Visit summary'**
  String get visitsSummary;

  /// No description provided for @visitsPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get visitsPrescription;

  /// No description provided for @visitsNoNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes come once your doctor writes them.'**
  String get visitsNoNotes;

  /// No description provided for @visitsYouCancelled.
  ///
  /// In en, this message translates to:
  /// **'You cancelled this visit'**
  String get visitsYouCancelled;

  /// No description provided for @visitsDidNotHappen.
  ///
  /// In en, this message translates to:
  /// **'This visit did not happen'**
  String get visitsDidNotHappen;

  /// No description provided for @visitsNothingCharged.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged.'**
  String get visitsNothingCharged;

  /// No description provided for @visitsRefundBy.
  ///
  /// In en, this message translates to:
  /// **'{amount} comes back by {date}.'**
  String visitsRefundBy(String amount, String date);

  /// No description provided for @visitsRefundOnWay.
  ///
  /// In en, this message translates to:
  /// **'{amount} goes back to you.'**
  String visitsRefundOnWay(String amount);

  /// No description provided for @visitsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get visitsMore;

  /// No description provided for @visitsCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get visitsCalendar;

  /// No description provided for @visitsWith.
  ///
  /// In en, this message translates to:
  /// **'Visit with {name}'**
  String visitsWith(String name);

  /// No description provided for @visitsInvoice.
  ///
  /// In en, this message translates to:
  /// **'Save invoice'**
  String get visitsInvoice;

  /// No description provided for @visitsInvoiceLater.
  ///
  /// In en, this message translates to:
  /// **'No invoice yet. It comes after you pay.'**
  String get visitsInvoiceLater;

  /// No description provided for @visitsChange.
  ///
  /// In en, this message translates to:
  /// **'Move or cancel?'**
  String get visitsChange;

  /// No description provided for @visitsCancelChat.
  ///
  /// In en, this message translates to:
  /// **'Cancel this chat?'**
  String get visitsCancelChat;

  /// No description provided for @visitsPickAnother.
  ///
  /// In en, this message translates to:
  /// **'Pick another time'**
  String get visitsPickAnother;

  /// No description provided for @visitsCancelIt.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, chat{Cancel the chat} other{Cancel this visit}}'**
  String visitsCancelIt(String kind);

  /// No description provided for @visitsCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get visitsCancelling;

  /// No description provided for @visitsKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get visitsKeep;

  /// No description provided for @visitsFreeBoth.
  ///
  /// In en, this message translates to:
  /// **'Both free until {n} hours before'**
  String visitsFreeBoth(int n);

  /// No description provided for @visitsFreeAnswer.
  ///
  /// In en, this message translates to:
  /// **'Free until the doctor answers'**
  String get visitsFreeAnswer;

  /// No description provided for @visitsFullRefund.
  ///
  /// In en, this message translates to:
  /// **'If you cancel, full refund in {from} to {to} days'**
  String visitsFullRefund(int from, int to);

  /// No description provided for @visitsTooLate.
  ///
  /// In en, this message translates to:
  /// **'Too late to change'**
  String get visitsTooLate;

  /// No description provided for @visitsTooLateWhy.
  ///
  /// In en, this message translates to:
  /// **'It was free to move or cancel until {time}.'**
  String visitsTooLateWhy(String time);

  /// No description provided for @visitsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test camera and microphone'**
  String get visitsTestTitle;

  /// No description provided for @visitsTestSub.
  ///
  /// In en, this message translates to:
  /// **'Turn each one on. Nothing is sent.'**
  String get visitsTestSub;

  /// No description provided for @visitsNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not time yet'**
  String get visitsNotYet;

  /// No description provided for @visitsNotYetSub.
  ///
  /// In en, this message translates to:
  /// **'Try your camera and microphone now. Nothing is sent.'**
  String get visitsNotYetSub;

  /// No description provided for @visitsCallOpens.
  ///
  /// In en, this message translates to:
  /// **'Call opens'**
  String get visitsCallOpens;

  /// No description provided for @visitsReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to join?'**
  String get visitsReady;

  /// No description provided for @visitsAllOff.
  ///
  /// In en, this message translates to:
  /// **'All is off until you turn it on.'**
  String get visitsAllOff;

  /// No description provided for @visitsOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Only you see this until you join {name}.'**
  String visitsOnlyYou(String name);

  /// No description provided for @visitsOver.
  ///
  /// In en, this message translates to:
  /// **'This visit is over'**
  String get visitsOver;

  /// No description provided for @visitsHeldUntil.
  ///
  /// In en, this message translates to:
  /// **'It was held until {time}. Ask for a new time.'**
  String visitsHeldUntil(String time);

  /// No description provided for @visitsOwnPicture.
  ///
  /// In en, this message translates to:
  /// **'Your camera picture. Only you see it'**
  String get visitsOwnPicture;

  /// No description provided for @visitsCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get visitsCamera;

  /// No description provided for @visitsMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get visitsMicrophone;

  /// No description provided for @visitsAskingPhone.
  ///
  /// In en, this message translates to:
  /// **'Asking permission…'**
  String get visitsAskingPhone;

  /// No description provided for @visitsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked for this app'**
  String get visitsBlocked;

  /// No description provided for @visitsBlockedWhy.
  ///
  /// In en, this message translates to:
  /// **'Allow it in the settings of your phone. You can also join without it.'**
  String get visitsBlockedWhy;

  /// No description provided for @visitsMissing.
  ///
  /// In en, this message translates to:
  /// **'{what} not found. Connect one'**
  String visitsMissing(String what);

  /// No description provided for @visitsRecordConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to a recording'**
  String get visitsRecordConsent;

  /// No description provided for @visitsSayRecordConsent.
  ///
  /// In en, this message translates to:
  /// **'I agree to a recording. Optional, the visit goes ahead either way'**
  String get visitsSayRecordConsent;

  /// No description provided for @visitsOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get visitsOptional;

  /// No description provided for @visitsRecordWho.
  ///
  /// In en, this message translates to:
  /// **'You start and stop it. Only you and {name} can open it.'**
  String visitsRecordWho(String name);

  /// No description provided for @visitsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get visitsYou;

  /// No description provided for @visitsSayTwo.
  ///
  /// In en, this message translates to:
  /// **'You and {name}, {when}'**
  String visitsSayTwo(String name, String when);

  /// No description provided for @visitsOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline'**
  String get visitsOffline;

  /// No description provided for @visitsWaitingNet.
  ///
  /// In en, this message translates to:
  /// **'Waiting for connection'**
  String get visitsWaitingNet;

  /// No description provided for @visitsJoinWith.
  ///
  /// In en, this message translates to:
  /// **'{on, select, camera_mic{Join with camera and mic} camera{Join muted} mic{Join without camera} other{Join without camera or mic}}'**
  String visitsJoinWith(String on);

  /// No description provided for @visitsNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get visitsNotNow;

  /// No description provided for @visitsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get visitsDone;

  /// No description provided for @visitsVideo.
  ///
  /// In en, this message translates to:
  /// **'Video visit'**
  String get visitsVideo;

  /// No description provided for @visitsConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get visitsConnecting;

  /// No description provided for @visitsWaiting.
  ///
  /// In en, this message translates to:
  /// **'You are in. Your doctor comes soon'**
  String get visitsWaiting;

  /// No description provided for @visitsTimeSound.
  ///
  /// In en, this message translates to:
  /// **'{time}, sound only'**
  String visitsTimeSound(String time);

  /// No description provided for @visitsCameraOn.
  ///
  /// In en, this message translates to:
  /// **'Your camera is on'**
  String get visitsCameraOn;

  /// No description provided for @visitsCameraOff.
  ///
  /// In en, this message translates to:
  /// **'Your camera is off'**
  String get visitsCameraOff;

  /// No description provided for @visitsRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get visitsRecording;

  /// No description provided for @visitsNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Not recording'**
  String get visitsNotRecording;

  /// No description provided for @visitsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get visitsStart;

  /// No description provided for @visitsStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get visitsStop;

  /// No description provided for @visitsStartRecording.
  ///
  /// In en, this message translates to:
  /// **'Start recording'**
  String get visitsStartRecording;

  /// No description provided for @visitsStopRecording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get visitsStopRecording;

  /// No description provided for @visitsVideoAgain.
  ///
  /// In en, this message translates to:
  /// **'Try video again'**
  String get visitsVideoAgain;

  /// No description provided for @visitsCaptions.
  ///
  /// In en, this message translates to:
  /// **'Captions'**
  String get visitsCaptions;

  /// No description provided for @visitsTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get visitsTranslate;

  /// No description provided for @visitsHindiEnglish.
  ///
  /// In en, this message translates to:
  /// **'Hindi and English'**
  String get visitsHindiEnglish;

  /// No description provided for @visitsChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get visitsChat;

  /// No description provided for @visitsCaptionsSoon.
  ///
  /// In en, this message translates to:
  /// **'Captions start once you are connected.'**
  String get visitsCaptionsSoon;

  /// No description provided for @visitsAutoCaptions.
  ///
  /// In en, this message translates to:
  /// **'Automatic captions, may contain errors'**
  String get visitsAutoCaptions;

  /// No description provided for @visitsAutoTranslation.
  ///
  /// In en, this message translates to:
  /// **'Automatic translation, may contain errors'**
  String get visitsAutoTranslation;

  /// No description provided for @visitsWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak connection'**
  String get visitsWeak;

  /// No description provided for @visitsWeakSub.
  ///
  /// In en, this message translates to:
  /// **'Video may freeze. Go on with sound only?'**
  String get visitsWeakSub;

  /// No description provided for @visitsKeepVideo.
  ///
  /// In en, this message translates to:
  /// **'Keep video'**
  String get visitsKeepVideo;

  /// No description provided for @visitsSoundOnly.
  ///
  /// In en, this message translates to:
  /// **'Sound only'**
  String get visitsSoundOnly;

  /// No description provided for @visitsOnceBack.
  ///
  /// In en, this message translates to:
  /// **'Once the call is back'**
  String get visitsOnceBack;

  /// No description provided for @visitsCallMore.
  ///
  /// In en, this message translates to:
  /// **'More, captions and chat'**
  String get visitsCallMore;

  /// No description provided for @visitsEndCall.
  ///
  /// In en, this message translates to:
  /// **'End the call'**
  String get visitsEndCall;

  /// No description provided for @visitsCallEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended. Notes come once your doctor writes them'**
  String get visitsCallEnded;

  /// No description provided for @visitsLeftBefore.
  ///
  /// In en, this message translates to:
  /// **'You left before connecting'**
  String get visitsLeftBefore;

  /// No description provided for @visitsReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get visitsReconnecting;

  /// No description provided for @visitsHeld.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{We keep trying.} other{We hold your time for {n} minutes.}}'**
  String visitsHeld(int n);

  /// No description provided for @visitsPaused.
  ///
  /// In en, this message translates to:
  /// **'Recording has stopped. Nothing is captured.'**
  String get visitsPaused;

  /// No description provided for @visitsLeaveCall.
  ///
  /// In en, this message translates to:
  /// **'Leave the call'**
  String get visitsLeaveCall;

  /// No description provided for @visitsRejoin.
  ///
  /// In en, this message translates to:
  /// **'You can rejoin within {n} minutes'**
  String visitsRejoin(int n);

  /// No description provided for @visitsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Could not connect'**
  String get visitsNotConnected;

  /// No description provided for @visitsNothingCaptured.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone are off. Nothing was captured.'**
  String get visitsNothingCaptured;

  /// No description provided for @visitsLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get visitsLeave;

  /// No description provided for @visitsCallAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get visitsCallAgain;

  /// No description provided for @visitsKeptUntil.
  ///
  /// In en, this message translates to:
  /// **'Your time is kept until {time}.'**
  String visitsKeptUntil(String time);

  /// No description provided for @visitsNothingBooked.
  ///
  /// In en, this message translates to:
  /// **'Nothing is booked.'**
  String get visitsNothingBooked;

  /// No description provided for @visitsBackBy.
  ///
  /// In en, this message translates to:
  /// **'By {date}. Nothing is booked.'**
  String visitsBackBy(String date);

  /// No description provided for @visitsNotDone.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through.'**
  String get visitsNotDone;

  /// No description provided for @visitsComeAt.
  ///
  /// In en, this message translates to:
  /// **'come at {time}'**
  String visitsComeAt(Object time);

  /// No description provided for @visitsStarts.
  ///
  /// In en, this message translates to:
  /// **'starts'**
  String get visitsStarts;

  /// No description provided for @visitsMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes'**
  String visitsMinutes(Object n);

  /// No description provided for @visitsYourNumber.
  ///
  /// In en, this message translates to:
  /// **'your number'**
  String get visitsYourNumber;

  /// No description provided for @visitsTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, followUp{Follow-up} newProblem{New problem} report{Show a report} medicine{Medicine} other{{topic}}}'**
  String visitsTopic(String topic);

  /// No description provided for @visitsWhy.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get visitsWhy;

  /// No description provided for @visitsWhySub.
  ///
  /// In en, this message translates to:
  /// **'Your doctor reads it before the visit.'**
  String get visitsWhySub;

  /// No description provided for @visitsMayBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'May stay empty'**
  String get visitsMayBeEmpty;

  /// No description provided for @visitsOwnWords.
  ///
  /// In en, this message translates to:
  /// **'In your words'**
  String get visitsOwnWords;

  /// No description provided for @visitsOwnWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Dizzy in the morning'**
  String get visitsOwnWordsHint;

  /// No description provided for @visitsCallClinic.
  ///
  /// In en, this message translates to:
  /// **'Call the clinic'**
  String get visitsCallClinic;

  /// No description provided for @visitsOldReports.
  ///
  /// In en, this message translates to:
  /// **'Old reports'**
  String get visitsOldReports;

  /// No description provided for @visitsYourMedicines.
  ///
  /// In en, this message translates to:
  /// **'Your medicines'**
  String get visitsYourMedicines;

  /// No description provided for @visitsAbhaCard.
  ///
  /// In en, this message translates to:
  /// **'ABHA card'**
  String get visitsAbhaCard;

  /// No description provided for @visitsPayThereRow.
  ///
  /// In en, this message translates to:
  /// **'{amount} at the clinic'**
  String visitsPayThereRow(Object amount);

  /// No description provided for @visitsQueue.
  ///
  /// In en, this message translates to:
  /// **'My place in the queue'**
  String get visitsQueue;

  /// No description provided for @visitsYouAre.
  ///
  /// In en, this message translates to:
  /// **'You are'**
  String get visitsYouAre;

  /// No description provided for @visitsInside.
  ///
  /// In en, this message translates to:
  /// **'inside now'**
  String get visitsInside;

  /// No description provided for @visitsAhead.
  ///
  /// In en, this message translates to:
  /// **'before you'**
  String get visitsAhead;

  /// No description provided for @visitsAboutThen.
  ///
  /// In en, this message translates to:
  /// **'about then'**
  String get visitsAboutThen;

  /// No description provided for @visitsAboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Any moment now} other{About {n} minutes}}'**
  String visitsAboutMinutes(num n);

  /// No description provided for @visitsLate.
  ///
  /// In en, this message translates to:
  /// **'The doctor is {n} minutes late. The time above counts it in.'**
  String visitsLate(Object n);

  /// No description provided for @visitsOpensAt.
  ///
  /// In en, this message translates to:
  /// **'Opens {when}'**
  String visitsOpensAt(Object when);

  /// No description provided for @visitsYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn. Please go in'**
  String get visitsYourTurn;

  /// No description provided for @visitsCannotCome.
  ///
  /// In en, this message translates to:
  /// **'I cannot come'**
  String get visitsCannotCome;

  /// No description provided for @visitsNoQueue.
  ///
  /// In en, this message translates to:
  /// **'This visit has no queue'**
  String get visitsNoQueue;

  /// No description provided for @medicineUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, tablet{{n, plural, =1{tablet} other{tablets}}} capsule{{n, plural, =1{capsule} other{capsules}}} lozenge{{n, plural, =1{lozenge} other{lozenges}}} suppository{{n, plural, =1{suppository} other{suppositories}}} patch{{n, plural, =1{patch} other{patches}}} drop{{n, plural, =1{drop} other{drops}}} puff{{n, plural, =1{puff} other{puffs}}} spray{{n, plural, =1{spray} other{sprays}}} ml{mL} g{g} unit{{n, plural, =1{unit} other{units}}} dose{{n, plural, =1{dose} other{doses}}} other{{unit}}}'**
  String medicineUnit(String unit, num n);

  /// No description provided for @medicineForm.
  ///
  /// In en, this message translates to:
  /// **'{form, select, tablet{Tablet} capsule{Capsule} syrup{Syrup} suspension{Suspension} lozenge{Lozenge} sublingual{Under the tongue} nasalSpray{Nasal spray} eyeDrops{Eye drops} earDrops{Ear drops} suppository{Suppository} cream{Cream} ointment{Ointment} gel{Gel} patch{Patch} inhaler{Inhaler} nebulizer{Nebuliser} injection{Injection} ivDrip{Drip} other{{form}}}'**
  String medicineForm(String form);

  /// No description provided for @medicineRoute.
  ///
  /// In en, this message translates to:
  /// **'{route, select, oral{By mouth} sublingual{Under the tongue} nasal{In the nose} ophthalmic{In the eye} ophthalmiceach{In each eye} ophthalmicboth{Both eyes} ophthalmicleft{Left eye} ophthalmicright{Right eye} otic{In the ear} oticeach{In each ear} oticboth{Both ears} oticleft{Left ear} oticright{Right ear} rectal{In the rectum} vaginal{In the vagina} topical{On the skin} transdermal{On the skin} inhaled{Breathe in} subcutaneous{Under the skin} intramuscular{Into a muscle} intravenous{Into a vein} other{{route}}}'**
  String medicineRoute(String route);

  /// No description provided for @medicineDevice.
  ///
  /// In en, this message translates to:
  /// **'{device, select, dropperBottle{Dropper bottle} meteredDoseInhaler{Inhaler} meteredDoseInhalerWithSpacer{Inhaler and spacer} dryPowderInhaler{Dry powder inhaler} prefilledPen{Pen} vialAndSyringe{Vial and syringe} other{{device}}}'**
  String medicineDevice(String device);

  /// No description provided for @medicineFood.
  ///
  /// In en, this message translates to:
  /// **'{food, select, anyTime{Any time} beforeFood{Before food} withFood{With food} afterFood{After food} other{{food}}}'**
  String medicineFood(String food);

  /// No description provided for @dayPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, morning{Morning} midday{Midday} evening{Evening} night{Night} other{{part}}}'**
  String dayPart(String part);

  /// No description provided for @notRecorded.
  ///
  /// In en, this message translates to:
  /// **'Not recorded'**
  String get notRecorded;

  /// No description provided for @doseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get doseAmount;

  /// No description provided for @doseStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get doseStrength;

  /// No description provided for @doseHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get doseHow;

  /// No description provided for @doseDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get doseDue;

  /// No description provided for @doseTook.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get doseTook;

  /// No description provided for @doseTakenAt.
  ///
  /// In en, this message translates to:
  /// **'Taken at'**
  String get doseTakenAt;

  /// No description provided for @doseAhead.
  ///
  /// In en, this message translates to:
  /// **'That time is still to come'**
  String get doseAhead;

  /// No description provided for @doseAlready.
  ///
  /// In en, this message translates to:
  /// **'{day, select, today{You took this at {time} today.} other{You took this at {time} yesterday.}}'**
  String doseAlready(String day, String time);

  /// No description provided for @doseStop.
  ///
  /// In en, this message translates to:
  /// **'This dose can\'\'t be logged yet'**
  String get doseStop;

  /// No description provided for @doseStopWhy.
  ///
  /// In en, this message translates to:
  /// **'Ask your prescriber to add what is missing. We never assume a dose.'**
  String get doseStopWhy;

  /// No description provided for @doseTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseTaken;

  /// No description provided for @aboveTarget.
  ///
  /// In en, this message translates to:
  /// **'Above target'**
  String get aboveTarget;

  /// No description provided for @belowTarget.
  ///
  /// In en, this message translates to:
  /// **'Below target'**
  String get belowTarget;

  /// No description provided for @noTarget.
  ///
  /// In en, this message translates to:
  /// **'No target set'**
  String get noTarget;

  /// No description provided for @daysOld.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String daysOld(int n);

  /// No description provided for @visitHow.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, video{video} voice{by phone} inPerson{in clinic} chat{chat} other{{kind}}}'**
  String visitHow(String kind);

  /// No description provided for @older.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get older;

  /// No description provided for @visit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visit;

  /// No description provided for @emergencyRequest.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get emergencyRequest;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'Consent'**
  String get consent;

  /// No description provided for @speciality.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General medicine} dentistry{Dentistry} dermatology{Dermatology} pediatrics{Paediatrics} cardiology{Cardiology} orthopedics{Orthopaedics} ent{ENT} ophthalmology{Ophthalmology} psychiatry{Psychiatry} gastroenterology{Gastroenterology} pulmonology{Pulmonology} neurology{Neurology} endocrinology{Endocrinology} nutrition{Nutrition} physiotherapy{Physiotherapy} general_surgery{General surgery} nephrology{Nephrology} allergy{Allergy} rheumatology{Rheumatology} hepatology{Hepatology} oncology{Oncology} hematology{Hematology} immunology{Immunology} radiology{Radiology} pathology{Pathology} anaesthesiology{Anaesthesiology} vascular{Vascular} neurosurgery{Neurosurgery} speech_therapy{Speech therapy} geriatrics{Geriatrics} emergency{Emergency} pharmacy{Pharmacy} other{{id}}}'**
  String speciality(String id);

  /// No description provided for @specialityPlain.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General health} dentistry{Teeth and gums} dermatology{Skin, hair and nails} pediatrics{Children} cardiology{Heart} orthopedics{Bones and joints} ent{Ear, nose and throat} ophthalmology{Eyes} psychiatry{Mind and mood} gastroenterology{Stomach and gut} pulmonology{Lungs} neurology{Brain and nerves} endocrinology{Diabetes and hormones} nutrition{Food and diet} physiotherapy{Movement and muscles} general_surgery{Operations} nephrology{Kidneys} allergy{Allergy} rheumatology{Arthritis} hepatology{Liver} oncology{Cancer} hematology{Blood} immunology{Immune system} radiology{Scans and X-rays} pathology{Lab tests} anaesthesiology{Anaesthesia} vascular{Blood vessels} neurosurgery{Brain and spine surgery} speech_therapy{Speech and voice} geriatrics{Older people} emergency{Emergency} pharmacy{Pharmacy} other{{id}}}'**
  String specialityPlain(String id);

  /// No description provided for @bodyPart.
  ///
  /// In en, this message translates to:
  /// **'{part, select, brain{Brain} heart{Heart} lungs{Lungs} liver{Liver} digestion{Digestion} kidneys{Kidneys} vision{Vision} nerves{Nerves} circulation{Circulation} skeleton{Skeleton} immuneSystem{Immune} hearing{Hearing} stomach{Stomach} gallbladder{Gallbladder} hormones{Hormones} smell{Smell} taste{Taste} metabolism{Metabolism} muscles{Muscles} arteries{Arteries} joints{Joints} larynx{Larynx} mouth{Jaw and mouth} other{{part}}}'**
  String bodyPart(String part);

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'{country, select, india{India} northAmerica{US or Canada} britain{UK} spain{Spain} emirates{UAE} singapore{Singapore} australia{Australia} other{{country}}}'**
  String country(String country);

  /// No description provided for @countryOf.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get countryOf;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get codeTitle;

  /// No description provided for @codeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {to}'**
  String codeSentTo(String to);

  /// No description provided for @codeChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get codeChange;

  /// No description provided for @codeBoxes.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeBoxes;

  /// No description provided for @codeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{The code has run out} =1{The code works for 1 more minute} other{The code works for {n} more minutes}}'**
  String codeMinutes(int n);

  /// No description provided for @codeLeft.
  ///
  /// In en, this message translates to:
  /// **'Works for {time}, {n, plural, =1{1 try} other{{n} tries}} left'**
  String codeLeft(String time, int n);

  /// No description provided for @codeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not right. {n, plural, =1{1 try} other{{n} tries}} left.'**
  String codeWrong(int n);

  /// No description provided for @codeLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Ask for a new one.'**
  String get codeLocked;

  /// No description provided for @codeEnded.
  ///
  /// In en, this message translates to:
  /// **'This code has run out. Ask for a new one.'**
  String get codeEnded;

  /// No description provided for @codeNewIn.
  ///
  /// In en, this message translates to:
  /// **'New code in {time}, it cancels this one'**
  String codeNewIn(String time);

  /// No description provided for @codeNew.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get codeNew;

  /// No description provided for @codeCancels.
  ///
  /// In en, this message translates to:
  /// **'It cancels this one'**
  String get codeCancels;

  /// No description provided for @codeNewSent.
  ///
  /// In en, this message translates to:
  /// **'A new code is on its way'**
  String get codeNewSent;

  /// No description provided for @codeTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Wait a little, then ask again'**
  String get codeTooSoon;

  /// No description provided for @codeTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many codes today. Try again tomorrow.'**
  String get codeTooMany;

  /// No description provided for @codeCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the code'**
  String get codeCheck;

  /// No description provided for @codeChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking the code…'**
  String get codeChecking;

  /// No description provided for @codeAsking.
  ///
  /// In en, this message translates to:
  /// **'Asking for a new code…'**
  String get codeAsking;

  /// No description provided for @previewOnly.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewOnly;

  /// No description provided for @codePreview.
  ///
  /// In en, this message translates to:
  /// **'No message is sent. The code is 123456.'**
  String get codePreview;

  /// No description provided for @call112.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, call 112'**
  String get call112;

  /// No description provided for @fileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a file'**
  String get fileAdd;

  /// No description provided for @fileKinds.
  ///
  /// In en, this message translates to:
  /// **'JPG, PNG, HEIC or PDF, up to 25 MB'**
  String get fileKinds;

  /// No description provided for @fileTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get fileTakePhoto;

  /// No description provided for @fileChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get fileChoosePhoto;

  /// No description provided for @fileChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a file'**
  String get fileChooseFile;

  /// No description provided for @fileNoCamera.
  ///
  /// In en, this message translates to:
  /// **'The camera is off for this app'**
  String get fileNoCamera;

  /// No description provided for @fileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get fileSettings;

  /// No description provided for @fileRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String fileRemove(String name);

  /// No description provided for @fileRefused.
  ///
  /// In en, this message translates to:
  /// **'{code, select, file_too_large{The file is larger than 25 MB} file_type_not_allowed{Only JPG, PNG, HEIC or PDF} file_unreadable{This file can not be read} other{Add the file again}}'**
  String fileRefused(String code);

  /// No description provided for @specialityShort.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General} dentistry{Teeth} dermatology{Skin} pediatrics{Children} cardiology{Heart} orthopedics{Bones} ent{Ear, nose, throat} ophthalmology{Eyes} psychiatry{Mind} gastroenterology{Stomach} pulmonology{Lungs} neurology{Brain} endocrinology{Diabetes} nutrition{Diet} physiotherapy{Muscles} general_surgery{Operations} nephrology{Kidneys} allergy{Allergy} rheumatology{Arthritis} hepatology{Liver} oncology{Cancer} hematology{Blood} immunology{Immunity} radiology{Scans} pathology{Lab tests} anaesthesiology{Anaesthesia} vascular{Blood vessels} neurosurgery{Brain surgery} speech_therapy{Speech} geriatrics{Older people} other{{id}}}'**
  String specialityShort(String id);

  /// No description provided for @specialityDoctor.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General physician} dentistry{Dentist} dermatology{Dermatologist} pediatrics{Paediatrician} cardiology{Cardiologist} orthopedics{Orthopaedic doctor} ent{ENT doctor} ophthalmology{Ophthalmologist} psychiatry{Psychiatrist} gastroenterology{Gastroenterologist} pulmonology{Pulmonologist} neurology{Neurologist} endocrinology{Endocrinologist} nutrition{Nutritionist} physiotherapy{Physiotherapist} general_surgery{General surgeon} nephrology{Nephrologist} allergy{Allergy doctor} rheumatology{Rheumatologist} hepatology{Hepatologist} oncology{Oncologist} hematology{Hematologist} immunology{Immunologist} radiology{Radiologist} pathology{Pathologist} anaesthesiology{Anaesthetist} vascular{Vascular surgeon} neurosurgery{Neurosurgeon} speech_therapy{Speech therapist} geriatrics{Geriatrician} other{{id}}}'**
  String specialityDoctor(String id);

  /// No description provided for @doctorNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get doctorNotVerified;

  /// No description provided for @doctorAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String doctorAway(String km);

  /// No description provided for @recordGroup.
  ///
  /// In en, this message translates to:
  /// **'{group, select, tests{Tests} medicines{Medicines} visits{Visits} stays{Stays} vaccines{Vaccines} wellness{Wellness} papers{Papers} keptInApp{Kept in this app} other{{group}}}'**
  String recordGroup(String group);

  /// No description provided for @recordCategory.
  ///
  /// In en, this message translates to:
  /// **'{category, select, labReports{Lab reports} imaging{Imaging reports} biopsies{Biopsy results} prescriptions{Prescriptions} visitNotes{Doctor\'\'s notes} dischargeSummaries{Discharge summaries} admissions{Intake forms} surgeries{Surgery notes} vaccinations{Vaccination records} vitals{Vitals} mentalHealth{Mental health notes} therapy{Therapy notes} dentalAndVision{Dental and vision} allergies{Allergies} familyHistory{Family history} insurance{Insurance and billing} emergencyContacts{Emergency contacts} directives{Advance directives} consentForms{Consent forms} selfTracking{Personal tracking} other{{category}}}'**
  String recordCategory(String category);

  /// No description provided for @recordCategoryShort.
  ///
  /// In en, this message translates to:
  /// **'{category, select, labReports{Lab} imaging{Imaging} biopsies{Biopsy} prescriptions{Medicines} visitNotes{Notes} dischargeSummaries{Discharge} admissions{Intake} surgeries{Surgery} vaccinations{Vaccines} vitals{Vitals} mentalHealth{Mental health} therapy{Therapy} dentalAndVision{Dental and vision} allergies{Allergies} familyHistory{Family} insurance{Insurance} emergencyContacts{Emergency contacts} directives{Directives} consentForms{Consent} selfTracking{Tracking} other{{category}}}'**
  String recordCategoryShort(String category);

  /// No description provided for @recordState.
  ///
  /// In en, this message translates to:
  /// **'{state, select, onFile{On file} signed{Signed} active{Active} ended{Ended} originalOnly{Original only} other{{state}}}'**
  String recordState(String state);

  /// No description provided for @resultFlag.
  ///
  /// In en, this message translates to:
  /// **'{flag, select, normal{In range} negative{Negative} benign{Benign} borderline{Borderline} low{Low} high{High} positive{Positive} abnormal{Not in range} critical{Critical} pending{Pending} notReviewed{Not reviewed} other{{flag}}}'**
  String resultFlag(String flag);

  /// No description provided for @recordResults.
  ///
  /// In en, this message translates to:
  /// **'{flag, select, borderline{{n, plural, =1{1 borderline result} other{{n} borderline results}}} low{{n, plural, =1{1 low result} other{{n} low results}}} high{{n, plural, =1{1 high result} other{{n} high results}}} positive{{n, plural, =1{1 positive result} other{{n} positive results}}} abnormal{{n, plural, =1{1 result not in range} other{{n} results not in range}}} critical{{n, plural, =1{1 critical result} other{{n} critical results}}} pending{{n, plural, =1{1 result pending} other{{n} results pending}}} other{{n, plural, =1{1 result not reviewed} other{{n} results not reviewed}}}}'**
  String recordResults(String flag, int n);

  /// No description provided for @recordsNeedLook.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 needs a look} other{{n} need a look}}'**
  String recordsNeedLook(int n);

  /// No description provided for @recordNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String recordNextDue(String date);

  /// No description provided for @recordWasDue.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String recordWasDue(String date);

  /// No description provided for @payWay.
  ///
  /// In en, this message translates to:
  /// **'{way, select, upi{UPI} card{Card} netbanking{Netbanking} cash{Cash} atClinic{At the clinic} other{{way}}}'**
  String payWay(String way);

  /// No description provided for @payWayHow.
  ///
  /// In en, this message translates to:
  /// **'{way, select, upi{Any UPI app} card{Credit or debit} netbanking{Your bank\'\'s page} cash{Pay the rider} atClinic{When you are there} other{{way}}}'**
  String payWayHow(String way);

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Pay with'**
  String get payWith;

  /// No description provided for @payOpenUpi.
  ///
  /// In en, this message translates to:
  /// **'Open your UPI app'**
  String get payOpenUpi;

  /// No description provided for @payAskingBank.
  ///
  /// In en, this message translates to:
  /// **'Asking your bank'**
  String get payAskingBank;

  /// No description provided for @payApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve {amount} to {who}, then come back here.'**
  String payApprove(String amount, String who);

  /// No description provided for @payStay.
  ///
  /// In en, this message translates to:
  /// **'{amount} to {who}. Stay here until it is done.'**
  String payStay(String amount, String who);

  /// No description provided for @payWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the answer'**
  String get payWaiting;

  /// No description provided for @payNumber.
  ///
  /// In en, this message translates to:
  /// **'Order {number}, never charged twice'**
  String payNumber(String number);

  /// No description provided for @payOpenAgain.
  ///
  /// In en, this message translates to:
  /// **'Open it again'**
  String get payOpenAgain;

  /// No description provided for @payNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer yet'**
  String get payNoAnswer;

  /// No description provided for @payNoAnswerWhy.
  ///
  /// In en, this message translates to:
  /// **'We can\'\'t say yet if you paid. Check again before you pay another time.'**
  String get payNoAnswerWhy;

  /// No description provided for @payCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get payCheckAgain;

  /// No description provided for @payNotDone.
  ///
  /// In en, this message translates to:
  /// **'Payment not completed'**
  String get payNotDone;

  /// No description provided for @payTimedOut.
  ///
  /// In en, this message translates to:
  /// **'It was not approved in time.'**
  String get payTimedOut;

  /// No description provided for @payDeclined.
  ///
  /// In en, this message translates to:
  /// **'Your bank said no.'**
  String get payDeclined;

  /// No description provided for @switchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch this medicine'**
  String get switchTitle;

  /// No description provided for @switchFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String switchFromTo(String from, String to);

  /// No description provided for @switchNeeds.
  ///
  /// In en, this message translates to:
  /// **'This needs your prescriber'**
  String get switchNeeds;

  /// No description provided for @switchDiffers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The {what} is different.} other{The {what} are different.}} Your prescriber has to approve this change.'**
  String switchDiffers(int count, String what);

  /// No description provided for @switchNoRecord.
  ///
  /// In en, this message translates to:
  /// **'We have no approval record that these two are equivalent. It can\'\'t be switched here.'**
  String get switchNoRecord;

  /// No description provided for @switchMadeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get switchMadeBy;

  /// No description provided for @switchPack.
  ///
  /// In en, this message translates to:
  /// **'Pack'**
  String get switchPack;

  /// No description provided for @switchPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get switchPrice;

  /// No description provided for @switchPriceNot.
  ///
  /// In en, this message translates to:
  /// **'{now}, not {before}'**
  String switchPriceNot(String now, String before);

  /// No description provided for @switchSame.
  ///
  /// In en, this message translates to:
  /// **'Same {what}.'**
  String switchSame(String what);

  /// No description provided for @switchCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get switchCompare;

  /// No description provided for @switchField.
  ///
  /// In en, this message translates to:
  /// **'{field, select, strength{strength} form{form} route{way to take it} device{device} pack{pack} other{{field}}}'**
  String switchField(String field);

  /// No description provided for @switchFieldName.
  ///
  /// In en, this message translates to:
  /// **'{field, select, strength{Strength} form{Form} route{How} device{With} other{{field}}}'**
  String switchFieldName(String field);

  /// No description provided for @switchThen.
  ///
  /// In en, this message translates to:
  /// **'{now}, then {next}'**
  String switchThen(String now, String next);

  /// No description provided for @switchNoDevice.
  ///
  /// In en, this message translates to:
  /// **'Nothing else'**
  String get switchNoDevice;

  /// No description provided for @switchRecord.
  ///
  /// In en, this message translates to:
  /// **'{authority}, {number}, from {day}. {source}'**
  String switchRecord(String authority, String number, String day, String source);

  /// No description provided for @switchRecordMissing.
  ///
  /// In en, this message translates to:
  /// **'No approval record found.'**
  String get switchRecordMissing;

  /// No description provided for @switchDo.
  ///
  /// In en, this message translates to:
  /// **'Switch to this'**
  String get switchDo;

  /// No description provided for @notMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get notMeasured;

  /// No description provided for @notTested.
  ///
  /// In en, this message translates to:
  /// **'Never done'**
  String get notTested;

  /// No description provided for @notAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get notAnswered;

  /// No description provided for @monthsOld.
  ///
  /// In en, this message translates to:
  /// **'{n} months ago'**
  String monthsOld(int n);

  /// No description provided for @hourShort.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get hourShort;

  /// No description provided for @minuteShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minuteShort;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @targetBelow.
  ///
  /// In en, this message translates to:
  /// **'below {n}'**
  String targetBelow(String n);

  /// No description provided for @targetBetween.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high}'**
  String targetBetween(String low, String high);

  /// No description provided for @targetFrom.
  ///
  /// In en, this message translates to:
  /// **'{n} or more'**
  String targetFrom(String n);

  /// No description provided for @targetUpTo.
  ///
  /// In en, this message translates to:
  /// **'up to {n}'**
  String targetUpTo(String n);

  /// No description provided for @targetBy.
  ///
  /// In en, this message translates to:
  /// **'{goal} by {day}'**
  String targetBy(String goal, String day);

  /// No description provided for @targetFasting.
  ///
  /// In en, this message translates to:
  /// **'fasting'**
  String get targetFasting;

  /// No description provided for @targetAtRest.
  ///
  /// In en, this message translates to:
  /// **'at rest'**
  String get targetAtRest;

  /// No description provided for @logWhich.
  ///
  /// In en, this message translates to:
  /// **'What did you measure?'**
  String get logWhich;

  /// No description provided for @logOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get logOther;

  /// No description provided for @logSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get logSave;

  /// No description provided for @logSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} saved'**
  String logSaved(String name);

  /// No description provided for @logLast.
  ///
  /// In en, this message translates to:
  /// **'Last {value}'**
  String logLast(String value);

  /// No description provided for @logReading.
  ///
  /// In en, this message translates to:
  /// **'Reading in {unit}'**
  String logReading(String unit);

  /// No description provided for @logAtRest.
  ///
  /// In en, this message translates to:
  /// **'Reading at rest in {unit}'**
  String logAtRest(String unit);

  /// No description provided for @logToday.
  ///
  /// In en, this message translates to:
  /// **'Total today in {unit}'**
  String logToday(String unit);

  /// No description provided for @logTop.
  ///
  /// In en, this message translates to:
  /// **'Top number'**
  String get logTop;

  /// No description provided for @logBottom.
  ///
  /// In en, this message translates to:
  /// **'Bottom number'**
  String get logBottom;

  /// No description provided for @logHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get logHours;

  /// No description provided for @logMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get logMinutes;

  /// No description provided for @logAt.
  ///
  /// In en, this message translates to:
  /// **'Measured at'**
  String get logAt;

  /// No description provided for @logWhen.
  ///
  /// In en, this message translates to:
  /// **'{name}, when?'**
  String logWhen(String name);

  /// No description provided for @logReplaces.
  ///
  /// In en, this message translates to:
  /// **'Replaces today\'\'s {value}'**
  String logReplaces(String value);

  /// No description provided for @logFault.
  ///
  /// In en, this message translates to:
  /// **'{fault, select, missing{Enter a number} unlikely{Check this number} notLower{Must be the lower one} other{{fault}}}'**
  String logFault(String fault);

  /// No description provided for @measureUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, steps{steps} glasses{glasses} other{{unit}}}'**
  String measureUnit(String unit);

  /// No description provided for @contactRelation.
  ///
  /// In en, this message translates to:
  /// **'{relation, select, spouse{Spouse} parent{Parent} sibling{Sibling} child{Child} friend{Friend} doctor{Doctor} neighbour{Neighbour} other{{relation}}}'**
  String contactRelation(String relation);

  /// No description provided for @personSex.
  ///
  /// In en, this message translates to:
  /// **'{sex, select, male{Male} female{Female} other{Other}}'**
  String personSex(String sex);

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 year} other{{n} years}}'**
  String yearsOld(int n);

  /// No description provided for @medicalIdBlood.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get medicalIdBlood;

  /// No description provided for @medicalIdAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get medicalIdAllergies;

  /// No description provided for @medicalIdConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions'**
  String get medicalIdConditions;

  /// No description provided for @medicalIdMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicalIdMedicines;

  /// No description provided for @medicalIdFirst.
  ///
  /// In en, this message translates to:
  /// **'Call first'**
  String get medicalIdFirst;

  /// No description provided for @medicalIdHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get medicalIdHidden;

  /// No description provided for @medicalIdNone.
  ///
  /// In en, this message translates to:
  /// **'None recorded'**
  String get medicalIdNone;

  /// No description provided for @medicalIdNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Not loaded'**
  String get medicalIdNotLoaded;

  /// No description provided for @doseOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get doseOften;

  /// No description provided for @doseNever.
  ///
  /// In en, this message translates to:
  /// **'I did not take it'**
  String get doseNever;

  /// No description provided for @doseRemoved.
  ///
  /// In en, this message translates to:
  /// **'That dose is removed'**
  String get doseRemoved;

  /// No description provided for @switchKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, biosimilar{Biosimilar} other{Generic}}'**
  String switchKind(String kind);

  /// No description provided for @switchUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not known: {what}. Your prescriber has to approve this change.'**
  String switchUnknown(String what);

  /// No description provided for @switchBack.
  ///
  /// In en, this message translates to:
  /// **'Go back to what is prescribed'**
  String get switchBack;

  /// No description provided for @targetOfDoctor.
  ///
  /// In en, this message translates to:
  /// **'{name}\'\'s target, {aim}'**
  String targetOfDoctor(String name, String aim);

  /// No description provided for @targetGoal.
  ///
  /// In en, this message translates to:
  /// **'Your goal is {aim}'**
  String targetGoal(String aim);

  /// No description provided for @targetOfLab.
  ///
  /// In en, this message translates to:
  /// **'The lab\'\'s range, {aim}'**
  String targetOfLab(String aim);

  /// No description provided for @targetOwn.
  ///
  /// In en, this message translates to:
  /// **'Your target, {aim}'**
  String targetOwn(String aim);

  /// No description provided for @adultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your health'**
  String get adultsTitle;

  /// No description provided for @adultsWhen.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get adultsWhen;

  /// No description provided for @adultsBorn.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get adultsBorn;

  /// No description provided for @adultsChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get adultsChoose;

  /// No description provided for @adultsOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your readings are only on this phone. If you lose it, they are gone.'**
  String get adultsOnPhone;

  /// No description provided for @adultsOnly.
  ///
  /// In en, this message translates to:
  /// **'Tracking is for adults'**
  String get adultsOnly;

  /// No description provided for @adultsStay.
  ///
  /// In en, this message translates to:
  /// **'Your records and medicines stay.'**
  String get adultsStay;

  /// No description provided for @adultsRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get adultsRecords;

  /// No description provided for @adultsMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get adultsMedicines;

  /// No description provided for @visitCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get visitCancelled;

  /// No description provided for @visitMissed.
  ///
  /// In en, this message translates to:
  /// **'Did not happen'**
  String get visitMissed;

  /// No description provided for @visitNoTime.
  ///
  /// In en, this message translates to:
  /// **'chat, no fixed time'**
  String get visitNoTime;

  /// No description provided for @consentYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get consentYou;

  /// No description provided for @consentNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing shared yet'**
  String get consentNothingYet;

  /// No description provided for @consentNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get consentNotVerified;

  /// No description provided for @consentKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{Clinic visit} diagnosticReport{Test report} prescription{Prescription} dischargeSummary{Discharge summary} immunization{Vaccination} invoice{Bill} wellness{Wellness record} other{Health document}}'**
  String consentKind(String kind);

  /// No description provided for @consentParty.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, doctor{Doctor} hospital{Hospital or lab} insurer{Insurer} other{App}}'**
  String consentParty(String kind);

  /// No description provided for @consentPurpose.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, careManagement{Care Management} breakTheGlass{Break the Glass} publicHealth{Public Health} healthcarePayment{Healthcare Payment} diseaseResearch{Disease Research} other{Self Requested}}'**
  String consentPurpose(String purpose);

  /// No description provided for @consentWhy.
  ///
  /// In en, this message translates to:
  /// **'{purpose, select, careManagement{For your ongoing care} breakTheGlass{For emergency treatment} publicHealth{For public health reporting} healthcarePayment{For your insurance claim} diseaseResearch{For medical research} other{At your own request}}'**
  String consentWhy(String purpose);

  /// No description provided for @consentAsksFor.
  ///
  /// In en, this message translates to:
  /// **'{who} asks to see {n, plural, =1{1 kind} other{{n} kinds}} of record'**
  String consentAsksFor(String who, int n);

  /// No description provided for @consentCanSee.
  ///
  /// In en, this message translates to:
  /// **'{who} can see {n, plural, =1{1 kind} other{{n} kinds}} of record'**
  String consentCanSee(String who, int n);

  /// No description provided for @consentCanSeeFacts.
  ///
  /// In en, this message translates to:
  /// **'{who} can see your emergency facts'**
  String consentCanSeeFacts(String who);

  /// No description provided for @consentViewDated.
  ///
  /// In en, this message translates to:
  /// **'View only, dated {dates}'**
  String consentViewDated(String dates);

  /// No description provided for @consentDates.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String consentDates(String from, String to);

  /// No description provided for @consentUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, hour{{n, plural, =1{hour} other{hours}}} month{{n, plural, =1{month} other{months}}} year{{n, plural, =1{year} other{years}}} other{{n, plural, =1{day} other{days}}}}'**
  String consentUnit(String unit, int n);

  /// No description provided for @consentLeft.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get consentLeft;

  /// No description provided for @consentIfYes.
  ///
  /// In en, this message translates to:
  /// **'if you approve'**
  String get consentIfYes;

  /// No description provided for @consentSayLeft.
  ///
  /// In en, this message translates to:
  /// **'{time} left, then access ends by itself'**
  String consentSayLeft(String time);

  /// No description provided for @consentSayIfYes.
  ///
  /// In en, this message translates to:
  /// **'{time} if you approve, then access ends by itself'**
  String consentSayIfYes(String time);

  /// No description provided for @consentSayAsks.
  ///
  /// In en, this message translates to:
  /// **'{who} asks to see your records. Nothing is shared yet.'**
  String consentSayAsks(String who);

  /// No description provided for @consentSaySees.
  ///
  /// In en, this message translates to:
  /// **'Your records are open to {who}'**
  String consentSaySees(String who);

  /// No description provided for @consentDoctorChecked.
  ///
  /// In en, this message translates to:
  /// **'Verified with NMC, {day}'**
  String consentDoctorChecked(String day);

  /// No description provided for @consentPlaceChecked.
  ///
  /// In en, this message translates to:
  /// **'Verified in the ABDM facility registry'**
  String get consentPlaceChecked;

  /// No description provided for @consentNotChecked.
  ///
  /// In en, this message translates to:
  /// **'No official register confirms who this is.'**
  String get consentNotChecked;

  /// No description provided for @consentGone.
  ///
  /// In en, this message translates to:
  /// **'This consent is no longer available'**
  String get consentGone;

  /// No description provided for @emergencyFact.
  ///
  /// In en, this message translates to:
  /// **'{fact, select, bloodGroup{Blood group} allergies{Allergies} currentMedicines{Current medicines} activeConditions{Active conditions} other{Emergency summary}}'**
  String emergencyFact(String fact);

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteSub.
  ///
  /// In en, this message translates to:
  /// **'Your records, medicines and contacts go.'**
  String get deleteSub;

  /// No description provided for @deleteAfter.
  ///
  /// In en, this message translates to:
  /// **'Erased after 14 days'**
  String get deleteAfter;

  /// No description provided for @deleteLaw.
  ///
  /// In en, this message translates to:
  /// **'Law keeps some records'**
  String get deleteLaw;

  /// No description provided for @deleteAbha.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA stays'**
  String get deleteAbha;

  /// No description provided for @deleteTick.
  ///
  /// In en, this message translates to:
  /// **'I understand: after 14 days it can’t be undone'**
  String get deleteTick;

  /// No description provided for @deleteTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the box first'**
  String get deleteTickFirst;

  /// No description provided for @deleteDo.
  ///
  /// In en, this message translates to:
  /// **'Delete your account'**
  String get deleteDo;

  /// No description provided for @deleteBusy.
  ///
  /// In en, this message translates to:
  /// **'Closing your account…'**
  String get deleteBusy;

  /// No description provided for @deleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep your account'**
  String get deleteKeep;

  /// No description provided for @deleteCopyFirst.
  ///
  /// In en, this message translates to:
  /// **'Download your data first'**
  String get deleteCopyFirst;

  /// No description provided for @deleteCopyWait.
  ///
  /// In en, this message translates to:
  /// **'Your copy comes by {day}. Wait for it before you delete.'**
  String deleteCopyWait(String day);

  /// No description provided for @deleteCopyReady.
  ///
  /// In en, this message translates to:
  /// **'Your copy is ready in Your data rights.'**
  String get deleteCopyReady;

  /// No description provided for @deleteMeans.
  ///
  /// In en, this message translates to:
  /// **'What this means'**
  String get deleteMeans;

  /// No description provided for @deleteMeansClose.
  ///
  /// In en, this message translates to:
  /// **'It closes now and is erased after 14 days. Sign in before then to keep it.'**
  String get deleteMeansClose;

  /// No description provided for @deleteMeansLaw.
  ///
  /// In en, this message translates to:
  /// **'Kept by law, locked and unused: consultations 3 years, invoices, logs 1 year.'**
  String get deleteMeansLaw;

  /// No description provided for @deleteMeansAbha.
  ///
  /// In en, this message translates to:
  /// **'Your ABHA stays with the NHA. We only unlink it.'**
  String get deleteMeansAbha;

  /// No description provided for @deleteMeansShares.
  ///
  /// In en, this message translates to:
  /// **'All shares, consents and use of your health data end. They stay ended.'**
  String get deleteMeansShares;

  /// No description provided for @deleteMeansPhone.
  ///
  /// In en, this message translates to:
  /// **'Readings and doses on this phone go now, also if you come back.'**
  String get deleteMeansPhone;

  /// No description provided for @deleteDone.
  ///
  /// In en, this message translates to:
  /// **'Account closed. Erased on {day}, reference {reference}'**
  String deleteDone(String day, String reference);

  /// No description provided for @deleteUnsure.
  ///
  /// In en, this message translates to:
  /// **'No answer came. Check your connection and try again'**
  String get deleteUnsure;

  /// No description provided for @copyComing.
  ///
  /// In en, this message translates to:
  /// **'Your data comes by {day}'**
  String copyComing(String day);

  /// No description provided for @copyAlready.
  ///
  /// In en, this message translates to:
  /// **'It is already on its way'**
  String get copyAlready;

  /// No description provided for @newsResult.
  ///
  /// In en, this message translates to:
  /// **'{name} is in'**
  String newsResult(String name);

  /// No description provided for @newsVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit confirmed'**
  String get newsVisit;

  /// No description provided for @newsAsked.
  ///
  /// In en, this message translates to:
  /// **'{who} asks for records'**
  String newsAsked(String who);

  /// No description provided for @newsSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen by {who}'**
  String newsSeen(String who);

  /// No description provided for @newsSynced.
  ///
  /// In en, this message translates to:
  /// **'Records up to date'**
  String get newsSynced;

  /// No description provided for @newsEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency access used'**
  String get newsEmergency;

  /// No description provided for @newsBody.
  ///
  /// In en, this message translates to:
  /// **'{part} changed'**
  String newsBody(String part);

  /// No description provided for @newsCopy.
  ///
  /// In en, this message translates to:
  /// **'Your data copy is ready'**
  String get newsCopy;

  /// No description provided for @notifyBlocked.
  ///
  /// In en, this message translates to:
  /// **'This phone blocks our notifications'**
  String get notifyBlocked;

  /// No description provided for @notifySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get notifySettings;

  /// No description provided for @dosesTakenOf.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {all} doses taken'**
  String dosesTakenOf(int taken, int all);

  /// No description provided for @worksOffline.
  ///
  /// In en, this message translates to:
  /// **'These still work'**
  String get worksOffline;

  /// No description provided for @worksOfflineMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get worksOfflineMedicines;

  /// No description provided for @worksOfflineMedicalId.
  ///
  /// In en, this message translates to:
  /// **'Medical ID'**
  String get worksOfflineMedicalId;

  /// No description provided for @worksOfflineCall.
  ///
  /// In en, this message translates to:
  /// **'Call 112'**
  String get worksOfflineCall;

  /// No description provided for @moneyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get moneyYou;

  /// No description provided for @moneyNotCharged.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged'**
  String get moneyNotCharged;

  /// No description provided for @moneyNotSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing was sent'**
  String get moneyNotSent;

  /// No description provided for @moneyGoingBack.
  ///
  /// In en, this message translates to:
  /// **'{amount} is coming back'**
  String moneyGoingBack(String amount);

  /// No description provided for @moneyUnknown.
  ///
  /// In en, this message translates to:
  /// **'We do not know yet if you paid'**
  String get moneyUnknown;

  /// No description provided for @moneyCheckFirst.
  ///
  /// In en, this message translates to:
  /// **'Check before you pay again.'**
  String get moneyCheckFirst;

  /// No description provided for @moneyBankShows.
  ///
  /// In en, this message translates to:
  /// **'My bank took it'**
  String get moneyBankShows;

  /// No description provided for @moneyHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help'**
  String get moneyHelp;

  /// No description provided for @moneyBankTook.
  ///
  /// In en, this message translates to:
  /// **'If your bank took {amount}'**
  String moneyBankTook(String amount);

  /// No description provided for @moneyComesBack.
  ///
  /// In en, this message translates to:
  /// **'It comes back by itself.'**
  String get moneyComesBack;

  /// No description provided for @moneyBackBy.
  ///
  /// In en, this message translates to:
  /// **'Back by'**
  String get moneyBackBy;

  /// No description provided for @moneyAfter.
  ///
  /// In en, this message translates to:
  /// **'After that, from your bank'**
  String get moneyAfter;

  /// No description provided for @moneyPerDay.
  ///
  /// In en, this message translates to:
  /// **'{amount} a day'**
  String moneyPerDay(String amount);

  /// No description provided for @moneyAskBank.
  ///
  /// In en, this message translates to:
  /// **'Ask your bank'**
  String get moneyAskBank;

  /// No description provided for @moneyRule.
  ///
  /// In en, this message translates to:
  /// **'A rule of the Reserve Bank for UPI and cards'**
  String get moneyRule;

  /// No description provided for @moneyRuleNone.
  ///
  /// In en, this message translates to:
  /// **'Your bank decides how long it takes.'**
  String get moneyRuleNone;

  /// No description provided for @moneyAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Check the payment again'**
  String get moneyAskAgain;

  /// No description provided for @logMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String logMessage(String name);

  /// No description provided for @logFindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get logFindDoctor;

  /// No description provided for @logRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get logRemove;

  /// No description provided for @logUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get logUndo;

  /// No description provided for @logRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String logRemoved(String name);

  /// No description provided for @logIsRight.
  ///
  /// In en, this message translates to:
  /// **'Is this right?'**
  String get logIsRight;

  /// No description provided for @logYesSave.
  ///
  /// In en, this message translates to:
  /// **'Yes, save it'**
  String get logYesSave;

  /// No description provided for @logChangeIt.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get logChangeIt;

  /// No description provided for @logAgain.
  ///
  /// In en, this message translates to:
  /// **'Measure again'**
  String get logAgain;

  /// No description provided for @careItem.
  ///
  /// In en, this message translates to:
  /// **'{item, select, doses{Today’s medicines} missedDose{Missed dose} visits{Next visit} lowStock{Running low} readings{Readings} sos{SOS} other{{item}}}'**
  String careItem(String item);

  /// No description provided for @careTaken.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all} taken'**
  String careTaken(int n, int all);

  /// No description provided for @careNotMarked.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 dose not marked} other{{n} doses not marked}}'**
  String careNotMarked(int n);

  /// No description provided for @careNoNews.
  ///
  /// In en, this message translates to:
  /// **'No news yet'**
  String get careNoNews;

  /// No description provided for @careSos.
  ///
  /// In en, this message translates to:
  /// **'SOS sent, {time}'**
  String careSos(String time);

  /// No description provided for @careSayPerson.
  ///
  /// In en, this message translates to:
  /// **'{name}, {state}'**
  String careSayPerson(String name, String state);

  /// No description provided for @newsCarerJoined.
  ///
  /// In en, this message translates to:
  /// **'{who} looks after you now'**
  String newsCarerJoined(String who);

  /// No description provided for @newsCarerLeft.
  ///
  /// In en, this message translates to:
  /// **'{who} no longer looks after you'**
  String newsCarerLeft(String who);

  /// No description provided for @newsCareEnded.
  ///
  /// In en, this message translates to:
  /// **'You no longer look after {who}'**
  String newsCareEnded(String who);

  /// No description provided for @careSosOf.
  ///
  /// In en, this message translates to:
  /// **'{who} sent an SOS'**
  String careSosOf(String who);

  /// No description provided for @careCallNow.
  ///
  /// In en, this message translates to:
  /// **'Call now'**
  String get careCallNow;

  /// No description provided for @doctorKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String doctorKm(Object km);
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
