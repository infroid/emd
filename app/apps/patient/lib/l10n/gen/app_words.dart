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

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @helpSearch.
  ///
  /// In en, this message translates to:
  /// **'Search questions'**
  String get helpSearch;

  /// No description provided for @helpTopicName.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, sos{Emergencies} records{Records} visits{Visits} other{Account}}'**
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
  /// **'Reach us'**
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
  /// **'Complaint'**
  String get helpComplaint;

  /// No description provided for @helpDays.
  ///
  /// In en, this message translates to:
  /// **'{n} days'**
  String helpDays(int n);

  /// No description provided for @helpSayComplaint.
  ///
  /// In en, this message translates to:
  /// **'Complaint to the Grievance Officer, answered within {n} days'**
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
  /// **'Hi {name}. How can we help today?'**
  String helpHello(String name);

  /// No description provided for @helpHelloAny.
  ///
  /// In en, this message translates to:
  /// **'Hi. How can we help today?'**
  String get helpHelloAny;

  /// No description provided for @helpAbout.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, sos{This is about an SOS.} records{This is about your records.} visit{This is about your visit.} payment{This is about your payment.} order{This is about your order.} recordAccess{This is about who opened your records.} consentRequest{This is about a consent request.} other{Tell us what happened.}}'**
  String helpAbout(String topic);

  /// No description provided for @helpTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get helpTopics;

  /// No description provided for @helpTopic.
  ///
  /// In en, this message translates to:
  /// **'{topic, select, sos{SOS and emergencies} records{Records and ABHA} visit{A visit} payment{A payment} order{A medicine order} recordAccess{Someone opened my records} consentRequest{A consent request} other{Something else}}'**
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
  /// **'Medicines'**
  String get insuranceMedicines;

  /// No description provided for @insuranceTiers.
  ///
  /// In en, this message translates to:
  /// **'Covered: tiers {from} to {to}'**
  String insuranceTiers(int from, int to);

  /// No description provided for @insuranceTierList.
  ///
  /// In en, this message translates to:
  /// **'Covered: tiers {tiers}'**
  String insuranceTierList(String tiers);

  /// No description provided for @insuranceNoTiers.
  ///
  /// In en, this message translates to:
  /// **'Not covered'**
  String get insuranceNoTiers;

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
  /// **'Show my card'**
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

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileLanguageYours.
  ///
  /// In en, this message translates to:
  /// **'Your language'**
  String get profileLanguageYours;

  /// No description provided for @profileLanguageWhat.
  ///
  /// In en, this message translates to:
  /// **'For the app, consents and notices'**
  String get profileLanguageWhat;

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
  /// **'Checked, you can not change it here'**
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
  /// **'{kind, select, identity{To reach you} health{Private until shared} location{Only SOS, nearby search} other{Security, 1 year}}'**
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
  /// **'Under 18, ask a parent or guardian'**
  String get startAdultNote;

  /// No description provided for @startHealthData.
  ///
  /// In en, this message translates to:
  /// **'I agree to this use of my health data'**
  String get startHealthData;

  /// No description provided for @startHealthDataNote.
  ///
  /// In en, this message translates to:
  /// **'Withdraw any time: Privacy, Delete account'**
  String get startHealthDataNote;

  /// No description provided for @startTips.
  ///
  /// In en, this message translates to:
  /// **'Health tips, optional'**
  String get startTips;

  /// No description provided for @startTickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tick the first two boxes to go on.'**
  String get startTickFirst;

  /// No description provided for @startFullNotice.
  ///
  /// In en, this message translates to:
  /// **'Full notice {version}'**
  String startFullNotice(String version);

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
