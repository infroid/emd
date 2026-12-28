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
  /// **'Free soonest'**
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
  /// **'No one is free this week'**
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
  /// **'No free times'**
  String get doctorsNoTimes;

  /// No description provided for @doctorsRated.
  ///
  /// In en, this message translates to:
  /// **'Rated {n}'**
  String doctorsRated(String n);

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
  /// **'{by, select, bestMatch{Best match} soonestFree{Free soonest} nearest{Nearest} lowestFee{Low fee} topRated{Top rated} mostExperience{Experience} other{{by}}}'**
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
  /// **'Your last results'**
  String get doctorsLastResults;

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

  /// No description provided for @doctorsFreeToday.
  ///
  /// In en, this message translates to:
  /// **'Free today'**
  String get doctorsFreeToday;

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

  /// No description provided for @doctorsRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get doctorsRating;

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

  /// No description provided for @doctorsFreeCount.
  ///
  /// In en, this message translates to:
  /// **'{n} free today'**
  String doctorsFreeCount(int n);

  /// No description provided for @doctorsNoneToday.
  ///
  /// In en, this message translates to:
  /// **'No one is free today'**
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

  /// No description provided for @doctorsPatientsRated.
  ///
  /// In en, this message translates to:
  /// **'Patients rated'**
  String get doctorsPatientsRated;

  /// No description provided for @doctorsYears.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Year} other{Years}}'**
  String doctorsYears(int n);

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
  /// **'Main doctor'**
  String get doctorsMain;

  /// No description provided for @doctorsMainWhy.
  ///
  /// In en, this message translates to:
  /// **'For referrals and shared records.'**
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
  /// **'{name} is your main doctor. Nothing was shared'**
  String doctorsChosen(String name);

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

  /// No description provided for @doctorsAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers {days}, {from} to {to}.'**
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
  /// **'Who saw your records'**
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

  /// No description provided for @privacyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get privacyAll;

  /// No description provided for @privacySayAll.
  ///
  /// In en, this message translates to:
  /// **'All who can see your records'**
  String get privacySayAll;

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
  /// **'Every share, consent and assistant ends now'**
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
  /// **'Scan, sync, share and export run on our servers, for that task only.'**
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
  /// **'Laws and rules we design for'**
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
  /// **'{rule, select, dpdp{DPDP Act 2023} gdpr{GDPR} hipaa{HIPAA} abdm{ABDM} fhir{HL7 FHIR R4} telemedicine{Telemedicine} pharmacy{Pharmacy rules} consumer{Consumer rules} nhcx{NHCX} cert{IT Act and CERT-In} iso{ISO 27001:2022} soc{SOC 2 Type II} other{WCAG 2.1 AA}}'**
  String privacyRuleName(String rule);

  /// No description provided for @privacyRuleFull.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{Digital Personal Data Protection Act} gdpr{General Data Protection Regulation} hipaa{Health Insurance Portability and Accountability Act} abdm{Ayushman Bharat Digital Mission} fhir{Fast Healthcare Interoperability Resources} telemedicine{Telemedicine Practice Guidelines, India} pharmacy{Drugs and Cosmetics Act, Schedules H and H1} consumer{Consumer Protection (E-Commerce) Rules, 2020} nhcx{National Health Claims Exchange} cert{Information Technology Act, 2000, and CERT-In Directions, 2022} iso{Information security management} soc{Service Organization Controls} other{Web Content Accessibility Guidelines, and India’s IS 17802}}'**
  String privacyRuleFull(String rule);

  /// No description provided for @privacyRuleSay.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{India} gdpr{European Union} hipaa{United States} abdm{India’s record network} fhir{Shared file format} telemedicine{Online visits} pharmacy{Selling medicines} consumer{Prices and refunds} nhcx{Insurance claims} cert{Cyber attacks} iso{Managing security} soc{Security audit} other{Usable by everyone}}'**
  String privacyRuleSay(String rule);

  /// No description provided for @privacyRuleWhat.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{India’s data protection law.} gdpr{It covers people in the EU.} hipaa{For care partners in the US: doctors, insurers and those who work for them.} abdm{It links your records to one ABHA number. They are shared only with your consent.} fhir{The common format for health records. ABDM uses it too.} telemedicine{India’s rules for seeing a doctor online.} pharmacy{Who may sell medicines, and which need a prescription.} consumer{India’s rules for anyone who sells online.} nhcx{India’s shared system for sending claims to insurers.} cert{India’s law on keeping digital data safe.} iso{An international standard for security in a company.} soc{How an outside auditor tests a service.} other{Apps that people with disabilities can use.}}'**
  String privacyRuleWhat(String rule);

  /// No description provided for @privacyRuleAsks.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{A plain notice first\nWithdrawing as easy as agreeing\nWays to see, correct and erase\nSomeone you name to act for you\nLeaks told to you and the Data Protection Board\nA parent’s verified consent under 18} gdpr{A copy of your data to take with you\nYour data erased when you ask\nSomeone to reach about your data} hipaa{Health data kept safe, stored or sent\nAccess only for those who need it\nA log of who opened what\nA signed agreement with partners} abdm{ABHA created, linked and checked\nEach record linked to its visit\nRecords fetched only with consent} fhir{Records other systems can read\nA copy you can take elsewhere} telemedicine{A registered doctor, with name, degree and number\nYour age and identity checked first\nYour consent before any recording\nNo Schedule X or narcotic drugs\nAdvice from a doctor, never from AI} pharmacy{Sale only by licensed pharmacies\nA pharmacist’s check on every order\nA prescription for Schedule H and H1\nGenerics only from licensed makers} consumer{Full price with taxes before you pay\nThe seller’s name and refund terms\nComplaints confirmed in 48 hours\nComplaints settled within a month} nhcx{Claims sent in one standard form\nCashless approval without paper\nClaim status from the insurer} cert{Attacks reported within 6 hours\nLogs kept in India for 180 days\nA yearly security audit from outside} iso{Risks that are known and planned for\nChanges made in a controlled way\nChecks on suppliers and cloud services\nYearly audits from outside} soc{Controls that keep it secure, running and private\nA test over months, not on one day} other{Enough contrast to read every word\nNames for screen readers to speak\nText that can grow and still fit}}'**
  String privacyRuleAsks(String rule);

  /// No description provided for @privacyRuleDo.
  ///
  /// In en, this message translates to:
  /// **'{rule, select, dpdp{Use your data rights} gdpr{Open privacy} abdm{Open ABHA} fhir{Export your data} telemedicine{Find a doctor} pharmacy{Open pharmacy} consumer{Make a complaint} other{See your claims}}'**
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
  /// **'{who, select, care{Only what the task needs} abdm{Only under your ABDM consent} contacts{During an SOS you start} assistants{Only what you pick, for 7 days} other{Cloud, SMS and payments, for us}}'**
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

  /// No description provided for @privacyTerms112.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, call 112'**
  String get privacyTerms112;

  /// No description provided for @privacyTermsNoSos.
  ///
  /// In en, this message translates to:
  /// **'This is not an emergency service.'**
  String get privacyTermsNoSos;

  /// No description provided for @privacyTermsName.
  ///
  /// In en, this message translates to:
  /// **'{term, select, doctors{Doctors are independent} pharmacies{Sold by licensed pharmacies} scores{Scores are not a diagnosis} fees{Fees show before you pay} other{18 or older}}'**
  String privacyTermsName(String term);

  /// No description provided for @privacyTermsSay.
  ///
  /// In en, this message translates to:
  /// **'{term, select, doctors{Registered. An online visit can’t replace a physical exam.} pharmacies{Some medicines need a prescription.} scores{They are wellness insights.} fees{Fees and refunds are both shown before you pay.} other{A parent or guardian manages a child’s account.}}'**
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
  /// **'Download my data, in 2 days, as PDF and FHIR R4'**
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
  /// **'Erase my data, for good. Closes your account'**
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
  /// **'{topic, select, dataUse{My data} abha{ABHA} doctor{A doctor} pharmacy{Pharmacy} insuranceClaim{Insurance} payment{Payment} other{Something else}}'**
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

  /// No description provided for @privacyAiListed.
  ///
  /// In en, this message translates to:
  /// **'Every read listed'**
  String get privacyAiListed;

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

  /// No description provided for @specialityShort.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General} dentistry{Teeth} dermatology{Skin} pediatrics{Children} cardiology{Heart} orthopedics{Bones} ent{Ear, nose, throat} ophthalmology{Eyes} psychiatry{Mind} gastroenterology{Stomach} pulmonology{Lungs} neurology{Brain} endocrinology{Diabetes} nutrition{Diet} physiotherapy{Muscles} general_surgery{Operations} nephrology{Kidneys} allergy{Allergy} rheumatology{Arthritis} hepatology{Liver} oncology{Cancer} hematology{Blood} immunology{Immunity} radiology{Scans} pathology{Lab tests} anaesthesiology{Anaesthesia} vascular{Blood vessels} neurosurgery{Brain surgery} speech_therapy{Speech} geriatrics{Older people} other{{id}}}'**
  String specialityShort(String id);

  /// No description provided for @specialityDoctor.
  ///
  /// In en, this message translates to:
  /// **'{id, select, general_medicine{General physician} dentistry{Dentist} dermatology{Dermatologist} pediatrics{Pediatrician} cardiology{Cardiologist} orthopedics{Orthopedic doctor} ent{ENT doctor} ophthalmology{Ophthalmologist} psychiatry{Psychiatrist} gastroenterology{Gastroenterologist} pulmonology{Pulmonologist} neurology{Neurologist} endocrinology{Endocrinologist} nutrition{Nutritionist} physiotherapy{Physiotherapist} general_surgery{General surgeon} nephrology{Nephrologist} allergy{Allergy doctor} rheumatology{Rheumatologist} hepatology{Hepatologist} oncology{Oncologist} hematology{Hematologist} immunology{Immunologist} radiology{Radiologist} pathology{Pathologist} anaesthesiology{Anaesthetist} vascular{Vascular surgeon} neurosurgery{Neurosurgeon} speech_therapy{Speech therapist} geriatrics{Geriatrician} other{{id}}}'**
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

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteTitle;

  /// No description provided for @deleteSub.
  ///
  /// In en, this message translates to:
  /// **'Records, medicines, contacts and settings go.'**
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
  /// **'Delete my account'**
  String get deleteDo;

  /// No description provided for @deleteBusy.
  ///
  /// In en, this message translates to:
  /// **'Closing your account…'**
  String get deleteBusy;

  /// No description provided for @deleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my account'**
  String get deleteKeep;

  /// No description provided for @deleteCopyFirst.
  ///
  /// In en, this message translates to:
  /// **'Download my data first'**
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
