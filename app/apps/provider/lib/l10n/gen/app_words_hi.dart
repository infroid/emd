// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_words.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppWordsHi extends AppWords {
  AppWordsHi([String locale = 'hi']) : super(locale);

  @override
  String get back => 'वापस';

  @override
  String get close => 'बंद करें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get loading => 'खुल रहा है…';

  @override
  String get slow => 'धीमा कनेक्शन';

  @override
  String get offlineTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get offlineBody => 'इंटरनेट से जुड़ें और फिर कोशिश करें।';

  @override
  String get faultTitle => 'यह नहीं हो पाया';

  @override
  String get faultBody => 'गड़बड़ी हमारी ओर से है। कृपया फिर कोशिश करें।';

  @override
  String get today => 'आज';

  @override
  String get tomorrow => 'कल';

  @override
  String get yesterday => 'बीता कल';

  @override
  String get tabToday => 'आज';

  @override
  String get tabInbox => 'फ़ॉलो-अप';

  @override
  String get set => 'तय करें';

  @override
  String get hour => 'घंटा';

  @override
  String get minute => 'मिनट';

  @override
  String get halfOfDay => 'सुबह या दोपहर बाद';

  @override
  String get day => 'दिन';

  @override
  String get month => 'महीना';

  @override
  String get year => 'साल';

  @override
  String get sessionEnded => 'आप साइन आउट हैं। फिर से साइन इन करें।';

  @override
  String get noInternet => 'इंटरनेट नहीं है';

  @override
  String noInternetSince(String at) {
    return 'इंटरनेट नहीं है, $at तक की जानकारी';
  }

  @override
  String get mayBeOld => 'इसमें कुछ जानकारी पुरानी हो सकती है';

  @override
  String mayBeOldSince(String at) {
    return 'इसमें कुछ जानकारी $at की है';
  }

  @override
  String get refresh => 'फिर लोड करें';

  @override
  String get needsInternet => 'इस पेज के लिए इंटरनेट चाहिए';

  @override
  String get needsInternetToo => 'इसके लिए इंटरनेट चाहिए';

  @override
  String get notLoaded => 'लोड नहीं हुआ';

  @override
  String get consultVisit => 'विज़िट';

  @override
  String get consultAskFirst => 'दवा लिखने से पहले पूछें';

  @override
  String get consultListening => 'सुन रहा है';

  @override
  String get consultWriting => 'लिखा जा रहा है';

  @override
  String get consultPaused => 'रुका हुआ';

  @override
  String get consultNotRecording => 'रिकॉर्डिंग नहीं हो रही';

  @override
  String get consultStart => 'शुरू करें';

  @override
  String get consultPause => 'रोकें';

  @override
  String consultAgreedAtCheckIn(String name) {
    return '$name ने आते समय रिकॉर्डिंग के लिए हाँ कहा।';
  }

  @override
  String get consultAudioDeleted => 'साइन करते ही ऑडियो मिट जाता है।';

  @override
  String consultAgrees(String name) {
    return '$name रिकॉर्डिंग के लिए राज़ी हैं';
  }

  @override
  String get consultAskFirstAudio => 'पहले पूछें। साइन करते ही ऑडियो मिट जाता है।';

  @override
  String get consultCannotRecord => 'यह ऐप अभी रिकॉर्ड नहीं कर सकता। पर्चा खुद लिखें।';

  @override
  String get consultNoMicrophone => 'माइक की अनुमति नहीं है। आप पर्चा फिर भी लिख सकते हैं।';

  @override
  String get consultOpenSettings => 'सेटिंग खोलें';

  @override
  String get consultNotUsable => 'वह रिकॉर्डिंग काम नहीं आई। कृपया खुद लिखें।';

  @override
  String consultUnsent(String time) {
    return '$time अभी लिखा नहीं गया। यह सिर्फ़ इस फ़ोन पर है।';
  }

  @override
  String get consultNotes => 'नोट';

  @override
  String get consultVitals => 'रीडिंग';

  @override
  String get consultVitalsAndHistory => 'रीडिंग और पुरानी जानकारी';

  @override
  String get consultTests => 'जाँच';

  @override
  String consultTestsMany(int n) {
    return 'जाँच, $n';
  }

  @override
  String get consultDraft => 'पर्चा बनाएँ';

  @override
  String get consultStopAndDraft => 'रोकें और पर्चा बनाएँ';

  @override
  String get consultIsSigned => 'इस विज़िट पर साइन हो चुका है';

  @override
  String get consultSeePrescription => 'पर्चा देखें';

  @override
  String get consultNothingHeard => 'अभी कुछ सुना नहीं।';

  @override
  String get consultYou => 'आप';

  @override
  String get consultOwnNote => 'आपका अपना नोट';

  @override
  String get consultOnlyClinic => 'इसे सिर्फ़ क्लिनिक देखता है';

  @override
  String get consultDeleteRecording => 'रिकॉर्डिंग मिटाएँ';

  @override
  String get consultDeleteTitle => 'रिकॉर्डिंग मिटाएँ?';

  @override
  String get consultDeleteAudio => 'ऑडियो और लिखा हुआ मिटेगा';

  @override
  String get consultDraftStays => 'पर्चा बना रहेगा';

  @override
  String get consultDeleteIt => 'मिटाएँ';

  @override
  String get consultDeleted => 'रिकॉर्डिंग मिट गई';

  @override
  String get consultNothingRecorded => 'अभी कुछ दर्ज नहीं।';

  @override
  String get consultHas => 'बीमारी';

  @override
  String get consultTakes => 'दवा';

  @override
  String get consultLastVisit => 'पिछली विज़िट';

  @override
  String consultWhatShared(String name) {
    return '$name ने क्या नोट किया';
  }

  @override
  String get consultSharedLogged => 'मरीज़ को दिखता है कि आपने देखा';

  @override
  String get consultTestsToOrder => 'कौन सी जाँच';

  @override
  String get consultAnotherTest => 'दूसरी जाँच';

  @override
  String get consultWhen => 'कब';

  @override
  String get consultNow => 'अभी';

  @override
  String consultInMonths(int n) {
    return '$n महीने में';
  }

  @override
  String consultIsAllergic(String name) {
    return 'क्या $name को किसी दवा से एलर्जी है?';
  }

  @override
  String get consultMedicine => 'दवा';

  @override
  String get consultMedicineHint => 'जैसे पेनिसिलिन';

  @override
  String get consultMoreThanOne => 'एक से ज़्यादा? बीच में कॉमा लगाएँ।';

  @override
  String get consultAllergyNeeded => 'दवा लिखें, या कोई पता नहीं चुनें';

  @override
  String get consultNoneKnown => 'कोई पता नहीं';

  @override
  String consultRemoveAllergy(String names) {
    return '$names की एलर्जी हटाएँ?';
  }

  @override
  String get consultRemove => 'हटाएँ';

  @override
  String get consultPrescription => 'पर्चा';

  @override
  String get consultMedicines => 'दवाएँ';

  @override
  String get consultAdd => 'जोड़ें';

  @override
  String get consultReady => 'आपके साइन के लिए तैयार';

  @override
  String get consultNothingWritten => 'अभी कुछ लिखा नहीं है';

  @override
  String consultIncompleteMany(int n) {
    return '$n लाइन अधूरी है';
  }

  @override
  String consultChangedMany(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n खुराकें बदलीं', one: '1 खुराक बदली');
    return '$_temp0';
  }

  @override
  String consultCannotStay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दवाएँ नहीं रह सकतीं',
      one: 'एक दवा नहीं रह सकती',
    );
    return '$_temp0';
  }

  @override
  String get consultAllergiesFirst => 'पहले एक सवाल';

  @override
  String get consultAiDraft => 'AI का लिखा पर्चा। हर लाइन देखें।';

  @override
  String get consultAiAddsNothing => 'जो देना है, जोड़ें। AI कुछ नहीं जोड़ता।';

  @override
  String get consultNothingUnderstood => 'कुछ समझ नहीं आया। जो देना है, जोड़ें।';

  @override
  String consultCheck(String medicine) {
    return '$medicine देखें';
  }

  @override
  String get consultAskAllergies => 'एलर्जी के बारे में पूछें';

  @override
  String get consultSign => 'साइन करें';

  @override
  String consultHit(String medicine, String allergy) {
    return '$medicine और $allergy की एलर्जी';
  }

  @override
  String get consultChangeOrRemove => 'साइन से पहले इसे बदलें या हटाएँ।';

  @override
  String get consultClashesNotChecked => 'दवाओं का आपसी टकराव नहीं जाँचा गया।';

  @override
  String consultNoneByName(String allergy) {
    return 'नाम की खोज: $allergy नहीं';
  }

  @override
  String get consultBrandsNotChecked => 'ब्रांड, टकराव नहीं जाँचे';

  @override
  String get consultNew => 'नई';

  @override
  String get consultIncomplete => 'अधूरी';

  @override
  String consultPerDay(String was, String now) {
    return 'पहले रोज़ $was, अब $now';
  }

  @override
  String consultWas(String dose) {
    return 'पहले $dose';
  }

  @override
  String consultYouSaid(String words) {
    return 'आपने कहा “$words”';
  }

  @override
  String get consultFromVisit => 'इस विज़िट में सुना';

  @override
  String get consultYouTyped => 'आपने लिखा';

  @override
  String get consultFromLast => 'पिछले पर्चे से';

  @override
  String get consultNotAsLast => 'पिछली बार जैसी नहीं।';

  @override
  String get consultNotAsHeard => 'जैसा सुना था, वैसा नहीं।';

  @override
  String get consultNoLength => 'कब तक, यह नहीं लिखा';

  @override
  String get consultConfirmDose => 'यह खुराक सही है';

  @override
  String consultConfirmed(String medicine) {
    return '$medicine की खुराक पक्की';
  }

  @override
  String get consultChange => 'बदलें';

  @override
  String consultRemoved(String medicine) {
    return '$medicine हटाई';
  }

  @override
  String get consultAddMedicine => 'दवा जोड़ें';

  @override
  String get consultAddMedicineNow => 'दवा जोड़ें';

  @override
  String consultIsAllergicTo(String name, String allergy) {
    return '$name को $allergy से एलर्जी है';
  }

  @override
  String get consultNameNeeded => 'नाम लिखें';

  @override
  String get consultStrength => 'ताकत';

  @override
  String get consultStrengthHint => 'जैसे 500 mg';

  @override
  String get consultStrengthNeeded => 'ताकत लिखें';

  @override
  String get consultAmount => 'हर बार कितनी';

  @override
  String get consultAmountNeeded => 'संख्या लिखें, जैसे 1 या 0.5';

  @override
  String get consultUnit => 'किसकी';

  @override
  String get consultUnitHint => 'गोली, ml, बूँदें';

  @override
  String get consultUnitNeeded => 'गोली, ml या कुछ और चुनें';

  @override
  String get consultTimesNeeded => 'कब लेनी है चुनें, या नीचे लिखें';

  @override
  String get consultFood => 'खाना';

  @override
  String get consultGoesOn => 'बिना रुके जारी';

  @override
  String get consultGoesOnNote => 'जब तक आप बंद न करें';

  @override
  String get consultDays => 'कितने दिन';

  @override
  String get consultDaysNeeded => 'कितने दिन, यह लिखें';

  @override
  String get consultAnythingElse => 'और कुछ';

  @override
  String get consultAnythingHint => 'जैसे सिर्फ़ ज़रूरत पर';

  @override
  String get consultAlsoOnIt => 'पर्चे पर और';

  @override
  String get consultDiagnosis => 'बीमारी';

  @override
  String get consultAddDiagnosis => 'बीमारी जोड़ें';

  @override
  String get consultAnotherDiagnosis => 'दूसरी बीमारी';

  @override
  String consultSuspected(String diagnosis) {
    return '$diagnosis, शक है';
  }

  @override
  String get consultOnlySuspected => 'सिर्फ़ शक है';

  @override
  String get consultTestsNow => 'जाँच, अभी';

  @override
  String consultTestsInMonths(int n) {
    return 'जाँच, $n महीने में';
  }

  @override
  String get consultAddTest => 'जाँच जोड़ें';

  @override
  String get consultAdvice => 'सलाह';

  @override
  String get consultAddAdvice => 'सलाह जोड़ें';

  @override
  String get consultWhatToDo => 'उन्हें क्या करना है?';

  @override
  String get consultNextVisit => 'अगली विज़िट';

  @override
  String get consultAddNext => 'अगली विज़िट जोड़ें';

  @override
  String consultNextIn(int n) {
    return 'अगली विज़िट $n दिन में';
  }

  @override
  String get consultReminderOn => 'याद दिलाना चालू';

  @override
  String get consultReminderOff => 'याद दिलाना बंद';

  @override
  String get consultNone => 'नहीं';

  @override
  String get consultRemindPatient => 'मरीज़ को याद दिलाएँ';

  @override
  String consultAround(String date) {
    return '$date को';
  }

  @override
  String consultSignFor(String name) {
    return '$name के लिए साइन करें?';
  }

  @override
  String consultSignAndSend(String name) {
    return 'साइन करके $name को भेजें';
  }

  @override
  String get consultAllergies => 'एलर्जी';

  @override
  String get consultLookAgain => 'पर्चा बदल गया है। साइन नहीं हुआ। फिर देखें।';

  @override
  String get consultNotTheDoctor => 'सिर्फ़ इस विज़िट के डॉक्टर साइन कर सकते हैं।';

  @override
  String get consultNotSigned => 'न साइन हुआ, न भेजा गया';

  @override
  String get consultSigned => 'साइन हुआ';

  @override
  String consultCanOpen(String name) {
    return '$name अब पर्चा खोल सकते हैं।';
  }

  @override
  String get consultRecordingDeleted => 'रिकॉर्डिंग मिट गई है।';

  @override
  String get consultNextPatient => 'अगला मरीज़';

  @override
  String get consultBackToToday => 'आज पर वापस';

  @override
  String consultSeeItAs(String name) {
    return '$name की तरह देखें';
  }

  @override
  String get consultShared => 'साझा पेज';

  @override
  String get consultStartVisit => 'विज़िट शुरू करें';

  @override
  String consultSharedUntil(String time) {
    return '$time तक साझा';
  }

  @override
  String get consultNotShared => 'यह पेज साझा नहीं है';

  @override
  String get consultNotSharedNote => 'मरीज़ ने इसे साझा नहीं किया, या बंद कर दिया।';

  @override
  String consultSince(String date) {
    return '$date से';
  }

  @override
  String consultSinceUnchecked(String date) {
    return '$date से, जाँचा नहीं गया';
  }

  @override
  String get consultAll => 'सभी';

  @override
  String get consultAllMeasures => 'सभी माप';

  @override
  String get consultPressure => 'बीपी';

  @override
  String get consultMeasuredAtHome => 'घर पर नापा, जाँचा नहीं गया';

  @override
  String get consultDosesTaken => 'खुराकें';

  @override
  String consultOfDoses(int n) {
    return '$n खुराकों में से';
  }

  @override
  String consultReadings(int n) {
    return '$n रीडिंग';
  }

  @override
  String get consultNoChange => 'वही है';

  @override
  String consultBefore(String value) {
    return 'पहले $value';
  }

  @override
  String consultBand(String name, String low, String high) {
    return '$name, लक्ष्य $low से $high';
  }

  @override
  String consultSayLine(String name, int n, String first, String last) {
    return '$name, $n रीडिंग, $first से $last';
  }

  @override
  String get consultTalkAbout => 'इन पर बात करें';

  @override
  String consultLastTested(String date) {
    return 'पिछली $date';
  }

  @override
  String get consultTestDue => 'यहाँ कभी जाँच नहीं हुई';

  @override
  String consultScan(String name) {
    return '$name इसे 24 घंटे में एक बार स्कैन करें।';
  }

  @override
  String consultCode(String name) {
    return '$name की विज़िट का कोड';
  }

  @override
  String dayOver(String date, int seen, int waiting) {
    return '$date, $seen देखे, $waiting इंतज़ार में';
  }

  @override
  String daySayDial(String name, int seen, int left) {
    return 'अब $name की बारी है। आज $seen देखे, $left बाकी';
  }

  @override
  String get dayStart => 'विज़िट शुरू करें';

  @override
  String get dayFeeDue => 'फ़ीस बाकी';

  @override
  String get dayNotHere => 'अभी नहीं आए';

  @override
  String dayRepliesNeedYou(int n) {
    return '$n जवाब आपको देखने हैं';
  }

  @override
  String get dayRepliesMissing => 'जवाब लोड नहीं हुए';

  @override
  String get dayAfterThat => 'इसके बाद';

  @override
  String get dayNobody => 'कोई इंतज़ार में नहीं है';

  @override
  String get dayAddWalkIn => 'बिना बुकिंग वाला मरीज़ जोड़ें';

  @override
  String get dayNextFree => 'अगला खाली समय';

  @override
  String get dayName => 'नाम';

  @override
  String get dayNameNeeded => 'नाम लिखें';

  @override
  String get dayReason => 'वजह, अगर बताएँ';

  @override
  String get dayReasonHint => 'जैसे खाँसी';

  @override
  String get dayAddToQueue => 'लाइन में जोड़ें';

  @override
  String dayInQueue(String name, String time) {
    return '$name $time के लिए लाइन में हैं';
  }

  @override
  String get dayAgeNotRecorded => 'उम्र दर्ज नहीं';

  @override
  String get dayHereWaiting => 'आ गए, इंतज़ार में';

  @override
  String get dayNotHereSign => 'अभी नहीं आए';

  @override
  String dayBookedOn(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'app': 'ऐप पर बुक',
      'website': 'वेबसाइट पर बुक',
      'other': 'बिना बुकिंग आए',
    });
    return '$_temp0';
  }

  @override
  String dayFee(String state, String amount) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'due': '$amount बाकी',
      'paid': '$amount मिले',
      'back': '$amount लौटाए',
      'other': '$amount',
    });
    return '$_temp0';
  }

  @override
  String get dayTakeNext => 'अगला यही';

  @override
  String dayIsNext(String name) {
    return 'अब $name की बारी है';
  }

  @override
  String get dayFollowUps => 'फ़ॉलो-अप';

  @override
  String get dayShow => 'दिखाएँ';

  @override
  String get dayNeedsYou => 'ज़रूरी';

  @override
  String get dayRoutine => 'सामान्य';

  @override
  String get dayRedFlag => 'खतरे का संकेत हो सकता है';

  @override
  String dayRedFlagWith(String symptoms) {
    return 'खतरे का संकेत हो सकता है: $symptoms';
  }

  @override
  String get dayPleaseReview => 'कृपया देखें';

  @override
  String get dayAMessage => 'एक संदेश';

  @override
  String daySaySymptoms(String name, String symptoms) {
    return '$name: $symptoms';
  }

  @override
  String dayNewSince(String symptoms) {
    return 'विज़िट के बाद नया: $symptoms।';
  }

  @override
  String dayStillThere(int n, String symptoms) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n दिन बाद भी है: $symptoms।',
      zero: 'ठीक नहीं हुआ: $symptoms।',
    );
    return '$_temp0';
  }

  @override
  String get dayFeelsWorse => 'तबीयत और खराब है।';

  @override
  String dayStarted(String names) {
    return '$names शुरू हुई।';
  }

  @override
  String dayYouCalled(String ago) {
    return 'आपने $ago कॉल खोला।';
  }

  @override
  String dayYouWrote(String ago) {
    return 'आपने $ago लिखा।';
  }

  @override
  String dayOfferOpen(String time) {
    return '$time का समय दिया है, जवाब नहीं आया।';
  }

  @override
  String dayOfferTaken(String name, String time) {
    return '$name $time पर आएँगे।';
  }

  @override
  String dayOfferOther(String name, String time) {
    return '$name $time पर नहीं आ सकते।';
  }

  @override
  String dayCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String dayCallAgain(String name) {
    return '$name को फिर कॉल करें';
  }

  @override
  String dayOpenReadings(String name) {
    return '$name की रीडिंग खोलें';
  }

  @override
  String dayWriteTo(String name) {
    return '$name को लिखें';
  }

  @override
  String get dayMarkDone => 'पूरा हुआ';

  @override
  String get dayOffer => 'आज का समय दें';

  @override
  String dayOffered(String time) {
    return '$time का समय दिया';
  }

  @override
  String get dayNoTimeToday => 'आज कोई खाली समय नहीं बचा';

  @override
  String get dayFollowUpOff => 'मरीज़ ने संदेश बंद किए हैं। कृपया कॉल करें।';

  @override
  String dayIsDone(String name) {
    return '$name का जवाब पूरा हुआ';
  }

  @override
  String dayNeedsAgain(String name) {
    return '$name का जवाब फिर देखना है';
  }

  @override
  String get dayThen => 'फिर';

  @override
  String get dayAiSorts => 'AI सिर्फ़ छाँटता और अनुवाद करता है। सलाह ख़ुद कभी नहीं भेजता।';

  @override
  String get dayNoReply => 'कोई जवाब बाकी नहीं है';

  @override
  String get dayAiCanMiss => 'AI इन्हें छाँटता है और चूक सकता है।';

  @override
  String get daySeeRoutine => 'सामान्य जवाब देखें';

  @override
  String get dayOnTrack => 'सब ठीक';

  @override
  String get dayAsPlanned => 'दवा समय पर ली';

  @override
  String dayOnTrackMany(int n) {
    return '$n मरीज़ ठीक चल रहे हैं';
  }

  @override
  String get dayOnTrackNote => 'दवा समय पर ली। AI ने इन्हें छाँटा है और गलत हो सकता है।';

  @override
  String get dayReadAll => 'सब पढ़ लिया';

  @override
  String dayMarkedRead(int n) {
    return '$n पढ़े हुए माने गए';
  }

  @override
  String get dayRefills => 'दवा दोबारा चाहिए';

  @override
  String get dayRefillsNote => 'पहले खुराक और पिछली विज़िट देखें।';

  @override
  String dayRefillOf(String name, String date) {
    return '$name, $date को देखा';
  }

  @override
  String dayRefillNoVisit(String name) {
    return '$name, कोई विज़िट दर्ज नहीं';
  }

  @override
  String dayApprove(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n को मंज़ूरी दें',
      one: 'मंज़ूरी दें',
      zero: 'मंज़ूरी दें',
    );
    return '$_temp0';
  }

  @override
  String dayApproved(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n को मंज़ूरी दी', one: 'मंज़ूरी दी');
    return '$_temp0';
  }

  @override
  String dayRefillDone(String medicine) {
    return '$medicine, दोबारा लेने की मंज़ूरी';
  }

  @override
  String get dayReadDone => 'पढ़ लिया';

  @override
  String get dayNoRoutine => 'कोई सामान्य जवाब नहीं';

  @override
  String get dayNothingDone => 'अभी कुछ पूरा नहीं हुआ';

  @override
  String dayPutBack(String name) {
    return '$name को वापस रखें';
  }

  @override
  String get dayToCall => 'कॉल करना है';

  @override
  String get dayWithoutApp => 'हाल-चाल, ऐप नहीं';

  @override
  String get dayToCallNote => 'हाल-चाल पूछना है, और उनके पास ऐप नहीं है।';

  @override
  String get dayNoNumber => 'फ़ोन नंबर नहीं';

  @override
  String dayVisitedOn(String date) {
    return 'विज़िट $date को';
  }

  @override
  String get daySeen => 'देख लिया, घंटी बंद करें';

  @override
  String daySeenAt(String ago) {
    return '$ago देखा';
  }

  @override
  String get linkPagesMessage => 'मैसेज';

  @override
  String get linkPagesSend => 'भेजें';

  @override
  String linkPagesCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get linkPagesSample => 'नमूना चैट';

  @override
  String get linkPagesNothingSent => 'यहाँ से कुछ भेजा नहीं जाता';

  @override
  String get linkPagesNobodyCalled => 'सिर्फ़ नमूना है। किसी को कॉल नहीं होती।';

  @override
  String get linkPagesAnswers => 'जवाब';

  @override
  String linkPagesFromDoctor(String time) {
    return '$time, डॉक्टर की ओर से';
  }

  @override
  String linkPagesAutomatic(String time) {
    return '$time, अपने आप';
  }

  @override
  String linkPagesDayAfter(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'विज़िट के बाद दिन $n', zero: 'विज़िट का दिन');
    return '$_temp0';
  }

  @override
  String get linkPagesChat => 'चैट';

  @override
  String get linkPagesNoChat => 'यह चैट यहाँ नहीं है';

  @override
  String get linkPagesNoChatNote => 'शायद यह फ़ॉलो-अप की सूची से पुरानी है।';

  @override
  String get linkPagesMessagesOff => 'इन्होंने मैसेज बंद किए हैं। कॉल करें।';

  @override
  String get linkPagesYourVisit => 'आपकी विज़िट';

  @override
  String get linkPagesNoVisit => 'इस लिंक पर कोई विज़िट नहीं है';

  @override
  String get linkPagesNoVisitNote => 'क्लिनिक से लिंक फिर भेजने को कहें।';

  @override
  String get linkPagesDailyTablets => 'गोलियाँ';

  @override
  String get linkPagesMedicines => 'दवाएँ';

  @override
  String get linkPagesReminders => 'याद दिलाना';

  @override
  String get linkPagesOn => 'चालू';

  @override
  String get linkPagesOff => 'बंद';

  @override
  String linkPagesSomeOn(int n, int all) {
    return '$all में से $n';
  }

  @override
  String get linkPagesAskAmount => 'मात्रा यहाँ नहीं लिखी है। क्लिनिक से पूछें।';

  @override
  String get linkPagesClose => 'बंद करें';

  @override
  String get linkPagesRemindMe => 'मुझे याद दिलाएँ';

  @override
  String get linkPagesTapForTime => 'समय बदलने के लिए लाइन दबाएँ';

  @override
  String get linkPagesRemindersGoOn => 'बंद करने तक याद दिलाया जाएगा।';

  @override
  String get linkPagesNoNotifications => 'फ़ोन ने नोटिफ़िकेशन की इजाज़त नहीं दी, इसलिए कुछ चालू नहीं हुआ।';

  @override
  String get linkPagesOpenSettings => 'फ़ोन की सेटिंग खोलें';

  @override
  String get linkPagesNext => 'अगली विज़िट';

  @override
  String get linkPagesBooked => 'बुक है';

  @override
  String get linkPagesCallToChange => 'बदलने के लिए कॉल करें';

  @override
  String get linkPagesCheckIn => 'हाल-चाल';

  @override
  String get linkPagesSent => 'भेज दिया';

  @override
  String linkPagesLog(String measure) {
    String _temp0 = intl.Intl.selectLogic(measure, {'glucose': 'शुगर लिखें', 'other': 'रीडिंग लिखें'});
    return '$_temp0';
  }

  @override
  String get linkPagesTests => 'जाँच';

  @override
  String linkPagesInMonths(int n) {
    return '$n महीने में';
  }

  @override
  String linkPagesTestsBy(String date) {
    return 'जाँच, $date तक';
  }

  @override
  String get linkPagesAnyLab => 'आपकी पसंद की लैब में';

  @override
  String get linkPagesMyRecord => 'आपका रिकॉर्ड';

  @override
  String get linkPagesWhoSees => 'कौन देखता है';

  @override
  String linkPagesDoctorGets(String doctor) {
    return 'हाल-चाल $doctor को मिलता है।';
  }

  @override
  String get linkPagesAdvice => 'सलाह';

  @override
  String linkPagesTranslated(String original) {
    return 'मशीन का अनुवाद। असल में लिखा है: $original';
  }

  @override
  String linkPagesSignedBy(String doctor) {
    return '$doctor के हस्ताक्षर';
  }

  @override
  String get linkPagesPrescription => 'पर्ची';

  @override
  String get linkPagesDownload => 'पर्ची डाउनलोड करें';

  @override
  String get linkPagesValue => 'रीडिंग';

  @override
  String linkPagesValueIn(String unit) {
    return 'रीडिंग, $unit में';
  }

  @override
  String get linkPagesNumberNeeded => 'नंबर लिखें';

  @override
  String linkPagesNumberBetween(String low, String high) {
    return '$low से $high के बीच का नंबर लिखें';
  }

  @override
  String get linkPagesOnlyHere => 'सिर्फ़ इसी फ़ोन पर रहेगा';

  @override
  String get linkPagesSavedHere => 'इस फ़ोन पर सेव हुआ';

  @override
  String linkPagesDayCheckIn(int n) {
    return 'दिन $n का हाल-चाल';
  }

  @override
  String linkPagesStep(int at, int of) {
    return '$of में से चरण $at';
  }

  @override
  String get linkPagesHowAreYou => 'अब तबीयत कैसी है?';

  @override
  String linkPagesDaysOn(int n, String medicine) {
    return '$medicine के $n दिन';
  }

  @override
  String linkPagesSinceVisit(String date) {
    return '$date की विज़िट के बाद से';
  }

  @override
  String get linkPagesAnyOfThese => 'इनमें से कुछ हुआ?';

  @override
  String get linkPagesAllThatFit => 'जो भी हुआ हो, चुनें';

  @override
  String get linkPagesNoneOfThese => 'इनमें से कोई नहीं';

  @override
  String linkPagesAnythingElse(String doctor) {
    return '$doctor से और कुछ कहना है?';
  }

  @override
  String get linkPagesCanBeEmpty => 'खाली छोड़ सकते हैं';

  @override
  String get linkPagesYourWords => 'अपने शब्दों में';

  @override
  String get linkPagesUnwell => 'बेहोशी या बहुत ख़राब हाल?';

  @override
  String get linkPagesUnwellNow => 'अभी 112 पर कॉल करें या पास के अस्पताल जाएँ।';

  @override
  String get linkPagesUnwellNoWait => '112 पर कॉल करें या पास के अस्पताल जाएँ। जवाब का इंतज़ार न करें।';

  @override
  String get linkPagesNextStep => 'आगे';

  @override
  String linkPagesSendTo(String doctor) {
    return '$doctor को भेजें';
  }

  @override
  String linkPagesSentTo(String doctor) {
    return '$doctor को भेजा गया';
  }

  @override
  String get linkPagesNotRead => 'हो सकता है डॉक्टर ने अभी न पढ़ा हो।';

  @override
  String get linkPagesWhoCanSee => 'आपका रिकॉर्ड कौन देख सकता है';

  @override
  String linkPagesUntil(String date) {
    return '$date तक';
  }

  @override
  String get linkPagesNeverOpened => 'अभी तक नहीं खोला';

  @override
  String linkPagesKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'विज़िट',
      'prescription': 'पर्चियाँ',
      'diagnosticReport': 'लैब रिपोर्ट',
      'wellness': 'घर की रीडिंग',
      'immunization': 'टीके',
      'invoice': 'बिल',
      'dischargeSummary': 'अस्पताल में भर्ती',
      'other': 'दूसरे काग़ज़',
    });
    return '$_temp0';
  }

  @override
  String get linkPagesNobody => 'अब कोई नहीं देख सकता';

  @override
  String get linkPagesNobodyNote => 'जो देखा या सहेजा जा चुका है, वह उनके पास रहेगा।';

  @override
  String get linkPagesWhoSaw => 'आपके रिकॉर्ड किसने देखे';

  @override
  String get linkPagesLastTimeOnly => 'यहाँ सिर्फ़ आख़िरी बार का समय है';

  @override
  String get linkPagesIfYouAgree => 'केवल आपकी सहमति से';

  @override
  String linkPagesCheckInsUntil(String date) {
    return 'हाल-चाल, $date तक';
  }

  @override
  String get linkPagesSayFollowUp => 'क्लिनिक से याद दिलाना और हाल-चाल';

  @override
  String get linkPagesImprove => 'EMD को बेहतर बनाना';

  @override
  String get linkPagesAnonymised => 'आपके डेटा से, नाम हटाकर';

  @override
  String get linkPagesSayImprove => 'आपके डेटा से, नाम हटाकर, EMD को बेहतर बनाना';

  @override
  String linkPagesNowSees(String name, int n, int all) {
    return '$name अब $all में से $n तरह के रिकॉर्ड देख सकता है';
  }

  @override
  String linkPagesStop(String name) {
    return '$name को रोकें?';
  }

  @override
  String get linkPagesStopNote => 'आगे वे कुछ नहीं देख पाएँगे। जो देखा या सहेजा जा चुका है, वह उनके पास रहेगा।';

  @override
  String get linkPagesWithdrawAccess => 'पहुँच वापस लें';

  @override
  String get linkPagesKeepSharing => 'साझा रखें';

  @override
  String linkPagesStopped(String name) {
    return '$name अब आपका रिकॉर्ड नहीं देख सकता';
  }

  @override
  String get linkPagesChange => 'बदलें';

  @override
  String get linkPagesWithdraw => 'वापस लें';

  @override
  String get linkPagesOrderOnly => 'सिर्फ़ जाँच का ऑर्डर';

  @override
  String get linkPagesWhy => 'क्यों';

  @override
  String get linkPagesEnds => 'कब तक';

  @override
  String get linkPagesLastUsed => 'आख़िरी बार खोला';

  @override
  String get linkPagesTreatment => 'इस क्लिनिक में आपका इलाज';

  @override
  String linkPagesToRun(String tests) {
    return 'डॉक्टर की लिखी जाँच करने के लिए: $tests';
  }

  @override
  String get linkPagesWhatCanTheySee => 'वे क्या देख सकते हैं?';

  @override
  String get linkPagesNothingChosen => 'कुछ भी साझा न करना हो तो पीछे जाकर वापस लें।';

  @override
  String get linkPagesInTheApp => 'ऐप में';

  @override
  String get linkPagesBook => 'विज़िट बुक करें';

  @override
  String get linkPagesPickTime => 'समय चुनें';

  @override
  String get linkPagesFreeTimes => 'खाली समय';

  @override
  String get linkPagesNoTimes => 'कोई खाली समय नहीं';

  @override
  String get linkPagesNoTimesNote => 'कृपया क्लिनिक को कॉल करें।';

  @override
  String get linkPagesEmergency => 'आपातकाल? 112 पर कॉल करें।';

  @override
  String get linkPagesWhoFor => 'विज़िट किसके लिए है?';

  @override
  String get linkPagesName => 'नाम';

  @override
  String get linkPagesNameNeeded => 'नाम लिखें';

  @override
  String get linkPagesPhone => 'फ़ोन';

  @override
  String get linkPagesPhoneWhy => 'सिर्फ़ इस विज़िट के लिए';

  @override
  String get linkPagesPhoneNeeded => '10 अंक लिखें';

  @override
  String get linkPagesBookIt => 'बुक करें';

  @override
  String linkPagesBookFor(String fee) {
    return 'बुक करें, $fee';
  }

  @override
  String get linkPagesTimeTaken => 'यह समय अभी किसी ने ले लिया। दूसरा चुनें।';

  @override
  String linkPagesPayThere(String fee) {
    return '$fee, क्लिनिक में दें';
  }

  @override
  String linkPagesCallsYou(String phone) {
    return 'क्लिनिक $phone पर कॉल करेगा';
  }

  @override
  String get linkPagesShareRecords => 'अपने रिकॉर्ड साझा करें';

  @override
  String get linkPagesShareRecordsNote => 'इस क्लिनिक से, इस विज़िट के लिए। कभी भी वापस लें।';

  @override
  String get linkPagesSignInFirst => 'सिर्फ़ झलक। पहले साइन इन करना होगा।';

  @override
  String linkPagesPayNow(String fee) {
    return 'अभी $fee दें';
  }

  @override
  String get linkPagesUpiSample => 'सिर्फ़ झलक। यहाँ आपका UPI ऐप खुलेगा।';

  @override
  String get linkPagesCancel => 'विज़िट रद्द करें';

  @override
  String get linkPagesCancelAsk => 'यह विज़िट रद्द करें?';

  @override
  String get linkPagesKeep => 'रहने दें';

  @override
  String get linkPagesCancelled => 'रद्द हुआ। कुछ बुक नहीं है।';

  @override
  String get linkPagesBirthYear => 'आपका जन्म कब हुआ?';

  @override
  String get linkPagesBirthYearWhy => 'ताकि यह विज़िट सिर्फ़ आप खोलें।';

  @override
  String get linkPagesYear => 'जन्म का साल';

  @override
  String get linkPagesWrongYear => 'क्लिनिक के पास यह साल नहीं है।';

  @override
  String get linkPagesOpen => 'विज़िट खोलें';

  @override
  String get linkPagesCodeEnded => 'यह कोड अब नहीं चलता';

  @override
  String get linkPagesCodeEndedNote => 'यह एक दिन में एक बार खुलता है। क्लिनिक से नया माँगें।';

  @override
  String get linkPagesToCalendar => 'अपने कैलेंडर में जोड़ें';

  @override
  String linkPagesVisitWith(String doctor) {
    return 'विज़िट, $doctor';
  }

  @override
  String get linkPagesGetApp => 'ऐप लें';

  @override
  String get linkPagesGetAppWhy => 'यह हाल पूछता है और याद दिलाता है';

  @override
  String get linkPagesNoStoreYet => 'ऐप अभी स्टोर में नहीं है';

  @override
  String get walkIn => 'बिना बुकिंग';

  @override
  String get thePatient => 'मरीज़';

  @override
  String get thePatientFirst => 'मरीज़';

  @override
  String sex(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'female': 'महिला', 'male': 'पुरुष', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String get agoNow => 'अभी';

  @override
  String agoMinutes(int n) {
    return '$n मिनट पहले';
  }

  @override
  String agoHours(int n) {
    return '$n घंटे पहले';
  }

  @override
  String dayNumber(int n) {
    return 'दिन $n';
  }

  @override
  String allergyTo(String names) {
    return '$names से एलर्जी';
  }

  @override
  String get allergyNone => 'कोई एलर्जी पता नहीं';

  @override
  String get allergyNotAsked => 'एलर्जी दर्ज नहीं';

  @override
  String prescribedUnit(String unit, num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'गोलियाँ', one: 'गोली');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'बूँदें', one: 'बूँद');
    String _temp2 = intl.Intl.selectLogic(unit, {
      'tablet': '$_temp0',
      'capsule': 'कैप्सूल',
      'lozenge': 'चूसने की गोली',
      'suppository': 'सपोसिटरी',
      'patch': 'पैच',
      'drop': '$_temp1',
      'puff': 'पफ',
      'spray': 'स्प्रे',
      'ml': 'ml',
      'g': 'g',
      'unit': 'यूनिट',
      'dose': 'खुराक',
      'other': '$unit',
    });
    return '$_temp2';
  }

  @override
  String prescribedFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'beforeFood': 'खाने से पहले',
      'withFood': 'खाने के साथ',
      'afterFood': 'खाने के बाद',
      'other': '$food',
    });
    return '$_temp0';
  }

  @override
  String dayPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'morning': 'सुबह',
      'midday': 'दोपहर',
      'evening': 'शाम',
      'night': 'रात',
      'other': '$part',
    });
    return '$_temp0';
  }

  @override
  String forDays(int n) {
    return '$n दिन';
  }

  @override
  String get goesOn => 'जारी';

  @override
  String symptom(String symptom) {
    String _temp0 = intl.Intl.selectLogic(symptom, {
      'dizzy': 'चक्कर',
      'shakyOrSweaty': 'कँपकँपी या पसीना',
      'nausea': 'जी मिचलाना',
      'vomiting': 'उल्टी',
      'skippedDose': 'खुराक छूटी',
      'fever': 'बुखार',
      'other': '$symptom',
    });
    return '$_temp0';
  }

  @override
  String feeling(String feeling) {
    String _temp0 = intl.Intl.selectLogic(feeling, {
      'better': 'बेहतर',
      'same': 'वैसा ही',
      'worse': 'और खराब',
      'other': '$feeling',
    });
    return '$_temp0';
  }

  @override
  String get save => 'सेव करें';

  @override
  String get done => 'हो गया';

  @override
  String get notYet => 'अभी नहीं';

  @override
  String sayTabInbox(int n) {
    return 'फ़ॉलो-अप, $n जवाब आपको देखने हैं';
  }
}
