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
