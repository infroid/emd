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
  String get doctorsTitle => 'डॉक्टर खोजें';

  @override
  String get doctorsYourVisits => 'आपकी मुलाकातें';

  @override
  String get doctorsSearch => 'डॉक्टर या बीमारी';

  @override
  String get doctorsAll => 'सभी';

  @override
  String get doctorsAllSpecialities => 'सभी विशेषताएँ';

  @override
  String doctorsSayBoth(String word, String name) {
    return '$word, $name';
  }

  @override
  String get doctorsSoonest => 'सबसे जल्दी खाली';

  @override
  String doctorsAllOf(int n) {
    return 'सभी $n';
  }

  @override
  String doctorsSayAllOf(int n) {
    return 'सभी $n डॉक्टर';
  }

  @override
  String get doctorsNoneSoon => 'इस हफ़्ते कोई खाली नहीं';

  @override
  String get doctorsFromRecords => 'आपके रिकॉर्ड से';

  @override
  String doctorsTestDue(String what) {
    return '$what जाँच का समय है';
  }

  @override
  String doctorsFollowUpDue(String what) {
    return '$what की दोबारा जाँच का समय है';
  }

  @override
  String doctorsSaySuggestion(String why, String speciality) {
    return '$why। डॉक्टर देखें: $speciality';
  }

  @override
  String doctorsSayRing(String name, String speciality, String fee, String when) {
    return '$name, $speciality, $fee, $when';
  }

  @override
  String get doctorsNoTimes => 'कोई समय खाली नहीं';

  @override
  String doctorsRated(String n) {
    return 'रेटिंग $n';
  }

  @override
  String doctorsYearsWork(int n) {
    return '$n साल';
  }

  @override
  String get doctorsAllDoctors => 'सभी डॉक्टर';

  @override
  String doctorsFound(int n) {
    return '$n मिले';
  }

  @override
  String doctorsFoundWith(int n, String filters) {
    return '$n मिले, $filters';
  }

  @override
  String doctorsFilterCount(int n) {
    return '$n फ़िल्टर';
  }

  @override
  String get doctorsFilters => 'फ़िल्टर';

  @override
  String doctorsFiltersOn(int n) {
    return 'फ़िल्टर, $n चालू';
  }

  @override
  String doctorsSort(String by) {
    String _temp0 = intl.Intl.selectLogic(by, {
      'bestMatch': 'सबसे सही',
      'soonestFree': 'सबसे जल्दी खाली',
      'nearest': 'सबसे पास',
      'lowestFee': 'कम फ़ीस',
      'topRated': 'अच्छी रेटिंग',
      'mostExperience': 'अनुभव',
      'other': '$by',
    });
    return '$_temp0';
  }

  @override
  String get doctorsSortBy => 'क्रम';

  @override
  String get doctorsNoMatch => 'कोई नहीं मिला';

  @override
  String get doctorsNoMatchWhy => 'फ़ीस बढ़ाएँ या फ़िल्टर कम करें।';

  @override
  String get doctorsClearFilters => 'फ़िल्टर हटाएँ';

  @override
  String get doctorsLastResults => 'आपके पिछले नतीजे';

  @override
  String get doctorsMore => 'और दिखाएँ';

  @override
  String get doctorsNoHome => 'आप कहाँ रहते हैं?';

  @override
  String get doctorsNoHomeWhy => 'पास के डॉक्टर देखने के लिए घर का पता जोड़ें।';

  @override
  String get doctorsOpenDetails => 'पता जोड़ें';

  @override
  String doctorsWay(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'any': 'कोई भी',
      'video': 'वीडियो',
      'voice': 'फ़ोन',
      'inPerson': 'क्लिनिक में',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String doctorsSayWay(String way) {
    return 'मुलाकात: $way';
  }

  @override
  String get doctorsFee => 'फ़ीस';

  @override
  String doctorsUpTo(String amount) {
    return '$amount तक';
  }

  @override
  String get doctorsAny => 'कोई भी';

  @override
  String get doctorsFreeToday => 'आज खाली';

  @override
  String get doctorsVerifiedOnly => 'सिर्फ़ सत्यापित';

  @override
  String get doctorsSayVerifiedOnly => 'सिर्फ़ सत्यापित, जो अपनी काउंसिल के रजिस्टर में हैं';

  @override
  String get doctorsMoreFilters => 'और फ़िल्टर';

  @override
  String doctorsMoreFiltersOn(int n) {
    return 'और फ़िल्टर, $n चालू';
  }

  @override
  String get doctorsExperience => 'अनुभव';

  @override
  String doctorsYearsOrMore(int n) {
    return '$n साल या ज़्यादा';
  }

  @override
  String get doctorsRating => 'रेटिंग';

  @override
  String doctorsGender(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'any': 'कोई भी', 'female': 'महिला', 'male': 'पुरुष', 'other': '$who'});
    return '$_temp0';
  }

  @override
  String get doctorsSayGender => 'महिला या पुरुष';

  @override
  String get doctorsQualification => 'डिग्री';

  @override
  String get doctorsLanguage => 'भाषा';

  @override
  String get doctorsClear => 'हटाएँ';

  @override
  String get doctorsShow => 'दिखाएँ';

  @override
  String doctorsShowCount(int n) {
    return '$n दिखाएँ';
  }

  @override
  String get doctorsSpecialities => 'विशेषताएँ';

  @override
  String doctorsSearchSpecialities(int n) {
    return '$n विशेषताओं में खोजें';
  }

  @override
  String get doctorsMostBooked => 'सबसे ज़्यादा बुक';

  @override
  String get doctorsOthers => 'बाकी सभी';

  @override
  String get doctorsNotDoctor => 'डॉक्टर नहीं';

  @override
  String get doctorsEmergency => 'आपातकाल, SOS';

  @override
  String get doctorsNoSpeciality => 'कोई विशेषता नहीं मिली';

  @override
  String get doctorsNoSpecialityWhy => 'शरीर का कोई अंग लिखें, जैसे त्वचा।';

  @override
  String get doctorsSearchAll => 'सभी डॉक्टरों में खोजें';

  @override
  String doctorsFreeCount(int n) {
    return 'आज $n खाली';
  }

  @override
  String get doctorsNoneToday => 'आज कोई खाली नहीं';

  @override
  String get doctorsNoneTodayWhy => 'आप आगे का समय ले सकते हैं।';

  @override
  String doctorsShowAll(int n) {
    return 'सभी $n दिखाएँ';
  }

  @override
  String get doctorsSave => 'डॉक्टर को सहेजें';

  @override
  String get doctorsUnsave => 'सहेजे हुए। हटाने के लिए दबाएँ';

  @override
  String get doctorsSaved => 'सहेजा गया';

  @override
  String get doctorsRemoved => 'सहेजे हुए से हटाया गया';

  @override
  String get doctorsPatientsRated => 'मरीज़ों की रेटिंग';

  @override
  String doctorsYears(int n) {
    return 'साल';
  }

  @override
  String get doctorsInClinic => 'क्लिनिक में';

  @override
  String doctorsMinutes(int n) {
    return '$n मिनट';
  }

  @override
  String doctorsRegistered(String number) {
    return 'पंजीकृत, $number';
  }

  @override
  String doctorsChecked(String day) {
    return '$day को जाँचा गया';
  }

  @override
  String get doctorsNotVerifiedWhy => 'काउंसिल की पुष्टि के बाद बुकिंग खुलेगी।';

  @override
  String get doctorsAbout => 'परिचय और पढ़ाई';

  @override
  String get doctorsDegree => 'डिग्री';

  @override
  String get doctorsCollege => 'कॉलेज';

  @override
  String get doctorsCouncil => 'काउंसिल';

  @override
  String get doctorsHpr => 'HPR ID';

  @override
  String get doctorsFocus => 'खास काम';

  @override
  String get doctorsSpeaks => 'भाषाएँ';

  @override
  String get doctorsBook => 'मुलाकात बुक करें';

  @override
  String get doctorsNotOpen => 'बुकिंग अभी बंद है';

  @override
  String doctorsMessage(String name) {
    return '$name को संदेश भेजें';
  }

  @override
  String get doctorsMain => 'मुख्य डॉक्टर';

  @override
  String get doctorsMainWhy => 'रेफ़रल और साझा रिकॉर्ड के लिए।';

  @override
  String get doctorsMainSearch => 'नाम या विशेषता';

  @override
  String get doctorsPickFirst => 'पहले डॉक्टर चुनें';

  @override
  String doctorsChoose(String name) {
    return '$name को चुनें';
  }

  @override
  String doctorsChosen(String name) {
    return '$name आपके मुख्य डॉक्टर हैं। कुछ साझा नहीं हुआ';
  }

  @override
  String get doctorsShorter => 'छोटा नाम लिखकर देखें।';

  @override
  String get doctorsClearSearch => 'खोज हटाएँ';

  @override
  String doctorsReplyBy(String when) {
    return '$when तक जवाब देने की कोशिश';
  }

  @override
  String doctorsAnswers(String days, String from, String to) {
    return 'जवाब का समय: $days, $from से $to।';
  }

  @override
  String get doctorsEveryDay => 'हर दिन';

  @override
  String doctorsDaysTo(String first, String last) {
    return '$first से $last';
  }

  @override
  String get doctorsUrgent => 'तुरंत वीडियो बुक करें';

  @override
  String get doctorsBookVideo => 'वीडियो मुलाकात बुक करें';

  @override
  String get doctorsBackToCall => 'कॉल पर वापस';

  @override
  String get doctorsNoMessages => 'अभी कोई संदेश नहीं';

  @override
  String get doctorsYou => 'आप';

  @override
  String get doctorsSending => 'भेज रहे हैं…';

  @override
  String get doctorsSent => 'भेजा गया';

  @override
  String get doctorsRead => 'पढ़ा गया';

  @override
  String get doctorsNotSent => 'नहीं भेजा गया';

  @override
  String get doctorsNotConfirmed => 'भेजने की पुष्टि नहीं हुई';

  @override
  String get doctorsRemove => 'हटाएँ';

  @override
  String get doctorsStillOffline => 'अभी भी ऑफ़लाइन। संदेश यहीं रखा है';

  @override
  String get doctorsDoNotWait => 'सीने में दर्द, साँस की तकलीफ़, बहुत खून? इंतज़ार न करें।';

  @override
  String get doctorsOpenSos => 'SOS खोलें';

  @override
  String get doctorsYourMessage => 'आपका संदेश';

  @override
  String get doctorsSend => 'भेजें';

  @override
  String get doctorsAddFile => 'फ़ोटो, रिकॉर्ड या PDF जोड़ें';

  @override
  String get doctorsSendFile => 'फ़ाइल भेजें';

  @override
  String doctorsSendFileWhy(String name) {
    return 'फ़ोटो या PDF तुरंत $name के पास जाती है। और कुछ साझा नहीं होता।';
  }

  @override
  String get doctorsPhoto => 'फ़ोटो';

  @override
  String get doctorsRecord => 'रिकॉर्ड';

  @override
  String get doctorsPdf => 'PDF';

  @override
  String doctorsSayPhoto(String size) {
    return 'फ़ोटो, JPG या PNG, $size तक';
  }

  @override
  String doctorsSayPdf(int pages, String size) {
    return 'PDF, $pages पन्ने और $size तक';
  }

  @override
  String get doctorsViewOnly => 'सिर्फ़ देखना';

  @override
  String doctorsTooBig(String size) {
    return 'बहुत बड़ी है। सीमा $size है।';
  }

  @override
  String doctorsTooLong(int pages) {
    return 'बहुत लंबी है। सीमा $pages पन्ने है।';
  }

  @override
  String get doctorsWrongType => 'सिर्फ़ JPG, PNG या PDF।';

  @override
  String doctorsSendRecordWhy(String name) {
    return '$name इसे सिर्फ़ देख सकते हैं, डाउनलोड नहीं।';
  }

  @override
  String get doctorsOpenFor => 'कब तक खुला';

  @override
  String doctorsHours(int n) {
    return '$n घंटे';
  }

  @override
  String doctorsDaysOpen(int n) {
    return '$n दिन';
  }

  @override
  String doctorsOpenUntil(String when) {
    return '$when तक खुला। आप इसे पहले बंद नहीं कर सकते।';
  }

  @override
  String doctorsSendThis(String title) {
    return '$title भेजें';
  }

  @override
  String doctorsSendTo(String name) {
    return '$name को भेजें';
  }

  @override
  String doctorsSayWayTo(String title, String name) {
    return '$title आपसे $name को जाएगी। अभी कुछ नहीं भेजा गया।';
  }

  @override
  String get doctorsPickRecord => 'रिकॉर्ड चुनें';

  @override
  String get doctorsNoRecords => 'अभी कोई रिकॉर्ड नहीं';

  @override
  String get doctorsRecordOver => 'अब खुला नहीं';

  @override
  String get doctorsNoChatWhy => 'काउंसिल की पुष्टि के बाद आप लिख सकते हैं।';

  @override
  String doctorsRecordOpen(String when) {
    return '$when तक सिर्फ़ देखना';
  }

  @override
  String doctorsWeekday(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'monday': 'सोम',
      'tuesday': 'मंगल',
      'wednesday': 'बुध',
      'thursday': 'गुरु',
      'friday': 'शुक्र',
      'saturday': 'शनि',
      'sunday': 'रवि',
      'other': '$day',
    });
    return '$_temp0';
  }

  @override
  String doctorsLanguageName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'en': 'अंग्रेज़ी',
      'hi': 'हिन्दी',
      'kn': 'कन्नड़',
      'ta': 'तमिल',
      'te': 'तेलुगु',
      'gu': 'गुजराती',
      'ml': 'मलयालम',
      'mr': 'मराठी',
      'bn': 'बांग्ला',
      'pa': 'पंजाबी',
      'ur': 'उर्दू',
      'or': 'ओड़िया',
      'as': 'असमिया',
      'other': '$code',
    });
    return '$_temp0';
  }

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

  @override
  String specialityShort(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य',
      'dentistry': 'दाँत',
      'dermatology': 'त्वचा',
      'pediatrics': 'बच्चे',
      'cardiology': 'दिल',
      'orthopedics': 'हड्डियाँ',
      'ent': 'कान, नाक, गला',
      'ophthalmology': 'आँखें',
      'psychiatry': 'मन',
      'gastroenterology': 'पेट',
      'pulmonology': 'फेफड़े',
      'neurology': 'दिमाग',
      'endocrinology': 'शुगर',
      'nutrition': 'डाइट',
      'physiotherapy': 'मांसपेशियाँ',
      'general_surgery': 'ऑपरेशन',
      'nephrology': 'गुर्दे',
      'allergy': 'एलर्जी',
      'rheumatology': 'गठिया',
      'hepatology': 'लिवर',
      'oncology': 'कैंसर',
      'hematology': 'खून',
      'immunology': 'इम्यूनिटी',
      'radiology': 'स्कैन',
      'pathology': 'लैब जाँच',
      'anaesthesiology': 'बेहोशी',
      'vascular': 'खून की नसें',
      'neurosurgery': 'दिमाग की सर्जरी',
      'speech_therapy': 'बोली',
      'geriatrics': 'बुज़ुर्ग',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String specialityDoctor(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'general_medicine': 'सामान्य डॉक्टर',
      'dentistry': 'दाँतों के डॉक्टर',
      'dermatology': 'त्वचा रोग विशेषज्ञ',
      'pediatrics': 'बच्चों के डॉक्टर',
      'cardiology': 'हृदय रोग विशेषज्ञ',
      'orthopedics': 'हड्डी रोग विशेषज्ञ',
      'ent': 'कान, नाक, गला विशेषज्ञ',
      'ophthalmology': 'आँखों के डॉक्टर',
      'psychiatry': 'मनोचिकित्सक',
      'gastroenterology': 'पेट रोग विशेषज्ञ',
      'pulmonology': 'फेफड़ा रोग विशेषज्ञ',
      'neurology': 'न्यूरोलॉजिस्ट',
      'endocrinology': 'शुगर और हार्मोन विशेषज्ञ',
      'nutrition': 'पोषण विशेषज्ञ',
      'physiotherapy': 'फिजियोथेरेपिस्ट',
      'general_surgery': 'सामान्य सर्जन',
      'nephrology': 'गुर्दा रोग विशेषज्ञ',
      'allergy': 'एलर्जी विशेषज्ञ',
      'rheumatology': 'गठिया रोग विशेषज्ञ',
      'hepatology': 'लिवर रोग विशेषज्ञ',
      'oncology': 'कैंसर रोग विशेषज्ञ',
      'hematology': 'रक्त रोग विशेषज्ञ',
      'immunology': 'इम्यूनिटी विशेषज्ञ',
      'radiology': 'रेडियोलॉजिस्ट',
      'pathology': 'पैथोलॉजिस्ट',
      'anaesthesiology': 'बेहोशी के डॉक्टर',
      'vascular': 'खून की नसों के सर्जन',
      'neurosurgery': 'न्यूरोसर्जन',
      'speech_therapy': 'स्पीच थेरेपिस्ट',
      'geriatrics': 'बुज़ुर्गों के डॉक्टर',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get doctorNotVerified => 'अभी सत्यापित नहीं';

  @override
  String doctorAway(String km) {
    return '$km किमी दूर';
  }
}
