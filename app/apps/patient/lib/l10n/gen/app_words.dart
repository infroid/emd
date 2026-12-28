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
  /// **'Upload'**
  String get pharmacyUpload;

  /// No description provided for @pharmacySayUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload a prescription'**
  String get pharmacySayUpload;

  /// No description provided for @pharmacySearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pharmacySearch;

  /// No description provided for @pharmacySaySearch.
  ///
  /// In en, this message translates to:
  /// **'Search all medicines'**
  String get pharmacySaySearch;

  /// No description provided for @pharmacyNear.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get pharmacyNear;

  /// No description provided for @pharmacySayNear.
  ///
  /// In en, this message translates to:
  /// **'Pharmacies near you'**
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
  /// **'Use my location'**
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
  /// **'Lowest price'**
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
  /// **'{why, select, notPaid{It was not paid in time. Nothing was ordered.} prescriptionRefused{The pharmacist could not accept your prescription.} outOfStock{The pharmacy ran out of a medicine.} other{The pharmacy could not send it.}}'**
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
  /// **'Not approved in time, so nothing was charged.'**
  String get payTimedOut;

  /// No description provided for @payDeclined.
  ///
  /// In en, this message translates to:
  /// **'Your bank said no. Nothing was charged.'**
  String get payDeclined;

  /// No description provided for @payAnotherWay.
  ///
  /// In en, this message translates to:
  /// **'Pay another way'**
  String get payAnotherWay;

  /// No description provided for @switchFor.
  ///
  /// In en, this message translates to:
  /// **'Switch for {person}'**
  String switchFor(String person);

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
