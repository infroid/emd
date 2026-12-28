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

  /// No description provided for @consultVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get consultVisit;

  /// No description provided for @consultAskFirst.
  ///
  /// In en, this message translates to:
  /// **'Ask before you prescribe'**
  String get consultAskFirst;

  /// No description provided for @consultListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get consultListening;

  /// No description provided for @consultWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing it down'**
  String get consultWriting;

  /// No description provided for @consultPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get consultPaused;

  /// No description provided for @consultNotRecording.
  ///
  /// In en, this message translates to:
  /// **'Not recording'**
  String get consultNotRecording;

  /// No description provided for @consultStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get consultStart;

  /// No description provided for @consultPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get consultPause;

  /// No description provided for @consultAgreedAtCheckIn.
  ///
  /// In en, this message translates to:
  /// **'{name} agreed to recording at check-in.'**
  String consultAgreedAtCheckIn(String name);

  /// No description provided for @consultAudioDeleted.
  ///
  /// In en, this message translates to:
  /// **'Audio is deleted once you sign.'**
  String get consultAudioDeleted;

  /// No description provided for @consultAgrees.
  ///
  /// In en, this message translates to:
  /// **'{name} agrees to recording'**
  String consultAgrees(String name);

  /// No description provided for @consultAskFirstAudio.
  ///
  /// In en, this message translates to:
  /// **'Ask first. Audio is deleted once you sign.'**
  String get consultAskFirstAudio;

  /// No description provided for @consultCannotRecord.
  ///
  /// In en, this message translates to:
  /// **'This app cannot record yet. Write the prescription yourself.'**
  String get consultCannotRecord;

  /// No description provided for @consultNoMicrophone.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not allowed. You can still write the prescription.'**
  String get consultNoMicrophone;

  /// No description provided for @consultOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get consultOpenSettings;

  /// No description provided for @consultNotUsable.
  ///
  /// In en, this message translates to:
  /// **'That recording could not be used. Please write it yourself.'**
  String get consultNotUsable;

  /// No description provided for @consultUnsent.
  ///
  /// In en, this message translates to:
  /// **'{time} is not written down yet. It is only on this phone.'**
  String consultUnsent(String time);

  /// No description provided for @consultNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get consultNotes;

  /// No description provided for @consultVitals.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get consultVitals;

  /// No description provided for @consultVitalsAndHistory.
  ///
  /// In en, this message translates to:
  /// **'Vitals and history'**
  String get consultVitalsAndHistory;

  /// No description provided for @consultTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get consultTests;

  /// No description provided for @consultTestsMany.
  ///
  /// In en, this message translates to:
  /// **'Tests, {n}'**
  String consultTestsMany(int n);

  /// No description provided for @consultDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft prescription'**
  String get consultDraft;

  /// No description provided for @consultStopAndDraft.
  ///
  /// In en, this message translates to:
  /// **'Stop and draft prescription'**
  String get consultStopAndDraft;

  /// No description provided for @consultIsSigned.
  ///
  /// In en, this message translates to:
  /// **'This visit is signed'**
  String get consultIsSigned;

  /// No description provided for @consultSeePrescription.
  ///
  /// In en, this message translates to:
  /// **'See the prescription'**
  String get consultSeePrescription;

  /// No description provided for @consultNothingHeard.
  ///
  /// In en, this message translates to:
  /// **'Nothing heard yet.'**
  String get consultNothingHeard;

  /// No description provided for @consultYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get consultYou;

  /// No description provided for @consultOwnNote.
  ///
  /// In en, this message translates to:
  /// **'Your own note'**
  String get consultOwnNote;

  /// No description provided for @consultOnlyClinic.
  ///
  /// In en, this message translates to:
  /// **'Only the clinic sees this'**
  String get consultOnlyClinic;

  /// No description provided for @consultDeleteRecording.
  ///
  /// In en, this message translates to:
  /// **'Delete the recording'**
  String get consultDeleteRecording;

  /// No description provided for @consultDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the recording?'**
  String get consultDeleteTitle;

  /// No description provided for @consultDeleteAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio and text go'**
  String get consultDeleteAudio;

  /// No description provided for @consultDraftStays.
  ///
  /// In en, this message translates to:
  /// **'The draft stays'**
  String get consultDraftStays;

  /// No description provided for @consultDeleteIt.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get consultDeleteIt;

  /// No description provided for @consultDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recording deleted'**
  String get consultDeleted;

  /// No description provided for @consultNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet.'**
  String get consultNothingRecorded;

  /// No description provided for @consultHas.
  ///
  /// In en, this message translates to:
  /// **'Has'**
  String get consultHas;

  /// No description provided for @consultTakes.
  ///
  /// In en, this message translates to:
  /// **'Takes'**
  String get consultTakes;

  /// No description provided for @consultLastVisit.
  ///
  /// In en, this message translates to:
  /// **'Last visit'**
  String get consultLastVisit;

  /// No description provided for @consultWhatShared.
  ///
  /// In en, this message translates to:
  /// **'What {name} tracked'**
  String consultWhatShared(String name);

  /// No description provided for @consultSharedLogged.
  ///
  /// In en, this message translates to:
  /// **'The patient sees that you looked'**
  String get consultSharedLogged;

  /// No description provided for @consultTestsToOrder.
  ///
  /// In en, this message translates to:
  /// **'Tests to order'**
  String get consultTestsToOrder;

  /// No description provided for @consultAnotherTest.
  ///
  /// In en, this message translates to:
  /// **'Another test'**
  String get consultAnotherTest;

  /// No description provided for @consultWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get consultWhen;

  /// No description provided for @consultNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get consultNow;

  /// No description provided for @consultInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In 1 month} other{In {n} months}}'**
  String consultInMonths(int n);

  /// No description provided for @consultIsAllergic.
  ///
  /// In en, this message translates to:
  /// **'Is {name} allergic to a medicine?'**
  String consultIsAllergic(String name);

  /// No description provided for @consultMedicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get consultMedicine;

  /// No description provided for @consultMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'Such as penicillin'**
  String get consultMedicineHint;

  /// No description provided for @consultMoreThanOne.
  ///
  /// In en, this message translates to:
  /// **'More than one? Put a comma between them.'**
  String get consultMoreThanOne;

  /// No description provided for @consultAllergyNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a medicine, or choose None known'**
  String get consultAllergyNeeded;

  /// No description provided for @consultNoneKnown.
  ///
  /// In en, this message translates to:
  /// **'None known'**
  String get consultNoneKnown;

  /// No description provided for @consultRemoveAllergy.
  ///
  /// In en, this message translates to:
  /// **'Remove the allergy to {names}?'**
  String consultRemoveAllergy(String names);

  /// No description provided for @consultRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get consultRemove;

  /// No description provided for @consultPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get consultPrescription;

  /// No description provided for @consultMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get consultMedicines;

  /// No description provided for @consultAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get consultAdd;

  /// No description provided for @consultReady.
  ///
  /// In en, this message translates to:
  /// **'Ready for you to sign'**
  String get consultReady;

  /// No description provided for @consultNothingWritten.
  ///
  /// In en, this message translates to:
  /// **'Nothing is written yet'**
  String get consultNothingWritten;

  /// No description provided for @consultIncompleteMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 line is not complete} other{{n} lines are not complete}}'**
  String consultIncompleteMany(int n);

  /// No description provided for @consultChangedMany.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 dose changed} other{{n} doses changed}}'**
  String consultChangedMany(int n);

  /// No description provided for @consultCannotStay.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{One medicine cannot stay} other{{n} medicines cannot stay}}'**
  String consultCannotStay(int n);

  /// No description provided for @consultAllergiesFirst.
  ///
  /// In en, this message translates to:
  /// **'One question first'**
  String get consultAllergiesFirst;

  /// No description provided for @consultAiDraft.
  ///
  /// In en, this message translates to:
  /// **'AI draft. Check each line.'**
  String get consultAiDraft;

  /// No description provided for @consultAiAddsNothing.
  ///
  /// In en, this message translates to:
  /// **'Add what you prescribe. AI adds nothing.'**
  String get consultAiAddsNothing;

  /// No description provided for @consultNothingUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Nothing was understood. Add what you prescribe.'**
  String get consultNothingUnderstood;

  /// No description provided for @consultCheck.
  ///
  /// In en, this message translates to:
  /// **'Check {medicine}'**
  String consultCheck(String medicine);

  /// No description provided for @consultAskAllergies.
  ///
  /// In en, this message translates to:
  /// **'Ask about allergies'**
  String get consultAskAllergies;

  /// No description provided for @consultSign.
  ///
  /// In en, this message translates to:
  /// **'Sign'**
  String get consultSign;

  /// No description provided for @consultHit.
  ///
  /// In en, this message translates to:
  /// **'{medicine} and the allergy to {allergy}'**
  String consultHit(String medicine, String allergy);

  /// No description provided for @consultChangeOrRemove.
  ///
  /// In en, this message translates to:
  /// **'Change or remove it before you sign.'**
  String get consultChangeOrRemove;

  /// No description provided for @consultClashesNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Clashes between medicines are not checked.'**
  String get consultClashesNotChecked;

  /// No description provided for @consultNoneByName.
  ///
  /// In en, this message translates to:
  /// **'Name search: no {allergy}'**
  String consultNoneByName(String allergy);

  /// No description provided for @consultBrandsNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Brands, clashes not checked'**
  String get consultBrandsNotChecked;

  /// No description provided for @consultNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get consultNew;

  /// No description provided for @consultIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Not complete'**
  String get consultIncomplete;

  /// No description provided for @consultPerDay.
  ///
  /// In en, this message translates to:
  /// **'Was {was}, now {now} daily'**
  String consultPerDay(String was, String now);

  /// No description provided for @consultWas.
  ///
  /// In en, this message translates to:
  /// **'Was {dose}'**
  String consultWas(String dose);

  /// No description provided for @consultYouSaid.
  ///
  /// In en, this message translates to:
  /// **'You said “{words}”'**
  String consultYouSaid(String words);

  /// No description provided for @consultFromVisit.
  ///
  /// In en, this message translates to:
  /// **'Heard in this visit'**
  String get consultFromVisit;

  /// No description provided for @consultYouTyped.
  ///
  /// In en, this message translates to:
  /// **'You typed this'**
  String get consultYouTyped;

  /// No description provided for @consultFromLast.
  ///
  /// In en, this message translates to:
  /// **'From the last prescription'**
  String get consultFromLast;

  /// No description provided for @consultNotAsLast.
  ///
  /// In en, this message translates to:
  /// **'Not the same as last time.'**
  String get consultNotAsLast;

  /// No description provided for @consultNotAsHeard.
  ///
  /// In en, this message translates to:
  /// **'Not what the draft said.'**
  String get consultNotAsHeard;

  /// No description provided for @consultNoLength.
  ///
  /// In en, this message translates to:
  /// **'No end given'**
  String get consultNoLength;

  /// No description provided for @consultConfirmDose.
  ///
  /// In en, this message translates to:
  /// **'Confirm this dose'**
  String get consultConfirmDose;

  /// No description provided for @consultConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{medicine} confirmed'**
  String consultConfirmed(String medicine);

  /// No description provided for @consultChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get consultChange;

  /// No description provided for @consultRemoved.
  ///
  /// In en, this message translates to:
  /// **'{medicine} removed'**
  String consultRemoved(String medicine);

  /// No description provided for @consultAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add a medicine'**
  String get consultAddMedicine;

  /// No description provided for @consultAddMedicineNow.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get consultAddMedicineNow;

  /// No description provided for @consultIsAllergicTo.
  ///
  /// In en, this message translates to:
  /// **'{name} is allergic to {allergy}'**
  String consultIsAllergicTo(String name, String allergy);

  /// No description provided for @consultNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the name'**
  String get consultNameNeeded;

  /// No description provided for @consultStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get consultStrength;

  /// No description provided for @consultStrengthHint.
  ///
  /// In en, this message translates to:
  /// **'Such as 500 mg'**
  String get consultStrengthHint;

  /// No description provided for @consultStrengthNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the strength'**
  String get consultStrengthNeeded;

  /// No description provided for @consultAmount.
  ///
  /// In en, this message translates to:
  /// **'How much each time'**
  String get consultAmount;

  /// No description provided for @consultAmountNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a number, such as 1 or 0.5'**
  String get consultAmountNeeded;

  /// No description provided for @consultUnit.
  ///
  /// In en, this message translates to:
  /// **'Of what'**
  String get consultUnit;

  /// No description provided for @consultUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Tablet, ml, drops'**
  String get consultUnitHint;

  /// No description provided for @consultUnitNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose tablet, ml or another'**
  String get consultUnitNeeded;

  /// No description provided for @consultTimesNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose when, or write it under Anything else'**
  String get consultTimesNeeded;

  /// No description provided for @consultFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get consultFood;

  /// No description provided for @consultGoesOn.
  ///
  /// In en, this message translates to:
  /// **'Goes on without an end'**
  String get consultGoesOn;

  /// No description provided for @consultGoesOnNote.
  ///
  /// In en, this message translates to:
  /// **'Until you stop it'**
  String get consultGoesOnNote;

  /// No description provided for @consultDays.
  ///
  /// In en, this message translates to:
  /// **'For how many days'**
  String get consultDays;

  /// No description provided for @consultDaysNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter for how long'**
  String get consultDaysNeeded;

  /// No description provided for @consultAnythingElse.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get consultAnythingElse;

  /// No description provided for @consultAnythingHint.
  ///
  /// In en, this message translates to:
  /// **'Such as only when needed'**
  String get consultAnythingHint;

  /// No description provided for @consultAlsoOnIt.
  ///
  /// In en, this message translates to:
  /// **'Also on it'**
  String get consultAlsoOnIt;

  /// No description provided for @consultDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get consultDiagnosis;

  /// No description provided for @consultAddDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Add a diagnosis'**
  String get consultAddDiagnosis;

  /// No description provided for @consultAnotherDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Another diagnosis'**
  String get consultAnotherDiagnosis;

  /// No description provided for @consultSuspected.
  ///
  /// In en, this message translates to:
  /// **'{diagnosis}, suspected'**
  String consultSuspected(String diagnosis);

  /// No description provided for @consultOnlySuspected.
  ///
  /// In en, this message translates to:
  /// **'Only suspected'**
  String get consultOnlySuspected;

  /// No description provided for @consultTestsNow.
  ///
  /// In en, this message translates to:
  /// **'Tests, now'**
  String get consultTestsNow;

  /// No description provided for @consultTestsInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Tests, in 1 month} other{Tests, in {n} months}}'**
  String consultTestsInMonths(int n);

  /// No description provided for @consultAddTest.
  ///
  /// In en, this message translates to:
  /// **'Add a test'**
  String get consultAddTest;

  /// No description provided for @consultAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get consultAdvice;

  /// No description provided for @consultAddAdvice.
  ///
  /// In en, this message translates to:
  /// **'Add advice'**
  String get consultAddAdvice;

  /// No description provided for @consultWhatToDo.
  ///
  /// In en, this message translates to:
  /// **'What should they do?'**
  String get consultWhatToDo;

  /// No description provided for @consultNextVisit.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get consultNextVisit;

  /// No description provided for @consultAddNext.
  ///
  /// In en, this message translates to:
  /// **'Add the next visit'**
  String get consultAddNext;

  /// No description provided for @consultNextIn.
  ///
  /// In en, this message translates to:
  /// **'Next visit in {n} days'**
  String consultNextIn(int n);

  /// No description provided for @consultReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder on'**
  String get consultReminderOn;

  /// No description provided for @consultReminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder off'**
  String get consultReminderOff;

  /// No description provided for @consultNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get consultNone;

  /// No description provided for @consultRemindPatient.
  ///
  /// In en, this message translates to:
  /// **'Remind the patient'**
  String get consultRemindPatient;

  /// No description provided for @consultAround.
  ///
  /// In en, this message translates to:
  /// **'On {date}'**
  String consultAround(String date);

  /// No description provided for @consultSignFor.
  ///
  /// In en, this message translates to:
  /// **'Sign for {name}?'**
  String consultSignFor(String name);

  /// No description provided for @consultSignAndSend.
  ///
  /// In en, this message translates to:
  /// **'Sign and send to {name}'**
  String consultSignAndSend(String name);

  /// No description provided for @consultAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get consultAllergies;

  /// No description provided for @consultLookAgain.
  ///
  /// In en, this message translates to:
  /// **'The draft has changed. Nothing was signed. Look again.'**
  String get consultLookAgain;

  /// No description provided for @consultNotTheDoctor.
  ///
  /// In en, this message translates to:
  /// **'Only the doctor of this visit can sign.'**
  String get consultNotTheDoctor;

  /// No description provided for @consultNotSigned.
  ///
  /// In en, this message translates to:
  /// **'Nothing was signed or sent'**
  String get consultNotSigned;

  /// No description provided for @consultSigned.
  ///
  /// In en, this message translates to:
  /// **'Signed'**
  String get consultSigned;

  /// No description provided for @consultCanOpen.
  ///
  /// In en, this message translates to:
  /// **'{name} can open the prescription now.'**
  String consultCanOpen(String name);

  /// No description provided for @consultRecordingDeleted.
  ///
  /// In en, this message translates to:
  /// **'The recording is deleted.'**
  String get consultRecordingDeleted;

  /// No description provided for @consultNextPatient.
  ///
  /// In en, this message translates to:
  /// **'Next patient'**
  String get consultNextPatient;

  /// No description provided for @consultBackToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get consultBackToToday;

  /// No description provided for @consultSeeItAs.
  ///
  /// In en, this message translates to:
  /// **'See it as {name}'**
  String consultSeeItAs(String name);

  /// No description provided for @consultShared.
  ///
  /// In en, this message translates to:
  /// **'Shared page'**
  String get consultShared;

  /// No description provided for @consultStartVisit.
  ///
  /// In en, this message translates to:
  /// **'Start the visit'**
  String get consultStartVisit;

  /// No description provided for @consultSharedUntil.
  ///
  /// In en, this message translates to:
  /// **'Shared until {time}'**
  String consultSharedUntil(String time);

  /// No description provided for @consultNotShared.
  ///
  /// In en, this message translates to:
  /// **'This page is not shared'**
  String get consultNotShared;

  /// No description provided for @consultNotSharedNote.
  ///
  /// In en, this message translates to:
  /// **'The patient has not shared it, or has stopped.'**
  String get consultNotSharedNote;

  /// No description provided for @consultSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String consultSince(String date);

  /// No description provided for @consultSinceUnchecked.
  ///
  /// In en, this message translates to:
  /// **'Since {date}, not checked'**
  String consultSinceUnchecked(String date);

  /// No description provided for @consultAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get consultAll;

  /// No description provided for @consultAllMeasures.
  ///
  /// In en, this message translates to:
  /// **'All measures'**
  String get consultAllMeasures;

  /// No description provided for @consultPressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get consultPressure;

  /// No description provided for @consultMeasuredAtHome.
  ///
  /// In en, this message translates to:
  /// **'Measured at home, not checked'**
  String get consultMeasuredAtHome;

  /// No description provided for @consultDosesTaken.
  ///
  /// In en, this message translates to:
  /// **'Doses'**
  String get consultDosesTaken;

  /// No description provided for @consultOfDoses.
  ///
  /// In en, this message translates to:
  /// **'of {n} doses'**
  String consultOfDoses(int n);

  /// No description provided for @consultReadings.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 reading} other{{n} readings}}'**
  String consultReadings(int n);

  /// No description provided for @consultNoChange.
  ///
  /// In en, this message translates to:
  /// **'no change'**
  String get consultNoChange;

  /// No description provided for @consultBefore.
  ///
  /// In en, this message translates to:
  /// **'was {value}'**
  String consultBefore(String value);

  /// No description provided for @consultBand.
  ///
  /// In en, this message translates to:
  /// **'{name}, target {low} to {high}'**
  String consultBand(String name, String low, String high);

  /// No description provided for @consultSayLine.
  ///
  /// In en, this message translates to:
  /// **'{name} over {n} readings, from {first} to {last}'**
  String consultSayLine(String name, int n, String first, String last);

  /// No description provided for @consultTalkAbout.
  ///
  /// In en, this message translates to:
  /// **'Talk about'**
  String get consultTalkAbout;

  /// No description provided for @consultLastTested.
  ///
  /// In en, this message translates to:
  /// **'Last {date}'**
  String consultLastTested(String date);

  /// No description provided for @consultTestDue.
  ///
  /// In en, this message translates to:
  /// **'Never tested here'**
  String get consultTestDue;

  /// No description provided for @consultScan.
  ///
  /// In en, this message translates to:
  /// **'{name} scans this once, within 24 hours.'**
  String consultScan(String name);

  /// No description provided for @consultCode.
  ///
  /// In en, this message translates to:
  /// **'Code for the visit of {name}'**
  String consultCode(String name);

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

  /// No description provided for @dayRepliesMissing.
  ///
  /// In en, this message translates to:
  /// **'Replies could not be loaded'**
  String get dayRepliesMissing;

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
  /// **'{by, select, app{Booked in the app} website{Booked on the website} other{Walked in}}'**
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

  /// No description provided for @dayRedFlagWith.
  ///
  /// In en, this message translates to:
  /// **'Possible red flag: {symptoms}'**
  String dayRedFlagWith(String symptoms);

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
  /// **'Call {name} again'**
  String dayCallAgain(String name);

  /// No description provided for @dayOpenReadings.
  ///
  /// In en, this message translates to:
  /// **'Open the readings of {name}'**
  String dayOpenReadings(String name);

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
  /// **'AI only sorts and translates. It never sends advice by itself.'**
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

  /// No description provided for @dayToCall.
  ///
  /// In en, this message translates to:
  /// **'To call'**
  String get dayToCall;

  /// No description provided for @dayWithoutApp.
  ///
  /// In en, this message translates to:
  /// **'Check-in, no app'**
  String get dayWithoutApp;

  /// No description provided for @dayToCallNote.
  ///
  /// In en, this message translates to:
  /// **'Their check-in is due, and they have no app.'**
  String get dayToCallNote;

  /// No description provided for @dayNoNumber.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get dayNoNumber;

  /// No description provided for @dayVisitedOn.
  ///
  /// In en, this message translates to:
  /// **'Visit on {date}'**
  String dayVisitedOn(String date);

  /// No description provided for @daySeen.
  ///
  /// In en, this message translates to:
  /// **'Seen, stop ringing'**
  String get daySeen;

  /// No description provided for @daySeenAt.
  ///
  /// In en, this message translates to:
  /// **'Seen {ago}'**
  String daySeenAt(String ago);

  /// No description provided for @linkPagesMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get linkPagesMessage;

  /// No description provided for @linkPagesSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get linkPagesSend;

  /// No description provided for @linkPagesCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String linkPagesCall(String name);

  /// No description provided for @linkPagesSample.
  ///
  /// In en, this message translates to:
  /// **'Sample chat'**
  String get linkPagesSample;

  /// No description provided for @linkPagesNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Nothing here is sent'**
  String get linkPagesNothingSent;

  /// No description provided for @linkPagesNobodyCalled.
  ///
  /// In en, this message translates to:
  /// **'Only a sample. Nobody is called.'**
  String get linkPagesNobodyCalled;

  /// No description provided for @linkPagesAnswers.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get linkPagesAnswers;

  /// No description provided for @linkPagesFromDoctor.
  ///
  /// In en, this message translates to:
  /// **'{time}, from the doctor'**
  String linkPagesFromDoctor(String time);

  /// No description provided for @linkPagesAutomatic.
  ///
  /// In en, this message translates to:
  /// **'{time}, automatic'**
  String linkPagesAutomatic(String time);

  /// No description provided for @linkPagesDayAfter.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Day of the visit} other{Day {n} after the visit}}'**
  String linkPagesDayAfter(int n);

  /// No description provided for @linkPagesChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get linkPagesChat;

  /// No description provided for @linkPagesNoChat.
  ///
  /// In en, this message translates to:
  /// **'This chat is not here'**
  String get linkPagesNoChat;

  /// No description provided for @linkPagesNoChatNote.
  ///
  /// In en, this message translates to:
  /// **'It may be older than the list of follow-ups.'**
  String get linkPagesNoChatNote;

  /// No description provided for @linkPagesMessagesOff.
  ///
  /// In en, this message translates to:
  /// **'They stopped messages. Please call.'**
  String get linkPagesMessagesOff;

  /// No description provided for @linkPagesYourVisit.
  ///
  /// In en, this message translates to:
  /// **'Your visit'**
  String get linkPagesYourVisit;

  /// No description provided for @linkPagesNoVisit.
  ///
  /// In en, this message translates to:
  /// **'This link shows no visit'**
  String get linkPagesNoVisit;

  /// No description provided for @linkPagesNoVisitNote.
  ///
  /// In en, this message translates to:
  /// **'Ask the clinic to send it again.'**
  String get linkPagesNoVisitNote;

  /// No description provided for @linkPagesDailyTablets.
  ///
  /// In en, this message translates to:
  /// **'Tablets'**
  String get linkPagesDailyTablets;

  /// No description provided for @linkPagesMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get linkPagesMedicines;

  /// No description provided for @linkPagesReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get linkPagesReminders;

  /// No description provided for @linkPagesOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get linkPagesOn;

  /// No description provided for @linkPagesOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get linkPagesOff;

  /// No description provided for @linkPagesSomeOn.
  ///
  /// In en, this message translates to:
  /// **'{n} of {all}'**
  String linkPagesSomeOn(int n, int all);

  /// No description provided for @linkPagesAskAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount is not written here. Ask the clinic.'**
  String get linkPagesAskAmount;

  /// No description provided for @linkPagesClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get linkPagesClose;

  /// No description provided for @linkPagesRemindMe.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get linkPagesRemindMe;

  /// No description provided for @linkPagesTapForTime.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to change its time'**
  String get linkPagesTapForTime;

  /// No description provided for @linkPagesRemindersGoOn.
  ///
  /// In en, this message translates to:
  /// **'Reminders go on until you switch them off.'**
  String get linkPagesRemindersGoOn;

  /// No description provided for @linkPagesNoNotifications.
  ///
  /// In en, this message translates to:
  /// **'Your phone does not allow notifications, so nothing is on.'**
  String get linkPagesNoNotifications;

  /// No description provided for @linkPagesOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get linkPagesOpenSettings;

  /// No description provided for @linkPagesNext.
  ///
  /// In en, this message translates to:
  /// **'Next visit'**
  String get linkPagesNext;

  /// No description provided for @linkPagesBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get linkPagesBooked;

  /// No description provided for @linkPagesCallToChange.
  ///
  /// In en, this message translates to:
  /// **'Call to change it'**
  String get linkPagesCallToChange;

  /// No description provided for @linkPagesCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get linkPagesCheckIn;

  /// No description provided for @linkPagesSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get linkPagesSent;

  /// No description provided for @linkPagesLog.
  ///
  /// In en, this message translates to:
  /// **'{measure, select, glucose{Log sugar} other{Log a reading}}'**
  String linkPagesLog(String measure);

  /// No description provided for @linkPagesTests.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get linkPagesTests;

  /// No description provided for @linkPagesInMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In 1 month} other{In {n} months}}'**
  String linkPagesInMonths(int n);

  /// No description provided for @linkPagesTestsBy.
  ///
  /// In en, this message translates to:
  /// **'Tests, by {date}'**
  String linkPagesTestsBy(String date);

  /// No description provided for @linkPagesAnyLab.
  ///
  /// In en, this message translates to:
  /// **'At a lab you choose'**
  String get linkPagesAnyLab;

  /// No description provided for @linkPagesMyRecord.
  ///
  /// In en, this message translates to:
  /// **'Your record'**
  String get linkPagesMyRecord;

  /// No description provided for @linkPagesWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Who sees it'**
  String get linkPagesWhoSees;

  /// No description provided for @linkPagesDoctorGets.
  ///
  /// In en, this message translates to:
  /// **'{doctor} gets your check-in.'**
  String linkPagesDoctorGets(String doctor);

  /// No description provided for @linkPagesAdvice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get linkPagesAdvice;

  /// No description provided for @linkPagesTranslated.
  ///
  /// In en, this message translates to:
  /// **'Translated by a machine from: {original}'**
  String linkPagesTranslated(String original);

  /// No description provided for @linkPagesSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Signed by {doctor}'**
  String linkPagesSignedBy(String doctor);

  /// No description provided for @linkPagesPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get linkPagesPrescription;

  /// No description provided for @linkPagesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download prescription'**
  String get linkPagesDownload;

  /// No description provided for @linkPagesValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get linkPagesValue;

  /// No description provided for @linkPagesValueIn.
  ///
  /// In en, this message translates to:
  /// **'Value in {unit}'**
  String linkPagesValueIn(String unit);

  /// No description provided for @linkPagesNumberNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get linkPagesNumberNeeded;

  /// No description provided for @linkPagesNumberBetween.
  ///
  /// In en, this message translates to:
  /// **'Enter a number from {low} to {high}'**
  String linkPagesNumberBetween(String low, String high);

  /// No description provided for @linkPagesOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Kept on this phone only'**
  String get linkPagesOnlyHere;

  /// No description provided for @linkPagesSavedHere.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get linkPagesSavedHere;

  /// No description provided for @linkPagesDayCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Day {n} check-in'**
  String linkPagesDayCheckIn(int n);

  /// No description provided for @linkPagesStep.
  ///
  /// In en, this message translates to:
  /// **'Step {at} of {of}'**
  String linkPagesStep(int at, int of);

  /// No description provided for @linkPagesHowAreYou.
  ///
  /// In en, this message translates to:
  /// **'How are you feeling?'**
  String get linkPagesHowAreYou;

  /// No description provided for @linkPagesDaysOn.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day on {medicine}} other{{n} days on {medicine}}}'**
  String linkPagesDaysOn(int n, String medicine);

  /// No description provided for @linkPagesSinceVisit.
  ///
  /// In en, this message translates to:
  /// **'Since the visit on {date}'**
  String linkPagesSinceVisit(String date);

  /// No description provided for @linkPagesAnyOfThese.
  ///
  /// In en, this message translates to:
  /// **'Any of these?'**
  String get linkPagesAnyOfThese;

  /// No description provided for @linkPagesAllThatFit.
  ///
  /// In en, this message translates to:
  /// **'Pick all that fit'**
  String get linkPagesAllThatFit;

  /// No description provided for @linkPagesNoneOfThese.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get linkPagesNoneOfThese;

  /// No description provided for @linkPagesAnythingElse.
  ///
  /// In en, this message translates to:
  /// **'Anything else for {doctor}?'**
  String linkPagesAnythingElse(String doctor);

  /// No description provided for @linkPagesCanBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'You can leave it empty'**
  String get linkPagesCanBeEmpty;

  /// No description provided for @linkPagesYourWords.
  ///
  /// In en, this message translates to:
  /// **'In your own words'**
  String get linkPagesYourWords;

  /// No description provided for @linkPagesUnwell.
  ///
  /// In en, this message translates to:
  /// **'Faint or very unwell?'**
  String get linkPagesUnwell;

  /// No description provided for @linkPagesUnwellNow.
  ///
  /// In en, this message translates to:
  /// **'Call 112 or go to the nearest hospital now.'**
  String get linkPagesUnwellNow;

  /// No description provided for @linkPagesUnwellNoWait.
  ///
  /// In en, this message translates to:
  /// **'Call 112 or go to the nearest hospital. Don’t wait for a reply.'**
  String get linkPagesUnwellNoWait;

  /// No description provided for @linkPagesNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get linkPagesNextStep;

  /// No description provided for @linkPagesSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {doctor}'**
  String linkPagesSendTo(String doctor);

  /// No description provided for @linkPagesSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {doctor}'**
  String linkPagesSentTo(String doctor);

  /// No description provided for @linkPagesNotRead.
  ///
  /// In en, this message translates to:
  /// **'The doctor may not have read it yet.'**
  String get linkPagesNotRead;

  /// No description provided for @linkPagesWhoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can see your record'**
  String get linkPagesWhoCanSee;

  /// No description provided for @linkPagesUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String linkPagesUntil(String date);

  /// No description provided for @linkPagesNeverOpened.
  ///
  /// In en, this message translates to:
  /// **'Not opened yet'**
  String get linkPagesNeverOpened;

  /// No description provided for @linkPagesKind.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, opConsultation{Visits} prescription{Prescriptions} diagnosticReport{Lab reports} wellness{Home readings} immunization{Vaccines} invoice{Bills} dischargeSummary{Hospital stays} other{Other papers}}'**
  String linkPagesKind(String kind);

  /// No description provided for @linkPagesNobody.
  ///
  /// In en, this message translates to:
  /// **'No one can see it now'**
  String get linkPagesNobody;

  /// No description provided for @linkPagesNobodyNote.
  ///
  /// In en, this message translates to:
  /// **'What was already seen or saved stays with them.'**
  String get linkPagesNobodyNote;

  /// No description provided for @linkPagesWhoSaw.
  ///
  /// In en, this message translates to:
  /// **'Who saw your records'**
  String get linkPagesWhoSaw;

  /// No description provided for @linkPagesLastTimeOnly.
  ///
  /// In en, this message translates to:
  /// **'Only the last time is kept here'**
  String get linkPagesLastTimeOnly;

  /// No description provided for @linkPagesIfYouAgree.
  ///
  /// In en, this message translates to:
  /// **'Only if you agree'**
  String get linkPagesIfYouAgree;

  /// No description provided for @linkPagesCheckInsUntil.
  ///
  /// In en, this message translates to:
  /// **'Check-ins, until {date}'**
  String linkPagesCheckInsUntil(String date);

  /// No description provided for @linkPagesSayFollowUp.
  ///
  /// In en, this message translates to:
  /// **'Reminders and check-ins of the clinic'**
  String get linkPagesSayFollowUp;

  /// No description provided for @linkPagesImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve EMD'**
  String get linkPagesImprove;

  /// No description provided for @linkPagesAnonymised.
  ///
  /// In en, this message translates to:
  /// **'With your anonymised data'**
  String get linkPagesAnonymised;

  /// No description provided for @linkPagesSayImprove.
  ///
  /// In en, this message translates to:
  /// **'Improve EMD with your anonymised data'**
  String get linkPagesSayImprove;

  /// No description provided for @linkPagesNowSees.
  ///
  /// In en, this message translates to:
  /// **'{name} can see {n} of {all} kinds'**
  String linkPagesNowSees(String name, int n, int all);

  /// No description provided for @linkPagesStop.
  ///
  /// In en, this message translates to:
  /// **'Stop {name}?'**
  String linkPagesStop(String name);

  /// No description provided for @linkPagesStopNote.
  ///
  /// In en, this message translates to:
  /// **'This stops future access. What they saw or saved stays with them.'**
  String get linkPagesStopNote;

  /// No description provided for @linkPagesWithdrawAccess.
  ///
  /// In en, this message translates to:
  /// **'Withdraw access'**
  String get linkPagesWithdrawAccess;

  /// No description provided for @linkPagesKeepSharing.
  ///
  /// In en, this message translates to:
  /// **'Keep sharing'**
  String get linkPagesKeepSharing;

  /// No description provided for @linkPagesStopped.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer see your record'**
  String linkPagesStopped(String name);

  /// No description provided for @linkPagesChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get linkPagesChange;

  /// No description provided for @linkPagesWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get linkPagesWithdraw;

  /// No description provided for @linkPagesOrderOnly.
  ///
  /// In en, this message translates to:
  /// **'The test order only'**
  String get linkPagesOrderOnly;

  /// No description provided for @linkPagesWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get linkPagesWhy;

  /// No description provided for @linkPagesEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get linkPagesEnds;

  /// No description provided for @linkPagesLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get linkPagesLastUsed;

  /// No description provided for @linkPagesTreatment.
  ///
  /// In en, this message translates to:
  /// **'Your treatment at this clinic'**
  String get linkPagesTreatment;

  /// No description provided for @linkPagesToRun.
  ///
  /// In en, this message translates to:
  /// **'To run the tests your doctor ordered: {tests}'**
  String linkPagesToRun(String tests);

  /// No description provided for @linkPagesWhatCanTheySee.
  ///
  /// In en, this message translates to:
  /// **'What can they see?'**
  String get linkPagesWhatCanTheySee;

  /// No description provided for @linkPagesNothingChosen.
  ///
  /// In en, this message translates to:
  /// **'To share nothing, go back and withdraw.'**
  String get linkPagesNothingChosen;

  /// No description provided for @linkPagesInTheApp.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get linkPagesInTheApp;

  /// No description provided for @linkPagesBook.
  ///
  /// In en, this message translates to:
  /// **'Book a visit'**
  String get linkPagesBook;

  /// No description provided for @linkPagesPickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get linkPagesPickTime;

  /// No description provided for @linkPagesFreeTimes.
  ///
  /// In en, this message translates to:
  /// **'Free times'**
  String get linkPagesFreeTimes;

  /// No description provided for @linkPagesNoTimes.
  ///
  /// In en, this message translates to:
  /// **'No free times'**
  String get linkPagesNoTimes;

  /// No description provided for @linkPagesNoTimesNote.
  ///
  /// In en, this message translates to:
  /// **'Please call the clinic.'**
  String get linkPagesNoTimesNote;

  /// No description provided for @linkPagesEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency? Call 112.'**
  String get linkPagesEmergency;

  /// No description provided for @linkPagesWhoFor.
  ///
  /// In en, this message translates to:
  /// **'Who is it for?'**
  String get linkPagesWhoFor;

  /// No description provided for @linkPagesName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get linkPagesName;

  /// No description provided for @linkPagesNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write a name'**
  String get linkPagesNameNeeded;

  /// No description provided for @linkPagesPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get linkPagesPhone;

  /// No description provided for @linkPagesPhoneWhy.
  ///
  /// In en, this message translates to:
  /// **'Only for this visit'**
  String get linkPagesPhoneWhy;

  /// No description provided for @linkPagesPhoneNeeded.
  ///
  /// In en, this message translates to:
  /// **'Write 10 digits'**
  String get linkPagesPhoneNeeded;

  /// No description provided for @linkPagesBookIt.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get linkPagesBookIt;

  /// No description provided for @linkPagesBookFor.
  ///
  /// In en, this message translates to:
  /// **'Book, {fee}'**
  String linkPagesBookFor(String fee);

  /// No description provided for @linkPagesTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Somebody just took this time. Pick another.'**
  String get linkPagesTimeTaken;

  /// No description provided for @linkPagesPayThere.
  ///
  /// In en, this message translates to:
  /// **'{fee}, pay at the clinic'**
  String linkPagesPayThere(String fee);

  /// No description provided for @linkPagesCallsYou.
  ///
  /// In en, this message translates to:
  /// **'The clinic calls {phone}'**
  String linkPagesCallsYou(String phone);

  /// No description provided for @linkPagesShareRecords.
  ///
  /// In en, this message translates to:
  /// **'Share your records'**
  String get linkPagesShareRecords;

  /// No description provided for @linkPagesShareRecordsNote.
  ///
  /// In en, this message translates to:
  /// **'With this clinic, for this visit. Withdraw any time.'**
  String get linkPagesShareRecordsNote;

  /// No description provided for @linkPagesSignInFirst.
  ///
  /// In en, this message translates to:
  /// **'Only a preview. You would sign in first.'**
  String get linkPagesSignInFirst;

  /// No description provided for @linkPagesPayNow.
  ///
  /// In en, this message translates to:
  /// **'Pay {fee} now'**
  String linkPagesPayNow(String fee);

  /// No description provided for @linkPagesUpiSample.
  ///
  /// In en, this message translates to:
  /// **'Only a preview. This would open your UPI app.'**
  String get linkPagesUpiSample;

  /// No description provided for @linkPagesCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the visit'**
  String get linkPagesCancel;

  /// No description provided for @linkPagesCancelAsk.
  ///
  /// In en, this message translates to:
  /// **'Cancel this visit?'**
  String get linkPagesCancelAsk;

  /// No description provided for @linkPagesKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get linkPagesKeep;

  /// No description provided for @linkPagesCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. Nothing is booked.'**
  String get linkPagesCancelled;

  /// No description provided for @linkPagesBirthYear.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get linkPagesBirthYear;

  /// No description provided for @linkPagesBirthYearWhy.
  ///
  /// In en, this message translates to:
  /// **'So that only you open this visit.'**
  String get linkPagesBirthYearWhy;

  /// No description provided for @linkPagesYear.
  ///
  /// In en, this message translates to:
  /// **'Year of birth'**
  String get linkPagesYear;

  /// No description provided for @linkPagesWrongYear.
  ///
  /// In en, this message translates to:
  /// **'That is not the year the clinic has.'**
  String get linkPagesWrongYear;

  /// No description provided for @linkPagesOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the visit'**
  String get linkPagesOpen;

  /// No description provided for @linkPagesCodeEnded.
  ///
  /// In en, this message translates to:
  /// **'This code has ended'**
  String get linkPagesCodeEnded;

  /// No description provided for @linkPagesCodeEndedNote.
  ///
  /// In en, this message translates to:
  /// **'It opens once, for a day. Ask the clinic for a new one.'**
  String get linkPagesCodeEndedNote;

  /// No description provided for @linkPagesToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to your calendar'**
  String get linkPagesToCalendar;

  /// No description provided for @linkPagesVisitWith.
  ///
  /// In en, this message translates to:
  /// **'Visit, {doctor}'**
  String linkPagesVisitWith(String doctor);

  /// No description provided for @linkPagesGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get linkPagesGetApp;

  /// No description provided for @linkPagesGetAppWhy.
  ///
  /// In en, this message translates to:
  /// **'It asks how you are and reminds you'**
  String get linkPagesGetAppWhy;

  /// No description provided for @linkPagesNoStoreYet.
  ///
  /// In en, this message translates to:
  /// **'The app is not in the store yet'**
  String get linkPagesNoStoreYet;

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

  /// No description provided for @forDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String forDays(int n);

  /// No description provided for @goesOn.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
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
