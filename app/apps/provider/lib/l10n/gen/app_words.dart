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

  /// No description provided for @tabToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get tabToday;

  /// No description provided for @tabInbox.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get tabInbox;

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

  /// No description provided for @dayName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get dayName;

  /// No description provided for @dayNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get dayNameNeeded;

  /// No description provided for @dayReason.
  ///
  /// In en, this message translates to:
  /// **'Reason, if they say'**
  String get dayReason;

  /// No description provided for @dayReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Such as cough'**
  String get dayReasonHint;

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
  /// **'{by, select, whatsapp{Booked on WhatsApp} app{Booked on the app} other{Walked in}}'**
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
  /// **'Call again'**
  String get dayCallAgain;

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

  /// No description provided for @daySendAdvice.
  ///
  /// In en, this message translates to:
  /// **'Send my advice'**
  String get daySendAdvice;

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
  /// **'AI only sorts and translates, never advises.'**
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

  /// No description provided for @twoWith.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String twoWith(String first, String last);

  /// No description provided for @forDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String forDays(int n);

  /// No description provided for @goesOn.
  ///
  /// In en, this message translates to:
  /// **'Goes on'**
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
