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

  /// No description provided for @offlineSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline, saved copy'**
  String get offlineSaved;

  /// No description provided for @faultTitle.
  ///
  /// In en, this message translates to:
  /// **'That did not work'**
  String get faultTitle;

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

  /// No description provided for @emergencyBackOnline.
  ///
  /// In en, this message translates to:
  /// **'You are back online.'**
  String get emergencyBackOnline;

  /// No description provided for @emergencyTryOrCall.
  ///
  /// In en, this message translates to:
  /// **'{where, select, known{Try again now or call 112.} other{Try again now, or call 112 and say where you are.}}'**
  String emergencyTryOrCall(String where);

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
  /// **'They confirm by text. {demo}'**
  String emergencyByText(String demo);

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

  /// No description provided for @homeTakenOf.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {all} taken'**
  String homeTakenOf(int taken, int all);

  /// No description provided for @homeNoAmount.
  ///
  /// In en, this message translates to:
  /// **'No dose recorded, ask your prescriber'**
  String get homeNoAmount;

  /// No description provided for @homeNoDoses.
  ///
  /// In en, this message translates to:
  /// **'Your medicines will show here'**
  String get homeNoDoses;

  /// No description provided for @homeAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get homeAddMedicine;

  /// No description provided for @homeMyHealth.
  ///
  /// In en, this message translates to:
  /// **'My health'**
  String get homeMyHealth;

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

  /// No description provided for @homeNewsResult.
  ///
  /// In en, this message translates to:
  /// **'{name} is in'**
  String homeNewsResult(String name);

  /// No description provided for @homeNewsVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit confirmed'**
  String get homeNewsVisit;

  /// No description provided for @homeNewsAsked.
  ///
  /// In en, this message translates to:
  /// **'{who} asks for records'**
  String homeNewsAsked(String who);

  /// No description provided for @homeNewsSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen by {who}'**
  String homeNewsSeen(String who);

  /// No description provided for @homeNewsSynced.
  ///
  /// In en, this message translates to:
  /// **'Records are up to date'**
  String get homeNewsSynced;

  /// No description provided for @homeNewsEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency access used'**
  String get homeNewsEmergency;

  /// No description provided for @homeNewsBody.
  ///
  /// In en, this message translates to:
  /// **'{part} changed'**
  String homeNewsBody(String part);

  /// No description provided for @homeNewsCopy.
  ///
  /// In en, this message translates to:
  /// **'Your data copy is ready'**
  String get homeNewsCopy;

  /// No description provided for @homeNewsLow.
  ///
  /// In en, this message translates to:
  /// **'{medicine}, {amount} left'**
  String homeNewsLow(String medicine, String amount);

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
  /// **'Who saw my records'**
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

  /// No description provided for @medicineUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit, select, tablet{{n, plural, =1{tablet} other{tablets}}} capsule{{n, plural, =1{capsule} other{capsules}}} lozenge{{n, plural, =1{lozenge} other{lozenges}}} suppository{{n, plural, =1{suppository} other{suppositories}}} patch{{n, plural, =1{patch} other{patches}}} drop{{n, plural, =1{drop} other{drops}}} puff{{n, plural, =1{puff} other{puffs}}} spray{{n, plural, =1{spray} other{sprays}}} ml{ml} g{g} unit{{n, plural, =1{unit} other{units}}} dose{{n, plural, =1{dose} other{doses}}} other{{unit}}}'**
  String medicineUnit(String unit, num n);

  /// No description provided for @medicineForm.
  ///
  /// In en, this message translates to:
  /// **'{form, select, tablet{Tablet} capsule{Capsule} syrup{Syrup} suspension{Suspension} lozenge{Lozenge} sublingual{Tablet under the tongue} nasalSpray{Nasal spray} eyeDrops{Eye drops} earDrops{Ear drops} suppository{Suppository} cream{Cream} ointment{Ointment} gel{Gel} patch{Patch} inhaler{Inhaler} nebulizer{Nebuliser} injection{Injection} ivDrip{Drip} other{{form}}}'**
  String medicineForm(String form);

  /// No description provided for @medicineRoute.
  ///
  /// In en, this message translates to:
  /// **'{route, select, oral{By mouth} sublingual{Under the tongue} nasal{In the nose} ophthalmic{In the eye} ophthalmicboth{Both eyes} ophthalmicleft{Left eye} ophthalmicright{Right eye} otic{In the ear} oticboth{Both ears} oticleft{Left ear} oticright{Right ear} rectal{In the rectum} vaginal{In the vagina} topical{On the skin} transdermal{On the skin} inhaled{Breathe in} subcutaneous{Under the skin} intramuscular{Into a muscle} intravenous{Into a vein} other{{route}}}'**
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

  /// No description provided for @doseTitle.
  ///
  /// In en, this message translates to:
  /// **'{medicine}, for {person}'**
  String doseTitle(String medicine, String person);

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
  /// **'You took this at {time} today.'**
  String doseAlready(String time);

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

  /// No description provided for @daysOld.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day ago} other{{n} days ago}}'**
  String daysOld(int n);

  /// No description provided for @notMeasuredYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notMeasuredYet;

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
  /// **'{id, select, general_medicine{General medicine} dentistry{Dentistry} dermatology{Dermatology} pediatrics{Pediatrics} cardiology{Cardiology} orthopedics{Orthopedics} ent{ENT} ophthalmology{Ophthalmology} psychiatry{Psychiatry} gastroenterology{Gastroenterology} pulmonology{Pulmonology} neurology{Neurology} endocrinology{Endocrinology} nutrition{Nutrition} physiotherapy{Physiotherapy} general_surgery{General surgery} nephrology{Nephrology} allergy{Allergy} rheumatology{Rheumatology} hepatology{Hepatology} oncology{Oncology} hematology{Hematology} immunology{Immunology} radiology{Radiology} pathology{Pathology} anaesthesiology{Anaesthesiology} vascular{Vascular} neurosurgery{Neurosurgery} speech_therapy{Speech therapy} geriatrics{Geriatrics} emergency{Emergency} pharmacy{Pharmacy} other{{id}}}'**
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
