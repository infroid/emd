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

  /// No description provided for @trackTitle.
  ///
  /// In en, this message translates to:
  /// **'My health'**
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

  /// No description provided for @trackNeedLook.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No alerts now} =1{1 topic needs a look} other{{n} topics need a look}}'**
  String trackNeedLook(int n);

  /// No description provided for @trackTarget.
  ///
  /// In en, this message translates to:
  /// **'Target {aim}'**
  String trackTarget(String aim);

  /// No description provided for @trackGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal {aim}'**
  String trackGoal(String aim);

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
  /// **'My week'**
  String get trackWeek;

  /// No description provided for @trackDoctor.
  ///
  /// In en, this message translates to:
  /// **'For my doctor'**
  String get trackDoctor;

  /// No description provided for @trackSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get trackSources;

  /// No description provided for @trackTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get trackTopics;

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
  /// **'{topic, select, glucose{Glucose} checks{Check-ups} heart{Heart} sleep{Sleep} move{Movement} body{Body} food{Food and water} mind{Mind} breath{Breathing} medicines{Medicines} labs{Lab tests} symptoms{Symptoms} cycle{Cycle} other{{topic}}}'**
  String trackTopic(String topic);

  /// No description provided for @trackAddReport.
  ///
  /// In en, this message translates to:
  /// **'Add a lab report'**
  String get trackAddReport;

  /// No description provided for @trackBook.
  ///
  /// In en, this message translates to:
  /// **'Book a check-up'**
  String get trackBook;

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

  /// No description provided for @trackAllMedicines.
  ///
  /// In en, this message translates to:
  /// **'All medicines'**
  String get trackAllMedicines;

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
  /// **'{source, select, watch{Watch} phone{This phone} meter{Sugar meter} scale{Weighing scale} cuff{Blood pressure cuff} lab{Lab report} clinic{From a visit} person{Typed in by you} other{{source}}}'**
  String trackSource(String source);

  /// No description provided for @trackAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor what to do.'**
  String get trackAskDoctor;

  /// No description provided for @trackAskTest.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor about a new test.'**
  String get trackAskTest;

  /// No description provided for @trackTimeForNext.
  ///
  /// In en, this message translates to:
  /// **'It is time for the next one.'**
  String get trackTimeForNext;

  /// No description provided for @trackInARow.
  ///
  /// In en, this message translates to:
  /// **'{n} readings in a row {side, select, above{above target} other{below target}}'**
  String trackInARow(int n, String side);

  /// No description provided for @trackMessage.
  ///
  /// In en, this message translates to:
  /// **'Message {name}'**
  String trackMessage(String name);

  /// No description provided for @trackFindDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get trackFindDoctor;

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
  /// **'Readings'**
  String get trackReadings;

  /// No description provided for @trackBodyMap.
  ///
  /// In en, this message translates to:
  /// **'Body map'**
  String get trackBodyMap;

  /// No description provided for @trackMyGoal.
  ///
  /// In en, this message translates to:
  /// **'My goal'**
  String get trackMyGoal;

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

  /// No description provided for @trackNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get trackNone;

  /// No description provided for @trackThis.
  ///
  /// In en, this message translates to:
  /// **'Track this'**
  String get trackThis;

  /// No description provided for @trackLogIt.
  ///
  /// In en, this message translates to:
  /// **'{shape, select, event{Add the day} choice{Add an answer} other{Log a reading}}'**
  String trackLogIt(String shape);

  /// No description provided for @trackAbout.
  ///
  /// In en, this message translates to:
  /// **'About this'**
  String get trackAbout;

  /// No description provided for @trackSetBy.
  ///
  /// In en, this message translates to:
  /// **'Target set by {name}'**
  String trackSetBy(String name);

  /// No description provided for @trackEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get trackEveryDay;

  /// No description provided for @trackEveryOne.
  ///
  /// In en, this message translates to:
  /// **'Every {day}'**
  String trackEveryOne(String day);

  /// No description provided for @trackEveryMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Every month} other{Every {n} months}}'**
  String trackEveryMonths(int n);

  /// No description provided for @trackOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get trackOff;

  /// No description provided for @trackByItselfSub.
  ///
  /// In en, this message translates to:
  /// **'No reminder needed'**
  String get trackByItselfSub;

  /// No description provided for @trackInBrief.
  ///
  /// In en, this message translates to:
  /// **'In the morning brief'**
  String get trackInBrief;

  /// No description provided for @trackNoReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get trackNoReminder;

  /// No description provided for @trackTellDoctor.
  ///
  /// In en, this message translates to:
  /// **'Off. Please tell {name}.'**
  String trackTellDoctor(String name);

  /// No description provided for @trackFind.
  ///
  /// In en, this message translates to:
  /// **'Find more'**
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
  /// **'I chose'**
  String get trackOwn;

  /// No description provided for @trackAlone.
  ///
  /// In en, this message translates to:
  /// **'Counted for you'**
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
  /// **'{n, plural, =1{1 report with values} other{{n} reports with values}}'**
  String trackReports(int n);

  /// No description provided for @trackTwice.
  ///
  /// In en, this message translates to:
  /// **'When two count the same'**
  String get trackTwice;

  /// No description provided for @trackFirst.
  ///
  /// In en, this message translates to:
  /// **'{name} first. Never added up.'**
  String trackFirst(String name);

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

  /// No description provided for @trackLeftWord.
  ///
  /// In en, this message translates to:
  /// **'left'**
  String get trackLeftWord;

  /// No description provided for @trackLate.
  ///
  /// In en, this message translates to:
  /// **'{n} late'**
  String trackLate(int n);

  /// No description provided for @trackDone.
  ///
  /// In en, this message translates to:
  /// **'Done {day}'**
  String trackDone(String day);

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

  /// No description provided for @trackBetter.
  ///
  /// In en, this message translates to:
  /// **'Better'**
  String get trackBetter;

  /// No description provided for @trackSlipped.
  ///
  /// In en, this message translates to:
  /// **'Slipped'**
  String get trackSlipped;

  /// No description provided for @trackDoneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get trackDoneToday;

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

  /// No description provided for @trackWas.
  ///
  /// In en, this message translates to:
  /// **'was {value}'**
  String trackWas(String value);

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

  /// No description provided for @notMeasured.
  ///
  /// In en, this message translates to:
  /// **'Not measured'**
  String get notMeasured;

  /// No description provided for @notTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested'**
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
