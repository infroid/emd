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
  String get doctorsAllSpecialities => 'सभी विभाग';

  @override
  String doctorsSayBoth(String word, String name) {
    return '$word, $name';
  }

  @override
  String get doctorsSoonest => 'सबसे जल्दी उपलब्ध';

  @override
  String doctorsAllOf(int n) {
    return 'सभी $n';
  }

  @override
  String doctorsSayAllOf(int n) {
    return 'सभी $n डॉक्टर';
  }

  @override
  String get doctorsNoneSoon => 'इस हफ़्ते कोई उपलब्ध नहीं';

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
  String get doctorsNoTimes => 'कोई समय उपलब्ध नहीं';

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
      'soonestFree': 'सबसे जल्दी उपलब्ध',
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
  String get doctorsLastResults => 'नई सूची नहीं खुली। ये पिछले नतीजे हैं, नए फ़िल्टर के बिना';

  @override
  String get doctorsFinding => 'डॉक्टर खोज रहे हैं…';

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
  String get doctorsAvailableToday => 'आज उपलब्ध';

  @override
  String get doctorsToday => 'आज';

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
  String get doctorsSpecialities => 'विभाग';

  @override
  String doctorsSearchSpecialities(int n) {
    return '$n विभागों में खोजें';
  }

  @override
  String get doctorsSearchMore => 'का के की में डॉक्टर विशेषज्ञ रोग बीमारी तकलीफ़';

  @override
  String get doctorsMostBooked => 'सबसे ज़्यादा बुक';

  @override
  String get doctorsOthers => 'बाकी सभी';

  @override
  String get doctorsNotDoctor => 'डॉक्टर के अलावा';

  @override
  String get doctorsEmergency => 'आपातकाल, SOS';

  @override
  String get doctorsNoSpeciality => 'कोई विभाग नहीं मिला';

  @override
  String get doctorsNoSpecialityWhy => 'शरीर का कोई अंग लिखें, जैसे त्वचा।';

  @override
  String get doctorsSearchAll => 'सभी डॉक्टरों में खोजें';

  @override
  String doctorsAvailableCount(int n) {
    return 'आज $n उपलब्ध';
  }

  @override
  String get doctorsNoneToday => 'आज कोई उपलब्ध नहीं';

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
  String get doctorsMainNow => 'अभी आपके मुख्य डॉक्टर';

  @override
  String get doctorsMainWhy => 'रेफ़रल और साझा रिकॉर्ड के लिए।';

  @override
  String get doctorsMainSearch => 'नाम या विभाग';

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
    return '$when तक जवाब की कोशिश';
  }

  @override
  String doctorsReplyTomorrow(String time) {
    return 'कल $time तक जवाब की कोशिश';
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
  String get doctorsDoNotWait => 'सीने में दर्द, साँस की तकलीफ़, ज़्यादा खून बहना? इंतज़ार न करें।';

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
    return '$title: आपसे $name तक। अभी कुछ नहीं भेजा गया।';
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
  String get emergencyTitle => 'आपातकाल';

  @override
  String get emergencyPast => 'पुराने अनुरोध';

  @override
  String get emergencyHold => '3 सेकंड दबाए रखें';

  @override
  String get emergencyLetGo => 'रोकना हो तो छोड़ दें';

  @override
  String get emergencySaySos => 'SOS, 3 सेकंड दबाए रखें। आपातकालीन मदद माँगें';

  @override
  String get emergencyNotHelp => 'सेवा के जवाब तक मदद पक्की नहीं।';

  @override
  String get emergencyOffline => 'आप ऑफ़लाइन हैं, SOS नहीं जा सकता।';

  @override
  String get emergencyCallAndSay => '112 पर कॉल करें और बताएँ कि आप कहाँ हैं।';

  @override
  String get emergencyCall112 => '112 पर कॉल करें';

  @override
  String get emergencyMedicalId => 'मेडिकल आईडी';

  @override
  String emergencySayMedicalId(String blood, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n एलर्जी', zero: 'कोई एलर्जी दर्ज नहीं');
    return 'मेडिकल आईडी, ब्लड ग्रुप $blood, $_temp0';
  }

  @override
  String get emergencyContacts => 'संपर्क';

  @override
  String emergencySaved(int n) {
    return '$n सेव हैं';
  }

  @override
  String get emergencyLocation => 'लोकेशन';

  @override
  String emergencyPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'on': 'चालू',
      'notChecked': 'जाँची नहीं',
      'offInPrivacy': 'प्राइवेसी में बंद',
      'refused': 'फ़ोन में बंद',
      'other': 'जाँची नहीं',
    });
    return '$_temp0';
  }

  @override
  String emergencyPlaceNotSent(String state) {
    return '$state, नहीं भेजी';
  }

  @override
  String emergencyPlaceKey(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'on': 'चालू, अभी शेयर करें',
      'notChecked': 'जाँची नहीं',
      'offInPrivacy': 'प्राइवेसी में बंद',
      'refused': 'फ़ोन में बंद, नहीं भेजी',
      'other': 'जाँची नहीं',
    });
    return '$_temp0';
  }

  @override
  String emergencySharedUntil(String time) {
    return '$time तक शेयर';
  }

  @override
  String get emergencyNumbers => 'एम्बुलेंस 108, मरीज़ वाहन 102।';

  @override
  String get emergencyDemo => 'यह डेमो कुछ नहीं भेजता।';

  @override
  String emergencyOpenFrom(String time) {
    return '$time का आपका SOS खुला है';
  }

  @override
  String emergencyFailedFrom(String time) {
    return '$time का आपका SOS नहीं गया';
  }

  @override
  String get emergencyShow => 'दिखाएँ';

  @override
  String get emergencyShowIt => 'इसे दिखाएँ';

  @override
  String get emergencyAskTitle => 'आपातकालीन मदद माँगें?';

  @override
  String get emergencyAskSub => 'सेवा के जवाब तक मदद पक्की नहीं। अभी ज़रूरत हो तो 112 पर कॉल करें।';

  @override
  String get emergencySend => 'अनुरोध भेजें';

  @override
  String get emergencyYou => 'आप';

  @override
  String get emergencyService => 'आपातकालीन सेवा';

  @override
  String get emergencySayNothingSent => 'आपसे आपातकालीन सेवा तक। अभी कुछ नहीं भेजा गया';

  @override
  String get emergencyStillOpen => 'आपका SOS अभी खुला है';

  @override
  String emergencyStillOpenSub(String time) {
    return 'यह $time पर शुरू हुआ। नया भेजने से यह बंद नहीं होगा।';
  }

  @override
  String get emergencyAnother => 'नया भेजें';

  @override
  String get emergencyYours => 'आपका SOS';

  @override
  String emergencyPhase(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'sending': 'अनुरोध भेजा जा रहा है',
      'waiting': 'अभी कोई जवाब नहीं',
      'answered': 'एक सेवा ने जवाब दिया',
      'notSent': 'अनुरोध नहीं गया',
      'offline': 'अनुरोध नहीं गया',
      'unsure': 'कोई जवाब नहीं आया',
      'other': 'यह अनुरोध बंद है',
    });
    return '$_temp0';
  }

  @override
  String emergencyPhaseSub(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'sending': 'अभी कुछ पक्का नहीं।',
      'waiting': 'कोई मदद पक्की नहीं।',
      'answered': 'कोई निकला है, यह पक्का नहीं।',
      'notSent': 'कोई नहीं आ रहा।',
      'offline': 'आप ऑफ़लाइन हैं। कोई नहीं आ रहा।',
      'unsure': 'पता नहीं कि यह गया या नहीं।',
      'other': 'यह पुराने अनुरोधों में मिलेगा।',
    });
    return '$_temp0';
  }

  @override
  String emergencyDoNotWait(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'known': 'रुकें नहीं, 112 पर कॉल करें।',
      'other': 'रुकें नहीं, 112 पर कॉल करें और बताएँ कि आप कहाँ हैं।',
    });
    return '$_temp0';
  }

  @override
  String emergencyJustCall(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'known': '112 पर कॉल करें।',
      'other': '112 पर कॉल करें और बताएँ कि आप कहाँ हैं।',
    });
    return '$_temp0';
  }

  @override
  String get emergencyBackOnline => 'आप फिर ऑनलाइन हैं।';

  @override
  String emergencyTryOrCall(String where) {
    String _temp0 = intl.Intl.selectLogic(where, {
      'known': 'अभी फिर कोशिश करें या 112 पर कॉल करें।',
      'other': 'अभी फिर कोशिश करें, या 112 पर कॉल करके बताएँ कि आप कहाँ हैं।',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTheirEstimate => 'यह उनका अंदाज़ा है, लाइव नहीं। कोई निकला है, यह पक्का नहीं।';

  @override
  String get emergencyTheyLackIt => 'उनके पास आपकी लोकेशन नहीं है। 112 पर कॉल करें और बताएँ कि आप कहाँ हैं।';

  @override
  String get emergencyWaiting => 'इंतज़ार';

  @override
  String get emergencySayWaiting => 'भेजा गया, जवाब का इंतज़ार';

  @override
  String get emergencyTheySay => 'मिनट, उनका कहना';

  @override
  String emergencySayMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'उनका कहना है $n मिनट');
    return '$_temp0';
  }

  @override
  String get emergencyNoCrew => 'अभी कोई टीम नहीं';

  @override
  String get emergencyNotConfirmed => 'पक्का नहीं';

  @override
  String emergencySayTold(String who, String told) {
    return 'आपके $who, $told';
  }

  @override
  String emergencyReached(int n, int all) {
    return '$all में से $n तक पहुँचा';
  }

  @override
  String get emergencyMayBeOld => 'ऑफ़लाइन, यह पुराना हो सकता है';

  @override
  String get emergencyCancel => 'अनुरोध रद्द करें';

  @override
  String get emergencySendSms => 'SMS भेजें';

  @override
  String get emergencySaySms => 'अपने संपर्कों को SMS भेजें';

  @override
  String get emergencySms => 'मुझे मदद चाहिए। कृपया मुझे अभी कॉल करें।';

  @override
  String emergencySmsPlace(String place) {
    return 'मेरी लोकेशन: $place';
  }

  @override
  String get emergencySayCallContacts => 'अपने संपर्कों को कॉल करें';

  @override
  String get emergencyNone => 'कोई SOS खुला नहीं है';

  @override
  String get emergencyDetails => 'जानकारी';

  @override
  String get emergencyAttempt => 'कोशिश';

  @override
  String get emergencyAnswered => 'जवाब मिला';

  @override
  String get emergencyCase => 'केस';

  @override
  String get emergencyCrew => 'टीम';

  @override
  String emergencyLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'firstResponder': 'फ़र्स्ट रिस्पॉन्डर',
      'patientTransport': 'मरीज़ वाहन',
      'basicLifeSupport': 'बेसिक लाइफ़ सपोर्ट',
      'advancedLifeSupport': 'एडवांस्ड लाइफ़ सपोर्ट',
      'other': '$level',
    });
    return '$_temp0';
  }

  @override
  String emergencyConfirmedAt(String time) {
    return '$time पर पक्की';
  }

  @override
  String get emergencyConnection => 'कनेक्शन';

  @override
  String emergencyConnectionIs(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'online': 'ऑनलाइन',
      'offline': 'ऑफ़लाइन',
      'lost': 'अभी ऑफ़लाइन, ऑनलाइन रहते भेजा गया',
      'dropped': 'भेजते समय टूट गया',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String get emergencySent => 'भेजी गई';

  @override
  String get emergencyTheyAccepted => 'उन्होंने लिया';

  @override
  String get emergencyTriedToSend => 'भेजने की कोशिश';

  @override
  String get emergencyGoesWithIt => 'साथ जाता है';

  @override
  String emergencyItem(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'location': 'लोकेशन',
      'medicalId': 'मेडिकल आईडी',
      'contactList': 'संपर्क सूची',
      'abhaFacts': 'ABHA की जानकारी',
      'other': '$item',
    });
    return '$_temp0';
  }

  @override
  String get emergencyNothing => 'कुछ नहीं';

  @override
  String get emergencyTrial => 'डेमो के बटन';

  @override
  String get emergencyTrialWhy => 'कोई आपातकालीन सेवा जुड़ी नहीं है। नकली जवाब चुनें।';

  @override
  String emergencyTrialAnswer(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'waiting': 'कोई जवाब नहीं',
      'answered': 'एक सेवा जवाब देती है',
      'notSent': 'भेजना नहीं होता',
      'offline': 'कनेक्शन नहीं',
      'other': '$answer',
    });
    return '$_temp0';
  }

  @override
  String emergencyTrialSub(String answer) {
    String _temp0 = intl.Intl.selectLogic(answer, {
      'waiting': 'यहाँ आम बात',
      'answered': 'नकली कंट्रोल रूम मान लेता है',
      'notSent': 'पहुँचना पक्का नहीं',
      'offline': 'फ़ोन से कुछ नहीं जाता',
      'other': '$answer',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTrialCrew => 'जवाब में टीम का नाम हो';

  @override
  String get emergencyCancelTitle => 'यह अनुरोध रद्द करें?';

  @override
  String get emergencyCallGoesOn => '112 की कॉल चलती रहेगी';

  @override
  String emergencyWhoHasIt(String phase) {
    String _temp0 = intl.Intl.selectLogic(phase, {
      'answered': 'एक सेवा ने जवाब दिया है',
      'notSent': 'किसी सेवा को नहीं मिला',
      'offline': 'किसी सेवा को नहीं मिला',
      'unsure': 'शायद किसी सेवा को मिला हो',
      'other': 'किसी सेवा ने जवाब नहीं दिया',
    });
    return '$_temp0';
  }

  @override
  String emergencyCallsNobodyOff(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nobody': 'इससे 112 की कॉल नहीं रुकती',
      'other': 'इससे न 112 रुकता है, न कोई सेवा',
    });
    return '$_temp0';
  }

  @override
  String get emergencyTell112 => 'अगर 112 पर कॉल किया था, तो उन्हें खुद बताएँ।';

  @override
  String get emergencyTellThem => 'सेवा फिर भी आ सकती है, इसलिए उन्हें बताएँ।';

  @override
  String get emergencyCancelAndKeep => 'रद्द करें, रिकॉर्ड रखें';

  @override
  String get emergencyCancelling => 'रद्द हो रहा है…';

  @override
  String get emergencyNotCancelled => 'रद्द नहीं हुआ';

  @override
  String get emergencyNotCancelledSub => 'अनुरोध अभी खुला है। फिर कोशिश करें या 112 पर कॉल करें।';

  @override
  String get emergencyKeepOpen => 'अनुरोध खुला रखें';

  @override
  String get emergencyCancelledAnswered => 'यहाँ रद्द हुआ। सेवा को खुद बताएँ';

  @override
  String get emergencyCancelledUnanswered => 'रद्द हुआ। कोई मदद पक्की नहीं थी';

  @override
  String get emergencyShareTitle => 'अपनी लोकेशन शेयर करें';

  @override
  String get emergencyShareSub => 'किसी आपातकालीन सेवा को नहीं बताया जाता।';

  @override
  String get emergencyShareWith => 'किसके साथ';

  @override
  String get emergencyHowLong => 'कितनी देर';

  @override
  String emergencyHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n घंटे');
    return '$_temp0';
  }

  @override
  String emergencyShareUntil(String time) {
    return '$time तक शेयर करें';
  }

  @override
  String get emergencySharing => 'शेयर हो रही है…';

  @override
  String get emergencyNoPlace => 'आप कहाँ हैं, यह पता नहीं चला';

  @override
  String get emergencySharedTitle => 'आपकी लोकेशन शेयर है';

  @override
  String emergencyTheySeeUntil(String time) {
    return 'वे इसे $time तक देख सकते हैं।';
  }

  @override
  String get emergencyStopSharing => 'शेयर करना रोकें';

  @override
  String get emergencyShareStopped => 'शेयर करना बंद हुआ';

  @override
  String get emergencyContactsTitle => 'SOS संपर्क';

  @override
  String emergencyCalledFirst(String relation) {
    return '$relation, पहले कॉल';
  }

  @override
  String emergencySayFirst(String name, String relation) {
    return '$name, $relation, पहले कॉल। बदलें या हटाएँ';
  }

  @override
  String emergencyCallPerson(String name) {
    return '$name को कॉल करें';
  }

  @override
  String emergencySayCallPerson(String name, String phone) {
    return '$name को कॉल करें, $phone';
  }

  @override
  String get emergencyThen => 'फिर';

  @override
  String get emergencyGoesWithSos => 'यह सूची हर SOS के साथ जाती है।';

  @override
  String get emergencyAddContact => 'संपर्क जोड़ें';

  @override
  String get emergencyNoContacts => 'कोई संपर्क सेव नहीं';

  @override
  String get emergencyNoContactsSub => 'किसी ऐसे को जोड़ें जिसे आपातकाल में पता होना चाहिए।';

  @override
  String get emergencyChangeContact => 'संपर्क बदलें';

  @override
  String get emergencyName => 'नाम';

  @override
  String get emergencyNameHint => 'पूरा नाम';

  @override
  String get emergencyPhone => 'फ़ोन';

  @override
  String emergencyByText(String demo) {
    return 'वे SMS से हाँ कहते हैं। $demo';
  }

  @override
  String get emergencyNameWrong => 'उनका नाम लिखें';

  @override
  String get emergencyPhoneShort => 'पूरा नंबर लिखें';

  @override
  String get emergencyPhoneDigits => 'सिर्फ़ अंक लिखें';

  @override
  String get emergencySaving => 'सेव हो रहा है…';

  @override
  String get emergencyGone => 'यह संपर्क अब सेव नहीं है';

  @override
  String get emergencyTheyAre => 'वे आपके';

  @override
  String get emergencyCallFirst => 'पहले इन्हें कॉल करें';

  @override
  String emergencyInsteadOf(String name) {
    return '$name की जगह';
  }

  @override
  String get emergencyTheyGet => 'SOS में उन्हें मिलता है';

  @override
  String get emergencyGetPlace => 'आपकी लाइव लोकेशन';

  @override
  String get emergencyGetSms => 'एक संदेश';

  @override
  String get emergencyGetUntil => 'SOS खत्म होने तक';

  @override
  String get emergencySaveContact => 'संपर्क सेव करें';

  @override
  String get emergencyRemove => 'हटाएँ';

  @override
  String emergencyRemoveTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get emergencyRemoveSub => 'आपके SOS भेजने पर उन्हें नहीं बताया जाएगा।';

  @override
  String emergencyContactAdded(String name) {
    return '$name को जोड़ा';
  }

  @override
  String emergencyContactSaved(String name) {
    return '$name सेव हुआ';
  }

  @override
  String emergencyContactRemoved(String name) {
    return '$name को हटाया';
  }

  @override
  String get emergencyLastContact => 'कम से कम एक संपर्क रखें';

  @override
  String get emergencyEditMedicalId => 'मेडिकल आईडी बदलें';

  @override
  String emergencyAllergicTo(String list) {
    return '$list से एलर्जी';
  }

  @override
  String get emergencyNoAllergies => 'कोई एलर्जी दर्ज नहीं';

  @override
  String get emergencyNoConditions => 'कोई बीमारी दर्ज नहीं';

  @override
  String emergencyCountOf(String part, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n एलर्जी', zero: 'कोई एलर्जी नहीं');
    String _temp1 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n बीमारियाँ',
      one: '1 बीमारी',
      zero: 'कोई बीमारी नहीं',
    );
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ', one: '1 दवा', zero: 'कोई दवा नहीं');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n संपर्क', zero: 'कोई संपर्क नहीं');
    String _temp4 = intl.Intl.selectLogic(part, {
      'allergies': '$_temp0',
      'conditions': '$_temp1',
      'medicines': '$_temp2',
      'other': '$_temp3',
    });
    return '$_temp4';
  }

  @override
  String emergencyNotLoaded(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'medicines': 'दवाएँ नहीं खुलीं', 'other': 'संपर्क नहीं खुले'});
    return '$_temp0';
  }

  @override
  String get emergencyHeight => 'कद';

  @override
  String get emergencyWeight => 'वज़न';

  @override
  String emergencyCm(String amount) {
    return '$amount cm';
  }

  @override
  String emergencyKg(String amount) {
    return '$amount kg';
  }

  @override
  String get emergencySex => 'लिंग';

  @override
  String get emergencyCallHead => 'कॉल करें';

  @override
  String emergencyAll(int n) {
    return 'सभी $n';
  }

  @override
  String emergencySayAllContacts(int n) {
    return 'सभी $n संपर्क';
  }

  @override
  String get emergencyShown => 'SOS में दिखता है';

  @override
  String get emergencyShownSub => 'मदद करने वाले क्या पढ़ सकते हैं';

  @override
  String get emergencyShownAll => 'सब कुछ';

  @override
  String emergencyShownNot(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'allergies': 'एलर्जी नहीं',
      'conditions': 'बीमारियाँ नहीं',
      'medicines': 'दवाएँ नहीं',
      'other': 'संपर्क नहीं',
    });
    return '$_temp0';
  }

  @override
  String emergencyShownHidden(int n) {
    return '$n हिस्से छिपे हैं';
  }

  @override
  String get emergencyHidden => 'छिपा है';

  @override
  String emergencySayShow(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'allergies': 'SOS में एलर्जी दिखाएँ',
      'conditions': 'SOS में बीमारियाँ दिखाएँ',
      'medicines': 'SOS में दवाएँ दिखाएँ',
      'other': 'SOS में संपर्क दिखाएँ',
    });
    return '$_temp0';
  }

  @override
  String get emergencyAbhaCard => 'ABHA कार्ड';

  @override
  String emergencyAbhaEnds(String end) {
    return 'अंत में $end';
  }

  @override
  String get emergencyLinkAbha => 'ABHA जोड़ें';

  @override
  String get emergencyAbhaNone => 'जुड़ा नहीं';

  @override
  String get emergencyAccess => 'आपातकालीन पहुँच';

  @override
  String get emergencyAccessSub => 'डॉक्टरों के लिए';

  @override
  String get emergencyDone => 'हो गया';

  @override
  String get emergencyRely => 'हर SOS और आपातकालीन पहुँच में शेयर होता है। इसे सही रखें।';

  @override
  String get emergencyBlood => 'ब्लड ग्रुप';

  @override
  String emergencySayBlood(String group) {
    return 'ब्लड ग्रुप $group';
  }

  @override
  String get emergencyNoBlood => 'ब्लड ग्रुप दर्ज नहीं';

  @override
  String emergencyListTitle(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'एलर्जी', 'other': 'बीमारियाँ'});
    return '$_temp0';
  }

  @override
  String get emergencyAdd => 'जोड़ें';

  @override
  String emergencySayAdd(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'एलर्जी जोड़ें', 'other': 'बीमारी जोड़ें'});
    return '$_temp0';
  }

  @override
  String emergencyExample(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {'allergies': 'जैसे पेनिसिलिन', 'other': 'जैसे दमा'});
    return '$_temp0';
  }

  @override
  String emergencySayRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String get emergencyNoneRecorded => 'कुछ दर्ज नहीं';

  @override
  String get emergencyFromList => 'आपकी दवाओं की सूची से';

  @override
  String get emergencySaveMedicalId => 'मेडिकल आईडी सेव करें';

  @override
  String get emergencyMedicalSaved => 'मेडिकल आईडी सेव हुई';

  @override
  String get emergencyHeightHint => 'cm में';

  @override
  String get emergencyWeightHint => 'kg में';

  @override
  String emergencyBetween(String least, String most) {
    return '$least से $most के बीच';
  }

  @override
  String get emergencyLeaveTitle => 'बदलाव सेव करें?';

  @override
  String get emergencyLeaveSub => 'ये अभी सेव नहीं हुए।';

  @override
  String get emergencyLeave => 'बिना सेव किए जाएँ';

  @override
  String get emergencyTried => 'इस डेमो में आज़माए';

  @override
  String get emergencySamples => 'नमूने';

  @override
  String emergencyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'sos': 'SOS अनुरोध',
      'sosAnswered': 'SOS का जवाब',
      'test': 'टेस्ट अलर्ट',
      'other': 'लोकेशन शेयर',
    });
    return '$_temp0';
  }

  @override
  String emergencyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'sending': 'भेजा जा रहा है',
      'waiting': 'अभी जवाब नहीं',
      'answered': 'जवाब मिला, अभी खुला',
      'notSent': 'नहीं गया',
      'sharing': 'अभी शेयर है',
      'cancelled': 'रद्द',
      'other': 'खत्म',
    });
    return '$_temp0';
  }

  @override
  String get emergencyMadeUp => 'ये बनाए गए नमूने हैं। असल में कुछ नहीं हुआ।';

  @override
  String get emergencyRunTest => 'टेस्ट अलर्ट चलाएँ';

  @override
  String get emergencyNobodyIsTold => 'किसी को नहीं बताया जाता';

  @override
  String get emergencyTestSaved => 'टेस्ट सेव हुआ। किसी को नहीं बताया';

  @override
  String get emergencyNoRequests => 'कोई पुराना अनुरोध नहीं';

  @override
  String get emergencyNoRequestsSub => 'हर SOS और हर टेस्ट यहाँ रहता है।';

  @override
  String get emergencyUnknown => 'यह अनुरोध नहीं मिला';

  @override
  String get emergencyTestDone => 'किसी को नहीं बताया गया';

  @override
  String get emergencyTestWords => 'टेस्ट से न संदेश जाता है, न कॉल।';

  @override
  String emergencySharedWith(String names) {
    return '$names के साथ शेयर';
  }

  @override
  String emergencySharedTo(String time) {
    return '$time तक।';
  }

  @override
  String get emergencyOutcomeNotSent => 'किसी सेवा को नहीं मिला। कोई नहीं आ रहा।';

  @override
  String get emergencyEndAnswered => 'जवाब के बाद आपने रद्द किया';

  @override
  String get emergencyOutcomeAnswered => 'इससे वह सेवा वापस नहीं लौटती जिसने हाँ कहा था।';

  @override
  String get emergencyEndWaiting => 'जवाब से पहले आपने रद्द किया';

  @override
  String get emergencyOutcomeWaiting => 'किसी सेवा ने जवाब नहीं दिया था।';

  @override
  String get emergencyOutcomeNoService => 'पहुँचा नहीं, फिर आपने रद्द किया।';

  @override
  String get emergencyEndSending => 'आपने इसे रद्द किया';

  @override
  String get emergencyOutcomeSending => 'पता नहीं कि यह गया या नहीं।';

  @override
  String emergencyTakenTo(String place) {
    return '$place ले जाया गया';
  }

  @override
  String get emergencyEnded => 'यह SOS खत्म है';

  @override
  String get emergencyStillOpenTitle => 'अभी खुला है';

  @override
  String get emergencyOutcomeOpen => 'अभी क्या पता है, यह देखने के लिए खोलें।';

  @override
  String get emergencyOpenIt => 'अपना SOS खोलें';

  @override
  String get emergencySampleNote => 'एक नकली नमूना, असली आपातकाल नहीं।';

  @override
  String get emergencyTriedNote => 'इस डेमो में आज़माया। किसी तक नहीं पहुँचा।';

  @override
  String get emergencyStatus => 'स्थिति';

  @override
  String get emergencyWho => 'किसने जवाब दिया';

  @override
  String get emergencyShared => 'शेयर हुआ';

  @override
  String get emergencyNobody => 'किसी ने नहीं';

  @override
  String get emergencyNoData => 'असल में कोई जानकारी शेयर नहीं हुई।';

  @override
  String get emergencyMore => 'और';

  @override
  String get emergencyShareReport => 'रिपोर्ट शेयर करें';

  @override
  String get emergencyReportIssue => 'समस्या बताएँ';

  @override
  String emergencyUntil(String time) {
    return '$time तक';
  }

  @override
  String emergencyEvent(String event, String name) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'started': 'SOS शुरू हुआ',
      'triedAgain': 'फिर कोशिश की',
      'delivered': 'सेवा तक पहुँचा',
      'deliveryFailed': 'नहीं पहुँचा',
      'answered': '$name ने जवाब दिया',
      'crewNamed': 'टीम बताई गई, $name',
      'contactsTold': 'संपर्कों को बताया गया',
      'abhaAccessGranted': 'ABHA आपातकालीन पहुँच, $name',
      'crewArrived': 'टीम पहुँची, $name',
      'admitted': 'भर्ती, $name',
      'discharged': 'छुट्टी मिली',
      'closedByService': 'सेवा ने बंद किया',
      'cancelled': 'आपने यहाँ रद्द किया',
      'sharingStarted': 'शेयर करना शुरू',
      'sharingStopped': 'शेयर करना रुका',
      'sharingExpired': 'शेयर का समय पूरा हुआ',
      'testStarted': 'टेस्ट शुरू हुआ',
      'testFinished': 'कुछ नहीं भेजा गया',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String emergencyStep(String event) {
    String _temp0 = intl.Intl.selectLogic(event, {
      'answered': 'सेवा ने जवाब दिया',
      'crewNamed': 'टीम बताई गई',
      'abhaAccessGranted': 'रिकॉर्ड खुले',
      'crewArrived': 'टीम पहुँची',
      'admitted': 'भर्ती',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get helpTitle => 'मदद';

  @override
  String get helpSearch => 'सवाल खोजें';

  @override
  String helpTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'आपात स्थिति',
      'records': 'रिकॉर्ड',
      'visits': 'मुलाकातें',
      'other': 'खाता',
    });
    return '$_temp0';
  }

  @override
  String get helpEmergency => 'आपात स्थिति में 112 पर कॉल करें। जब तक कोई सेवा जवाब न दे, मदद पक्की नहीं है।';

  @override
  String get helpCall112 => '112 पर कॉल करें';

  @override
  String get helpNone => 'यहाँ अभी कोई जवाब नहीं';

  @override
  String get helpNoneWhy => 'हमसे चैट करें।';

  @override
  String get helpNotFound => 'कोई जवाब नहीं मिला';

  @override
  String get helpNotFoundWhy => 'दूसरा शब्द लिखें, या हमसे चैट करें।';

  @override
  String get helpClear => 'खोज हटाएँ';

  @override
  String get helpReachUs => 'हमसे संपर्क';

  @override
  String get helpAskCall => 'कॉल मँगाएँ';

  @override
  String get helpSayAskCall => 'अपने खाते के नंबर पर कॉल मँगाएँ';

  @override
  String get helpAbdm => 'ABDM हेल्पलाइन';

  @override
  String get helpAbdmFree => '14477, मुफ़्त';

  @override
  String get helpSayAbdm => 'ABDM हेल्पलाइन, 14477, मुफ़्त, ABHA और KYC की दिक्कत के लिए';

  @override
  String get helpComplaint => 'शिकायत';

  @override
  String helpDays(int n) {
    return '$n दिन';
  }

  @override
  String helpSayComplaint(int n) {
    return 'शिकायत अधिकारी से शिकायत, $n दिनों में जवाब';
  }

  @override
  String get helpChat => 'हमसे चैट करें';

  @override
  String helpCallAsked(String end) {
    return 'हम $end वाले नंबर पर कॉल करेंगे';
  }

  @override
  String get helpCallAlready => 'आप पहले ही कह चुके हैं। हम कॉल करेंगे।';

  @override
  String get helpNoPhone => 'पहले अपनी जानकारी में नंबर जोड़ें';

  @override
  String get helpCare => 'EMD Care';

  @override
  String helpHello(String name) {
    return 'नमस्ते $name। आज हम क्या मदद करें?';
  }

  @override
  String get helpHelloAny => 'नमस्ते। आज हम क्या मदद करें?';

  @override
  String helpAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'यह SOS के बारे में है।',
      'records': 'यह आपके रिकॉर्ड के बारे में है।',
      'visit': 'यह आपकी मुलाकात के बारे में है।',
      'payment': 'यह आपके भुगतान के बारे में है।',
      'order': 'यह आपके ऑर्डर के बारे में है।',
      'recordAccess': 'यह इस बारे में है कि आपके रिकॉर्ड किसने देखे।',
      'consentRequest': 'यह सहमति के अनुरोध के बारे में है।',
      'other': 'बताएँ, क्या हुआ।',
    });
    return '$_temp0';
  }

  @override
  String get helpTopics => 'विषय';

  @override
  String helpTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'SOS और आपात स्थिति',
      'records': 'रिकॉर्ड और ABHA',
      'visit': 'मुलाकात',
      'payment': 'भुगतान',
      'order': 'दवा का ऑर्डर',
      'recordAccess': 'किसी ने मेरे रिकॉर्ड देखे',
      'consentRequest': 'सहमति का अनुरोध',
      'other': 'कुछ और',
    });
    return '$_temp0';
  }

  @override
  String helpAutomatic(String time) {
    return '$time, अपने आप भेजा जवाब';
  }

  @override
  String get helpYou => 'आप';

  @override
  String get helpMessage => 'आपका संदेश';

  @override
  String get helpSend => 'भेजें';

  @override
  String get helpSending => 'भेज रहे हैं…';

  @override
  String get helpAttach => 'फ़ाइल जोड़ें';

  @override
  String get helpTooLong => 'यह बहुत लंबा है। इसे हिस्सों में भेजें।';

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
  String get insuranceTitle => 'बीमा';

  @override
  String insuranceAmount(String unit, String n) {
    String _temp0 = intl.Intl.selectLogic(unit, {'lakh': '$n लाख', 'crore': '$n करोड़', 'other': '$n'});
    return '$_temp0';
  }

  @override
  String insuranceLeft(String cover) {
    return '$cover में से बाकी';
  }

  @override
  String insuranceSayLeft(String left, String cover) {
    return '$cover के कवर में से $left बाकी';
  }

  @override
  String insuranceUsed(String used, String day) {
    return '$used इस्तेमाल, $day को नया होगा';
  }

  @override
  String insuranceEnded(String day) {
    return 'यह पॉलिसी $day को खत्म हो गई';
  }

  @override
  String get insuranceEndedDo => 'इसे नया कराने के लिए बीमा कंपनी से बात करें।';

  @override
  String get insurancePolicy => 'पॉलिसी';

  @override
  String get insuranceNone => 'यहाँ अभी कोई बीमा नहीं';

  @override
  String get insuranceNoneDo => 'इसे जोड़ने में हमारी टीम मदद करेगी।';

  @override
  String get insuranceAskUs => 'हमसे चैट करें';

  @override
  String get insuranceClaims => 'क्लेम';

  @override
  String insuranceNeedYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n में आपकी ज़रूरत है',
      one: '1 में आपकी ज़रूरत है',
    );
    return '$_temp0';
  }

  @override
  String insuranceThisYear(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'इस साल $n', zero: 'इस साल कोई नहीं');
    return '$_temp0';
  }

  @override
  String get insuranceMedicines => 'दवाएँ';

  @override
  String insuranceTiers(int from, int to) {
    return 'कवर में: श्रेणी $from से $to';
  }

  @override
  String insuranceTierList(String tiers) {
    return 'कवर में: श्रेणी $tiers';
  }

  @override
  String get insuranceNoTiers => 'कवर में नहीं';

  @override
  String get insuranceCashless => 'यहाँ कैशलेस';

  @override
  String insuranceAll(int n) {
    return 'सभी $n';
  }

  @override
  String get insuranceShowCard => 'मेरा कार्ड दिखाएँ';

  @override
  String get insuranceMember => 'सदस्य नंबर';

  @override
  String insuranceGroup(String number) {
    return 'ग्रुप $number';
  }

  @override
  String get insuranceDownload => 'कार्ड डाउनलोड करें';

  @override
  String insuranceClaimed(String sum) {
    return 'इस साल $sum';
  }

  @override
  String insuranceStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'inReview': 'जाँच चल रही है',
      'documentsNeeded': 'आपको कुछ करना है',
      'approved': 'मंज़ूर, पैसा अभी नहीं आया',
      'settled': 'भुगतान हो गया',
      'rejected': 'नामंज़ूर',
      'other': '$status',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNoAmount => 'रकम अभी पता नहीं';

  @override
  String insuranceAsked(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'बीमा कंपनी ने पर्चा माँगा है',
      'bill': 'बीमा कंपनी ने बिल माँगा है',
      'dischargeSummary': 'बीमा कंपनी ने डिस्चार्ज समरी माँगी है',
      'testReport': 'बीमा कंपनी ने जाँच रिपोर्ट माँगी है',
      'other': 'बीमा कंपनी ने एक कागज़ माँगा है',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepDone(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'preApprovalRequested': 'मंज़ूरी माँगी गई',
      'submitted': 'क्लेम भेजा गया',
      'documentsAsked': 'बीमा कंपनी ने कागज़ माँगा',
      'documentsSent': 'कागज़ भेजा गया',
      'documentsVerified': 'कागज़ जाँचे गए',
      'payoutReviewed': 'भुगतान जाँचा गया',
      'approved': 'बीमा कंपनी ने मंज़ूर किया',
      'rejected': 'बीमा कंपनी ने नामंज़ूर किया',
      'settled': 'भुगतान हो गया',
      'other': '$step',
    });
    return '$_temp0';
  }

  @override
  String insuranceStepOpen(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'documentsSent': 'आपके कागज़ का इंतज़ार',
      'documentsVerified': 'बीमा कंपनी कागज़ जाँच रही है',
      'payoutReviewed': 'बीमा कंपनी भुगतान जाँच रही है',
      'approved': 'बीमा कंपनी की मंज़ूरी का इंतज़ार',
      'settled': 'भुगतान का इंतज़ार',
      'other': 'बीमा कंपनी के जवाब का इंतज़ार',
    });
    return '$_temp0';
  }

  @override
  String get insuranceNow => 'अभी';

  @override
  String get insuranceStands => 'क्लेम कहाँ तक पहुँचा';

  @override
  String get insuranceSteps => 'सभी कदम और जानकारी';

  @override
  String get insuranceReference => 'नंबर';

  @override
  String get insuranceKindOf => 'प्रकार';

  @override
  String insuranceKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'cashless': 'कैशलेस',
      'reimbursement': 'पैसे वापसी',
      'outpatient': 'बिना भर्ती की मुलाकात',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get insuranceStarted => 'शुरू हुआ';

  @override
  String get insuranceVia => 'किससे भेजा';

  @override
  String insuranceRoute(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {'nhcx': 'NHCX, राष्ट्रीय क्लेम एक्सचेंज', 'other': 'बीमा कंपनी'});
    return '$_temp0';
  }

  @override
  String get insuranceUpload => 'कागज़ भेजें';

  @override
  String get insuranceStart => 'क्लेम शुरू करें';

  @override
  String get insuranceNothing => 'आपको कुछ नहीं करना है';

  @override
  String get insuranceNoClaims => 'अभी कोई क्लेम नहीं';

  @override
  String get insurancePaid => 'क्या आप पैसे दे चुके हैं?';

  @override
  String get insuranceNotPaid => 'नहीं, कैशलेस माँगें';

  @override
  String get insuranceNotPaidSub => 'भर्ती होने से पहले';

  @override
  String get insurancePayBack => 'हाँ, पैसे वापस चाहिए';

  @override
  String get insurancePayBackSub => 'जो बिल भरे, वे भेजें';

  @override
  String insuranceDocument(String document) {
    String _temp0 = intl.Intl.selectLogic(document, {
      'prescription': 'पर्चा भेजें',
      'bill': 'बिल भेजें',
      'dischargeSummary': 'डिस्चार्ज समरी भेजें',
      'testReport': 'जाँच रिपोर्ट भेजें',
      'other': 'कागज़ भेजें',
    });
    return '$_temp0';
  }

  @override
  String insuranceOnlyThis(String insurer) {
    return '$insurer को सिर्फ़ यह फ़ाइल मिलेगी, सिर्फ़ इस क्लेम के लिए।';
  }

  @override
  String insuranceOnlyBills(String insurer) {
    return '$insurer को सिर्फ़ ये बिल और जानकारी मिलेगी, और कुछ नहीं।';
  }

  @override
  String insuranceOnlyPlan(String insurer) {
    return '$insurer और अस्पताल को सिर्फ़ यह जानकारी मिलेगी, और कुछ नहीं।';
  }

  @override
  String get insuranceInsurer => 'आपकी बीमा कंपनी';

  @override
  String insuranceSendTo(String insurer) {
    return '$insurer को भेजें';
  }

  @override
  String get insuranceSending => 'भेज रहे हैं…';

  @override
  String insuranceSent(String insurer) {
    return '$insurer को भेज दिया';
  }

  @override
  String get insuranceAskCashless => 'कैशलेस माँगें';

  @override
  String get insuranceHospital => 'अस्पताल';

  @override
  String get insuranceChoose => 'चुनें';

  @override
  String get insuranceTreatment => 'इलाज';

  @override
  String get insuranceTreatmentHint => 'जैसा डॉक्टर ने बताया';

  @override
  String get insuranceFirstDay => 'भर्ती का पहला दिन';

  @override
  String insuranceMissing(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'hospital': 'अस्पताल चुनें',
      'treatment': 'इलाज लिखें',
      'day': 'दिन चुनें',
      'title': 'लिखें कि किस चीज़ के लिए',
      'provider': 'लिखें कि किसे पैसे दिए',
      'amount': 'कुल रकम रुपये में लिखें',
      'other': 'कम से कम एक बिल जोड़ें',
    });
    return '$_temp0';
  }

  @override
  String get insuranceGetBack => 'अपने पैसे वापस पाएँ';

  @override
  String get insuranceFor => 'किस चीज़ के लिए';

  @override
  String get insuranceForHint => 'लैब जाँच';

  @override
  String get insurancePaidTo => 'किसे पैसे दिए';

  @override
  String get insuranceTotal => 'बिलों की कुल रकम, ₹ में';

  @override
  String get insuranceAddBill => 'बिल जोड़ें';

  @override
  String get insuranceAddFile => 'कागज़ जोड़ें';

  @override
  String insuranceRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'policy_not_active': 'यह पॉलिसी चालू नहीं है',
      'already_requested': 'इस अस्पताल और दिन के लिए आप पहले ही माँग चुके हैं',
      'hospital_not_cashless': 'यह अस्पताल अब कैशलेस नहीं है',
      'day_passed': 'यह दिन बीत चुका है',
      'bill_already_claimed': 'यह बिल दूसरे क्लेम में है',
      'claim_closed': 'यह क्लेम बंद हो चुका है',
      'document_not_asked': 'यह कागज़ बीमा कंपनी के पास पहले से है',
      'other': 'अपनी भरी जानकारी जाँचें',
    });
    return '$_temp0';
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
  String get pharmacyTitle => 'दवा की दुकान';

  @override
  String get pharmacyOrders => 'आपके ऑर्डर';

  @override
  String get pharmacyNoMedicines => 'अभी कोई दवा नहीं';

  @override
  String get pharmacyAddMedicine => 'दवा जोड़ें';

  @override
  String get pharmacyNoneLeft => 'खत्म हो गई';

  @override
  String pharmacyLeft(String amount) {
    return '$amount बची';
  }

  @override
  String pharmacyDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन की बची', one: '1 दिन की बची');
    return '$_temp0';
  }

  @override
  String pharmacyRunsOutFirst(String medicine, String left) {
    return '$medicine सबसे पहले खत्म होगी, $left';
  }

  @override
  String get pharmacyNext => 'इसके बाद खत्म होंगी';

  @override
  String get pharmacyAll => 'सभी';

  @override
  String get pharmacySayAll => 'सभी दवाएँ';

  @override
  String pharmacySayRefill(String medicine, String left) {
    return '$medicine, $left. फिर से मँगाएँ';
  }

  @override
  String pharmacyOrderDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ मँगाएँ', one: '1 दवा मँगाएँ');
    return '$_temp0';
  }

  @override
  String get pharmacyChoose => 'दवाएँ चुनें';

  @override
  String get pharmacyUpload => 'अपलोड';

  @override
  String get pharmacySayUpload => 'पर्चा अपलोड करें';

  @override
  String get pharmacySearch => 'खोजें';

  @override
  String get pharmacySaySearch => 'सभी दवाओं में खोजें';

  @override
  String get pharmacyNear => 'आपके पास';

  @override
  String get pharmacySayNear => 'आपके पास की दवा की दुकानें';

  @override
  String get pharmacyChecked => 'फ़ार्मासिस्ट जाँचते हैं';

  @override
  String get pharmacyCheckedWhy =>
      'आपके पर्चे ऑर्डर के साथ जाते हैं। भेजने से पहले रजिस्टर्ड फ़ार्मासिस्ट उन्हें जाँचते हैं। लाइसेंस वाली दुकानें ही बेचती हैं।';

  @override
  String get pharmacyFromHome => 'आपके घर से दूरी';

  @override
  String get pharmacyFromHere => 'आप जहाँ हैं वहाँ से दूरी';

  @override
  String get pharmacyUseHere => 'मेरी जगह से देखें';

  @override
  String get pharmacyLocationOff => 'इस ऐप के लिए लोकेशन बंद है';

  @override
  String get pharmacyOpenMap => 'नक्शा खोलें';

  @override
  String get pharmacyOnMap => 'दवा की दुकान';

  @override
  String get pharmacyNoPlace => 'कहाँ के पास देखें?';

  @override
  String get pharmacyNoPlaceWhy => 'आपके घर का पता अभी हमारे पास नहीं है।';

  @override
  String get pharmacyNoneNear => 'आपके पास कोई दुकान नहीं मिली';

  @override
  String pharmacyKm(String km) {
    return '$km किमी';
  }

  @override
  String pharmacyUnit(String unit) {
    String _temp0 = intl.Intl.selectLogic(unit, {'min': 'मिनट', 'h': 'घंटे', 'km': 'किमी', 'other': '$unit'});
    return '$_temp0';
  }

  @override
  String get pharmacyRefills => 'आपकी दवाएँ';

  @override
  String pharmacyStep(int n) {
    return '3 में से चरण $n';
  }

  @override
  String pharmacyPackOf(int n) {
    return '$n का पैक';
  }

  @override
  String get pharmacySayNeedsRx => 'पर्चा चाहिए';

  @override
  String get pharmacyAlreadyComing => 'पहले से आ रही है';

  @override
  String get pharmacySignRx => 'पर्चा साथ जाता है';

  @override
  String get pharmacySignPack => 'हर दवा का एक पैक';

  @override
  String get pharmacySignCheck => 'फ़ार्मासिस्ट जाँचते हैं';

  @override
  String get pharmacyNotDue => 'अभी ज़रूरी नहीं';

  @override
  String get pharmacyDone => 'हो गया';

  @override
  String get pharmacyWhichRx => 'किनके लिए पर्चा चाहिए';

  @override
  String pharmacyOnFile(String names) {
    return '$names। जो पर्चा हमारे पास है वही ऑर्डर के साथ जाएगा।';
  }

  @override
  String pharmacyChooseShop(String amount) {
    return 'दुकान चुनें, $amount';
  }

  @override
  String get pharmacyPickFirst => 'पहले दवा चुनें';

  @override
  String get pharmacyNothingToOrder => 'मँगाने को कुछ नहीं';

  @override
  String get pharmacyNothingToOrderWhy => 'जो दवाएँ आप अभी लेते हैं वे यहाँ दिखेंगी।';

  @override
  String get pharmacyPaper => 'पर्चा जोड़ें';

  @override
  String pharmacyPaperFor(String names) {
    return '$names के लिए';
  }

  @override
  String get pharmacyPaperAdded => 'पर्चा जुड़ गया';

  @override
  String get pharmacyPaperFirst => 'पहले पर्चा जोड़ें';

  @override
  String get pharmacyPaperWho => 'यह सिर्फ़ उसी दुकान को जाएगा जहाँ से आप मँगाएँगे।';

  @override
  String get pharmacyTakePhoto => 'फ़ोटो लें';

  @override
  String get pharmacyPicture => 'तस्वीर';

  @override
  String get pharmacyFile => 'फ़ाइल';

  @override
  String get pharmacyCameraOff => 'इस ऐप के लिए कैमरा बंद है';

  @override
  String get pharmacyUploading => 'पर्चा भेजा जा रहा है';

  @override
  String get pharmacyFileBig => 'यह फ़ाइल 10 MB से बड़ी है';

  @override
  String get pharmacyFileKind => 'फ़ोटो या PDF चुनें';

  @override
  String get pharmacyGenerics => 'सस्ती जेनेरिक दवाएँ';

  @override
  String get pharmacyGenericsNote => 'मंज़ूरी के रिकॉर्ड के बिना कोई दवा नहीं बदलती।';

  @override
  String pharmacyGenericFor(String medicine, String amount) {
    return '$medicine के लिए, $amount';
  }

  @override
  String pharmacyBiosimilarFor(String medicine, String amount) {
    return '$medicine की बायोसिमिलर, $amount';
  }

  @override
  String pharmacyBackTo(String medicine) {
    return 'वापस $medicine';
  }

  @override
  String get pharmacyAsPrescribed => 'जैसा पर्चे में है';

  @override
  String pharmacySwitched(String medicine) {
    return 'अगली बार $medicine आएगी';
  }

  @override
  String get pharmacyNoGenerics => 'कोई सस्ती दवा नहीं मिली';

  @override
  String get pharmacyHowSwitch => 'दवा कैसे बदलती है';

  @override
  String get pharmacyHowSame => 'जेनेरिक में वही दवा, वही ताकत और वही रूप होना चाहिए, कम दाम में।';

  @override
  String get pharmacyHowRecord => 'हम सिर्फ़ मंज़ूरी के रिकॉर्ड पर बदलते हैं: किसने, नंबर, तारीख और स्रोत।';

  @override
  String get pharmacyHowCheck => 'भेजने से पहले फ़ार्मासिस्ट हर बदलाव जाँचते हैं।';

  @override
  String get pharmacyHowDoctor => 'आपके डॉक्टर को बताया जाता है, और पर्चों के इतिहास में दिखता है।';

  @override
  String get pharmacyWhich => 'कौन सी दुकान?';

  @override
  String get pharmacyHowGet => 'दवा कैसे मिलेगी';

  @override
  String get pharmacyBring => 'घर पहुँचाएँ';

  @override
  String get pharmacyCollect => 'खुद ले आएँ';

  @override
  String get pharmacyFastest => 'सबसे जल्दी';

  @override
  String get pharmacyNearest => 'सबसे पास';

  @override
  String get pharmacyLowest => 'सबसे कम दाम';

  @override
  String get pharmacySoldOut => 'सब स्टॉक में नहीं';

  @override
  String get pharmacyAway => 'दूर';

  @override
  String get pharmacyReadyIn => 'लगभग इतने में तैयार';

  @override
  String get pharmacyRated => 'रेटिंग';

  @override
  String get pharmacyInStock => 'स्टॉक में';

  @override
  String pharmacyAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मिनट पहले',
      one: '1 मिनट पहले',
      zero: 'अभी देखा',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyOnline => 'ऑनलाइन';

  @override
  String get pharmacyDeliveryOnly => 'सिर्फ़ डिलीवरी';

  @override
  String get pharmacyAlwaysOpen => 'दिन रात खुली';

  @override
  String pharmacyToPayment(String amount) {
    return 'भुगतान करें, $amount';
  }

  @override
  String get pharmacyNoShop => 'अभी किसी दुकान में ये नहीं हैं';

  @override
  String get pharmacyNoShopWhy => 'कम दवाएँ चुनें, या बाद में फिर देखें।';

  @override
  String get pharmacyNoCollect => 'इन्हें खुद ले जाने के लिए कोई दुकान नहीं';

  @override
  String get pharmacyNotForSale => 'इनमें से एक नहीं मँगा सकते';

  @override
  String get pharmacyChangeList => 'सूची बदलें';

  @override
  String get pharmacyChooseAnother => 'दुकान चुनें';

  @override
  String get pharmacyPayment => 'भुगतान';

  @override
  String pharmacyToShop(String pharmacy) {
    return '$pharmacy को';
  }

  @override
  String pharmacyFee(String amount) {
    return '$amount डिलीवरी';
  }

  @override
  String get pharmacyFreeDelivery => 'मुफ़्त डिलीवरी';

  @override
  String pharmacyInsuranceOff(String amount) {
    return 'बीमा से $amount कम';
  }

  @override
  String get pharmacyCollectCode => 'अपना कोड दिखाकर लें';

  @override
  String pharmacyPlace(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'home': 'घर', 'office': 'दफ़्तर', 'other': 'दूसरी जगह'});
    return '$_temp0';
  }

  @override
  String get pharmacyNoAddress => 'अभी कोई पता नहीं';

  @override
  String get pharmacyNoAddressWhy => 'अपने खाते में जोड़ें';

  @override
  String pharmacySoon(String day, String time) {
    return '$day, लगभग $time में';
  }

  @override
  String pharmacyWindow(String day, String from, String to) {
    return '$day, $from से $to';
  }

  @override
  String pharmacyMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ', one: '1 दवा');
    return '$_temp0';
  }

  @override
  String pharmacySayPayWay(String way) {
    return '$way। भुगतान का तरीका बदलें';
  }

  @override
  String get pharmacyBill => 'बिल';

  @override
  String get pharmacyBillMedicines => 'दवाएँ';

  @override
  String get pharmacyBillDelivery => 'डिलीवरी';

  @override
  String get pharmacyFree => 'मुफ़्त';

  @override
  String pharmacyBillBenefit(String insurer, int share) {
    return '$insurer की छूट, $share%';
  }

  @override
  String get pharmacyBillTotal => 'कुल';

  @override
  String get pharmacyMrp => 'कोई दाम MRP से ऊपर नहीं। सारे टैक्स शामिल हैं।';

  @override
  String pharmacyGenericsSave(String amount) {
    return 'जेनेरिक से $amount की बचत। भेजने से पहले फ़ार्मासिस्ट हर बदलाव जाँचते हैं।';
  }

  @override
  String get pharmacySeller => 'कौन बेच रहा है';

  @override
  String get pharmacySoldBy => 'बेचने और भेजने वाले';

  @override
  String get pharmacyLicence => 'दवा का लाइसेंस';

  @override
  String get pharmacyLicenceMissing => 'नंबर दुकान से आना बाकी है';

  @override
  String get pharmacyPharmacist => 'फ़ार्मासिस्ट';

  @override
  String get pharmacyPharmacistMissing => 'नाम और रजिस्ट्रेशन आना बाकी है';

  @override
  String get pharmacySellerNote => 'भेजने से पहले फ़ार्मासिस्ट ऑर्डर जाँचते हैं। Schedule X या NDPS दवाएँ नहीं मिलतीं।';

  @override
  String pharmacySees(String pharmacy, String day) {
    return '$pharmacy आपका पर्चा $day तक देख सकती है।';
  }

  @override
  String pharmacyPay(String amount) {
    return '$amount दें';
  }

  @override
  String pharmacyPayCash(String amount) {
    return 'मँगाएँ, डिलीवरी पर $amount दें';
  }

  @override
  String pharmacyTryAgain(String amount) {
    return 'फिर कोशिश करें, $amount';
  }

  @override
  String get pharmacyDeliverTo => 'कहाँ पहुँचाएँ';

  @override
  String get pharmacyWhen => 'कब पहुँचाएँ?';

  @override
  String get pharmacyChange => 'बदलें';

  @override
  String get pharmacyGeneric => 'जेनेरिक';

  @override
  String get pharmacyPlacing => 'ऑर्डर भेजा जा रहा है';

  @override
  String get pharmacyOneMoment => 'एक पल';

  @override
  String get pharmacyNotOrdered => 'कुछ नहीं मँगाया गया';

  @override
  String pharmacyRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'quote_expired': 'दाम पुराने हो गए थे। नया कुल देखें, फिर भुगतान करें।',
      'slot_gone': 'वह समय निकल गया। दूसरा चुनें।',
      'out_of_stock': 'वहाँ एक दवा अभी खत्म हो गई। दूसरी दुकान चुनें।',
      'address_not_served': 'वे वहाँ डिलीवरी नहीं करते। दूसरा पता चुनें।',
      'prescription_needed': 'एक पर्चा बाकी है। उसे अपनी दवाओं में जोड़ें।',
      'method_not_offered': 'यहाँ उस तरह भुगतान नहीं होता। दूसरा तरीका चुनें।',
      'order_expired': 'बहुत देर हो गई। नया कुल देखें, फिर भुगतान करें।',
      'other': 'अपना ऑर्डर देखें, फिर कोशिश करें।',
    });
    return '$_temp0';
  }

  @override
  String get pharmacyNoAnswer => 'अभी जवाब नहीं आया';

  @override
  String get pharmacyNoAnswerWhy => 'ऑर्डर पहुँचा या नहीं, अभी पता नहीं। फिर देखें, वह एक ही बार जाता है।';

  @override
  String get pharmacyOfflineWhy => 'इंटरनेट आने पर फिर कोशिश करें। वही ऑर्डर एक ही बार जाता है।';

  @override
  String get pharmacyCheckAgain => 'फिर देखें';

  @override
  String get pharmacyPlaced => 'ऑर्डर हो गया';

  @override
  String pharmacyIsChecking(String pharmacy) {
    return '$pharmacy आपका पर्चा जाँच रही है।';
  }

  @override
  String pharmacyIsPacking(String pharmacy) {
    return '$pharmacy पैक कर रही है।';
  }

  @override
  String pharmacyComesTo(String when, String place) {
    return '$when, $place।';
  }

  @override
  String get pharmacyWeTell => 'तैयार होने पर हम बताएँगे।';

  @override
  String get pharmacyPaid => 'भुगतान हुआ';

  @override
  String get pharmacyDueAtDoor => 'डिलीवरी पर देना है';

  @override
  String pharmacyCountMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'दवाएँ', one: 'दवा');
    return '$_temp0';
  }

  @override
  String get pharmacyNumberIs => 'ऑर्डर';

  @override
  String get pharmacyTrack => 'ऑर्डर कहाँ है';

  @override
  String get pharmacyGoHome => 'होम पर जाएँ';

  @override
  String pharmacyState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'awaitingPayment': 'भुगतान बाकी',
      'checkingPrescription': 'पर्चा जाँचा जा रहा है',
      'packing': 'ऑर्डर पैक हो रहा है',
      'outForDelivery': 'रास्ते में',
      'readyToCollect': 'ले जाने को तैयार',
      'delivered': 'पहुँच गया',
      'collected': 'ले लिया',
      'cancelled': 'रद्द',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String pharmacyExpected(String time) {
    return 'लगभग $time तक';
  }

  @override
  String pharmacyReadyAround(String time) {
    return 'लगभग $time तक तैयार';
  }

  @override
  String pharmacyPlannedFor(String when) {
    return '$when के लिए तय';
  }

  @override
  String get pharmacyAtCounter => 'काउंटर पर आपके लिए रखा है';

  @override
  String get pharmacyNotPaid => 'भुगतान के बाद ही दुकान को मिलेगा।';

  @override
  String pharmacyCancelReason(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'notPaid': 'समय पर भुगतान नहीं हुआ। कुछ नहीं मँगाया गया।',
      'prescriptionRefused': 'फ़ार्मासिस्ट आपका पर्चा नहीं मान सके।',
      'outOfStock': 'दुकान में एक दवा खत्म हो गई।',
      'other': 'दुकान इसे नहीं भेज सकी।',
    });
    return '$_temp0';
  }

  @override
  String pharmacySentBack(String amount) {
    return '$amount आपको लौटा दिए गए।';
  }

  @override
  String get pharmacyEstimatedTime => 'अनुमानित समय';

  @override
  String get pharmacyLater => 'उम्मीद से देर';

  @override
  String get pharmacyEstimate => 'यह एक अनुमान है';

  @override
  String get pharmacySayPath => 'आपका ऑर्डर कहाँ तक पहुँचा';

  @override
  String pharmacyStation(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'ऑर्डर हुआ',
      'prescriptionChecked': 'पर्चा जाँचा गया',
      'packed': 'पैक हुआ',
      'outForDelivery': 'डिलीवरी के लिए निकला',
      'delivered': 'पहुँच गया',
      'readyToCollect': 'ले जाने को तैयार',
      'collected': 'ले लिया',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyStationNow(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'placed': 'भुगतान बाकी',
      'prescriptionChecked': 'पर्चा जाँचा जा रहा है',
      'packed': 'पैक हो रहा है',
      'outForDelivery': 'रास्ते में',
      'readyToCollect': 'ले जाने को तैयार',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String pharmacyAbout(String time) {
    return 'लगभग $time';
  }

  @override
  String get pharmacyYou => 'आप';

  @override
  String pharmacyVehicle(String vehicle) {
    String _temp0 = intl.Intl.selectLogic(vehicle, {
      'motorbike': 'मोटरसाइकिल',
      'bicycle': 'साइकिल',
      'car': 'कार',
      'other': '$vehicle',
    });
    return '$_temp0';
  }

  @override
  String pharmacyCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get pharmacyCode => 'आपका कोड';

  @override
  String get pharmacyCodeDoor => 'दरवाज़े पर बताएँ';

  @override
  String get pharmacyCodeCounter => 'काउंटर पर दिखाएँ';

  @override
  String get pharmacyEveryStep => 'हर चरण';

  @override
  String get pharmacyHelp => 'मदद लें';

  @override
  String get pharmacyInvoice => 'बिल पाएँ';

  @override
  String get pharmacyInvoiceLater => 'पैक होने के बाद बिल मिलेगा';

  @override
  String pharmacyOrderNumber(String number) {
    return 'ऑर्डर $number';
  }

  @override
  String get pharmacyAgain => 'फिर से मँगाएँ';

  @override
  String get pharmacyNotFound => 'यह ऑर्डर नहीं मिला';

  @override
  String get pharmacyEarlier => 'पहले के';

  @override
  String get pharmacyNoOrders => 'अभी कोई ऑर्डर नहीं';

  @override
  String get pharmacyNoOrdersWhy => 'आपकी मँगाई दवाएँ यहाँ दिखेंगी।';

  @override
  String get pharmacyOrderMore => 'दवाएँ मँगाएँ';

  @override
  String get profileLanguage => 'भाषा';

  @override
  String get profileLanguageYours => 'आपकी भाषा';

  @override
  String get profileLanguageWhat => 'ऐप, सहमति और सूचनाओं के लिए';

  @override
  String get profileLanguageSet => 'ऐप अब हिन्दी में है';

  @override
  String get profileLanguageHere => 'सिर्फ़ इस फ़ोन पर बदली';

  @override
  String get records => 'रिकॉर्ड';

  @override
  String get recordsAdd => 'रिकॉर्ड जोड़ें';

  @override
  String get recordsLoading => 'आपके रिकॉर्ड खुल रहे हैं…';

  @override
  String recordsSearch(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n रिकॉर्ड में खोजें',
      one: '1 रिकॉर्ड में खोजें',
    );
    return '$_temp0';
  }

  @override
  String recordsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n रिकॉर्ड', one: '1 रिकॉर्ड');
    return '$_temp0';
  }

  @override
  String get recordsBody => 'शरीर';

  @override
  String get recordsSayBody => 'शरीर, अंगों के हिसाब से रिकॉर्ड';

  @override
  String get recordsFromAbha => 'ABHA से';

  @override
  String get recordsLinkAbha => 'ABHA जोड़ें';

  @override
  String get recordsSayLinkAbha => 'ABHA जोड़ें। इससे दूसरे अस्पतालों के रिकॉर्ड आ जाते हैं';

  @override
  String get recordsNew => 'नया';

  @override
  String get recordsAll => 'सब';

  @override
  String get recordsSayAll => 'सारी गतिविधि';

  @override
  String get recordsInRange => 'सभी नतीजे सीमा में';

  @override
  String recordsSharedWith(String doctor) {
    return '$doctor देख सकते हैं';
  }

  @override
  String recordsEnds(String day) {
    return '$day को बंद';
  }

  @override
  String get recordsMore => 'और';

  @override
  String get recordsCounter => 'काउंटर पर चेक इन करें';

  @override
  String recordsSynced(String moment) {
    return 'ABDM, $moment';
  }

  @override
  String get recordsSyncing => 'ABDM से अपडेट हो रहा है…';

  @override
  String get recordsRefresh => 'अपडेट करें';

  @override
  String get recordsUpToDate => 'सब अपडेट है';

  @override
  String get recordsAbdmSilent => 'ABDM से जवाब नहीं मिला। आपके रिकॉर्ड यहीं हैं';

  @override
  String get recordsFacilitySilent => 'एक अस्पताल से जवाब नहीं मिला। बाद में फिर करें';

  @override
  String get recordsAbhaOff => 'आपका ABHA चालू नहीं है। पहले उसे चालू करें';

  @override
  String get recordsNone => 'अभी यहाँ कुछ नहीं';

  @override
  String get recordsNoneWords => 'किसी कागज़ की फ़ोटो लें और यहाँ रखें।';

  @override
  String get recordsNewest => 'हर एक का सबसे नया';

  @override
  String get recordsSomeFromAbha => 'इनमें से कुछ ABHA से आए';

  @override
  String get recordsOnlyHere => 'सिर्फ़ इसी ऐप में रखा है';

  @override
  String get recordsMenu => 'और';

  @override
  String get recordsSortAz => 'नाम के क्रम में';

  @override
  String get recordsSortNew => 'नया सबसे ऊपर';

  @override
  String get recordsShareAll => 'सब साझा करें';

  @override
  String recordsNeeds(int n) {
    return 'पर ध्यान दें';
  }

  @override
  String recordsNeedsOfThese(int n, String all) {
    return 'इन $all में से, ध्यान दें';
  }

  @override
  String recordsNeedOf(int n, String all) {
    return '$all में से $n पर ध्यान दें';
  }

  @override
  String get recordsLog => 'रीडिंग लिखें';

  @override
  String get recordsNoReadings => 'अभी कोई रीडिंग नहीं';

  @override
  String get recordsNoReadingsWords => 'एक रीडिंग लिखें या कोई मशीन जोड़ें।';

  @override
  String get recordsThisOne => 'इस पर ध्यान दें';

  @override
  String get recordsAskDoctor => 'इसका मतलब अपने डॉक्टर से पूछें।';

  @override
  String get recordsOwn => 'यह आपने खुद जोड़ा है।';

  @override
  String get recordsBlank => 'खाली';

  @override
  String get recordsCorrected => 'आपने सुधारा';

  @override
  String get recordsLeftBlank => 'आपने खाली छोड़ा';

  @override
  String get recordsNotChecked => 'जाँचा नहीं';

  @override
  String recordsSayRange(String low, String high) {
    return 'सीमा $low से $high';
  }

  @override
  String recordsSayUpTo(String high) {
    return 'सीमा $high तक';
  }

  @override
  String recordsSayFrom(String low) {
    return 'सीमा $low से';
  }

  @override
  String recordsLabRange(String range) {
    return 'लैब की सीमा: $range';
  }

  @override
  String get recordsDetails => 'विवरण';

  @override
  String get recordsReviewedBy => 'किसने देखा';

  @override
  String get recordsReference => 'लैब का नंबर';

  @override
  String get recordsAlsoOnPaper => 'कागज़ पर यह भी है';

  @override
  String get recordsPatient => 'मरीज़';

  @override
  String get recordsNote => 'नोट';

  @override
  String get recordsShareDoctor => 'डॉक्टर से साझा करें';

  @override
  String get recordsPdf => 'PDF डाउनलोड करें';

  @override
  String get recordsSpecialist => 'विशेषज्ञ से बात करें';

  @override
  String get recordsOriginal => 'पूरा कागज़';

  @override
  String get recordsNoOriginal => 'इसका कोई कागज़ नहीं रखा है';

  @override
  String recordsAlert(String alert) {
    String _temp0 = intl.Intl.selectLogic(alert, {'alert': 'सावधान', 'other': 'ध्यान रखें'});
    return '$_temp0';
  }

  @override
  String recordsShareWhat(String what) {
    return '$what साझा करें';
  }

  @override
  String get recordsShareNothing => 'साझा करने को कुछ नहीं';

  @override
  String get recordsShareNoDoctor => 'साझा करने के लिए कोई डॉक्टर नहीं';

  @override
  String get recordsShareNoDoctorWords => 'मुलाकात बुक करें। फिर आपके डॉक्टर यहाँ दिखेंगे।';

  @override
  String get recordsFindDoctor => 'डॉक्टर खोजें';

  @override
  String get recordsYou => 'आप';

  @override
  String recordsSayWay(String doctor, String speciality, String hospital) {
    return 'आपसे $doctor, $speciality, $hospital तक। वे सिर्फ़ देख सकते हैं, डाउनलोड या बदल नहीं सकते। अभी कुछ साझा नहीं हुआ';
  }

  @override
  String recordsKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'मुलाकात का नोट',
      'diagnosticReport': 'जाँच रिपोर्ट',
      'prescription': 'पर्चा',
      'dischargeSummary': 'अस्पताल का कागज़',
      'immunization': 'टीके का रिकॉर्ड',
      'invoice': 'बिल',
      'wellness': 'सेहत का रिकॉर्ड',
      'other': 'सेहत का कागज़',
    });
    return '$_temp0';
  }

  @override
  String recordsAnd(String a, String b) {
    return '$a और $b';
  }

  @override
  String recordsShareDay(String kinds, String day) {
    return '$day के रिकॉर्ड: हर $kinds';
  }

  @override
  String recordsShareDays(String kinds, String from, String to) {
    return '$from से $to तक के रिकॉर्ड: हर $kinds';
  }

  @override
  String get recordsShareUndated => 'जिस पर तारीख नहीं, वह आज का माना जाता है।';

  @override
  String get recordsShareMind => 'इन दिनों के मन की सेहत के नोट भी इसमें हैं।';

  @override
  String get recordsShareWith => 'किससे साझा करें';

  @override
  String get recordsAccessEnds => 'कब बंद होगा';

  @override
  String recordsLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {'oneDay': '24 घंटे', 'sevenDays': '7 दिन', 'other': '30 दिन'});
    return '$_temp0';
  }

  @override
  String get recordsViewOnly => 'सिर्फ़ देखें';

  @override
  String get recordsStopAnyTime => 'कभी भी रोकें';

  @override
  String recordsShareFor(String length) {
    return '$length के लिए साझा करें';
  }

  @override
  String get recordsSharing => 'साझा हो रहा है…';

  @override
  String get recordsShareWarn => 'जो देख लिया, वह वापस नहीं हो सकता';

  @override
  String recordsShared(String doctor, String length) {
    return '$doctor इसे $length देख सकते हैं';
  }

  @override
  String get recordsView => 'देखें';

  @override
  String get recordsShareOffline => 'आप ऑफ़लाइन हैं। कुछ साझा नहीं हुआ';

  @override
  String get recordsShareUnsure => 'जवाब नहीं आया। फिर दबाएँ, एक ही बार साझा होगा';

  @override
  String get recordsShareNotVerified => 'इस डॉक्टर की जाँच नहीं हो सकी। कुछ साझा नहीं हुआ';

  @override
  String get recordsCamera => 'कैमरा';

  @override
  String get recordsSayCamera => 'कैमरा, कागज़ की फ़ोटो लें';

  @override
  String get recordsPhotos => 'फ़ोटो';

  @override
  String get recordsFile => 'फ़ाइल';

  @override
  String get recordsPlace => 'अस्पताल या लैब';

  @override
  String get recordsSayPlace => 'अस्पताल या लैब, आपकी ABHA सहमति से';

  @override
  String get recordsAppleHealth => 'Apple Health';

  @override
  String get recordsHealthConnect => 'Health Connect';

  @override
  String get recordsYouCheck => 'सहेजने से पहले आप खुद जाँचते हैं।';

  @override
  String get recordsLimits => 'JPG, PNG, HEIC, PDF. 20 पन्ने, 25 MB तक';

  @override
  String get recordsCameraOff => 'कैमरा बंद है';

  @override
  String get recordsCameraWhy => 'यह सिर्फ़ आपके कागज़ों की फ़ोटो के लिए है। सहेजने से पहले आप हर एक जाँचते हैं।';

  @override
  String get recordsHealthOff => 'सेहत का डेटा पढ़ना बंद है';

  @override
  String get recordsHealthWhy => 'अनुमति दें, फिर वाइटल्स, कदम और नींद अपने आप आते हैं।';

  @override
  String get recordsSettings => 'सेटिंग खोलें';

  @override
  String get recordsPhotoInstead => 'इसके बजाय फ़ोटो चुनें';

  @override
  String get recordsTypeInstead => 'रीडिंग खुद लिखें';

  @override
  String get recordsStillOff => 'अब भी बंद है। पहले सेटिंग में अनुमति दें';

  @override
  String recordsLastSync(String day) {
    return 'पिछला अपडेट: $day';
  }

  @override
  String get recordsNoSync => 'अभी अपडेट नहीं हुआ';

  @override
  String get recordsWithConsent => 'सिर्फ़ आपकी ABHA सहमति से';

  @override
  String get recordsFindAnother => 'कोई और खोजें';

  @override
  String get recordsNoPlace => 'अभी कोई अस्पताल नहीं जुड़ा';

  @override
  String get recordsNoPlaceWords => 'ABHA से उनकी रिपोर्ट अपने आप यहाँ आती हैं।';

  @override
  String get recordsUploading => 'भेज रहे हैं';

  @override
  String get recordsReading => 'पढ़ रहे हैं';

  @override
  String get recordsStopped => 'रुक गया';

  @override
  String recordsSayWait(String what, String percent) {
    return '$what, $percent प्रतिशत';
  }

  @override
  String recordsPages(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n पन्ने', one: '1 पन्ना');
    return '$_temp0';
  }

  @override
  String get recordsNotSaved => 'अभी कुछ नहीं सहेजा';

  @override
  String get recordsCancelled => 'रद्द किया। कुछ नहीं सहेजा';

  @override
  String get recordsLeft => 'कुछ नहीं सहेजा';

  @override
  String get recordsUploadStopped => 'भेजना रुक गया';

  @override
  String get recordsUploadStoppedWords => 'फ़ाइल आपके फ़ोन में ही है। फिर कोशिश करने से दूसरी कॉपी नहीं बनती।';

  @override
  String get recordsFileRefused => 'यह फ़ाइल नहीं ली जा सकती';

  @override
  String get recordsWrongType => 'यह JPG, PNG, HEIC या PDF होनी चाहिए।';

  @override
  String get recordsTooLarge => 'यह 25 MB से बड़ी है।';

  @override
  String get recordsTooManyPages => 'इसमें 20 से ज़्यादा पन्ने हैं।';

  @override
  String get recordsPickAnother => 'दूसरी चुनें';

  @override
  String get recordsUnread => 'हम इसे पढ़ नहीं सके';

  @override
  String get recordsUnreadWords => 'शायद फ़ोटो साफ़ नहीं है। फिर कोशिश करें, या अच्छी रोशनी में फ़ोटो लें।';

  @override
  String get recordsAsPaper => 'सिर्फ़ मूल कागज़ सहेजें';

  @override
  String recordsAsking(String name) {
    return '$name से पूछ रहे हैं';
  }

  @override
  String recordsSayFetch(String name, String what) {
    return '$name से आप तक। $what';
  }

  @override
  String recordsNoAnswer(String name) {
    return '$name से जवाब नहीं मिला';
  }

  @override
  String get recordsNoAnswerWords => 'कुछ नहीं बदला। बाद में फिर कोशिश करें।';

  @override
  String get recordsCheckTitle => 'जाँचें और सहेजें';

  @override
  String recordsPleaseCheck(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'कृपया $n मान जाँचें',
      one: 'कृपया 1 मान जाँचें',
    );
    return '$_temp0';
  }

  @override
  String get recordsIsItRight => 'क्या यह सही है?';

  @override
  String recordsOr(String a, String b) {
    return '$a या $b?';
  }

  @override
  String get recordsNotRead => 'पढ़ा नहीं जा सका';

  @override
  String get recordsTwin => 'पहले से आपके रिकॉर्ड में है?';

  @override
  String get recordsLook => 'देखें';

  @override
  String get recordsTwinSub => 'इसे सहेजने पर दोनों रहेंगे।';

  @override
  String get recordsOpenSaved => 'सहेजा हुआ खोलें';

  @override
  String get recordsKeepBoth => 'दोनों रखें';

  @override
  String get recordsReadClearly => 'साफ़ पढ़ा गया';

  @override
  String get recordsOnPaper => 'कागज़ पर';

  @override
  String get recordsCheckedByYou => 'आपने जाँचा';

  @override
  String get recordsSavedWith => 'इसके साथ सहेजेंगे';

  @override
  String get recordsTheOriginal => 'मूल कागज़';

  @override
  String get recordsUnchanged => 'बिना बदलाव रहेगा';

  @override
  String get recordsSuggested => 'सुझाव';

  @override
  String get recordsYourChoice => 'आपकी पसंद';

  @override
  String get recordsChoose => 'चुनें कि यह कहाँ रहे';

  @override
  String get recordsSaveUnder => 'कहाँ सहेजें';

  @override
  String get recordsSaveUnderSub => 'इससे कागज़ नहीं बदलता';

  @override
  String get recordsSave => 'मेरे रिकॉर्ड में सहेजें';

  @override
  String recordsSaveOpen(String n) {
    return 'सहेजें, $n नहीं जाँचे';
  }

  @override
  String get recordsSaving => 'सहेज रहे हैं…';

  @override
  String get recordsDraftsNote => 'बिना जाँचे मान ड्राफ़्ट रहेंगे, स्कोर में नहीं';

  @override
  String recordsFieldKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'title': 'किस्म',
      'issuer': 'लैब या क्लिनिक',
      'day': 'तारीख',
      'patient': 'मरीज़',
      'note': 'डॉक्टर का नोट',
      'other': 'मान',
    });
    return '$_temp0';
  }

  @override
  String recordsSayPlease(String what) {
    return '$what। कृपया जाँचें';
  }

  @override
  String recordsPage(String page) {
    return 'पन्ना $page';
  }

  @override
  String recordsWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'blurry': 'यह धुंधला है।',
      'handwriting': 'लिखावट पढ़ी नहीं जा सकी।',
      'other': 'हमें पक्का नहीं है।',
    });
    return '$_temp0';
  }

  @override
  String recordsCouldBe(String a, String b) {
    return 'यह $a या $b हो सकता है।';
  }

  @override
  String recordsWeRead(String value) {
    return 'हमने $value पढ़ा।';
  }

  @override
  String get recordsWhichOne => 'कागज़ पर कौन सा है?';

  @override
  String get recordsValue => 'मान';

  @override
  String recordsValueIn(String unit) {
    return 'मान, $unit में';
  }

  @override
  String get recordsAsOnPaper => 'ठीक जैसा कागज़ पर है। न पढ़ पाएँ तो खाली छोड़ें।';

  @override
  String get recordsCorrect => 'यह सही है';

  @override
  String get recordsCorrection => 'सुधार सहेजें';

  @override
  String get recordsLeaveBlank => 'खाली छोड़ें';

  @override
  String get recordsSeeOriginal => 'मूल कागज़ देखें';

  @override
  String get recordsNotADay => 'यह तारीख नहीं है। एक चुनें';

  @override
  String get recordsAhead => 'वह दिन अभी आना है';

  @override
  String get recordsDiscard => 'हटाएँ';

  @override
  String get recordsDiscardAsk => 'बिना सहेजे जाएँ?';

  @override
  String get recordsDiscardSub => 'आपने जो जाँचा, वह चला जाएगा।';

  @override
  String get recordsStay => 'जाँचते रहें';

  @override
  String get recordsDiscarded => 'हटा दिया। कुछ नहीं सहेजा';

  @override
  String get recordsSaved => 'सहेज लिया';

  @override
  String recordsSavedWhere(String title, String category) {
    return '$title, मूल कागज़ के साथ, यहाँ है: $category.';
  }

  @override
  String get recordsPaperSaved => 'मूल कागज़ सहेज लिया';

  @override
  String recordsPaperSavedWhere(String category) {
    return 'यह सिर्फ़ कागज़ के रूप में यहाँ है: $category. आपके स्कोर नहीं बदलते।';
  }

  @override
  String recordsDrafts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मान अभी ड्राफ़्ट हैं',
      one: '1 मान अभी ड्राफ़्ट है',
    );
    return '$_temp0';
  }

  @override
  String recordsCameIn(int n, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$name से $n नए रिकॉर्ड आए।',
      one: '$name से 1 नया रिकॉर्ड आया।',
      zero: '$name से कुछ नया नहीं है।',
    );
    return '$_temp0';
  }

  @override
  String get recordsSeeRecord => 'रिकॉर्ड देखें';

  @override
  String get recordsSeeRecords => 'रिकॉर्ड देखें';

  @override
  String get recordsDone => 'हो गया';

  @override
  String get recordsBodyMap => 'शरीर का नक्शा';

  @override
  String get recordsFigure => 'शरीर, सामने से। एक हिस्सा चुनें';

  @override
  String get recordsAllParts => 'शरीर के सब हिस्से';

  @override
  String get recordsPartsHint => 'दिल, sleep, cholesterol';

  @override
  String get recordsWatch => 'इस पर नज़र रखें';

  @override
  String get recordsWatchList => 'इन पर नज़र रखें';

  @override
  String get recordsNothingFound => 'कुछ अलग नहीं दिखा';

  @override
  String recordsAskAbout(String values) {
    return 'डॉक्टर से पूछें: $values.';
  }

  @override
  String get recordsLookAt => 'ध्यान दें';

  @override
  String get recordsRest => 'बाकी';

  @override
  String recordsAllOf(String n) {
    return 'सभी $n';
  }

  @override
  String recordsNoPart(String typed) {
    return '“$typed” के लिए कुछ नहीं';
  }

  @override
  String get recordsClearSearch => 'खोज हटाएँ';

  @override
  String recordsSayPart(String part, String score, String state) {
    return '$part, 100 में से $score, $state';
  }

  @override
  String get recordsScoresNote =>
      'स्कोर आपकी जाँचों और कागज़ों से बनते हैं। ये बीमारी की पहचान नहीं हैं। कुछ करने से पहले डॉक्टर से बात करें।';

  @override
  String get recordsScoreNote => 'स्कोर बीमारी की पहचान नहीं है। कुछ करने से पहले डॉक्टर से पूछें।';

  @override
  String get recordsNoScores => 'अभी कोई स्कोर नहीं';

  @override
  String get recordsNoScoresWords => 'ये आपकी लैब रिपोर्ट से बनते हैं।';

  @override
  String get recordsOf100 => '100 में से';

  @override
  String get recordsBehind => 'रिकॉर्ड';

  @override
  String get recordsAllTests => 'सभी जाँचें';

  @override
  String get recordsTrack => 'इसे ट्रैक करें';

  @override
  String get recordsTrackStop => 'ट्रैक करना बंद करें';

  @override
  String recordsTracked(String part) {
    return '$part ट्रैक हो रहा है';
  }

  @override
  String recordsTrackEnded(String part) {
    return '$part को ट्रैक करना बंद';
  }

  @override
  String get recordsShareSummary => 'सारांश साझा करें';

  @override
  String recordsPartSummary(String part) {
    return '$part का सारांश';
  }

  @override
  String get startApp => 'EaseMyDisease';

  @override
  String get startWhat => 'आपकी सेहत, एक ही जगह';

  @override
  String get startRecords => 'रिकॉर्ड';

  @override
  String get startDoctors => 'डॉक्टर';

  @override
  String get startMedicines => 'दवाएँ';

  @override
  String get startSos => 'SOS';

  @override
  String get startCreate => 'अपना खाता बनाएँ';

  @override
  String get startHaveOne => 'मेरा खाता पहले से है';

  @override
  String get startWelcomeBack => 'फिर से स्वागत है';

  @override
  String get startAbha => 'ABHA';

  @override
  String get startAbhaWhat => 'सभी रिकॉर्ड के लिए एक हेल्थ ID';

  @override
  String get startWithAbha => 'ABHA से आगे बढ़ें';

  @override
  String get startSayAbha => 'ABHA, यानी आयुष्मान भारत हेल्थ अकाउंट से आगे बढ़ें';

  @override
  String startWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'google': 'Google', 'apple': 'Apple', 'other': 'ईमेल'});
    return '$_temp0';
  }

  @override
  String startSayWay(String way) {
    return '$way से आगे बढ़ें';
  }

  @override
  String get startTerms => 'इस्तेमाल की शर्तें';

  @override
  String get startNotice => 'गोपनीयता सूचना';

  @override
  String get startChooseNext => 'किस बात पर सहमत हैं, यह आप आगे चुनेंगे।';

  @override
  String get startYourEmail => 'आपका ईमेल';

  @override
  String get startEmail => 'ईमेल';

  @override
  String get startEmailHow => 'हम एक लिंक भेजते हैं, पासवर्ड नहीं चाहिए।';

  @override
  String get startEmailWrong => 'सही ईमेल पता लिखें';

  @override
  String get startEmailWait => 'थोड़ा रुकें, फिर दोबारा भेजें';

  @override
  String get startSendLink => 'लिंक भेजें';

  @override
  String get startSending => 'भेज रहे हैं…';

  @override
  String get startOtherWays => 'साइन इन के दूसरे तरीके';

  @override
  String get startCheckEmail => 'अपना ईमेल देखें';

  @override
  String get startLinkSent => 'लिंक भेज दिया गया है';

  @override
  String get startNotYet => 'अभी साइन इन नहीं हुआ';

  @override
  String startWorksUntil(String time) {
    return '$time तक चलेगा';
  }

  @override
  String get startOnlyLast => 'सिर्फ़ आखिरी लिंक चलेगा';

  @override
  String get startSendAgain => 'फिर से भेजें';

  @override
  String startSendAgainIn(String time) {
    return '$time में फिर से भेजें';
  }

  @override
  String get startLinkAgain => 'नया लिंक भेज दिया गया';

  @override
  String get startChangeEmail => 'ईमेल बदलें';

  @override
  String get startPreviewLink => 'कोई ईमेल नहीं जाता। यह उस लिंक की जगह है।';

  @override
  String get startOpenLink => 'लिंक खोलें';

  @override
  String get startSigningIn => 'साइन इन हो रहा है…';

  @override
  String get startNotIn => 'साइन इन नहीं हुआ';

  @override
  String get startLinkEnded => 'लिंक का समय खत्म हो गया या वह इस्तेमाल हो चुका है।';

  @override
  String startLinkEndedTo(String email) {
    return '$email पर भेजा लिंक खत्म हो गया या इस्तेमाल हो चुका है।';
  }

  @override
  String get startTryOther => 'फिर कोशिश करें, या दूसरा तरीका चुनें।';

  @override
  String get startAgain => 'फिर से शुरू करें';

  @override
  String get startConfirm => 'अपनी जानकारी जाँचें';

  @override
  String startStep(int at, int all) {
    return '$all में से कदम $at';
  }

  @override
  String get startNumber => 'आपका मोबाइल नंबर';

  @override
  String get startNameNumber => 'आपका नाम और नंबर';

  @override
  String get startNumberWhy => 'आपसे संपर्क और SOS के लिए';

  @override
  String get startName => 'पूरा नाम';

  @override
  String get startNameMissing => 'अपना नाम लिखें';

  @override
  String get startPhone => 'मोबाइल नंबर';

  @override
  String get startPhoneMissing => 'अपना मोबाइल नंबर लिखें';

  @override
  String get startPhoneTen => '10 अंक, जैसे 98765 43210';

  @override
  String get startPhoneWrong => 'नंबर जाँचें, सिर्फ़ अंक लिखें';

  @override
  String get startPhoneChecked => 'पहले से जाँचा हुआ। नए नंबर के लिए कोड चाहिए।';

  @override
  String get startEmailFixed => 'जाँचा हुआ है, यहाँ नहीं बदल सकते';

  @override
  String get startNameEmail => 'आपका नाम और ईमेल';

  @override
  String get startSave => 'सेव करें';

  @override
  String get startUseNumber => 'यही नंबर रखें';

  @override
  String get startCollect => 'हम क्या लेते हैं';

  @override
  String startCollectName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान',
      'health': 'रिकॉर्ड',
      'location': 'स्थान',
      'other': 'डिवाइस',
    });
    return '$_temp0';
  }

  @override
  String startCollectShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'आपसे संपर्क',
      'health': 'साझा करने तक निजी',
      'location': 'केवल SOS, पास खोजना',
      'other': 'सुरक्षा, 1 वर्ष',
    });
    return '$_temp0';
  }

  @override
  String startCollectTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान और संपर्क',
      'health': 'स्वास्थ्य रिकॉर्ड',
      'location': 'स्थान',
      'other': 'डिवाइस और सुरक्षा लॉग',
    });
    return '$_temp0';
  }

  @override
  String startCollectWhy(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'खाता बनाने और आपसे संपर्क के लिए',
      'health': 'संभालकर रखने और सिर्फ़ आपके चुने लोगों को दिखाने के लिए',
      'location': 'केवल SOS या पास की खोज में',
      'other': 'खाते की सुरक्षा के लिए। 1 वर्ष तक।',
    });
    return '$_temp0';
  }

  @override
  String startCollectItems(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता',
      'health': 'रिपोर्ट, पर्चे, एलर्जी और बीमारियाँ, जो आप जोड़ें। माप सिर्फ़ तब, जब आप साझा करें।',
      'location': 'SOS के दौरान या पास की खोज में आपकी जगह',
      'other': 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग',
    });
    return '$_temp0';
  }

  @override
  String get startConsent => 'आपकी सहमति';

  @override
  String get startAdult => 'मेरी उम्र 18 वर्ष या अधिक है';

  @override
  String get startAdultNote => '18 से कम? माता-पिता या अभिभावक से कहें';

  @override
  String get startHealthData => 'मेरे स्वास्थ्य डेटा का यह उपयोग मुझे स्वीकार है';

  @override
  String get startHealthDataNote => 'कभी भी वापस लें: गोपनीयता, खाता हटाएँ';

  @override
  String get startTips => 'सेहत के सुझाव, ज़रूरी नहीं';

  @override
  String get startTickFirst => 'आगे बढ़ने के लिए पहले दो खाने चुनें।';

  @override
  String startFullNotice(String version) {
    return 'पूरी सूचना $version';
  }

  @override
  String get startTermsShort => 'शर्तें';

  @override
  String get startComplaint => 'शिकायत';

  @override
  String get startAgreeSend => 'सहमत, कोड भेजें';

  @override
  String get startAgreeFinish => 'सहमत, पूरा करें';

  @override
  String get startSignedIn => 'साइन इन हो गया';

  @override
  String get startEnded => 'बहुत देर हो गई। फिर से शुरू करें।';

  @override
  String get startCheckNumber => 'अपना नाम और नंबर जाँचें';

  @override
  String get startComplaintTo => 'शिकायत अधिकारी';

  @override
  String startComplaintDays(int n) {
    return '$n दिनों में जवाब';
  }

  @override
  String get startOfficerName => 'नाम';

  @override
  String get startOfficerNone => 'अभी तय नहीं';

  @override
  String get startOfficerAddress => 'पता';

  @override
  String get startAfterSignIn => 'साइन इन के बाद इसे मदद से भेज सकते हैं।';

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
  String get noTarget => 'कोई लक्ष्य तय नहीं';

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
      'vascular': 'रक्त वाहिका रोग',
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
      'physiotherapy': 'चलना फिरना और मांसपेशियाँ',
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
      'anaesthesiology': 'ऑपरेशन में सुन्न करना',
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
  String country(String country) {
    String _temp0 = intl.Intl.selectLogic(country, {
      'india': 'भारत',
      'northAmerica': 'अमेरिका या कनाडा',
      'britain': 'ब्रिटेन',
      'spain': 'स्पेन',
      'emirates': 'UAE',
      'singapore': 'सिंगापुर',
      'australia': 'ऑस्ट्रेलिया',
      'other': '$country',
    });
    return '$_temp0';
  }

  @override
  String get countryOf => 'देश';

  @override
  String get codeTitle => '6 अंकों का कोड लिखें';

  @override
  String codeSentTo(String to) {
    return '$to पर भेजा गया';
  }

  @override
  String get codeChange => 'बदलें';

  @override
  String get codeBoxes => '6 अंकों का कोड';

  @override
  String codeMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'कोड $n मिनट और चलेगा',
      one: 'कोड 1 मिनट और चलेगा',
      zero: 'कोड का समय खत्म हो गया',
    );
    return '$_temp0';
  }

  @override
  String codeLeft(String time, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n कोशिशें', one: '1 कोशिश');
    return '$time तक चलेगा, $_temp0 बाकी';
  }

  @override
  String codeWrong(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n कोशिशें', one: '1 कोशिश');
    return 'यह कोड सही नहीं है। $_temp0 बाकी।';
  }

  @override
  String get codeLocked => 'कई बार गलत कोड लिखा गया। नया कोड मँगाएँ।';

  @override
  String get codeEnded => 'इस कोड का समय खत्म हो गया। नया कोड मँगाएँ।';

  @override
  String codeNewIn(String time) {
    return 'नया कोड $time में, तब यह बंद हो जाएगा';
  }

  @override
  String get codeNew => 'नया कोड भेजें';

  @override
  String get codeCancels => 'तब यह बंद हो जाएगा';

  @override
  String get codeNewSent => 'नया कोड भेज दिया गया';

  @override
  String get codeTooSoon => 'थोड़ा रुकें, फिर दोबारा मँगाएँ';

  @override
  String get codeTooMany => 'आज बहुत सारे कोड भेजे गए। कल फिर कोशिश करें।';

  @override
  String get codeCheck => 'कोड जाँचें';

  @override
  String get codeChecking => 'कोड जाँच रहे हैं…';

  @override
  String get codeAsking => 'नया कोड मँगा रहे हैं…';

  @override
  String get previewOnly => 'प्रीव्यू';

  @override
  String get codePreview => 'कोई मैसेज नहीं जाता। कोड 123456 है।';

  @override
  String get call112 => 'आपात स्थिति में 112 पर कॉल करें';

  @override
  String get fileAdd => 'फ़ाइल जोड़ें';

  @override
  String get fileKinds => 'JPG, PNG, HEIC या PDF, 25 MB तक';

  @override
  String get fileTakePhoto => 'फ़ोटो खींचें';

  @override
  String get fileChoosePhoto => 'फ़ोटो चुनें';

  @override
  String get fileChooseFile => 'फ़ाइल चुनें';

  @override
  String get fileNoCamera => 'इस ऐप के लिए कैमरा बंद है';

  @override
  String get fileSettings => 'सेटिंग';

  @override
  String fileRemove(String name) {
    return '$name हटाएँ';
  }

  @override
  String fileRefused(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'file_too_large': 'फ़ाइल 25 MB से बड़ी है',
      'file_type_not_allowed': 'सिर्फ़ JPG, PNG, HEIC या PDF',
      'file_unreadable': 'यह फ़ाइल पढ़ी नहीं जा सकती',
      'other': 'फ़ाइल फिर से जोड़ें',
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
      'anaesthesiology': 'एनेस्थीसिया',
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
      'anaesthesiology': 'एनेस्थीसिया के डॉक्टर',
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

  @override
  String recordGroup(String group) {
    String _temp0 = intl.Intl.selectLogic(group, {
      'tests': 'जाँचें',
      'medicines': 'दवाएँ',
      'visits': 'मुलाकातें',
      'stays': 'भर्ती',
      'vaccines': 'टीके',
      'wellness': 'सेहत',
      'papers': 'कागज़ात',
      'keptInApp': 'इसी ऐप में',
      'other': '$group',
    });
    return '$_temp0';
  }

  @override
  String recordCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'लैब रिपोर्ट',
      'imaging': 'स्कैन और एक्स-रे',
      'biopsies': 'बायोप्सी रिपोर्ट',
      'prescriptions': 'पर्चे',
      'visitNotes': 'डॉक्टर के नोट',
      'dischargeSummaries': 'डिस्चार्ज सारांश',
      'admissions': 'भर्ती के फ़ॉर्म',
      'surgeries': 'ऑपरेशन के नोट',
      'vaccinations': 'टीकों का रिकॉर्ड',
      'vitals': 'वाइटल्स',
      'mentalHealth': 'मन की सेहत के नोट',
      'therapy': 'थेरेपी के नोट',
      'dentalAndVision': 'दाँत और आँखें',
      'allergies': 'एलर्जी',
      'familyHistory': 'परिवार की बीमारियाँ',
      'insurance': 'बीमा और बिल',
      'emergencyContacts': 'आपात संपर्क',
      'directives': 'पहले से लिखी इच्छाएँ',
      'consentForms': 'सहमति फ़ॉर्म',
      'selfTracking': 'खुद का हिसाब',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordCategoryShort(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'labReports': 'लैब',
      'imaging': 'स्कैन',
      'biopsies': 'बायोप्सी',
      'prescriptions': 'दवाएँ',
      'visitNotes': 'नोट',
      'dischargeSummaries': 'डिस्चार्ज',
      'admissions': 'भर्ती',
      'surgeries': 'ऑपरेशन',
      'vaccinations': 'टीके',
      'vitals': 'वाइटल्स',
      'mentalHealth': 'मन की सेहत',
      'therapy': 'थेरेपी',
      'dentalAndVision': 'दाँत और आँखें',
      'allergies': 'एलर्जी',
      'familyHistory': 'परिवार',
      'insurance': 'बीमा',
      'emergencyContacts': 'आपात संपर्क',
      'directives': 'इच्छाएँ',
      'consentForms': 'सहमति',
      'selfTracking': 'हिसाब',
      'other': '$category',
    });
    return '$_temp0';
  }

  @override
  String recordState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'onFile': 'दर्ज है',
      'signed': 'हस्ताक्षर है',
      'active': 'जारी है',
      'ended': 'खत्म हुआ',
      'originalOnly': 'सिर्फ़ मूल कागज़',
      'other': '$state',
    });
    return '$_temp0';
  }

  @override
  String resultFlag(String flag) {
    String _temp0 = intl.Intl.selectLogic(flag, {
      'normal': 'सीमा में',
      'negative': 'नेगेटिव',
      'benign': 'बिनाइन',
      'borderline': 'बॉर्डरलाइन',
      'low': 'कम',
      'high': 'ज़्यादा',
      'positive': 'पॉज़िटिव',
      'abnormal': 'सीमा से बाहर',
      'critical': 'गंभीर',
      'pending': 'रिपोर्ट बाकी',
      'notReviewed': 'डॉक्टर ने नहीं देखा',
      'other': '$flag',
    });
    return '$_temp0';
  }

  @override
  String recordResults(String flag, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे बॉर्डरलाइन',
      one: '1 नतीजा बॉर्डरलाइन',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे कम', one: '1 नतीजा कम');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे ज़्यादा', one: '1 नतीजा ज़्यादा');
    String _temp3 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे पॉज़िटिव', one: '1 नतीजा पॉज़िटिव');
    String _temp4 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे सीमा से बाहर',
      one: '1 नतीजा सीमा से बाहर',
    );
    String _temp5 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे गंभीर', one: '1 नतीजा गंभीर');
    String _temp6 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n नतीजे बाकी', one: '1 नतीजा बाकी');
    String _temp7 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n नतीजे डॉक्टर ने नहीं देखे',
      one: '1 नतीजा डॉक्टर ने नहीं देखा',
    );
    String _temp8 = intl.Intl.selectLogic(flag, {
      'borderline': '$_temp0',
      'low': '$_temp1',
      'high': '$_temp2',
      'positive': '$_temp3',
      'abnormal': '$_temp4',
      'critical': '$_temp5',
      'pending': '$_temp6',
      'other': '$_temp7',
    });
    return '$_temp8';
  }

  @override
  String recordsNeedLook(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n पर ध्यान दें', one: '1 पर ध्यान दें');
    return '$_temp0';
  }

  @override
  String recordNextDue(String date) {
    return 'अगला $date को';
  }

  @override
  String recordWasDue(String date) {
    return '$date को होना था';
  }

  @override
  String payWay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'UPI',
      'card': 'कार्ड',
      'netbanking': 'नेट बैंकिंग',
      'cash': 'नकद',
      'atClinic': 'क्लिनिक में',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String payWayHow(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'upi': 'कोई भी UPI ऐप',
      'card': 'क्रेडिट या डेबिट',
      'netbanking': 'आपके बैंक का पेज',
      'cash': 'लाने वाले को दें',
      'atClinic': 'वहाँ पहुँचकर',
      'other': '$way',
    });
    return '$_temp0';
  }

  @override
  String get payWith => 'भुगतान का तरीका';

  @override
  String get payOpenUpi => 'अपना UPI ऐप खोलें';

  @override
  String get payAskingBank => 'आपके बैंक से पूछ रहे हैं';

  @override
  String payApprove(String amount, String who) {
    return '$who को $amount मंज़ूर करें, फिर यहाँ लौटें।';
  }

  @override
  String payStay(String amount, String who) {
    return '$who को $amount। पूरा होने तक यहीं रहें।';
  }

  @override
  String get payWaiting => 'जवाब का इंतज़ार';

  @override
  String payNumber(String number) {
    return 'ऑर्डर $number, पैसा दो बार नहीं कटता';
  }

  @override
  String get payOpenAgain => 'फिर से खोलें';

  @override
  String get payNoAnswer => 'अभी जवाब नहीं आया';

  @override
  String get payNoAnswerWhy => 'भुगतान हुआ या नहीं, अभी पता नहीं। दोबारा देने से पहले फिर देखें।';

  @override
  String get payCheckAgain => 'फिर देखें';

  @override
  String get payNotDone => 'भुगतान पूरा नहीं हुआ';

  @override
  String get payTimedOut => 'समय पर मंज़ूरी नहीं मिली, इसलिए पैसा नहीं कटा।';

  @override
  String get payDeclined => 'आपके बैंक ने मना किया। पैसा नहीं कटा।';

  @override
  String get payAnotherWay => 'दूसरे तरीके से दें';

  @override
  String switchFor(String person) {
    return '$person के लिए बदलें';
  }

  @override
  String get switchTitle => 'यह दवा बदलें';

  @override
  String switchFromTo(String from, String to) {
    return '$from से $to';
  }

  @override
  String get switchNeeds => 'इसके लिए डॉक्टर की मंज़ूरी चाहिए';

  @override
  String switchDiffers(int count, String what) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$what अलग हैं।', one: '$what अलग है।');
    return '$_temp0 यह बदलाव डॉक्टर ही मंज़ूर कर सकते हैं।';
  }

  @override
  String get switchNoRecord => 'इन दोनों के बराबर होने का कोई मंज़ूरी रिकॉर्ड नहीं है। यहाँ नहीं बदल सकते।';

  @override
  String get switchMadeBy => 'बनाने वाली कंपनी';

  @override
  String get switchPack => 'पैक';

  @override
  String get switchPrice => 'दाम';

  @override
  String switchPriceNot(String now, String before) {
    return '$now, $before नहीं';
  }

  @override
  String switchSame(String what) {
    return 'वही $what।';
  }

  @override
  String get switchCompare => 'तुलना करें';

  @override
  String switchField(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'ताकत',
      'form': 'रूप',
      'route': 'लेने का तरीका',
      'device': 'साधन',
      'pack': 'पैक',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchFieldName(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'strength': 'ताकत',
      'form': 'रूप',
      'route': 'कैसे',
      'device': 'किससे',
      'other': '$field',
    });
    return '$_temp0';
  }

  @override
  String switchThen(String now, String next) {
    return '$now, फिर $next';
  }

  @override
  String get switchNoDevice => 'और कुछ नहीं';

  @override
  String switchRecord(String authority, String number, String day, String source) {
    return '$authority, $number, $day से। $source';
  }

  @override
  String get switchRecordMissing => 'मंज़ूरी का कोई रिकॉर्ड नहीं मिला।';

  @override
  String get switchDo => 'इससे बदलें';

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

  @override
  String contactRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'spouse': 'पति या पत्नी',
      'parent': 'माता या पिता',
      'sibling': 'भाई या बहन',
      'child': 'बेटा या बेटी',
      'friend': 'दोस्त',
      'doctor': 'डॉक्टर',
      'neighbour': 'पड़ोसी',
      'other': '$relation',
    });
    return '$_temp0';
  }

  @override
  String personSex(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'male': 'पुरुष', 'female': 'महिला', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String yearsOld(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n साल');
    return '$_temp0';
  }

  @override
  String get medicalIdBlood => 'ब्लड ग्रुप';

  @override
  String get medicalIdAllergies => 'एलर्जी';

  @override
  String get medicalIdConditions => 'बीमारियाँ';

  @override
  String get medicalIdMedicines => 'दवाएँ';

  @override
  String get medicalIdFirst => 'पहले कॉल करें';

  @override
  String get medicalIdHidden => 'छिपा है';

  @override
  String get medicalIdNone => 'कुछ दर्ज नहीं';

  @override
  String get medicalIdNotLoaded => 'नहीं खुला';
}
