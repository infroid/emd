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
  String get trackTitle => 'मेरी सेहत';

  @override
  String get trackLog => 'माप लिखें';

  @override
  String get trackEmpty => 'अभी कुछ मापा नहीं';

  @override
  String trackNeedLook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n विषयों पर ध्यान दें',
      one: '1 विषय पर ध्यान दें',
      zero: 'अभी कोई चेतावनी नहीं',
    );
    return '$_temp0';
  }

  @override
  String trackTarget(String aim) {
    return 'लक्ष्य $aim';
  }

  @override
  String trackGoal(String aim) {
    return 'लक्ष्य $aim';
  }

  @override
  String trackDue(String day) {
    return 'अगली बार $day';
  }

  @override
  String trackWasDue(String day) {
    return '$day को होनी थी';
  }

  @override
  String get trackTodo => 'करना है';

  @override
  String trackLeft(int n) {
    return '$n बाकी';
  }

  @override
  String get trackWeek => 'मेरा हफ़्ता';

  @override
  String get trackDoctor => 'डॉक्टर के लिए';

  @override
  String get trackSources => 'स्रोत';

  @override
  String get trackTopics => 'विषय';

  @override
  String get trackPlan => 'क्या मापना है';

  @override
  String get trackNotChecked => 'देखा नहीं गया';

  @override
  String trackDosesLate(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n खुराकें देर से', one: '1 खुराक देर से');
    return '$_temp0';
  }

  @override
  String trackTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'glucose': 'शुगर',
      'checks': 'जाँचें',
      'heart': 'दिल',
      'sleep': 'नींद',
      'move': 'चलना-फिरना',
      'body': 'शरीर',
      'food': 'खाना और पानी',
      'mind': 'मन',
      'breath': 'साँस',
      'medicines': 'दवाएँ',
      'labs': 'लैब जाँच',
      'symptoms': 'लक्षण',
      'cycle': 'माहवारी',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get trackAddReport => 'लैब रिपोर्ट जोड़ें';

  @override
  String get trackBook => 'जाँच बुक करें';

  @override
  String get trackNever => 'अभी तक मापा नहीं';

  @override
  String get trackNotThere => 'यह पेज नहीं है';

  @override
  String get trackNoDoses => 'कोई खुराक तय नहीं';

  @override
  String get trackAllMedicines => 'सभी दवाएँ';

  @override
  String trackDosesTaken(int taken, int all) {
    return '$all में से $taken खुराकें लीं';
  }

  @override
  String get trackDays14 => 'पिछले 14 दिन';

  @override
  String trackShare(int n) {
    return '$n%';
  }

  @override
  String trackTested(String day) {
    return 'जाँच $day को हुई';
  }

  @override
  String trackSource(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'watch': 'घड़ी',
      'phone': 'यह फ़ोन',
      'meter': 'शुगर मीटर',
      'scale': 'वज़न की मशीन',
      'cuff': 'बीपी मशीन',
      'lab': 'लैब रिपोर्ट',
      'clinic': 'डॉक्टर के यहाँ से',
      'person': 'आपने लिखा',
      'other': '$source',
    });
    return '$_temp0';
  }

  @override
  String get trackAskDoctor => 'अपने डॉक्टर से पूछें कि क्या करें।';

  @override
  String get trackAskTest => 'अपने डॉक्टर से नई जाँच के बारे में पूछें।';

  @override
  String get trackTimeForNext => 'अब अगली जाँच का समय है।';

  @override
  String trackInARow(int n, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {'above': 'लक्ष्य से ज़्यादा', 'other': 'लक्ष्य से कम'});
    return 'लगातार $n बार $_temp0';
  }

  @override
  String trackMessage(String name) {
    return '$name को संदेश भेजें';
  }

  @override
  String get trackFindDoctor => 'डॉक्टर खोजें';

  @override
  String trackLast(String kind, int n) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'days': 'पिछले $n दिन',
      'nights': 'पिछली $n रातें',
      'other': 'पिछली $n माप',
    });
    return '$_temp0';
  }

  @override
  String trackSpan(String low, String high) {
    return '$low से $high तक';
  }

  @override
  String get trackAverage => 'औसत';

  @override
  String get trackLowest => 'सबसे कम';

  @override
  String get trackHighest => 'सबसे ज़्यादा';

  @override
  String get trackGoalMet => 'लक्ष्य पूरा';

  @override
  String trackOf(int n, int all) {
    return '$all में से $n';
  }

  @override
  String get trackBmi => 'BMI';

  @override
  String get trackSameWeek => 'पिछले हफ़्ते जैसा ही';

  @override
  String trackThanWeek(String amount, String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'more': 'ज़्यादा', 'less': 'कम', 'higher': 'ज़्यादा', 'other': 'कम'});
    return 'पिछले हफ़्ते से $amount $_temp0';
  }

  @override
  String get trackReadings => 'माप';

  @override
  String get trackBodyMap => 'शरीर का नक्शा';

  @override
  String get trackMyGoal => 'मेरा लक्ष्य';

  @override
  String get trackGoalBy => 'कब तक पाना है';

  @override
  String get trackNoDay => 'कोई दिन तय नहीं';

  @override
  String trackLess(String name) {
    return '$name कम करें';
  }

  @override
  String trackMore(String name) {
    return '$name बढ़ाएँ';
  }

  @override
  String get trackGoalSet => 'लक्ष्य सेव हुआ';

  @override
  String get trackMealPlan => 'खाने की योजना';

  @override
  String get trackNone => 'कोई नहीं';

  @override
  String get trackThis => 'इस पर नज़र रखें';

  @override
  String trackLogIt(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {
      'event': 'दिन जोड़ें',
      'choice': 'जवाब जोड़ें',
      'other': 'माप लिखें',
    });
    return '$_temp0';
  }

  @override
  String get trackAbout => 'इसके बारे में';

  @override
  String trackSetBy(String name) {
    return 'लक्ष्य $name ने तय किया';
  }

  @override
  String get trackEveryDay => 'हर दिन';

  @override
  String trackEveryOne(String day) {
    return 'हर $day';
  }

  @override
  String trackEveryMonths(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'हर $n महीने', one: 'हर महीने');
    return '$_temp0';
  }

  @override
  String get trackOff => 'बंद';

  @override
  String get trackByItselfSub => 'याद दिलाने की ज़रूरत नहीं';

  @override
  String get trackInBrief => 'सुबह की जानकारी में';

  @override
  String get trackNoReminder => 'कोई रिमाइंडर नहीं';

  @override
  String trackTellDoctor(String name) {
    return 'बंद। कृपया $name को बताएँ।';
  }

  @override
  String get trackFind => 'और खोजें';

  @override
  String get trackNotFound => 'ऐसा कोई माप नहीं';

  @override
  String trackAskedFor(String name) {
    return '$name ने कहा है';
  }

  @override
  String get trackOwn => 'मैंने चुना';

  @override
  String get trackAlone => 'अपने आप गिने जाते हैं';

  @override
  String get trackReminders => 'रिमाइंडर';

  @override
  String trackSilent(int n) {
    return '$n दिन से नहीं दिखा';
  }

  @override
  String trackMinutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n मिनट पहले', zero: 'अभी');
    return '$_temp0';
  }

  @override
  String get trackPhoneSettings => 'फ़ोन की सेटिंग';

  @override
  String get trackWakeIt => 'इस ऐप को खोलकर इसे एक बार इस्तेमाल करें।';

  @override
  String get trackAddSource => 'डिवाइस या फ़ाइल जोड़ें';

  @override
  String get trackAddDevice => 'घड़ी या फ़िटनेस ऐप';

  @override
  String get trackAddTyped => 'खुद लिखें';

  @override
  String get trackAllowed => 'अनुमति मिली';

  @override
  String get trackRefused => 'सेहत के डेटा की अनुमति नहीं है';

  @override
  String get trackRefusedWhy => 'आप इसे फ़ोन की सेटिंग में बदल सकते हैं।';

  @override
  String get trackNoSource => 'अभी कुछ जुड़ा नहीं';

  @override
  String get trackLabReports => 'लैब रिपोर्ट';

  @override
  String trackReports(int n) {
    return '$n रिपोर्ट में माप हैं';
  }

  @override
  String get trackTwice => 'जब दो एक ही चीज़ गिनें';

  @override
  String trackFirst(String name) {
    return 'पहले $name। कभी जोड़ा नहीं जाता।';
  }

  @override
  String trackWhoFirst(String name) {
    return '$name: पहले किसकी गिनती?';
  }

  @override
  String get trackYearly => 'साल में एक बार';

  @override
  String trackBookThe(String name) {
    return '$name बुक करें';
  }

  @override
  String get trackNoSteps => 'कुछ करना बाकी नहीं';

  @override
  String get trackAllDone => 'सब पूरा';

  @override
  String get trackLeftWord => 'बाकी';

  @override
  String trackLate(int n) {
    return '$n देर से';
  }

  @override
  String trackDone(String day) {
    return '$day पूरा';
  }

  @override
  String trackDaysLate(int n) {
    return '$n दिन की देरी';
  }

  @override
  String trackBy(String day) {
    return '$day तक';
  }

  @override
  String trackChange(String choice) {
    String _temp0 = intl.Intl.selectLogic(choice, {
      'walk': 'रात के खाने के बाद टहलें',
      'bed': '11 बजे तक सोएँ',
      'other': 'व्यस्त हफ़्ता',
    });
    return '$_temp0';
  }

  @override
  String get trackNothingSet => 'इस बार कुछ नहीं जोड़ा';

  @override
  String get trackChangeSet => 'आपकी सूची में जोड़ा गया';

  @override
  String get trackSetIt => 'तय करें';

  @override
  String get trackOneChange => 'अगले हफ़्ते एक बदलाव';

  @override
  String get trackBetter => 'बेहतर';

  @override
  String get trackSlipped => 'पीछे रहा';

  @override
  String get trackDoneToday => 'आज पूरा हुआ';

  @override
  String get trackDoses => 'खुराकें';

  @override
  String get trackAtHome => 'घर पर मापा, जाँचा नहीं गया';

  @override
  String get trackTalk => 'इस पर बात करें';

  @override
  String trackWas(String value) {
    return 'पहले $value';
  }

  @override
  String trackLastOn(String day) {
    return 'पिछली बार $day';
  }

  @override
  String get trackChoose => 'क्या दिखाना है';

  @override
  String get trackChooseIt => 'चुनें';

  @override
  String get trackChosen => 'हो गया';

  @override
  String get trackShareTitle => 'यह पन्ना शेयर करें';

  @override
  String get trackShareIt => 'शेयर करें';

  @override
  String trackShareWith(String name) {
    return '$name के साथ शेयर करें';
  }

  @override
  String get trackCannotShareWith => 'इस डॉक्टर के साथ शेयर नहीं कर सकते';

  @override
  String get trackPageEmpty => 'अभी दिखाने को कुछ नहीं';

  @override
  String get trackWith => 'डॉक्टर';

  @override
  String get trackNoDoctor => 'अभी कोई डॉक्टर नहीं';

  @override
  String get trackHowLong => 'कितने समय के लिए';

  @override
  String trackDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन', one: '24 घंटे');
    return '$_temp0';
  }

  @override
  String get trackAs => 'किस रूप में';

  @override
  String get trackLink => 'लिंक';

  @override
  String get trackPdf => 'PDF';

  @override
  String trackEnds(String when) {
    return '$when को बंद होगा';
  }

  @override
  String get trackAlsoShows => 'आपका नाम, उम्र, लिंग और एलर्जी भी दिखेगी';

  @override
  String get trackPdfStays => 'सेव किया PDF वापस नहीं लिया जा सकता';

  @override
  String get trackSharedNow => 'अभी शेयर है';

  @override
  String trackUntil(String when) {
    return '$when तक';
  }

  @override
  String get trackSendLink => 'लिंक भेजें';

  @override
  String get trackSendPdf => 'PDF भेजें';

  @override
  String get trackStop => 'शेयर करना बंद करें';

  @override
  String get trackMe => 'मैं';

  @override
  String trackCanOpen(String name) {
    return '$name यह पन्ना खोल सकते हैं';
  }

  @override
  String get trackWhoHasLink => 'जिसके पास लिंक है वह पढ़ सकता है';

  @override
  String trackStopAsk(String name) {
    return '$name के साथ शेयर करना बंद करें?';
  }

  @override
  String get trackStopped => 'शेयर करना बंद हुआ';

  @override
  String get trackOnlyThis => 'सिर्फ़ यह पन्ना';

  @override
  String trackAim(String aim) {
    return 'लक्ष्य $aim';
  }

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

  @override
  String get notMeasured => 'मापा नहीं';

  @override
  String get notTested => 'जाँच नहीं हुई';

  @override
  String get notAnswered => 'जवाब नहीं दिया';

  @override
  String monthsOld(int n) {
    return '$n महीने पहले';
  }

  @override
  String get hourShort => 'घं';

  @override
  String get minuteShort => 'मि';

  @override
  String get hours => 'घंटे';

  @override
  String targetBelow(String n) {
    return '$n से कम';
  }

  @override
  String targetBetween(String low, String high) {
    return '$low से $high';
  }

  @override
  String targetFrom(String n) {
    return '$n या ज़्यादा';
  }

  @override
  String targetUpTo(String n) {
    return '$n तक';
  }

  @override
  String targetBy(String goal, String day) {
    return '$day तक $goal';
  }

  @override
  String get targetFasting => 'खाली पेट';

  @override
  String get targetAtRest => 'आराम में';

  @override
  String get logWhich => 'आपने क्या मापा?';

  @override
  String get logOther => 'कुछ और';

  @override
  String get logSave => 'सेव करें';

  @override
  String logSaved(String name) {
    return '$name सेव हुआ';
  }

  @override
  String logLast(String value) {
    return 'पिछली बार $value';
  }

  @override
  String logReading(String unit) {
    return 'माप, $unit में';
  }

  @override
  String logAtRest(String unit) {
    return 'आराम में माप, $unit में';
  }

  @override
  String logToday(String unit) {
    return 'आज का कुल, $unit में';
  }

  @override
  String get logTop => 'ऊपर वाला';

  @override
  String get logBottom => 'नीचे वाला';

  @override
  String get logHours => 'घंटे';

  @override
  String get logMinutes => 'मिनट';

  @override
  String get logAt => 'कब मापा';

  @override
  String logWhen(String name) {
    return '$name, कब?';
  }

  @override
  String logReplaces(String value) {
    return 'आज के $value की जगह लेगा';
  }

  @override
  String logFault(String fault) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'missing': 'संख्या लिखें',
      'unlikely': 'यह संख्या देखें',
      'notLower': 'यह छोटी होनी चाहिए',
      'other': '$fault',
    });
    return '$_temp0';
  }

  @override
  String measureUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'steps': 'कदम', 'glasses': 'गिलास', 'other': '$unit'});
    return '$_temp0';
  }
}
