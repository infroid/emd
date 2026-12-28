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

  /// No description provided for @recordsThisOne.
  ///
  /// In en, this message translates to:
  /// **'This one needs a look'**
  String get recordsThisOne;

  /// No description provided for @recordsAskDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor what it means.'**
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

  /// No description provided for @recordsSayRange.
  ///
  /// In en, this message translates to:
  /// **'Range {low} to {high}'**
  String recordsSayRange(String low, String high);

  /// No description provided for @recordsSayUpTo.
  ///
  /// In en, this message translates to:
  /// **'Range up to {high}'**
  String recordsSayUpTo(String high);

  /// No description provided for @recordsSayFrom.
  ///
  /// In en, this message translates to:
  /// **'Range from {low}'**
  String recordsSayFrom(String low);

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
  /// **'Save to my records'**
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
  /// **'Unchecked values stay drafts, not in your scores'**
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
  /// **'It is in {category} as a document only. Your scores do not change.'**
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

  /// No description provided for @recordsLookAt.
  ///
  /// In en, this message translates to:
  /// **'Needs a look'**
  String get recordsLookAt;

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

  /// No description provided for @recordsNoScores.
  ///
  /// In en, this message translates to:
  /// **'No scores yet'**
  String get recordsNoScores;

  /// No description provided for @recordsNoScoresWords.
  ///
  /// In en, this message translates to:
  /// **'They come from your lab reports.'**
  String get recordsNoScoresWords;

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
