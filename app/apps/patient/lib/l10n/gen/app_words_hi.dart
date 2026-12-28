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
  String get offlineSaved => 'ऑफ़लाइन, सहेजी हुई कॉपी';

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
  String get tabHome => 'होम';

  @override
  String get tabRecords => 'रिकॉर्ड';

  @override
  String get tabSos => 'SOS';

  @override
  String get tabDoctors => 'डॉक्टर';

  @override
  String get tabYou => 'आप';

  @override
  String get sayTabSos => 'SOS, आपातकालीन मदद';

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
  String get homeMorning => 'सुप्रभात';

  @override
  String get homeAfternoon => 'नमस्ते';

  @override
  String get homeEvening => 'शुभ संध्या';

  @override
  String get homeNotifications => 'सूचनाएँ';

  @override
  String homeNewNotifications(int n) {
    return 'सूचनाएँ, $n नई';
  }

  @override
  String get homeDosesToday => 'आज की खुराकें';

  @override
  String get homeTake => 'लें';

  @override
  String homeDoseDue(String strength, String time) {
    return '$strength, समय $time';
  }

  @override
  String homeSayTake(String medicine, String strength, String time) {
    return '$medicine $strength लें, समय $time';
  }

  @override
  String homeSayTakeLate(String medicine, String strength, String time) {
    return '$medicine $strength लें, $time से बाकी';
  }

  @override
  String get homeUpToDate => 'सब ली हुई';

  @override
  String get homeAllDone => 'आज की सब हो गईं';

  @override
  String homeNextDose(String medicine, String time) {
    return '$medicine, $time';
  }

  @override
  String homeTakenOf(int taken, int all) {
    return '$all में से $taken ली';
  }

  @override
  String get homeNoAmount => 'खुराक दर्ज नहीं, डॉक्टर से पूछें';

  @override
  String get homeNoDoses => 'आपकी दवाएँ यहाँ दिखेंगी';

  @override
  String get homeAddMedicine => 'दवा जोड़ें';

  @override
  String get homeMyHealth => 'मेरी सेहत';

  @override
  String get homeAllMedicines => 'सभी दवाएँ';

  @override
  String homeDoseTaken(String time) {
    return '$time पर ली';
  }

  @override
  String homeDoseLate(String time) {
    return 'देर, $time';
  }

  @override
  String homeDoseLater(String time) {
    return 'समय $time';
  }

  @override
  String get homeReadAll => 'सब पढ़ा हुआ करें';

  @override
  String get homeAllRead => 'सब पढ़ लिया';

  @override
  String get homeNoNews => 'कुछ नया नहीं';

  @override
  String get homeNew => 'नया';

  @override
  String get homeEarlier => 'पहले';

  @override
  String homeNewsResult(String name) {
    return '$name आ गई';
  }

  @override
  String get homeNewsVisit => 'मुलाकात पक्की';

  @override
  String homeNewsAsked(String who) {
    return '$who रिकॉर्ड माँग रहे हैं';
  }

  @override
  String homeNewsSeen(String who) {
    return '$who ने देखा';
  }

  @override
  String get homeNewsSynced => 'रिकॉर्ड अपडेट हैं';

  @override
  String get homeNewsEmergency => 'आपातकालीन पहुँच का उपयोग';

  @override
  String homeNewsBody(String part) {
    return '$part में बदलाव';
  }

  @override
  String get homeNewsCopy => 'आपके डेटा की कॉपी तैयार है';

  @override
  String homeNewsLow(String medicine, String amount) {
    return '$medicine, $amount बची';
  }

  @override
  String homeConsentEnds(String day) {
    return 'सहमति $day तक';
  }

  @override
  String get homeActivity => 'गतिविधि';

  @override
  String get homeNoActivity => 'अभी कुछ नहीं हुआ';

  @override
  String get homeWhoSaw => 'मेरे रिकॉर्ड किसने देखे';

  @override
  String homeEventAdded(String name) {
    return '$name जोड़ी गई';
  }

  @override
  String homeEventFetched(String name) {
    return '$name मँगवाई गई';
  }

  @override
  String homeEventShared(String who) {
    return '$who के साथ साझा';
  }

  @override
  String homeEventRefill(String medicine) {
    return '$medicine रिफ़िल';
  }

  @override
  String get homeEventVisit => 'मुलाकात पक्की';

  @override
  String get homeEventTest => 'SOS जाँच';

  @override
  String get homeEventSynced => 'रिकॉर्ड अपडेट हुए';

  @override
  String get homeSearch => 'खोजें';

  @override
  String get homeSearchAll => 'रिकॉर्ड, डॉक्टर, दवाएँ';

  @override
  String get homeSearchRecords => 'अपने रिकॉर्ड खोजें';

  @override
  String get homeSearchDoctors => 'डॉक्टर या विशेषता';

  @override
  String get homeSearchMedicines => 'दवा का नाम';

  @override
  String get homeRecent => 'हाल की खोज';

  @override
  String get homeForget => 'मिटाएँ';

  @override
  String homeNothingFor(String text) {
    return '“$text” के लिए कुछ नहीं';
  }

  @override
  String get homeCheckSpelling => 'वर्तनी देखें, या दूसरा नाम आज़माएँ।';

  @override
  String get homeSearchEverywhere => 'हर जगह खोजें';

  @override
  String homeAllOf(int n) {
    return 'सभी $n';
  }

  @override
  String homeKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'record': 'रिकॉर्ड',
      'doctor': 'डॉक्टर',
      'medicine': 'दवाएँ',
      'speciality': 'विशेषताएँ',
      'bodyPart': 'शरीर का नक्शा',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get homeInApp => 'ऐप में';

  @override
  String get homeBodyMap => 'शरीर का नक्शा';

  @override
  String get homeAddRecord => 'जोड़ें';

  @override
  String get homeSayAddRecord => 'रिकॉर्ड जोड़ें';

  @override
  String get homeCheckIn => 'चेक इन';

  @override
  String get homeSayCheckIn => 'काउंटर पर चेक इन करें';

  @override
  String get homeDoctors => 'डॉक्टर';

  @override
  String get homeMedicines => 'दवाएँ';

  @override
  String get homeMealPlan => 'खाने की योजना';

  @override
  String get homeNotTaking => 'अभी नहीं ले रहे';

  @override
  String homeEventReadings(int n) {
    return '$n माप जोड़े';
  }

  @override
  String get medicinesTitle => 'दवाएँ';

  @override
  String get medicinesAdd => 'दवा जोड़ें';

  @override
  String get medicinesNow => 'अभी';

  @override
  String get medicinesPast => 'पुरानी';

  @override
  String get medicinesPastTitle => 'पुरानी दवाएँ';

  @override
  String get medicinesNone => 'अभी कोई दवा नहीं';

  @override
  String medicinesOrder(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n रिफ़िल मँगाएँ', one: '1 रिफ़िल मँगाएँ');
    return '$_temp0';
  }

  @override
  String get medicinesPharmacy => 'फार्मेसी';

  @override
  String medicinesWeek(int share) {
    return 'इस हफ़्ते $share%';
  }

  @override
  String medicinesSayWeek(String days) {
    return 'हर दिन ली गई खुराकें: $days';
  }

  @override
  String get medicinesPapers => 'पर्चे';

  @override
  String get medicinesPapersNone => 'अभी नहीं';

  @override
  String medicinesPapersSaved(int n) {
    return '$n सहेजे';
  }

  @override
  String medicinesSayPapers(String saved) {
    return 'कागज़ के पर्चे, $saved';
  }

  @override
  String medicinesLeft(String amount) {
    return '$amount बची';
  }

  @override
  String get medicinesNoneLeft => 'बिल्कुल नहीं बची';

  @override
  String get medicinesLow => 'कम बची है';

  @override
  String medicinesOfPack(String amount) {
    return '$amount में से बची';
  }

  @override
  String medicinesUnitLeft(String unit) {
    return '$unit बची';
  }

  @override
  String medicinesSayOf(String left, String amount) {
    return '$amount में से $left बची';
  }

  @override
  String get medicinesOne => 'दवा';

  @override
  String get medicinesGone => 'यह दवा आपकी सूची में नहीं है';

  @override
  String get medicinesAll => 'सभी दवाएँ';

  @override
  String get medicinesMore => 'और';

  @override
  String get medicinesFinished => 'पूरी हो गई';

  @override
  String medicinesCourseOver(String day) {
    return 'कोर्स $day को पूरा हुआ';
  }

  @override
  String medicinesCourseLater(String day) {
    return '$day से शुरू';
  }

  @override
  String medicinesADay(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {
      'tablet': 'रोज़ की गोलियाँ',
      'capsule': 'रोज़ के कैप्सूल',
      'lozenge': 'रोज़ की चूसने की गोलियाँ',
      'suppository': 'रोज़ की सपोसिटरी',
      'patch': 'रोज़ के पैच',
      'drop': 'रोज़ की बूँदें',
      'puff': 'रोज़ के पफ',
      'spray': 'रोज़ के स्प्रे',
      'ml': 'रोज़ के ml',
      'g': 'रोज़ के g',
      'unit': 'रोज़ की यूनिट',
      'other': 'रोज़ की खुराकें',
    });
    return '$_temp0';
  }

  @override
  String get medicinesNoAmount => 'मात्रा दर्ज नहीं';

  @override
  String medicinesEachTime(String amount) {
    return 'हर बार $amount';
  }

  @override
  String medicinesAnd(String first, String last) {
    return '$first और $last';
  }

  @override
  String get medicinesAsNeeded => 'ज़रूरत पर';

  @override
  String get medicinesOnceADay => 'दिन में एक बार';

  @override
  String medicinesEveryHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'हर $n घंटे', one: 'हर घंटे');
    return '$_temp0';
  }

  @override
  String medicinesEveryMinutes(int n) {
    return 'हर $n मिनट';
  }

  @override
  String medicinesKeepOn(String time) {
    return '$time तक लगाएँ';
  }

  @override
  String medicinesHoursLong(int n) {
    return '$n घंटे';
  }

  @override
  String medicinesMinutesLong(int n) {
    return '$n मिनट';
  }

  @override
  String get medicinesNoSchedule => 'समय दर्ज नहीं';

  @override
  String get medicinesReminders => 'रिमाइंडर';

  @override
  String get medicinesOff => 'बंद';

  @override
  String medicinesOn(int n) {
    return '$n चालू';
  }

  @override
  String get medicinesAlert => 'रिफ़िल अलर्ट';

  @override
  String medicinesSayAlert(String amount) {
    return '$amount बचने पर रिफ़िल अलर्ट';
  }

  @override
  String get medicinesTaken => 'ली गई';

  @override
  String medicinesTakenOf(int taken, int all) {
    return '$all में से $taken';
  }

  @override
  String medicinesSayTaken(int taken, int all) {
    return 'पिछले 14 दिनों में $all में से $taken खुराकें लीं';
  }

  @override
  String medicinesRefills(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n रिफ़िल बचे',
      one: '1 रिफ़िल बचा',
      zero: 'रिफ़िल नहीं बचे, और माँगें',
    );
    return '$_temp0';
  }

  @override
  String get medicinesPrescribed => 'इन्होंने लिखी';

  @override
  String get medicinesLogDose => 'खुराक दर्ज करें';

  @override
  String get medicinesOrderOne => 'रिफ़िल मँगाएँ';

  @override
  String medicinesDoseSaved(String left) {
    return 'खुराक दर्ज, $left';
  }

  @override
  String get medicinesDoseLast => 'खुराक दर्ज। यह आख़िरी थी';

  @override
  String get medicinesDoseCount => 'खुराक दर्ज। अब गिनती ठीक करें';

  @override
  String get medicinesCorrect => 'गिनती ठीक करें';

  @override
  String get medicinesEdit => 'बदलें';

  @override
  String get medicinesFinish => 'पूरी हुई बताएँ';

  @override
  String get medicinesAgain => 'फिर से लें';

  @override
  String get medicinesDelete => 'मिटाएँ';

  @override
  String medicinesMovedPast(String medicine) {
    return '$medicine पुरानी दवाओं में गई';
  }

  @override
  String medicinesMovedNow(String medicine) {
    return '$medicine फिर आपकी सूची में है';
  }

  @override
  String medicinesDeleteAsk(String medicine) {
    return '$medicine मिटाएँ?';
  }

  @override
  String get medicinesDeleteSub => 'सिर्फ़ बंद कर रहे हैं? तो पूरी हुई बताएँ।';

  @override
  String get medicinesCountToo => 'गिनती भी मिटेगी';

  @override
  String get medicinesDosesToo => 'खुराकें भी मिटेंगी';

  @override
  String get medicinesRemindersToo => 'रिमाइंडर भी मिटेंगे';

  @override
  String medicinesDeleted(String medicine) {
    return '$medicine मिटाई गई';
  }

  @override
  String get medicinesHowManyLeft => 'कितनी बची हैं?';

  @override
  String get medicinesTellMe => 'इतनी बचने पर मुझे बताएँ';

  @override
  String get medicinesLess => 'कम';

  @override
  String get medicinesMoreOf => 'ज़्यादा';

  @override
  String get medicinesSave => 'सहेजें';

  @override
  String medicinesCountSet(String amount) {
    return 'गिनती $amount की गई';
  }

  @override
  String medicinesAlertSet(String amount) {
    return '$amount पर अलर्ट तय';
  }

  @override
  String medicinesTakenTitle(int taken, int all) {
    return '$all में से $taken खुराकें लीं';
  }

  @override
  String medicinesLast14(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'पिछले 14 दिन, $n छूटीं', zero: 'पिछले 14 दिन');
    return '$_temp0';
  }

  @override
  String medicinesSpan(String from, String to) {
    return '$from से $to';
  }

  @override
  String get medicinesAllTaken => 'सब ली गईं';

  @override
  String get medicinesNotStarted => 'अभी शुरू नहीं';

  @override
  String medicinesMissed(String days) {
    return 'छूटीं: $days';
  }

  @override
  String medicinesMissedSome(String day, int n, int all) {
    return '$day ($all में से $n)';
  }

  @override
  String get medicinesNoReminders => 'अभी कोई रिमाइंडर नहीं';

  @override
  String get medicinesAddTime => 'समय जोड़ें';

  @override
  String get medicinesReminder => 'रिमाइंडर';

  @override
  String medicinesSayReminder(String name) {
    return '$name का रिमाइंडर';
  }

  @override
  String get medicinesDone => 'हो गया';

  @override
  String get medicinesRemove => 'हटाएँ';

  @override
  String get medicinesName => 'नाम';

  @override
  String get medicinesTime => 'समय';

  @override
  String get medicinesDays => 'दिन';

  @override
  String get medicinesPickDay => 'कम से कम एक दिन चुनें';

  @override
  String get medicinesWeekdays => 'सोम से शुक्र';

  @override
  String get medicinesWeekend => 'शनि और रवि';

  @override
  String get medicinesCantRing => 'सूचनाएँ बंद हैं, इसलिए कुछ नहीं बजेगा';

  @override
  String get medicinesSettings => 'सेटिंग';

  @override
  String medicinesSaveShare(String kind, int share) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biosimilar': 'बायोसिमिलर, $share% बचत',
      'other': 'जेनेरिक, $share% बचत',
    });
    return '$_temp0';
  }

  @override
  String medicinesGenericInUse(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'biosimilar': 'अगले रिफ़िल में बायोसिमिलर',
      'other': 'अगले रिफ़िल में जेनेरिक',
    });
    return '$_temp0';
  }

  @override
  String medicinesSwitchFor(String person) {
    return '$person के लिए बदलें';
  }

  @override
  String get medicinesSwitch => 'दवा बदलें';

  @override
  String medicinesSayFromTo(String from, String to) {
    return '$from से $to';
  }

  @override
  String get medicinesNeedsPrescriber => 'इसमें आपके डॉक्टर की ज़रूरत है';

  @override
  String medicinesDiffers(String what) {
    return 'अलग या पता नहीं: $what। आपके डॉक्टर को यह बदलाव मंज़ूर करना होगा।';
  }

  @override
  String get medicinesNoRecord => 'दोनों के बराबर होने का कोई मंज़ूरी रिकॉर्ड नहीं है। यहाँ नहीं बदल सकते।';

  @override
  String get medicinesMaker => 'बनाने वाली कंपनी';

  @override
  String get medicinesPackPrice => 'पूरा पैक';

  @override
  String medicinesPriceNow(String price, String was) {
    return '$price, अभी $was';
  }

  @override
  String medicinesSame(String what) {
    return 'एक जैसा: $what';
  }

  @override
  String get medicinesCompare => 'तुलना करें';

  @override
  String medicinesFact(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'strength': 'ताकत',
      'form': 'रूप',
      'route': 'कैसे',
      'device': 'साधन',
      'pack': 'पैक',
      'other': '$what',
    });
    return '$_temp0';
  }

  @override
  String medicinesThen(String now, String next) {
    return '$now, फिर $next';
  }

  @override
  String get medicinesNoDevice => 'कोई नहीं';

  @override
  String medicinesMatch(String match) {
    String _temp0 = intl.Intl.selectLogic(match, {'same': 'एक जैसा', 'differs': 'अलग', 'other': 'दर्ज नहीं'});
    return '$_temp0';
  }

  @override
  String get medicinesNoApproval => 'कोई मंज़ूरी रिकॉर्ड नहीं मिला।';

  @override
  String medicinesApproval(String authority, String number, String day, String source) {
    return '$authority, $number, $day से। $source';
  }

  @override
  String get medicinesSwitchTo => 'इसे चुनें';

  @override
  String get medicinesSwitchBack => 'लिखी हुई दवा पर लौटें';

  @override
  String get medicinesSwitchedBack => 'अगला रिफ़िल लिखी हुई दवा का होगा';

  @override
  String get medicinesDetails => 'विवरण';

  @override
  String get medicinesIngredient => 'असली दवा';

  @override
  String get medicinesFood => 'खाना';

  @override
  String get medicinesAnyFood => 'खाने के साथ या बिना';

  @override
  String get medicinesLength => 'कितने दिन';

  @override
  String get medicinesNotes => 'नोट';

  @override
  String get medicinesBy => 'किसने लिखी';

  @override
  String medicinesDaysLong(int n) {
    return '$n दिन';
  }

  @override
  String get medicinesOngoing => 'लगातार';

  @override
  String medicinesFrom(String day) {
    return '$day से';
  }

  @override
  String medicinesLengthFrom(String length, String day) {
    return '$length, $day से';
  }

  @override
  String medicinesStep(int at, int all) {
    return '$all में से चरण $at';
  }

  @override
  String get medicinesHowStrong => 'कितनी ताकत की है?';

  @override
  String get medicinesHowMuch => 'हर बार कितनी?';

  @override
  String get medicinesWhen => 'आप इसे कब लेते हैं?';

  @override
  String get medicinesRight => 'क्या यह सही है?';

  @override
  String get medicinesNext => 'आगे';

  @override
  String medicinesAdded(String medicine) {
    return '$medicine जोड़ी गई';
  }

  @override
  String medicinesAddedSilent(String medicine) {
    return '$medicine जोड़ी गई। रिमाइंडर बंद हैं';
  }

  @override
  String medicinesChanged(String medicine) {
    return '$medicine सहेजी गई';
  }

  @override
  String medicinesClash(String allergy) {
    return 'आपको $allergy से एलर्जी है';
  }

  @override
  String get medicinesClashDo => 'पहले अपने डॉक्टर या फार्मासिस्ट से पूछें।';

  @override
  String get medicinesPackName => 'पैक पर लिखा नाम';

  @override
  String get medicinesPackNameEg => 'जैसे Paracetamol';

  @override
  String get medicinesNameMissing => 'दवा का नाम लिखें';

  @override
  String get medicinesWhatForm => 'यह किस रूप में है?';

  @override
  String get medicinesFormMissing => 'रूप चुनें';

  @override
  String medicinesSayForms(int n) {
    return 'और, सभी $n रूप';
  }

  @override
  String get medicinesAllForms => 'सभी रूप';

  @override
  String get medicinesFindForm => 'पैच, स्प्रे, ड्रिप';

  @override
  String medicinesNoForm(String text) {
    return '$text जैसा कुछ नहीं मिला। गोली, स्प्रे या पैच लिखें।';
  }

  @override
  String medicinesFormGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'swallowed': 'निगलने वाली',
      'openings': 'नाक, आँख, कान और अन्य',
      'skin': 'त्वचा पर',
      'breathed': 'साँस से',
      'needle': 'सुई से',
      'other': '$group',
    });
    return '$_temp0';
  }

  @override
  String get medicinesPackStrength => 'पैक पर लिखी ताकत';

  @override
  String medicinesSuchAs(String example) {
    return 'जैसे $example';
  }

  @override
  String medicinesStrengthWrong(String example) {
    return 'संख्या और इकाई लिखें, जैसे $example';
  }

  @override
  String get medicinesIngredientIf => 'असली दवा का नाम, अगर पता हो';

  @override
  String get medicinesIngredientEg => 'जैसे Acetaminophen';

  @override
  String get medicinesChecked => 'नाम आपकी एलर्जी से मिलाए जाते हैं';

  @override
  String get medicinesNoAllergies => 'आपकी कोई एलर्जी दर्ज नहीं है';

  @override
  String get medicinesNotChecked => 'आपकी एलर्जी से नहीं मिलाया गया';

  @override
  String get medicinesByIf => 'किसने लिखी, अगर किसी ने';

  @override
  String get medicinesByEg => 'डॉक्टर का नाम';

  @override
  String medicinesAmount(String unit) {
    return 'मात्रा ($unit)';
  }

  @override
  String get medicinesAmountHelp => 'जैसा डॉक्टर ने या पैक पर लिखा है';

  @override
  String get medicinesAmountWrong => '0 से बड़ी संख्या लिखें';

  @override
  String get medicinesUnit => 'किसमें गिनें';

  @override
  String get medicinesHowTaken => 'इसे कैसे लेते हैं?';

  @override
  String get medicinesHowMissing => 'चुनें कि कैसे लेते हैं';

  @override
  String medicinesWhichSide(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'otic': 'कौन सा कान?', 'other': 'कौन सी आँख?'});
    return '$_temp0';
  }

  @override
  String medicinesForEach(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'otic': 'हर कान के लिए', 'other': 'हर आँख के लिए'});
    return '$_temp0';
  }

  @override
  String get medicinesSideMissing => 'एक चुनें';

  @override
  String get medicinesDontKnow => 'मुझे नहीं पता';

  @override
  String get medicinesDontKnowNote => 'तब अभी खुराक दर्ज नहीं हो सकती';

  @override
  String get medicinesHowOften => 'कितनी बार';

  @override
  String get medicinesByTimes => 'दिन के समय';

  @override
  String get medicinesByClock => 'घड़ी से';

  @override
  String get medicinesTimesMissing => 'दिन का कम से कम एक समय चुनें';

  @override
  String get medicinesTimes => 'समय';

  @override
  String get medicinesDayNight => 'दिन और रात';

  @override
  String get medicinesHours => 'घंटे';

  @override
  String get medicinesMinutes => 'मिनट';

  @override
  String get medicinesMin => 'मिनट';

  @override
  String get medicinesNoFixed => 'कोई तय समय नहीं';

  @override
  String get medicinesNoFixedDo => 'हर खुराक दर्ज करें। बची हुई हम गिनेंगे।';

  @override
  String get medicinesFoodAsk => 'खाने के साथ?';

  @override
  String get medicinesHowLong => 'कितने दिन?';

  @override
  String get medicinesFirstDay => 'पहला दिन';

  @override
  String get medicinesNotesIf => 'नोट, अगर कोई हो';

  @override
  String get medicinesNotesEg => 'जैसे पूरे गिलास पानी के साथ';

  @override
  String get medicinesHave => 'आपके पास';

  @override
  String get medicinesAlertAt => 'अलर्ट';

  @override
  String get medicinesMealPlan => 'खाने की योजना';

  @override
  String get medicinesYou => 'आप';

  @override
  String medicinesSayWay(String who) {
    return 'आपकी सेहत की जानकारी $who को जाएगी। अभी कुछ साझा नहीं हुआ';
  }

  @override
  String medicinesShareWith(String who) {
    return '$who के साथ साझा करें?';
  }

  @override
  String medicinesPartner(String linked) {
    String _temp0 = intl.Intl.selectLogic(linked, {
      'true': 'हमारा मुफ़्त साथी ऐप, पहले से जुड़ा है।',
      'other': 'हमारा मुफ़्त साथी ऐप।',
    });
    return '$_temp0';
  }

  @override
  String medicinesConditions(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n बीमारियाँ', zero: 'कोई बीमारी नहीं');
    return '$_temp0';
  }

  @override
  String medicinesMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ', zero: 'कोई दवा नहीं');
    return '$_temp0';
  }

  @override
  String get medicinesSeeNames => 'नाम देखें';

  @override
  String medicinesOnlyNames(String who) {
    return '$who को ये नाम दिखेंगे।';
  }

  @override
  String medicinesUntil(String who, String time) {
    return '$who इन्हें $time तक ले सकता है। ली हुई जानकारी उसके पास रहेगी।';
  }

  @override
  String medicinesAllergiesNot(String who) {
    return 'एलर्जी नहीं भेजी जाती। $who को बताएँ।';
  }

  @override
  String get medicinesAgree => 'ये साझा करें, ताकि योजना मेरे लिए सही बने';

  @override
  String get medicinesEveryTime => 'हम हर बार पूछते हैं';

  @override
  String get medicinesShareOpen => 'साझा करें और खोलें';

  @override
  String get medicinesTickFirst => 'पहले बॉक्स पर टिक करें';

  @override
  String get medicinesSharing => 'साझा हो रहा है…';

  @override
  String get medicinesNotNow => 'अभी नहीं';

  @override
  String medicinesShared(String who, String time) {
    return '$who के साथ $time तक साझा';
  }

  @override
  String get medicinesNotShared => 'आप ऑफ़लाइन हैं। कुछ साझा नहीं हुआ';

  @override
  String get medicinesNoAnswer => 'अभी जवाब नहीं आया। फिर दबाएँ, साझा एक ही बार होगा';

  @override
  String get medicinesListChanged => 'आपकी जानकारी बदल गई है। फिर से देखें';

  @override
  String medicinesPartnerAway(String who) {
    return '$who से संपर्क नहीं हुआ। कुछ साझा नहीं हुआ';
  }

  @override
  String get medicinesNothingToShare => 'अभी साझा करने को कुछ नहीं';

  @override
  String get medicinesNothingToShareDo => 'पहले दवा जोड़ें। फिर खाने की योजना उससे मिल सकती है।';

  @override
  String medicineUnit(String unit, num n) {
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
  String medicineForm(String form) {
    String _temp0 = intl.Intl.selectLogic(form, {
      'tablet': 'गोली',
      'capsule': 'कैप्सूल',
      'syrup': 'सिरप',
      'suspension': 'सस्पेंशन',
      'lozenge': 'चूसने की गोली',
      'sublingual': 'जीभ के नीचे की गोली',
      'nasalSpray': 'नाक का स्प्रे',
      'eyeDrops': 'आँखों की दवा',
      'earDrops': 'कान की दवा',
      'suppository': 'सपोसिटरी',
      'cream': 'क्रीम',
      'ointment': 'मरहम',
      'gel': 'जेल',
      'patch': 'पैच',
      'inhaler': 'इनहेलर',
      'nebulizer': 'नेबुलाइज़र',
      'injection': 'इंजेक्शन',
      'ivDrip': 'ड्रिप',
      'other': '$form',
    });
    return '$_temp0';
  }

  @override
  String medicineRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'oral': 'मुँह से',
      'sublingual': 'जीभ के नीचे',
      'nasal': 'नाक में',
      'ophthalmic': 'आँख में',
      'ophthalmicboth': 'दोनों आँखें',
      'ophthalmicleft': 'बाईं आँख',
      'ophthalmicright': 'दाईं आँख',
      'otic': 'कान में',
      'oticboth': 'दोनों कान',
      'oticleft': 'बायाँ कान',
      'oticright': 'दायाँ कान',
      'rectal': 'मलाशय में',
      'vaginal': 'योनि में',
      'topical': 'त्वचा पर',
      'transdermal': 'त्वचा पर',
      'inhaled': 'साँस से',
      'subcutaneous': 'त्वचा के नीचे',
      'intramuscular': 'मांसपेशी में',
      'intravenous': 'नस में',
      'other': '$route',
    });
    return '$_temp0';
  }

  @override
  String medicineDevice(String device) {
    String _temp0 = intl.Intl.selectLogic(device, {
      'dropperBottle': 'ड्रॉपर बोतल',
      'meteredDoseInhaler': 'इनहेलर',
      'meteredDoseInhalerWithSpacer': 'इनहेलर और स्पेसर',
      'dryPowderInhaler': 'पाउडर इनहेलर',
      'prefilledPen': 'पेन',
      'vialAndSyringe': 'शीशी और सिरिंज',
      'other': '$device',
    });
    return '$_temp0';
  }

  @override
  String medicineFood(String food) {
    String _temp0 = intl.Intl.selectLogic(food, {
      'anyTime': 'कभी भी',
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
  String get notRecorded => 'दर्ज नहीं';

  @override
  String doseTitle(String medicine, String person) {
    return '$medicine, $person के लिए';
  }

  @override
  String get doseAmount => 'मात्रा';

  @override
  String get doseStrength => 'ताकत';

  @override
  String get doseHow => 'कैसे';

  @override
  String get doseDue => 'समय';

  @override
  String get doseTook => 'मैंने ले ली';

  @override
  String get doseTakenAt => 'कब ली';

  @override
  String get doseAhead => 'यह समय अभी नहीं आया';

  @override
  String doseAlready(String time) {
    return 'आपने आज $time पर यह ली थी।';
  }

  @override
  String get doseStop => 'यह खुराक अभी दर्ज नहीं हो सकती';

  @override
  String get doseStopWhy => 'जो कमी है, अपने डॉक्टर से भरवाएँ। हम खुराक का अंदाज़ा नहीं लगाते।';

  @override
  String get doseTaken => 'ले ली';

  @override
  String get aboveTarget => 'लक्ष्य से ज़्यादा';

  @override
  String get belowTarget => 'लक्ष्य से कम';

  @override
  String daysOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन पहले', one: '1 दिन पहले');
    return '$_temp0';
  }

  @override
  String get notMeasuredYet => 'अभी नहीं';

  @override
  String visitHow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'वीडियो',
      'voice': 'फ़ोन पर',
      'inPerson': 'क्लिनिक में',
      'chat': 'चैट',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get older => 'पुराने';

  @override
  String get visit => 'मुलाकात';

  @override
  String get emergencyRequest => 'SOS';

  @override
  String get order => 'ऑर्डर';

  @override
  String get consent => 'सहमति';

  @override
  String speciality(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य चिकित्सा',
      'dentistry': 'दंत चिकित्सा',
      'dermatology': 'त्वचा रोग',
      'pediatrics': 'बाल रोग',
      'cardiology': 'हृदय रोग',
      'orthopedics': 'हड्डी रोग',
      'ent': 'ENT',
      'ophthalmology': 'नेत्र रोग',
      'psychiatry': 'मनोरोग',
      'gastroenterology': 'पाचन रोग',
      'pulmonology': 'फेफड़ा रोग',
      'neurology': 'तंत्रिका रोग',
      'endocrinology': 'हार्मोन रोग',
      'nutrition': 'पोषण',
      'physiotherapy': 'फिजियोथेरेपी',
      'general_surgery': 'सामान्य सर्जरी',
      'nephrology': 'गुर्दा रोग',
      'allergy': 'एलर्जी',
      'rheumatology': 'गठिया रोग',
      'hepatology': 'यकृत रोग',
      'oncology': 'कैंसर रोग',
      'hematology': 'रक्त रोग',
      'immunology': 'प्रतिरक्षा रोग',
      'radiology': 'रेडियोलॉजी',
      'pathology': 'पैथोलॉजी',
      'anaesthesiology': 'निश्चेतना',
      'vascular': 'नाड़ी रोग',
      'neurosurgery': 'न्यूरोसर्जरी',
      'speech_therapy': 'वाक् चिकित्सा',
      'geriatrics': 'वृद्ध चिकित्सा',
      'emergency': 'आपातकाल',
      'pharmacy': 'फार्मेसी',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityPlain(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य सेहत',
      'dentistry': 'दाँत और मसूड़े',
      'dermatology': 'त्वचा, बाल और नाखून',
      'pediatrics': 'बच्चे',
      'cardiology': 'दिल',
      'orthopedics': 'हड्डियाँ और जोड़',
      'ent': 'कान, नाक और गला',
      'ophthalmology': 'आँखें',
      'psychiatry': 'मन और मूड',
      'gastroenterology': 'पेट और आँत',
      'pulmonology': 'फेफड़े',
      'neurology': 'दिमाग और नसें',
      'endocrinology': 'शुगर और हार्मोन',
      'nutrition': 'खाना और डाइट',
      'physiotherapy': 'हरकत और मांसपेशियाँ',
      'general_surgery': 'ऑपरेशन',
      'nephrology': 'गुर्दे',
      'allergy': 'एलर्जी',
      'rheumatology': 'गठिया',
      'hepatology': 'लिवर',
      'oncology': 'कैंसर',
      'hematology': 'खून',
      'immunology': 'रोग से लड़ने की ताकत',
      'radiology': 'स्कैन और एक्स-रे',
      'pathology': 'लैब जाँच',
      'anaesthesiology': 'बेहोशी की दवा',
      'vascular': 'खून की नसें',
      'neurosurgery': 'दिमाग और रीढ़ की सर्जरी',
      'speech_therapy': 'बोली और आवाज़',
      'geriatrics': 'बुज़ुर्ग',
      'emergency': 'आपातकाल',
      'pharmacy': 'फार्मेसी',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String bodyPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'brain': 'दिमाग',
      'heart': 'दिल',
      'lungs': 'फेफड़े',
      'liver': 'लिवर',
      'digestion': 'पाचन',
      'kidneys': 'गुर्दे',
      'vision': 'नज़र',
      'nerves': 'नसें',
      'circulation': 'रक्त संचार',
      'skeleton': 'कंकाल',
      'immuneSystem': 'रोग प्रतिरोध',
      'hearing': 'सुनना',
      'stomach': 'पेट',
      'gallbladder': 'पित्त की थैली',
      'hormones': 'हार्मोन',
      'smell': 'सूँघना',
      'taste': 'स्वाद',
      'metabolism': 'चयापचय',
      'muscles': 'मांसपेशियाँ',
      'arteries': 'धमनियाँ',
      'joints': 'जोड़',
      'larynx': 'स्वर यंत्र',
      'mouth': 'जबड़ा और मुँह',
      'other': '$part',
    });
    return '$_temp0';
  }
}
