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
  /// **'{share}% this week'**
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

  /// No description provided for @medicinesOfPack.
  ///
  /// In en, this message translates to:
  /// **'of {amount} left'**
  String medicinesOfPack(String amount);

  /// No description provided for @medicinesUnitLeft.
  ///
  /// In en, this message translates to:
  /// **'{unit} left'**
  String medicinesUnitLeft(String unit);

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
  /// **'{unit, select, tablet{Tablets a day} capsule{Capsules a day} lozenge{Lozenges a day} suppository{Suppositories a day} patch{Patches a day} drop{Drops a day} puff{Puffs a day} spray{Sprays a day} ml{ml a day} g{g a day} unit{Units a day} other{Doses a day}}'**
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
  /// **'{medicine} is back in your list'**
  String medicinesMovedNow(String medicine);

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
  /// **'Count goes too'**
  String get medicinesCountToo;

  /// No description provided for @medicinesDosesToo.
  ///
  /// In en, this message translates to:
  /// **'Doses go too'**
  String get medicinesDosesToo;

  /// No description provided for @medicinesRemindersToo.
  ///
  /// In en, this message translates to:
  /// **'Reminders go too'**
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

  /// No description provided for @medicinesSwitchFor.
  ///
  /// In en, this message translates to:
  /// **'Switch for {person}'**
  String medicinesSwitchFor(String person);

  /// No description provided for @medicinesSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch the medicine'**
  String get medicinesSwitch;

  /// No description provided for @medicinesSayFromTo.
  ///
  /// In en, this message translates to:
  /// **'From {from} to {to}'**
  String medicinesSayFromTo(String from, String to);

  /// No description provided for @medicinesNeedsPrescriber.
  ///
  /// In en, this message translates to:
  /// **'This needs your prescriber'**
  String get medicinesNeedsPrescriber;

  /// No description provided for @medicinesDiffers.
  ///
  /// In en, this message translates to:
  /// **'Different or not known: {what}. Your prescriber has to approve this change.'**
  String medicinesDiffers(String what);

  /// No description provided for @medicinesNoRecord.
  ///
  /// In en, this message translates to:
  /// **'We have no approval record that these two are equivalent. It can’t be switched here.'**
  String get medicinesNoRecord;

  /// No description provided for @medicinesMaker.
  ///
  /// In en, this message translates to:
  /// **'Made by'**
  String get medicinesMaker;

  /// No description provided for @medicinesPackPrice.
  ///
  /// In en, this message translates to:
  /// **'Full pack'**
  String get medicinesPackPrice;

  /// No description provided for @medicinesPriceNow.
  ///
  /// In en, this message translates to:
  /// **'{price}, now {was}'**
  String medicinesPriceNow(String price, String was);

  /// No description provided for @medicinesSame.
  ///
  /// In en, this message translates to:
  /// **'Same {what}'**
  String medicinesSame(String what);

  /// No description provided for @medicinesCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get medicinesCompare;

  /// No description provided for @medicinesFact.
  ///
  /// In en, this message translates to:
  /// **'{what, select, strength{Strength} form{Form} route{How} device{Device} pack{Pack} other{{what}}}'**
  String medicinesFact(String what);

  /// No description provided for @medicinesThen.
  ///
  /// In en, this message translates to:
  /// **'{now}, then {next}'**
  String medicinesThen(String now, String next);

  /// No description provided for @medicinesNoDevice.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get medicinesNoDevice;

  /// No description provided for @medicinesMatch.
  ///
  /// In en, this message translates to:
  /// **'{match, select, same{Same} differs{Different} other{Not recorded}}'**
  String medicinesMatch(String match);

  /// No description provided for @medicinesNoApproval.
  ///
  /// In en, this message translates to:
  /// **'No approval record found.'**
  String get medicinesNoApproval;

  /// No description provided for @medicinesApproval.
  ///
  /// In en, this message translates to:
  /// **'{authority}, {number}, from {day}. {source}'**
  String medicinesApproval(String authority, String number, String day, String source);

  /// No description provided for @medicinesSwitchTo.
  ///
  /// In en, this message translates to:
  /// **'Switch to this'**
  String get medicinesSwitchTo;

  /// No description provided for @medicinesSwitchBack.
  ///
  /// In en, this message translates to:
  /// **'Go back to what is prescribed'**
  String get medicinesSwitchBack;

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
  /// **'Such as Acetaminophen'**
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

  /// No description provided for @medicinesMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Meal plan'**
  String get medicinesMealPlan;

  /// No description provided for @medicinesYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get medicinesYou;

  /// No description provided for @medicinesSayWay.
  ///
  /// In en, this message translates to:
  /// **'Your health details would go to {who}. Nothing is shared yet'**
  String medicinesSayWay(String who);

  /// No description provided for @medicinesShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with {who}?'**
  String medicinesShareWith(String who);

  /// No description provided for @medicinesPartner.
  ///
  /// In en, this message translates to:
  /// **'{linked, select, true{Our free partner app, already linked.} other{Our free partner app.}}'**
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

  /// No description provided for @medicinesSeeNames.
  ///
  /// In en, this message translates to:
  /// **'See the names'**
  String get medicinesSeeNames;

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
  /// **'Tick the box first'**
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
