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
  String get loadFault => 'यह लोड नहीं हुआ';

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
  String get abhaTitle => 'ABHA';

  @override
  String get abhaCreateOrLink => 'ABHA बनाएँ या जोड़ें';

  @override
  String get abhaNone => 'अभी ABHA नहीं है';

  @override
  String get abhaNoneDo => 'पहले एक बनाएँ या अपना जोड़ें।';

  @override
  String get abhaOneId => 'आपकी एक हेल्थ आईडी';

  @override
  String get abhaMeans => 'आयुष्मान भारत हेल्थ अकाउंट';

  @override
  String get abhaWhyTogether => 'रिकॉर्ड एक साथ';

  @override
  String get abhaWhyScan => 'स्कैन से चेक इन';

  @override
  String get abhaWhyAsked => 'सहमति से साझा';

  @override
  String get abhaWhat => 'यह क्या करता है';

  @override
  String get abhaWhatRecords => 'ABDM अस्पतालों और लैब के रिकॉर्ड लाता है';

  @override
  String get abhaWhatScan => 'काउंटर पर स्कैन से चेक इन कराता है';

  @override
  String get abhaWhatShared => 'केवल वही साझा करता है जिसकी आप सहमति दें';

  @override
  String get abhaFree => 'मुफ़्त, राष्ट्रीय स्वास्थ्य प्राधिकरण से';

  @override
  String abhaCardOf(String name, String last, String address) {
    return '$name का ABHA कार्ड, नंबर के आखिरी अंक $last, पता $address';
  }

  @override
  String get abhaCheckIn => 'चेक इन';

  @override
  String get abhaCheckInSay => 'काउंटर पर स्कैन से चेक इन';

  @override
  String get abhaLinkedRecords => 'रिकॉर्ड';

  @override
  String abhaLinkedRecordsSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'रिकॉर्ड, $count जुड़े',
      zero: 'रिकॉर्ड, अभी कोई नहीं जुड़ा',
    );
    return '$_temp0';
  }

  @override
  String get abhaAsks => 'सहमति';

  @override
  String abhaAsksWaiting(int count) {
    return '$count बाकी';
  }

  @override
  String abhaAsksSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सहमति, $count अनुरोध आपके जवाब के इंतज़ार में',
      zero: 'सहमति, कौन आपके रिकॉर्ड देख सकता है',
    );
    return '$_temp0';
  }

  @override
  String get abhaPlaces => 'अस्पताल';

  @override
  String abhaPlacesSay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अस्पताल और लैब, $count जुड़े',
      zero: 'अस्पताल और लैब, अभी कोई नहीं जुड़ा',
    );
    return '$_temp0';
  }

  @override
  String get abhaChildren => 'बच्चे';

  @override
  String get abhaUrgentAccess => 'आपातकालीन पहुँच';

  @override
  String get abhaProfile => 'ABHA प्रोफ़ाइल';

  @override
  String get abhaHelpline => 'ABDM हेल्पलाइन';

  @override
  String get abhaPaused => 'आपका ABHA अभी ABDM पर बंद है। कुछ नया नहीं जुड़ेगा, न साझा होगा।';

  @override
  String get abhaWake => 'चालू करें';

  @override
  String get abhaCardTitle => 'ABHA कार्ड';

  @override
  String get abhaCode => 'आपके ABHA कार्ड का QR कोड';

  @override
  String abhaShowNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'नंबर दिखाएँ');
    return '$_temp0';
  }

  @override
  String abhaHideNumber(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'नंबर छिपाएँ');
    return '$_temp0';
  }

  @override
  String abhaNumberSay(String number) {
    return 'ABHA नंबर $number';
  }

  @override
  String abhaNumberEnds(String last) {
    return 'ABHA नंबर, आखिरी अंक $last';
  }

  @override
  String abhaBornOn(String day) {
    return 'जन्म $day';
  }

  @override
  String abhaGender(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {'female': 'महिला', 'male': 'पुरुष', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String abhaChecked(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'aadhaar': 'आधार से जाँचा गया',
      'drivingLicence': 'लाइसेंस से जाँचा गया',
      'pan': 'पैन से जाँचा गया',
      'none': 'पहचान नहीं जाँची गई',
      'other': 'पहचान जाँची गई',
    });
    return '$_temp0';
  }

  @override
  String get abhaDetails => 'विवरण';

  @override
  String get abhaCreated => 'बना';

  @override
  String get abhaCreatedWith => 'किससे बना';

  @override
  String abhaProof(String how) {
    String _temp0 = intl.Intl.selectLogic(how, {
      'aadhaar': 'आधार',
      'mobile': 'मोबाइल नंबर',
      'drivingLicence': 'ड्राइविंग लाइसेंस',
      'pan': 'पैन कार्ड',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get abhaBrighten => 'स्क्रीन की चमक बढ़ाएँ';

  @override
  String get abhaDim => 'चमक पहले जैसी करें';

  @override
  String get abhaDownload => 'कार्ड डाउनलोड करें';

  @override
  String get abhaCardUse => 'काउंटर इसे पंजीकरण या रिकॉर्ड जोड़ने के लिए स्कैन करते हैं';

  @override
  String get abhaCreate => 'ABHA बनाएँ';

  @override
  String get abhaLink => 'ABHA जोड़ें';

  @override
  String abhaStep(int at, int all) {
    return '$all में से कदम $at';
  }

  @override
  String get abhaHow => 'आपकी पहचान कैसे जाँचें?';

  @override
  String get abhaIsFree => 'आपका ABHA मुफ़्त है।';

  @override
  String abhaWaySay(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'आधार, इससे जुड़े मोबाइल पर कोड जाएगा',
      'mobile': 'मोबाइल नंबर, इसी पर कोड जाएगा',
      'drivingLicence': 'ड्राइविंग लाइसेंस, इससे जुड़े मोबाइल पर कोड जाएगा',
      'pan': 'पैन कार्ड, इससे जुड़े मोबाइल पर कोड जाएगा',
      'other': 'अन्य',
    });
    return '$_temp0';
  }

  @override
  String get abhaHaveOne => 'मेरे पास ABHA है';

  @override
  String abhaAsk(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'अपना आधार नंबर लिखें',
      'mobile': 'अपना मोबाइल नंबर लिखें',
      'drivingLicence': 'अपना लाइसेंस नंबर लिखें',
      'pan': 'अपना पैन लिखें',
      'other': 'अपना मौजूदा ABHA जोड़ें',
    });
    return '$_temp0';
  }

  @override
  String abhaAskWhy(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'mobile': 'इसी पर कोड भेजा जाएगा। आपकी पहचान नहीं जाँची जाती।',
      'other': 'इससे जुड़े मोबाइल पर कोड भेजा जाएगा।',
    });
    return '$_temp0';
  }

  @override
  String abhaFieldName(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'आधार नंबर, 12 अंक',
      'mobile': 'मोबाइल नंबर',
      'drivingLicence': 'लाइसेंस नंबर',
      'pan': 'पैन',
      'abhaNumber': 'ABHA नंबर, 14 अंक',
      'other': 'ABHA पता',
    });
    return '$_temp0';
  }

  @override
  String abhaIdWrong(String way) {
    String _temp0 = intl.Intl.selectLogic(way, {
      'aadhaar': 'आधार में 12 अंक होते हैं।',
      'mobile': 'पूरा मोबाइल नंबर लिखें, 10 अंक।',
      'drivingLicence': 'पूरा नंबर लिखें, जैसे KA01 2019 0000000।',
      'pan': 'पैन ऐसा दिखता है: ABCDE1234F।',
      'abhaNumber': 'ABHA नंबर में 14 अंक होते हैं।',
      'other': 'ABHA पता ऐसा होता है: name@abdm।',
    });
    return '$_temp0';
  }

  @override
  String get abhaLinkBy => 'किससे जोड़ें';

  @override
  String get abhaNumber => 'नंबर';

  @override
  String get abhaAddress => 'पता';

  @override
  String get abhaAgree => 'मैं ABDM सत्यापन को सहमति देता/देती हूँ';

  @override
  String abhaAgreeNote(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'link': 'राष्ट्रीय स्वास्थ्य प्राधिकरण मेरा ABHA जोड़ने के लिए मेरी पहचान जाँच सकता है',
      'mobile': 'राष्ट्रीय स्वास्थ्य प्राधिकरण मेरा मोबाइल बदलने के लिए मेरी पहचान जाँच सकता है',
      'other': 'राष्ट्रीय स्वास्थ्य प्राधिकरण मेरा ABHA बनाने के लिए मेरी पहचान जाँच सकता है',
    });
    return '$_temp0';
  }

  @override
  String get abhaTickFirst => 'पहले सहमति पर टिक करें';

  @override
  String get abhaSendCode => 'कोड भेजें';

  @override
  String get abhaSending => 'कोड भेज रहे हैं';

  @override
  String get abhaNotFound => 'ABDM पर यह नहीं मिला';

  @override
  String get abhaNoMobile => 'इससे कोई मोबाइल नहीं जुड़ा। दूसरा तरीका चुनें';

  @override
  String get abhaLinkedAlready => 'आपका ABHA पहले से जुड़ा है';

  @override
  String get abhaCheckOver => 'यह जाँच खत्म हो गई। फिर से शुरू करें';

  @override
  String get abhaNotSignedIn => 'कोड सही होने तक साइन इन नहीं होगा';

  @override
  String get abhaNothingLinked => 'कोड सही होने तक कुछ नहीं जुड़ेगा';

  @override
  String get abhaChooseAddress => 'अपना ABHA पता चुनें';

  @override
  String get abhaChooseAddressWhy => 'रिकॉर्ड के लिए, ईमेल पते जैसा।';

  @override
  String get abhaAddressField => 'ABHA पता, @abdm से पहले का भाग';

  @override
  String get abhaAddressOffers => 'सुझाव';

  @override
  String get abhaAddressFree => 'उपलब्ध है';

  @override
  String get abhaAddressLooking => 'देख रहे हैं कि खाली है या नहीं';

  @override
  String get abhaAddressUnknown => 'खाली है या नहीं, यह जाँच नहीं पाए';

  @override
  String get abhaAddressTaken => 'यह किसी और का है। दूसरा लिखें।';

  @override
  String get abhaAddressShort => 'कम से कम 3 अक्षर या अंक लिखें।';

  @override
  String get abhaAddressWrong => 'केवल अक्षर, अंक और बिंदु लिखें';

  @override
  String get abhaSaving => 'सेव हो रहा है';

  @override
  String get abhaIsLinked => 'ABHA जुड़ गया';

  @override
  String get abhaIsCreated => 'ABHA बन गया';

  @override
  String get abhaFoundYours => 'आपके पास पहले से एक था। यह वही है।';

  @override
  String get abhaNowLinks => 'नए रिकॉर्ड अब इससे जुड़ सकते हैं।';

  @override
  String get abhaConfirmDetails => 'विवरण की पुष्टि करें';

  @override
  String get abhaSeeCard => 'ABHA कार्ड देखें';

  @override
  String get abhaGoToHub => 'ABHA पर जाएँ';

  @override
  String get abhaMore => 'और विकल्प';

  @override
  String get abhaMobile => 'मोबाइल';

  @override
  String abhaMobileSay(String number) {
    return 'मोबाइल $number, बदलें';
  }

  @override
  String abhaMobileEnds(String last) {
    return 'मोबाइल, आखिरी अंक $last, बदलें';
  }

  @override
  String get abhaLinkNew => 'नए रिकॉर्ड जोड़ें';

  @override
  String get abhaLinkNewSub => 'साझा के लिए सहमति ज़रूरी';

  @override
  String get abhaLinkNewSay => 'नए रिकॉर्ड अपने-आप जोड़ें, केवल जुड़े अस्पतालों और लैब से';

  @override
  String get abhaLinkNewWhy =>
      'नए रिकॉर्ड केवल जुड़े अस्पतालों और लैब से अपने-आप जुड़ते हैं। साझा करने के लिए आपकी सहमति ज़रूरी है।';

  @override
  String get abhaBorn => 'जन्म';

  @override
  String get abhaGenderName => 'लिंग';

  @override
  String get abhaState => 'राज्य';

  @override
  String get abhaChangeMobile => 'अपना मोबाइल बदलें';

  @override
  String get abhaChangeMobileWhy => 'नए नंबर पर कोड जाएगा।';

  @override
  String get abhaNewMobile => 'नया मोबाइल नंबर';

  @override
  String get abhaMobileChanged => 'मोबाइल बदल गया';

  @override
  String get abhaSwitchAddress => 'ABHA पता बदलें';

  @override
  String get abhaSwitch => 'बदलें';

  @override
  String get abhaSwitched => 'ABHA पता बदल गया';

  @override
  String get abhaLeave => 'हटाएँ या मिटाएँ';

  @override
  String get abhaLeaveTitle => 'ABHA हटाएँ या मिटाएँ';

  @override
  String get abhaUnlinkHere => 'इस ऐप से हटाएँ';

  @override
  String get abhaUnlinkHereSub => 'आपका ABHA बना रहेगा';

  @override
  String get abhaDeactivate => 'ABHA निष्क्रिय करें';

  @override
  String get abhaDeactivateSub => 'कुछ समय छिपेगा। ABDM की साइट पर';

  @override
  String get abhaDelete => 'ABHA मिटाएँ';

  @override
  String get abhaDeleteSub => 'हमेशा के लिए। ABDM की साइट पर';

  @override
  String get abhaKeep => 'जैसा है वैसा रखें';

  @override
  String get abhaUnlinkSure => 'इस ऐप से अपना ABHA हटाएँ?';

  @override
  String get abhaUnlinkKeep => 'आपका ABHA बना रहेगा';

  @override
  String get abhaUnlinkStops => 'नए रिकॉर्ड नहीं आएँगे';

  @override
  String get abhaUnlinkGoesOn => 'दी हुई सहमतियाँ चलती रहेंगी';

  @override
  String get abhaUnlink => 'हटाएँ';

  @override
  String get abhaUnlinked => 'ABHA हटाया गया';

  @override
  String abhaStateName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'AN': 'अंडमान और निकोबार',
      'AP': 'आंध्र प्रदेश',
      'AR': 'अरुणाचल प्रदेश',
      'AS': 'असम',
      'BR': 'बिहार',
      'CH': 'चंडीगढ़',
      'CG': 'छत्तीसगढ़',
      'DH': 'दादरा, नगर हवेली, दमन और दीव',
      'DL': 'दिल्ली',
      'GA': 'गोवा',
      'GJ': 'गुजरात',
      'HR': 'हरियाणा',
      'HP': 'हिमाचल प्रदेश',
      'JK': 'जम्मू और कश्मीर',
      'JH': 'झारखंड',
      'KA': 'कर्नाटक',
      'KL': 'केरल',
      'LA': 'लद्दाख',
      'LD': 'लक्षद्वीप',
      'MP': 'मध्य प्रदेश',
      'MH': 'महाराष्ट्र',
      'MN': 'मणिपुर',
      'ML': 'मेघालय',
      'MZ': 'मिज़ोरम',
      'NL': 'नागालैंड',
      'OD': 'ओडिशा',
      'PY': 'पुदुचेरी',
      'PB': 'पंजाब',
      'RJ': 'राजस्थान',
      'SK': 'सिक्किम',
      'TN': 'तमिलनाडु',
      'TS': 'तेलंगाना',
      'TR': 'त्रिपुरा',
      'UP': 'उत्तर प्रदेश',
      'UK': 'उत्तराखंड',
      'WB': 'पश्चिम बंगाल',
      'CT': 'छत्तीसगढ़',
      'OR': 'ओडिशा',
      'TG': 'तेलंगाना',
      'UT': 'उत्तराखंड',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get abhaConsentShow => 'दिखाएँ';

  @override
  String abhaConsentRequests(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'अनुरोध $n', zero: 'अनुरोध');
    return '$_temp0';
  }

  @override
  String get abhaConsentActive => 'सक्रिय';

  @override
  String get abhaConsentHistory => 'इतिहास';

  @override
  String get abhaConsentUntilYes => 'आपकी मंज़ूरी तक ये कुछ नहीं देख सकते';

  @override
  String get abhaConsentTheySee => 'ये कुछ रिकॉर्ड देख सकते हैं';

  @override
  String get abhaConsentNoRequests => 'कोई अनुरोध बाकी नहीं';

  @override
  String get abhaConsentSeeActive => 'देखें किसके पास पहुँच है';

  @override
  String get abhaConsentNoOne => 'किसी के पास पहुँच नहीं';

  @override
  String get abhaConsentSeeRequests => 'अनुरोध देखें';

  @override
  String get abhaConsentNoHistory => 'यहाँ अभी कुछ नहीं';

  @override
  String abhaConsentHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n घंटे पहले', zero: 'अभी-अभी');
    return '$_temp0';
  }

  @override
  String abhaConsentEndsIn(String time) {
    return '$time में खत्म';
  }

  @override
  String abhaConsentOver(String outcome) {
    String _temp0 = intl.Intl.selectLogic(outcome, {'denied': 'मना किया', 'stopped': 'रोका गया', 'other': 'समाप्त'});
    return '$_temp0';
  }

  @override
  String get abhaConsentPurpose => 'उद्देश्य';

  @override
  String get abhaConsentWho => 'कौन';

  @override
  String get abhaConsentRecords => 'रिकॉर्ड';

  @override
  String get abhaConsentLinkFirst => 'पहले अपना ABHA जोड़ें';

  @override
  String get abhaConsentLink => 'ABHA खोलें';

  @override
  String get abhaConsentRequest => 'सहमति का अनुरोध';

  @override
  String abhaConsentShare(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'चल रही देखभाल के लिए साझा करें?',
      'breakTheGlass': 'आपातकालीन इलाज के लिए साझा करें?',
      'publicHealth': 'जन स्वास्थ्य रिपोर्ट के लिए साझा करें?',
      'healthcarePayment': 'बीमा क्लेम के लिए साझा करें?',
      'diseaseResearch': 'मेडिकल शोध के लिए साझा करें?',
      'other': 'अपने अनुरोध पर साझा करें?',
    });
    return '$_temp0';
  }

  @override
  String get abhaConsentOnlyTicked => 'सिर्फ़ चुने हुए रिकॉर्ड साझा होंगे';

  @override
  String get abhaConsentViewOnly => 'सिर्फ़ देखना';

  @override
  String abhaConsentSayDates(String dates) {
    return '$dates के रिकॉर्ड। तारीखें बदलें';
  }

  @override
  String abhaConsentSayDays(String time) {
    return '$time तक सिर्फ़ देखना, फिर अपने-आप समाप्त। समय बदलें';
  }

  @override
  String get abhaConsentReportThis => 'शिकायत करें';

  @override
  String get abhaConsentLater => 'बाद में तय करें';

  @override
  String get abhaConsentDetails => 'विवरण';

  @override
  String get abhaConsentAccess => 'पहुँच';

  @override
  String get abhaConsentNoDownload => 'सिर्फ़ देखना, डाउनलोड नहीं';

  @override
  String get abhaConsentCheck => 'जाँच';

  @override
  String abhaConsentInRegister(String day) {
    return 'राष्ट्रीय चिकित्सा रजिस्टर, आखिरी जाँच $day';
  }

  @override
  String abhaConsentInFacilities(String day) {
    return 'ABDM स्वास्थ्य सुविधा रजिस्ट्री, आखिरी जाँच $day';
  }

  @override
  String get abhaConsentYourAddress => 'आपका ABHA पता';

  @override
  String get abhaConsentRegistration => 'चिकित्सा पंजीकरण';

  @override
  String get abhaConsentFacilityId => 'HFR सुविधा ID';

  @override
  String get abhaConsentClaim => 'क्लेम नंबर';

  @override
  String get abhaConsentType => 'अनुरोध करने वाला';

  @override
  String get abhaConsentInformationUser => 'स्वास्थ्य सूचना उपयोगकर्ता';

  @override
  String get abhaConsentManager => 'प्रबंधक';

  @override
  String get abhaConsentSeeRawRequest => 'मूल अनुरोध देखें';

  @override
  String get abhaConsentSeeRaw => 'मूल सहमति देखें';

  @override
  String get abhaConsentDeny => 'मना करें';

  @override
  String abhaConsentApproveFor(String time) {
    return '$time की मंज़ूरी दें';
  }

  @override
  String get abhaConsentSending => 'भेज रहे हैं…';

  @override
  String get abhaConsentRecallLater => 'बाद में रोकने पर भी, देखा या सेव किया हुआ वापस नहीं आता।';

  @override
  String get abhaConsentRecall => 'जो देखा या सेव किया गया, वह वापस नहीं आता।';

  @override
  String get abhaConsentPickOne => 'मंज़ूरी के लिए कम से कम एक चुनें';

  @override
  String get abhaConsentGiven => 'सहमति दी गई';

  @override
  String get abhaConsentReceipt => 'रसीद';

  @override
  String get abhaConsentDenied => 'मना किया। कुछ साझा नहीं हुआ';

  @override
  String get abhaConsentOffline => 'आप ऑफ़लाइन हैं। कुछ नहीं बदला';

  @override
  String get abhaConsentUnsure => 'जवाब नहीं आया। हो सकता है यह हो गया हो';

  @override
  String get abhaConsentNotDone => 'यह नहीं हुआ। कुछ नहीं बदला';

  @override
  String get abhaConsentRequestGone => 'यह अनुरोध अब उपलब्ध नहीं है';

  @override
  String get abhaConsentSeeAll => 'अपनी सहमतियाँ देखें';

  @override
  String get abhaConsentWhichDates => 'कब के रिकॉर्ड?';

  @override
  String abhaConsentAsked(String what) {
    return 'माँगे गए: $what।';
  }

  @override
  String abhaConsentAskedTime(String time) {
    return 'माँगा गया: $time। फिर अपने-आप समाप्त।';
  }

  @override
  String get abhaConsentFrom => 'से';

  @override
  String get abhaConsentTo => 'तक';

  @override
  String get abhaConsentDone => 'हो गया';

  @override
  String get abhaConsentHowLong => 'पहुँच कब तक?';

  @override
  String abhaConsentUntil(String day) {
    return '$day तक';
  }

  @override
  String abhaConsentOpened(int n, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n बार खोला गया, आखिरी $day',
      one: 'एक बार खोला गया, $day',
    );
    return '$_temp0';
  }

  @override
  String get abhaConsentNotOpened => 'अभी नहीं खोला गया';

  @override
  String get abhaConsentOpenedSome => 'रिकॉर्ड खोले गए';

  @override
  String get abhaConsentYouGave => 'आपने सहमति दी';

  @override
  String get abhaConsentId => 'सहमति ID';

  @override
  String get abhaConsentEnds => 'समाप्ति';

  @override
  String get abhaConsentSignature => 'हस्ताक्षर';

  @override
  String get abhaConsentSigned => 'हस्ताक्षरित, HIE-CM';

  @override
  String get abhaConsentUnsigned => 'अभी हस्ताक्षर नहीं';

  @override
  String get abhaConsentStop => 'साझा करना रोकें';

  @override
  String get abhaConsentStopping => 'रोक रहे हैं…';

  @override
  String get abhaConsentStopSure => 'साझा करना रोकें?';

  @override
  String get abhaConsentStopsNow => 'यह सहमति तुरंत समाप्त होगी।';

  @override
  String get abhaConsentKeep => 'साझा रखें';

  @override
  String get abhaConsentStopYes => 'रोकें';

  @override
  String abhaConsentSayCloses(String who) {
    return '$who की पहुँच बंद होगी';
  }

  @override
  String get abhaConsentStopped => 'साझा करना रुक गया';

  @override
  String get abhaConsentStopOffline => 'आप ऑफ़लाइन हैं। साझा करना नहीं रुका';

  @override
  String get abhaConsentStopUnsure => 'जवाब नहीं आया। साझा करना शायद अब भी चालू है';

  @override
  String get abhaConsentStopFailed => 'यह नहीं हुआ। साझा करना जारी है';

  @override
  String get abhaConsentInactive => 'यह सहमति अब सक्रिय नहीं है';

  @override
  String get abhaConsentReportRequest => 'इस अनुरोध की शिकायत';

  @override
  String get abhaConsentReportMisuse => 'गलत इस्तेमाल की शिकायत';

  @override
  String get abhaConsentReportOpen => 'हम जाँच करेंगे। आपकी मंज़ूरी तक कुछ साझा नहीं होगा।';

  @override
  String get abhaConsentReportRuns => 'हम जाँच करेंगे। आपके रोकने तक साझा करना जारी रहेगा।';

  @override
  String get abhaConsentReportWhat => 'क्या गलत लगता है?';

  @override
  String get abhaConsentReportHelp => 'इसे खाली छोड़ सकते हैं';

  @override
  String get abhaConsentReportSend => 'शिकायत भेजें';

  @override
  String abhaConsentReported(String reference) {
    return 'शिकायत दर्ज। आपका नंबर $reference है';
  }

  @override
  String get abhaConsentReportChat => 'हमसे बात करें';

  @override
  String get abhaConsentReportOffline => 'आप ऑफ़लाइन हैं। शिकायत नहीं भेजी गई';

  @override
  String get abhaConsentReportUnsure => 'जवाब नहीं आया। हो सकता है शिकायत चली गई हो';

  @override
  String get abhaConsentReportFailed => 'यह नहीं हुआ। शिकायत नहीं भेजी गई';

  @override
  String get abhaEmergencyTitle => 'आपातकालीन पहुँच';

  @override
  String get abhaEmergencyClosed => 'बंद';

  @override
  String get abhaEmergencyClosedSub => 'आपात स्थिति में कोई डॉक्टर या अस्पताल आपके रिकॉर्ड नहीं माँग सकता।';

  @override
  String get abhaEmergencyOpen => 'माँगने पर खुलेगी';

  @override
  String get abhaEmergencyOpenSub => 'सत्यापित डॉक्टर या अस्पताल के माँगने तक कुछ साझा नहीं होता।';

  @override
  String get abhaEmergencyAllow => 'आपातकालीन अनुरोध की अनुमति';

  @override
  String abhaEmergencyLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {'oneDay': '24 घंटे', 'sevenDays': '7 दिन', 'other': 'तारीख चुनें'});
    return '$_temp0';
  }

  @override
  String abhaEmergencyLasts(String time) {
    return 'हर अनुरोध $time';
  }

  @override
  String abhaEmergencyUntil(String when) {
    return '$when तक';
  }

  @override
  String get abhaEmergencyCanRead => 'वे केवल यह पढ़ सकेंगे';

  @override
  String get abhaEmergencyIfAllowed => 'अनुमति देने पर वे केवल यह पढ़ सकेंगे';

  @override
  String get abhaEmergencyNotThese => 'कोई रिपोर्ट या पर्चा नहीं';

  @override
  String get abhaEmergencyTold => 'हर बार आपको बताया जाता है और यह दर्ज होता है।';

  @override
  String get abhaEmergencyAlwaysTold => 'हर बार आपको बताया जाता है।';

  @override
  String get abhaEmergencyChanges => 'बदलाव';

  @override
  String get abhaEmergencyNoChanges => 'अभी कोई बदलाव नहीं';

  @override
  String abhaEmergencyChange(String change) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'turnedOn': 'चालू किया',
      'turnedOff': 'बंद किया',
      'other': 'अपने-आप समाप्त',
    });
    return '$_temp0';
  }

  @override
  String get abhaEmergencySayHistory => 'सहमति का इतिहास';

  @override
  String get abhaEmergencyAsk => 'आपातकालीन पहुँच चालू करें?';

  @override
  String get abhaEmergencyEach => 'हर अनुरोध चलेगा';

  @override
  String get abhaEmergencyEnds => 'समाप्ति';

  @override
  String get abhaEmergencyPick => 'तारीख और समय चुनें';

  @override
  String get abhaEmergencyWhichDay => 'कौन सा दिन?';

  @override
  String get abhaEmergencyWhichTime => 'कितने बजे?';

  @override
  String get abhaEmergencyFuture => 'आगे का समय चुनें।';

  @override
  String get abhaEmergencyUnlock => 'फ़ोन अनलॉक करें और चालू करें';

  @override
  String get abhaEmergencyTurningOn => 'चालू कर रहे हैं…';

  @override
  String get abhaEmergencyLeave => 'बंद रहने दें';

  @override
  String get abhaEmergencyLocked => 'फ़ोन अनलॉक नहीं हुआ। आपातकालीन पहुँच बंद रहेगी।';

  @override
  String get abhaEmergencyOffline => 'आप ऑफ़लाइन हैं। आपातकालीन पहुँच बंद रहेगी।';

  @override
  String get abhaEmergencyUnsure => 'जवाब नहीं आया। शायद यह चालू हो, स्विच देख लें।';

  @override
  String get abhaEmergencyFailed => 'यह नहीं हुआ। आपातकालीन पहुँच बंद रहेगी।';

  @override
  String get abhaEmergencyIsOn => 'आपातकालीन पहुँच चालू है';

  @override
  String get abhaEmergencyIsOff => 'आपातकालीन पहुँच बंद है';

  @override
  String get abhaEmergencyStillOnOffline => 'आप ऑफ़लाइन हैं। आपातकालीन पहुँच अब भी चालू है';

  @override
  String get abhaEmergencyMaybeOn => 'जवाब नहीं आया। आपातकालीन पहुँच शायद अब भी चालू है';

  @override
  String get abhaEmergencyStillOn => 'यह नहीं हुआ। आपातकालीन पहुँच अब भी चालू है';

  @override
  String get abhaLinkedRecordsRefresh => 'रिकॉर्ड ताज़ा करें';

  @override
  String get abhaLinkedRecordsFetching => 'ABDM से ला रहे हैं…';

  @override
  String get abhaLinkedRecordsNew => 'इस हफ़्ते नए';

  @override
  String get abhaLinkedRecordsEarlier => 'पहले के';

  @override
  String get abhaLinkedRecordsAll => 'सभी रिकॉर्ड';

  @override
  String get abhaLinkedRecordsVisit => 'मुलाकात';

  @override
  String get abhaLinkedRecordsFrom => 'ये कहाँ से आए';

  @override
  String get abhaLinkedRecordsFromSub => 'ABDM से लाए गए। मूल रिकॉर्ड अस्पताल या लैब के पास रहता है।';

  @override
  String get abhaLinkedRecordsLink => 'अस्पताल या लैब जोड़ें';

  @override
  String get abhaLinkedRecordsNone => 'अभी कोई रिकॉर्ड नहीं';

  @override
  String get abhaLinkedRecordsNoneSub => 'उन्हें यहाँ लाने के लिए अस्पताल या लैब जोड़ें।';

  @override
  String get abhaLinkedRecordsDone => 'आपके रिकॉर्ड ताज़ा हैं';

  @override
  String get abhaLinkedRecordsOffline => 'आप ऑफ़लाइन हैं। आपके सेव किए रिकॉर्ड यहाँ हैं';

  @override
  String get abhaLinkedRecordsAbdm => 'ABDM से जवाब नहीं आया। बाद में कोशिश करें';

  @override
  String get abhaLinkedRecordsFacility => 'एक अस्पताल या लैब से जवाब नहीं आया। बाद में कोशिश करें';

  @override
  String get abhaLinkedRecordsNotLinked => 'पहले अस्पताल या लैब जोड़ें';

  @override
  String get abhaLinkedRecordsTitle => 'जुड़े रिकॉर्ड';

  @override
  String get abhaFacilitiesTitle => 'अस्पताल और लैब';

  @override
  String get abhaFacilitiesNone => 'कुछ भी जुड़ा नहीं है';

  @override
  String get abhaFacilitiesNoneSub => 'रिकॉर्ड यहाँ लाने के लिए एक जोड़ें।';

  @override
  String abhaFacilitiesSay(int records, int places) {
    return '$places अस्पतालों और लैब से $records रिकॉर्ड';
  }

  @override
  String abhaFacilitiesRecords(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'रिकॉर्ड');
    return '$_temp0';
  }

  @override
  String get abhaFacilitiesWaiting => 'उनके जवाब का इंतज़ार';

  @override
  String get abhaFacilitiesUpdated => 'अपडेट';

  @override
  String get abhaFacilitiesNever => 'अभी कुछ नहीं भेजा';

  @override
  String get abhaFacilitiesSee => 'रिकॉर्ड देखें';

  @override
  String abhaFacilitiesUnlinkSure(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get abhaFacilitiesStay => 'जो रिकॉर्ड यहाँ हैं, वे रहेंगे';

  @override
  String get abhaFacilitiesKeep => 'जुड़ा रहने दें';

  @override
  String abhaFacilitiesUnlinked(String name) {
    return '$name हटाया गया';
  }

  @override
  String abhaFacilitiesAsked(String name) {
    return '$name को अनुरोध भेजा';
  }

  @override
  String get abhaFacilitiesAlready => 'यह पहले से जुड़ा है';

  @override
  String get abhaFacilitiesAddAll => 'जहाँ भी जाते हैं, सब जोड़ें।';

  @override
  String get abhaFacilitiesScan => 'उनका QR कोड स्कैन करें';

  @override
  String get abhaFacilitiesNoneNear => 'आपके पास कोई नहीं मिला।';

  @override
  String get abhaFacilitiesLink => 'जोड़ें';

  @override
  String abhaFacilityKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'hospital': 'अस्पताल',
      'clinic': 'क्लिनिक',
      'diagnosticLab': 'लैब',
      'pharmacy': 'फ़ार्मेसी',
      'other': 'सरकारी स्वास्थ्य केंद्र',
    });
    return '$_temp0';
  }

  @override
  String get abhaScanTitle => 'चेक इन';

  @override
  String get abhaScanSub => 'स्कैन और शेयर';

  @override
  String get abhaScanLight => 'लाइट';

  @override
  String get abhaScanView => 'कैमरे का दृश्य';

  @override
  String get abhaScanPoint => 'ABHA QR कोड पर कैमरा रखें';

  @override
  String get abhaScanWhere => 'रजिस्ट्रेशन डेस्क, फ़ार्मेसी या लैब पर';

  @override
  String get abhaScanNeedsCamera => 'यह काउंटर का QR कोड पढ़ता है।';

  @override
  String get abhaScanShowCard => 'इसकी जगह अपना कार्ड दिखाएँ';

  @override
  String abhaScanSaySharing(String name) {
    return '$name को आपकी ABHA प्रोफ़ाइल भेजी जा रही है';
  }

  @override
  String get abhaScanGetting => 'आपका टोकन ले रहे हैं';

  @override
  String get abhaScanOffline => 'आप ऑफ़लाइन हैं';

  @override
  String get abhaScanNothing => 'कुछ साझा नहीं हुआ।';

  @override
  String get abhaScanUnsure => 'जवाब नहीं आया';

  @override
  String get abhaScanUnsureSub => 'आपकी प्रोफ़ाइल शायद साझा हो गई हो। दो टोकन कभी नहीं मिलते।';

  @override
  String get abhaScanNotCounter => 'यह ABHA काउंटर का कोड नहीं है';

  @override
  String get abhaScanClosed => 'यह काउंटर बंद है';

  @override
  String get abhaScanFailed => 'यह नहीं हुआ';

  @override
  String get abhaScanAgain => 'फिर से स्कैन करें';

  @override
  String get abhaScanShare => 'अपनी ABHA प्रोफ़ाइल साझा करें?';

  @override
  String abhaScanWhy(String what) {
    return '$what में पंजीकरण के लिए। कोई मेडिकल रिकॉर्ड नहीं।';
  }

  @override
  String get abhaScanYes => 'साझा करें और टोकन लें';

  @override
  String abhaScanSayBefore(String name) {
    return 'आपकी ABHA प्रोफ़ाइल $name को जाएगी। अभी कुछ साझा नहीं';
  }

  @override
  String abhaScanPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'abhaNumber': 'ABHA नंबर',
      'abhaAddress': 'ABHA पता',
      'gender': 'लिंग',
      'birthDate': 'जन्म',
      'mobile': 'मोबाइल',
      'other': 'नाम',
    });
    return '$_temp0';
  }

  @override
  String get abhaScanDone => 'हो गया';

  @override
  String get abhaScanSeeRecords => 'जुड़े रिकॉर्ड देखें';

  @override
  String abhaScanSayToken(String token, int ahead) {
    String _temp0 = intl.Intl.pluralLogic(
      ahead,
      locale: localeName,
      other: 'आपसे पहले $ahead लोग हैं',
      zero: 'अब आपकी बारी है',
    );
    return 'आपका टोकन $token है, $_temp0';
  }

  @override
  String get abhaScanToken => 'आपका टोकन';

  @override
  String abhaScanGo(String counter) {
    return 'टोकन दिखने पर काउंटर $counter पर जाएँ';
  }

  @override
  String abhaScanGoNow(String counter) {
    return 'काउंटर $counter पर अब आपकी बारी है';
  }

  @override
  String get abhaScanAhead => 'आपसे पहले';

  @override
  String abhaScanMinutes(int n) {
    return 'लगभग $n मिनट';
  }

  @override
  String get abhaScanWait => 'इंतज़ार';

  @override
  String get abhaScanLinks => 'आज का पर्चा और लैब रिपोर्ट आपके ABHA से जुड़ेंगी।';

  @override
  String get abhaChildUnder => '18 से कम उम्र';

  @override
  String get abhaChildNone => 'अभी कोई बच्चा नहीं जुड़ा';

  @override
  String get abhaChildNoneSub => 'जन्म प्रमाणपत्र से जोड़ें।';

  @override
  String get abhaChildAdd => 'बच्चा जोड़ें';

  @override
  String abhaChildCreate(String name) {
    return '$name का ABHA बनाएँ';
  }

  @override
  String get abhaChildTheirs => '18 की उम्र में ABHA उनका हो जाता है।';

  @override
  String abhaChildTheirsIn(int n) {
    return '18 की उम्र में ABHA उनका हो जाता है, $n साल बाद।';
  }

  @override
  String get abhaChildOnly => 'केवल उनके सत्यापित माता-पिता या कानूनी अभिभावक के लिए।';

  @override
  String abhaChildRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {'daughter': 'बेटी', 'son': 'बेटा', 'other': 'आश्रित'});
    return '$_temp0';
  }

  @override
  String abhaChildWho(String relation, int age) {
    String _temp0 = intl.Intl.selectLogic(relation, {'daughter': 'बेटी', 'son': 'बेटा', 'other': 'आश्रित'});
    String _temp1 = intl.Intl.pluralLogic(age, locale: localeName, other: '$age साल', zero: '1 साल से कम');
    return '$_temp0, $_temp1';
  }

  @override
  String abhaChildState(String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'checkingPaper': 'कागज़ की जाँच चल रही है',
      'paperRefused': 'कागज़ स्वीकार नहीं हुआ',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String abhaChildLeft(int n) {
    return '18 तक $n साल';
  }

  @override
  String get abhaChildSent => 'भेज दिया। ABDM पहले कागज़ जाँचेगा';

  @override
  String get abhaChildGrown => 'केवल 18 से कम उम्र के बच्चों के लिए';

  @override
  String get abhaChildCheckYou => 'पहले आपके अपने ABHA की पहचान जाँच ज़रूरी है';

  @override
  String get abhaChildWrongPaper => 'नवजात के लिए केवल जन्म प्रमाणपत्र मान्य है';

  @override
  String get abhaChildHasOne => 'इस बच्चे का ABHA पहले से है';

  @override
  String get abhaChildPapers => 'इनमें से एक कागज़ चाहिए';

  @override
  String get abhaChildCertificate => 'जन्म प्रमाणपत्र';

  @override
  String get abhaChildCertificateSub => 'इस पर आपका नाम हो';

  @override
  String get abhaChildCourt => 'न्यायालय आदेश';

  @override
  String get abhaChildCourtSub => 'नवजात के लिए नहीं';

  @override
  String get abhaChildAdults => 'वयस्क अपना ABHA खुद बनाते हैं और आपसे रिकॉर्ड साझा कर सकते हैं।';

  @override
  String get abhaChildNext => 'आगे, कागज़';

  @override
  String get abhaChildName => 'जन्म प्रमाणपत्र पर नाम';

  @override
  String get abhaChildNameMissing => 'नाम लिखें';

  @override
  String get abhaChildYour => 'यह बच्चा आपका';

  @override
  String get abhaChildMissing => 'जन्म की तारीख और दोनों विकल्प भरें।';

  @override
  String get briefTitle => 'सुबह की झलक';

  @override
  String get briefGoodMorning => 'सुप्रभात';

  @override
  String get briefSlept => 'की नींद';

  @override
  String briefSaySlept(String time) {
    return 'आप $time सोए. कोई लक्ष्य नहीं';
  }

  @override
  String briefSaySleptOf(String time, String goal) {
    return 'आप $time सोए, लक्ष्य $goal है';
  }

  @override
  String briefMore(int n) {
    return '$n और';
  }

  @override
  String briefMedicines(int n) {
    return '$n दवाएँ';
  }

  @override
  String get briefNotMarked => 'दर्ज नहीं';

  @override
  String briefMessages(int n) {
    return '$n नए संदेश';
  }

  @override
  String briefDaysLate(int n) {
    return '$n दिन की देरी';
  }

  @override
  String briefMonthsLate(int n) {
    return '$n महीने की देरी';
  }

  @override
  String get briefStudy => '1 नया अध्ययन';

  @override
  String get briefNothing => 'आज सुबह कुछ बाकी नहीं';

  @override
  String get briefCut => 'दवाएँ और संदेश नहीं खुले';

  @override
  String briefQuestions(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n छोटे सवाल', one: '1 छोटा सवाल');
    return '$_temp0';
  }

  @override
  String get briefChange => 'अपने जवाब बदलें';

  @override
  String get briefAskTitle => 'छोटे सवाल';

  @override
  String briefQuestionOf(int n, int all) {
    return 'सवाल $n, कुल $all';
  }

  @override
  String briefAsk(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'sleepSaid': 'नींद कैसी रही?',
      'energy': 'शरीर में ताकत कैसी है?',
      'mood': 'मन कैसा है?',
      'stress': 'क्या तनाव है?',
      'appetite': 'भूख कैसी है?',
      'pain': 'कहीं दर्द है?',
      'dizzy': 'चक्कर आ रहे हैं?',
      'headache': 'सिरदर्द है?',
      'other': 'आप कैसे हैं?',
    });
    return '$_temp0';
  }

  @override
  String get briefNext => 'आगे';

  @override
  String get briefSave => 'सेव करें';

  @override
  String get briefSkip => 'छोड़ें';

  @override
  String get briefSaved => 'जवाब इस फ़ोन पर सेव हुए';

  @override
  String get briefNoneSaved => 'कोई जवाब सेव नहीं हुआ';

  @override
  String get briefNoQuestions => 'कोई सवाल नहीं चुना';

  @override
  String get briefPlan => 'क्या मापना है';

  @override
  String briefToMeasure(int n) {
    return '$n चीज़ें मापनी हैं';
  }

  @override
  String get briefNoMessages => 'संदेश नहीं खुले';

  @override
  String get clinicCodeTitle => 'आपके क्लिनिक का कोड';

  @override
  String get clinicFromClinic => 'अपना पर्चा यहाँ लाएँ';

  @override
  String get clinicWhere => 'कोड आपके काग़ज़ पर है, या क्लिनिक की स्क्रीन पर।';

  @override
  String get clinicScan => 'कोड स्कैन करें';

  @override
  String get clinicTypeIt => 'या लिखें';

  @override
  String get clinicGoOn => 'आगे बढ़ें';

  @override
  String get clinicNoCamera => 'कैमरा नहीं है। आप कोड लिख सकते हैं।';

  @override
  String get clinicOtherCode => 'यह क्लिनिक का कोड नहीं है।';

  @override
  String clinicVisitOf(Object day) {
    return '$day की आपकी मुलाकात';
  }

  @override
  String get clinicFor => 'किसके लिए';

  @override
  String get clinicPrescription => 'पर्चा';

  @override
  String get clinicTests => 'जाँच';

  @override
  String get clinicNextVisit => 'अगली मुलाकात';

  @override
  String get clinicSees => 'क्लिनिक देख सकेगा कि यह आपके पास है।';

  @override
  String get clinicTake => 'मेरे रिकॉर्ड में रखें';

  @override
  String get clinicTaking => 'एक पल…';

  @override
  String get clinicTaken => 'अब यह आपके रिकॉर्ड में है';

  @override
  String get clinicNotYours => 'यह कोड किसी और का है';

  @override
  String get clinicNotYoursWhy => 'नाम या जन्म का साल आपसे अलग है। क्लिनिक से जाँचने को कहें।';

  @override
  String get clinicCodeOver => 'यह कोड काम नहीं करता';

  @override
  String get clinicCodeOverWhy => 'यह इस्तेमाल हो चुका, पुराना है, या लिखने में गलती है। क्लिनिक नया बना सकता है।';

  @override
  String get clinicTryOther => 'दूसरा कोड आज़माएँ';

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
      'soonestFree': 'सबसे जल्दी',
      'nearest': 'सबसे पास',
      'lowestFee': 'कम फ़ीस',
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
  String get doctorsSave => 'डॉक्टर को सेव करें';

  @override
  String get doctorsUnsave => 'सेव है। हटाने के लिए दबाएँ';

  @override
  String get doctorsSaved => 'सेव हुआ';

  @override
  String get doctorsRemoved => 'सेव सूची से हटाया गया';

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
  String get doctorsMain => 'मेरे डॉक्टर';

  @override
  String get doctorsMainNow => 'अभी आपके डॉक्टर';

  @override
  String get doctorsMainWhy => 'बुकिंग और रिकॉर्ड साझा करने में सबसे पहले।';

  @override
  String get doctorsMainSearch => 'नाम या विभाग';

  @override
  String get doctorsPickFirst => 'पहले डॉक्टर चुनें';

  @override
  String doctorsChoose(String name) {
    return '$name को चुनें';
  }

  @override
  String doctorsChosen(Object name) {
    return 'अब $name आपके डॉक्टर हैं। कुछ साझा नहीं हुआ';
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
  String doctorsYearsWorking(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'साल का काम', one: 'साल का काम');
    return '$_temp0';
  }

  @override
  String get doctorsFromHome => 'घर से';

  @override
  String get doctorsCity => 'शहर';

  @override
  String get doctorsAllCities => 'सभी';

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
      'offInPrivacy': 'गोपनीयता में बंद',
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
      'on': 'चालू, अभी साझा करें',
      'notChecked': 'जाँची नहीं',
      'offInPrivacy': 'गोपनीयता में बंद',
      'refused': 'फ़ोन में बंद, नहीं भेजी',
      'other': 'जाँची नहीं',
    });
    return '$_temp0';
  }

  @override
  String emergencySharedUntil(String time) {
    return '$time तक साझा';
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
  String get emergencyShareTitle => 'अपनी लोकेशन साझा करें';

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
    return '$time तक साझा करें';
  }

  @override
  String get emergencySharing => 'साझा हो रही है…';

  @override
  String get emergencyNoPlace => 'आप कहाँ हैं, यह पता नहीं चला';

  @override
  String get emergencySharedTitle => 'आपकी लोकेशन साझा है';

  @override
  String emergencyTheySeeUntil(String time) {
    return 'वे इसे $time तक देख सकते हैं।';
  }

  @override
  String get emergencyStopSharing => 'साझा करना रोकें';

  @override
  String get emergencyShareStopped => 'साझा करना बंद हुआ';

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
  String emergencyByText(Object demo) {
    return 'उन्हें बताएँ कि आपने उन्हें चुना है। $demo';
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
  String get emergencyRely => 'हर SOS और आपातकालीन पहुँच में साझा होता है। इसे सही रखें।';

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
      'other': 'लोकेशन साझा',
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
      'sharing': 'अभी साझा है',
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
    return '$names के साथ साझा';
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
  String get emergencyShared => 'साझा हुआ';

  @override
  String get emergencyNobody => 'किसी ने नहीं';

  @override
  String get emergencyNoData => 'असल में कोई जानकारी साझा नहीं हुई।';

  @override
  String get emergencyMore => 'और';

  @override
  String get emergencyShareReport => 'रिपोर्ट साझा करें';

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
      'sharingStarted': 'साझा करना शुरू',
      'sharingStopped': 'साझा करना रुका',
      'sharingExpired': 'साझा करने का समय पूरा हुआ',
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
  String get emergencyKeepsTrying => 'कोशिश जारी है';

  @override
  String get familyTitle => 'परिवार';

  @override
  String get familySharedWithYou => 'आपसे साझा';

  @override
  String get familyNoRequest => 'कोई अनुरोध नहीं';

  @override
  String get familyConsentOver => 'सहमति खत्म';

  @override
  String familyLeft(String number, String unit) {
    return '$number $unit बाकी';
  }

  @override
  String familyUnitLeft(String unit) {
    return '$unit बाकी';
  }

  @override
  String familyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'दिन');
    return '$_temp0';
  }

  @override
  String familyHours(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'घंटे', one: 'घंटा');
    return '$_temp0';
  }

  @override
  String familyMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'मिनट');
    return '$_temp0';
  }

  @override
  String familyNamedYou(String name) {
    return '$name ने आपको नॉमिनी चुना है';
  }

  @override
  String familySayWouldGo(String name) {
    return '$name के रिकॉर्ड जाँचे हुए अस्पताल को जाएँगे, आपको कभी नहीं';
  }

  @override
  String familyOnlyIf(String name) {
    return 'सिर्फ़ तब, जब गंभीर आपातकाल में $name जवाब न दे सकें';
  }

  @override
  String get familyYouApprove => 'इलाज करने वाले अस्पताल को आप मंज़ूरी देते हैं';

  @override
  String get familyNeverSee => 'रिकॉर्ड आपको कभी नहीं मिलते या दिखते';

  @override
  String get familyYou => 'आप';

  @override
  String familySayShares(String name) {
    return '$name आपको अपने रिकॉर्ड सिर्फ़ देखने देते हैं';
  }

  @override
  String get familyLookOnly => 'सिर्फ़ देखने के लिए';

  @override
  String familyCanEnd(String name) {
    return '$name इसे कभी भी बंद कर सकते हैं';
  }

  @override
  String familyUntil(String day) {
    return '$day तक';
  }

  @override
  String familySayLeft(String number, String unit, String when) {
    return '$number $unit बाकी। $when को खत्म';
  }

  @override
  String get familyRecords => 'सेहत के रिकॉर्ड';

  @override
  String get familyMedicineList => 'दवाओं की सूची';

  @override
  String get familyMedicines => 'दवाएँ';

  @override
  String get familyDetails => 'पूरी जानकारी';

  @override
  String get familySharedBy => 'किसने साझा किया';

  @override
  String get familyIncludes => 'क्या शामिल है';

  @override
  String get familyStarted => 'शुरू';

  @override
  String get familyEnds => 'खत्म';

  @override
  String get familyEnded => 'खत्म हुई';

  @override
  String familyView(String name) {
    return '$name के रिकॉर्ड देखें';
  }

  @override
  String get familyBack => 'अपनी प्रोफ़ाइल पर लौटें';

  @override
  String get familyShareEnded => 'साझा करना खत्म हो गया';

  @override
  String get familyShareEndedWhy => 'अब आप ये रिकॉर्ड नहीं देख सकते।';

  @override
  String familyRecordsOf(String name) {
    return '$name के रिकॉर्ड';
  }

  @override
  String familyCopyUntil(String day) {
    return 'कॉपी, सिर्फ़ देखें, $day तक';
  }

  @override
  String get familyNothingYet => 'इसमें अभी कुछ नहीं';

  @override
  String familyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'डॉक्टर के नोट',
      'diagnosticReport': 'जाँच की रिपोर्ट',
      'prescription': 'पर्चे और दवाएँ',
      'dischargeSummary': 'डिस्चार्ज समरी',
      'immunization': 'टीके',
      'invoice': 'बिल',
      'wellness': 'माप',
      'healthDocument': 'दूसरे कागज़ात',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get familyConsent => 'आपातकालीन सहमति';

  @override
  String familyEndsItself(String when) {
    return 'अपने आप खत्म: $when';
  }

  @override
  String familySayGoesTo(String name, String hospital) {
    return '$name के रिकॉर्ड $hospital को जाते हैं, आपको नहीं';
  }

  @override
  String get familyNotYou => 'अस्पताल देखता है, आप नहीं';

  @override
  String familyAsNominee(String name) {
    return 'आपने $name के नॉमिनी के तौर पर मंज़ूरी दी';
  }

  @override
  String get familyConsentEnded => 'आपातकालीन सहमति खत्म हो गई';

  @override
  String familyConsentEndedWhy(String when) {
    return '$when तक थी। सिर्फ़ अस्पताल देख सकता था, आप कभी नहीं।';
  }

  @override
  String get familyChecked => 'जाँचा हुआ अस्पताल';

  @override
  String get familyNotChecked => 'अस्पताल जाँचा नहीं गया';

  @override
  String familyPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {'emergencyCare': 'आपातकालीन इलाज', 'other': '$purpose'});
    return '$_temp0';
  }

  @override
  String familyOpened(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n बार खोला गया',
      one: 'एक बार खोला गया',
      zero: 'अभी नहीं खोला गया',
    );
    return '$_temp0';
  }

  @override
  String get familyApproved => 'आपने क्या मंज़ूर किया';

  @override
  String get familyPatient => 'मरीज़';

  @override
  String get familyApprovedBy => 'किसने मंज़ूर किया';

  @override
  String get familyYouNominee => 'आपने, नॉमिनी के तौर पर';

  @override
  String get familyGoesTo => 'किसे मिलता है';

  @override
  String get familyAskedBy => 'किसने माँगा';

  @override
  String get familyFor => 'किसलिए';

  @override
  String familyFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'bloodGroup': 'ब्लड ग्रुप',
      'allergies': 'एलर्जी',
      'currentMedicines': 'अभी की दवाएँ',
      'activeConditions': 'बीमारियाँ',
      'emergencySummary': 'आपातकालीन सारांश',
      'other': '$fact',
    });
    return '$_temp0';
  }

  @override
  String get familyRecordsFrom => 'रिकॉर्ड कब के';

  @override
  String familyDates(String from, String to) {
    return '$from से $to';
  }

  @override
  String get familyOpenedName => 'कितनी बार खोला';

  @override
  String familyOpenedTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n बार', one: 'एक बार', zero: 'अभी नहीं');
    return '$_temp0, अस्पताल की गिनती';
  }

  @override
  String get familyLookAfterYou => 'ये आपका ध्यान रखते हैं';

  @override
  String get familyInvited => 'न्योता भेजा';

  @override
  String get familyAskSomeone => 'किसी से ध्यान रखने को कहें';

  @override
  String get familyAskNobody => 'अभी कोई नहीं';

  @override
  String get familyAskWhy => 'कोई अपना देख सकता है कि आपका दिन कैसा है।';

  @override
  String familyCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get familyAskFirst => 'पहले पूछें। शायद ली जा चुकी हो।';

  @override
  String familyNewsSince(String time) {
    return '$time से कोई खबर नहीं';
  }

  @override
  String familyAsOf(String time) {
    return '$time तक';
  }

  @override
  String familyMarkedAt(String time) {
    return '$time पर ली';
  }

  @override
  String get familyMarkMissing => 'निशान नहीं';

  @override
  String get familyADose => 'एक खुराक';

  @override
  String familyLeftOver(String amount) {
    return '$amount बची';
  }

  @override
  String get familyVideo => 'वीडियो मुलाकात';

  @override
  String get familyYouSee => 'आप देखते हैं';

  @override
  String get familyTheySeeYou => 'वे देखते हैं कि आपने कब देखा।';

  @override
  String familyLeave(String name) {
    return '$name का ध्यान रखना बंद करें';
  }

  @override
  String familyLeaveWhy(String name) {
    return '$name को बताया जाएगा, ताकि वे आप पर निर्भर न रहें।';
  }

  @override
  String familyGone(String name) {
    return 'अब आप $name का ध्यान नहीं रखते';
  }

  @override
  String get familyCareEnded => 'यह खत्म हो गया';

  @override
  String get familyCareEndedWhy => 'उन्होंने बंद किया, या समय पूरा हुआ।';

  @override
  String get familyNothingSent => 'उनके फ़ोन से अभी कुछ नहीं आया।';

  @override
  String get familyWho => 'कौन';

  @override
  String get familySomeoneElse => 'कोई और';

  @override
  String get familyWhatSee => 'वे क्या देखें';

  @override
  String get familyHowLong => 'कब तक';

  @override
  String familyLength(String length) {
    String _temp0 = intl.Intl.selectLogic(length, {
      'thirtyDays': '30 दिन',
      'sixMonths': '6 महीने',
      'oneYear': '1 साल',
      'other': '$length',
    });
    return '$_temp0';
  }

  @override
  String get familyName => 'नाम';

  @override
  String get familyPhone => 'मोबाइल नंबर';

  @override
  String get familyTheyAre => 'वे आपके';

  @override
  String get familyNameWrong => 'उनका नाम लिखें';

  @override
  String get familyPhoneWrong => 'यह नंबर जाँचें';

  @override
  String familyWillSee(String name, String items, String day) {
    return '$name देखेंगे: $items, $day तक।';
  }

  @override
  String familyPickItems(String name) {
    return 'चुनें कि $name क्या देख सकें।';
  }

  @override
  String get familyPickThem => 'चुनें कि वे क्या देख सकें।';

  @override
  String familyAsk(String name) {
    return '$name से कहें';
  }

  @override
  String get familyAskThem => 'उनसे कहें';

  @override
  String get familyAsking => 'भेज रहे हैं…';

  @override
  String familyAlready(String name) {
    return '$name पहले से ध्यान रखते हैं, या न्योता जा चुका है।';
  }

  @override
  String get familyOwnNumber => 'यह आपका अपना नंबर है';

  @override
  String familySendLink(String name) {
    return '$name को लिंक भेजें';
  }

  @override
  String get familySend => 'लिंक भेजें';

  @override
  String get familyOnlyTheirs => 'यह सिर्फ़ उनके फ़ोन नंबर से चलता है।';

  @override
  String familyLinkUntil(String day) {
    return '$day तक चलता है।';
  }

  @override
  String familyLinkText(String link) {
    return 'EaseMyDisease में मेरा ध्यान रखें: $link';
  }

  @override
  String get familyTakeBack => 'वापस लें';

  @override
  String familyLooksAfterYou(String name) {
    return '$name आपका ध्यान रखते हैं';
  }

  @override
  String familyLastLooked(String when) {
    return 'पिछली बार देखा: $when';
  }

  @override
  String get familyNeverLooked => 'अभी तक नहीं देखा';

  @override
  String familySeesNow(String name) {
    return '$name देखते हैं';
  }

  @override
  String familyAsTheySee(String name) {
    return 'देखें कि $name को क्या दिखता है';
  }

  @override
  String familyTheirPage(String name) {
    return '$name को अभी क्या दिखता है';
  }

  @override
  String get familyLastOne => 'कुछ न दिखाना हो, तो नीचे बंद करें।';

  @override
  String get familyStop => 'बंद करें';

  @override
  String familyStopAsk(String name) {
    return '$name को अभी रोकें?';
  }

  @override
  String get familyStopWhy => 'जो वे देख चुके हैं, वह उन्हें पता रहेगा।';

  @override
  String familyStopped(String name) {
    return '$name को अब कुछ नहीं दिखता';
  }

  @override
  String get familyLonger => 'समय बदलें';

  @override
  String familyInvite(String name) {
    return '$name चाहते हैं कि आप उनका ध्यान रखें';
  }

  @override
  String get familyYouWouldSee => 'आप देखेंगे';

  @override
  String get familyNotInName => 'आप उनके लिए बुक, ऑर्डर या भुगतान नहीं कर सकते।';

  @override
  String familyAccept(String name) {
    return '$name का ध्यान रखें';
  }

  @override
  String get familyDecline => 'नहीं, धन्यवाद';

  @override
  String familyDeclined(String name) {
    return '$name को बताया जाएगा कि आपने मना किया';
  }

  @override
  String get familyInviteOver => 'यह न्योता खत्म हो गया';

  @override
  String get familyInviteOverWhy => 'यह इस्तेमाल हो चुका, वापस लिया गया या पुराना है। नया माँगें।';

  @override
  String get familyInviteOther => 'यह किसी और नंबर के लिए है';

  @override
  String get familyInviteOtherWhy => 'उसी नंबर से साइन इन करें जिसके लिए यह भेजा गया।';

  @override
  String familySayAsk(String name) {
    return 'आप $name से ध्यान रखने को कहते हैं';
  }

  @override
  String familySayAsks(String name) {
    return '$name आपको अपना दिन दिखाते हैं';
  }

  @override
  String get familyAskTitle => 'मेरा ध्यान रखें';

  @override
  String familyCovers(String what) {
    return '$what उनके मानने से पहले कुछ नहीं दिखता।';
  }

  @override
  String get familyYouHelp => 'आप इनकी मदद करते हैं';

  @override
  String familyRecordsUntil(String day) {
    return 'रिकॉर्ड, $day तक';
  }

  @override
  String familyEmergencyLeft(String number, String unit) {
    return 'आपातकालीन सहमति, $number $unit बाकी';
  }

  @override
  String familyNomineeOf(String name) {
    return '$name के नॉमिनी';
  }

  @override
  String get familyChildAbha => 'आपके बच्चों का ABHA';

  @override
  String familyDayOf(String name) {
    return '$name का दिन';
  }

  @override
  String familyNowYours(String name) {
    return 'अब आप $name का ध्यान रखते हैं';
  }

  @override
  String get helpTitle => 'मदद';

  @override
  String get helpSearch => 'सारे जवाबों में खोजें';

  @override
  String helpTopicName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'medicines': 'दवाएँ',
      'records': 'रिकॉर्ड और ABHA',
      'visits': 'मुलाकात और भुगतान',
      'sos': 'SOS कैसे काम करता है',
      'other': 'खाता और गोपनीयता',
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
  String get helpReachUs => 'या हमसे बात करें';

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
  String get helpComplaint => 'शिकायत करें';

  @override
  String helpDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन', one: '1 दिन');
    return '$_temp0';
  }

  @override
  String helpSayComplaint(int n) {
    return 'शिकायत अधिकारी से शिकायत करें, $n दिनों में जवाब';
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
    return 'नमस्ते $name।';
  }

  @override
  String get helpHelloAny => 'नमस्ते।';

  @override
  String helpAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'sos': 'क्या यह SOS के बारे में है?',
      'records': 'क्या यह आपके रिकॉर्ड के बारे में है?',
      'visit': 'क्या यह आपकी मुलाकात के बारे में है?',
      'payment': 'क्या यह आपके भुगतान के बारे में है?',
      'order': 'क्या यह आपके ऑर्डर के बारे में है?',
      'recordAccess': 'क्या यह इस बारे में है कि आपके रिकॉर्ड किसने देखे?',
      'consentRequest': 'क्या यह सहमति के अनुरोध के बारे में है?',
      'other': 'क्या हुआ?',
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
      'recordAccess': 'किसी ने आपके रिकॉर्ड देखे',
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
  String get helpAsk => 'आपको किसमें मदद चाहिए?';

  @override
  String helpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n जवाब', one: '1 जवाब');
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
  String get homeNoAmount => 'खुराक दर्ज नहीं, डॉक्टर से पूछें';

  @override
  String get homeAddMedicine => 'दवा जोड़ें';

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
  String homeNewsLow(String medicine) {
    return '$medicine खत्म होने वाली है';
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
  String get homeWhoSaw => 'आपके रिकॉर्ड किसने देखे';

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
  String get homeHealth => 'आपकी सेहत';

  @override
  String homeDoseLateAt(String strength, String time) {
    return '$strength, देर, $time';
  }

  @override
  String homeLeft(String amount) {
    return '$amount बची';
  }

  @override
  String get homeBrief => 'सुबह की झलक';

  @override
  String homeEventVisitOn(String day) {
    return '$day की मुलाकात पक्की';
  }

  @override
  String get homePhotoOfRx => 'पर्चे की फ़ोटो';

  @override
  String get homeNoDosesToday => 'आज कोई खुराक नहीं';

  @override
  String get homeTodaysRx => 'आज का पर्चा';

  @override
  String get homeOpen => 'खोलें';

  @override
  String get homeNext => 'आगे';

  @override
  String get homeNotNow => 'अभी नहीं';

  @override
  String get homeStepContact => 'आपात संपर्क जोड़ें';

  @override
  String get homeStepContactWhy => 'SOS दबाने पर इन्हें बताया जाएगा';

  @override
  String get homeStepMedicalId => 'अपनी मेडिकल आईडी भरें';

  @override
  String get homeStepMedicalIdWhy => 'आपकी मदद करने वालों के लिए';

  @override
  String homeRxMedicines(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ', one: '1 दवा');
    return '$_temp0';
  }

  @override
  String get homeClinicCode => 'मेरे पास क्लिनिक का कोड है';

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
  String get insuranceMedicines => 'अस्पताल में भर्ती के बिना दवाएँ';

  @override
  String get insuranceCashless => 'यहाँ कैशलेस';

  @override
  String insuranceAll(int n) {
    return 'सभी $n';
  }

  @override
  String get insuranceShowCard => 'अपना कार्ड दिखाएँ';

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
  String get insuranceMedicinesPaid => 'भुगतान होता है';

  @override
  String get insuranceMedicinesNot => 'भुगतान नहीं होता';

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
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दवाएँ मँगाएँ', one: '1 दवा मँगाएँ');
    return '$_temp0';
  }

  @override
  String get medicinesPharmacy => 'दवा की दुकान';

  @override
  String medicinesWeek(int share) {
    return '7 दिन, $share% ली गईं';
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
    return '$n सेव';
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
  String get medicinesNoneLeft => 'खत्म हो गई';

  @override
  String get medicinesLow => 'कम बची है';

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
      'ml': 'रोज़ के mL',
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
    return '$time तक लगाए रखें';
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
  String medicinesAt(String amount) {
    return '$amount पर';
  }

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
  String get medicinesOrderOne => 'फिर से मँगाएँ';

  @override
  String medicinesDoseSaved(String left) {
    return 'खुराक दर्ज, $left';
  }

  @override
  String get medicinesDoseLast => 'खुराक दर्ज। यह आखिरी थी';

  @override
  String get medicinesDoseCount => 'खुराक दर्ज। अब गिनती ठीक करें';

  @override
  String get medicinesUndo => 'वापस लें';

  @override
  String get medicinesCorrect => 'गिनती ठीक करें';

  @override
  String get medicinesEdit => 'बदलें';

  @override
  String get medicinesFinish => 'दवा पूरी हो गई';

  @override
  String get medicinesAgain => 'फिर से लें';

  @override
  String get medicinesDelete => 'मिटाएँ';

  @override
  String medicinesMovedPast(String medicine) {
    return '$medicine पुरानी दवाओं में गई';
  }

  @override
  String medicinesMovedNow(String medicine, String silent) {
    String _temp0 = intl.Intl.selectLogic(silent, {
      'true': '$medicine फिर सूची में है। इसके रिमाइंडर बंद हैं',
      'other': '$medicine फिर आपकी सूची में है',
    });
    return '$_temp0';
  }

  @override
  String medicinesDeleteAsk(String medicine) {
    return '$medicine मिटाएँ?';
  }

  @override
  String get medicinesDeleteSub => 'सिर्फ़ बंद कर रहे हैं? तो “दवा पूरी हो गई” चुनें।';

  @override
  String get medicinesCountToo => 'गिनती और खुराकें मिटेंगी';

  @override
  String get medicinesRemindersToo => 'रिमाइंडर बंद होंगे';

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
  String get medicinesSave => 'सेव करें';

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
  String get medicinesAllReminders => 'सभी रिमाइंडर';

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
  String get medicinesSwitchedBack => 'अगला रिफ़िल लिखी हुई दवा का होगा';

  @override
  String get medicinesDetails => 'विवरण';

  @override
  String get medicinesIngredient => 'सॉल्ट';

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
    return '$medicine सेव हुई';
  }

  @override
  String medicinesClash(String allergy) {
    return 'आपको $allergy से एलर्जी है';
  }

  @override
  String get medicinesClashDo => 'पहले अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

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
  String get medicinesIngredientIf => 'सॉल्ट का नाम, अगर पता हो';

  @override
  String get medicinesIngredientEg => 'जैसे पैरासिटामोल';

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
  String get medicinesYou => 'आप';

  @override
  String medicinesSayWay(String who, String partner) {
    return 'आपकी सेहत की जानकारी $who को जाएगी। $partner। अभी कुछ साझा नहीं हुआ';
  }

  @override
  String medicinesShareWith(String who) {
    return '$who के साथ साझा करें?';
  }

  @override
  String medicinesPartner(String linked) {
    String _temp0 = intl.Intl.selectLogic(linked, {'true': 'मुफ़्त साथी ऐप, जुड़ा हुआ', 'other': 'मुफ़्त साथी ऐप'});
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
  String get medicinesTickFirst => 'पहले यहाँ टिक करें';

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
  String get medicinesOnWay => 'रास्ते में';

  @override
  String get medicinesTakenToday => 'आज ली';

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
  String get pharmacyUpload => 'पर्चा';

  @override
  String get pharmacySayUpload => 'पर्चा अपलोड करें';

  @override
  String get pharmacySearch => 'दवाएँ';

  @override
  String get pharmacySaySearch => 'दवाएँ, सब में खोजें';

  @override
  String get pharmacyNear => 'आपके पास';

  @override
  String get pharmacySayNear => 'आपके पास, दवा की दुकानें';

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
  String get pharmacyUseHere => 'अपनी जगह से देखें';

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
  String get pharmacyMore => 'और दवाएँ मँगाएँ';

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
  String get pharmacyLowest => 'सबसे कम';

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
      'byPerson': 'आपने इसे रद्द किया।',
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
  String get pharmacyCancel => 'यह ऑर्डर रद्द करें';

  @override
  String get pharmacyCancelAsk => 'यह ऑर्डर रद्द करें?';

  @override
  String get pharmacyCancelSub => 'यह मुफ़्त है। आपका पैसा वापस आएगा।';

  @override
  String get pharmacyCancelLate => 'यह दुकान से निकल चुका है। आप दरवाज़े पर मना कर सकते हैं।';

  @override
  String get pharmacyCancelKeep => 'रहने दें';

  @override
  String get privacyArtefactBack => 'वापस जाएँ';

  @override
  String get privacyArtefactLogged => 'हर बार देखना दर्ज';

  @override
  String get privacyArtefactStop => 'कभी भी रोकें';

  @override
  String get privacyArtefactSigned => 'हस्ताक्षरित';

  @override
  String get privacyArtefactUnsigned => 'अभी हस्ताक्षर नहीं';

  @override
  String get privacyArtefactDevelopers => 'डेवलपर के लिए';

  @override
  String get privacyArtefactRaw => 'मूल रिकॉर्ड';

  @override
  String get privacyArtefactFrom => 'FHIR R4, ABDM सहमति प्रबंधक से';

  @override
  String get privacyArtefactCopy => 'कॉपी करें';

  @override
  String get privacyArtefactDownload => 'डाउनलोड करें';

  @override
  String get privacyArtefactCopied => 'मूल रिकॉर्ड कॉपी हुआ';

  @override
  String get privacyArtefactNotCopied => 'कॉपी नहीं हुआ। टेक्स्ट चुनकर कॉपी करें';

  @override
  String get privacyArtefactVerify => 'इसे HIE-CM की सार्वजनिक कुंजी से जाँचें।';

  @override
  String get privacyArtefactNoSignature => 'बिना हस्ताक्षर। हस्ताक्षर आपकी मंज़ूरी पर जुड़ता है।';

  @override
  String privacyKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'परामर्श',
      'diagnosticReport': 'जाँच',
      'prescription': 'दवाएँ',
      'dischargeSummary': 'अस्पताल में भर्ती',
      'immunization': 'टीके',
      'invoice': 'बिल',
      'wellness': 'वेलनेस',
      'healthDocument': 'कागज़ात',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String privacyLeft(String unit, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n घंटे बाकी',
      one: '1 घंटा बाकी',
      zero: 'जल्द खत्म',
    );
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n दिन बाकी', one: '1 दिन बाकी');
    String _temp2 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n महीने बाकी', one: '1 महीना बाकी');
    String _temp3 = intl.Intl.selectLogic(unit, {'hour': '$_temp0', 'day': '$_temp1', 'other': '$_temp2'});
    return '$_temp3';
  }

  @override
  String privacyEnds(String day) {
    return '$day को खत्म';
  }

  @override
  String get privacyWhoSaw => 'किसने देखा';

  @override
  String get privacyRights => 'आपके डेटा अधिकार';

  @override
  String get privacyComplain => 'शिकायत करें';

  @override
  String get privacyNotNow => 'अभी नहीं';

  @override
  String get privacyTitle => 'गोपनीयता';

  @override
  String get privacyCanSee => 'आपके रिकॉर्ड देख सकते हैं';

  @override
  String privacySayViewer(String name, String left) {
    return '$name आपके कुछ रिकॉर्ड देख सकते हैं, $left';
  }

  @override
  String get privacyNobody => 'आपके रिकॉर्ड कोई नहीं खोल सकता';

  @override
  String get privacyYourData => 'आपका डेटा';

  @override
  String get privacyYourRights => 'आपके अधिकार';

  @override
  String get privacySayYourRights => 'आपके अधिकार: देखें, सुधारें, मिटाएँ, शिकायत करें';

  @override
  String get privacyExport => 'एक्सपोर्ट';

  @override
  String get privacySayExport => 'सारा डेटा एक्सपोर्ट करें, PDF और FHIR में';

  @override
  String get privacyStopAll => 'सारा साझा करना रोकें';

  @override
  String get privacyStopAllAsk => 'सारा साझा करना रोकें?';

  @override
  String get privacyStopAllStays => 'आपातकालीन पहुँच वैसी ही रहेगी, जैसी आपने रखी है।';

  @override
  String get privacyStopAllEnds => 'हर साझेदारी, सहमति और AI की पहुँच अभी खत्म';

  @override
  String get privacyStopAllSeen => 'जो देखा या सेव हुआ, वह रहेगा';

  @override
  String get privacyStopAllNext => 'अगली मुलाकात में फिर पूछा जा सकता है';

  @override
  String get privacyStopAllDo => 'सब रोकें';

  @override
  String get privacyStopAllDone => 'सभी साझेदारी और सहमति खत्म';

  @override
  String get privacyStopAllNone => 'कुछ भी साझा नहीं था';

  @override
  String get privacyReceipt => 'रसीद';

  @override
  String get privacyUnsure => 'जवाब नहीं आया। देखें, फिर दोबारा कोशिश करें';

  @override
  String privacyStopShareAsk(String name) {
    return '$name के साथ साझा करना रोकें?';
  }

  @override
  String privacyStopShareWhat(String kinds, String day) {
    return '$kinds। $day को खत्म।';
  }

  @override
  String get privacyStopShare => 'साझा करना रोकें';

  @override
  String privacyStopShareDone(String name) {
    return '$name अब इन्हें नहीं खोल सकते';
  }

  @override
  String get privacySettings => 'सेटिंग';

  @override
  String get privacyAssistants => 'AI असिस्टेंट';

  @override
  String privacyAssistantsOn(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n चालू', zero: 'कोई नहीं');
    return '$_temp0';
  }

  @override
  String privacySwitch(String which) {
    String _temp0 = intl.Intl.selectLogic(which, {
      'lock': 'चेहरे या उँगली का लॉक',
      'location': 'SOS में लोकेशन',
      'usage': 'इस्तेमाल का डेटा',
      'other': 'बिना नाम के शोध',
    });
    return '$_temp0';
  }

  @override
  String privacySwitchMeans(String which) {
    String _temp0 = intl.Intl.selectLogic(which, {
      'lock': 'ऐप खोलने के लिए ज़रूरी।',
      'location': 'सिर्फ़ चालू SOS में भेजी जाती है। इसके बिना खुद बताएँ कि आप कहाँ हैं।',
      'usage': 'गिनता है कि ऐप कैसे इस्तेमाल होता है। इसमें स्वास्थ्य डेटा कभी नहीं होता।',
      'other': 'आपकी पहचान के बिना रुझान। 24 महीने तक रखे जाते हैं, छोड़ने के 30 दिन में मिटाए जाते हैं।',
    });
    return '$_temp0';
  }

  @override
  String get privacyDetails => 'विवरण';

  @override
  String get privacyServers => 'रिपोर्ट यही फ़ोन पढ़ता है। साझा करना, एक्सपोर्ट और बैकअप हमारे सर्वर से होते हैं।';

  @override
  String get privacyResearchAsk => 'बिना नाम के शोध में शामिल हों?';

  @override
  String get privacyResearchSub => 'सिर्फ़ रुझान, आपकी पहचान हटाकर।';

  @override
  String get privacyResearchNames => 'नाम, संपर्क या कागज़ात नहीं';

  @override
  String get privacyResearchKept => '24 महीने तक रखा जाता है';

  @override
  String get privacyResearchGone => 'छोड़ने के 30 दिन में मिटाया जाता है';

  @override
  String get privacyResearchJoin => 'शामिल हों';

  @override
  String get privacySignOutOthers => 'दूसरे डिवाइस से साइन आउट करें';

  @override
  String get privacySignOutAsk => 'दूसरे डिवाइस से साइन आउट करें?';

  @override
  String get privacySignOutStays => 'यह फ़ोन साइन इन रहेगा।';

  @override
  String privacySignOutLast(String day) {
    return 'पिछली बार $day';
  }

  @override
  String get privacySignOutNone => 'कोई दूसरा डिवाइस साइन इन नहीं है';

  @override
  String get privacySignOutDo => 'साइन आउट';

  @override
  String get privacySignOutDone => 'दूसरे सभी डिवाइस से साइन आउट हो गया';

  @override
  String get privacyDelete => 'खाता हटाएँ';

  @override
  String get privacyDeleteAlso => 'आपके स्वास्थ्य डेटा का उपयोग भी खत्म होता है';

  @override
  String get privacyLogNone => 'आपके रिकॉर्ड अभी किसी ने नहीं खोले';

  @override
  String get privacyLogYou => 'आप';

  @override
  String get privacyLogExported => 'एक कॉपी एक्सपोर्ट की';

  @override
  String get privacyLogEmergency => 'आपातकालीन पहुँच';

  @override
  String privacyLogReported(String what) {
    return '$what, रिपोर्ट किया';
  }

  @override
  String get privacyLogUnknown => 'कोई अनजान दिखा? दबाकर रिपोर्ट करें।';

  @override
  String get privacyLogManage => 'सहमतियाँ देखें';

  @override
  String get privacyLogAllowedBy => 'किससे अनुमति';

  @override
  String privacyLogBasis(String basis) {
    String _temp0 = intl.Intl.selectLogic(basis, {
      'consent': 'आपकी सहमति',
      'emergency': 'आपातकालीन पहुँच',
      'other': 'आप',
    });
    return '$_temp0';
  }

  @override
  String get privacyLogAccessNow => 'पहुँच';

  @override
  String privacyLogEndedOn(String day) {
    return '$day को खत्म';
  }

  @override
  String get privacyLogEndedEarly => 'पहले ही खत्म';

  @override
  String get privacyLogGlass => 'इसे Break the Glass भी कहते हैं। ';

  @override
  String get privacyLogReportWhy => 'इन्हें नहीं जानते? रिपोर्ट करें, हम जाँच करेंगे।';

  @override
  String privacyLogReportedOn(String day) {
    return 'आपने $day को रिपोर्ट किया। हम जाँच कर रहे हैं।';
  }

  @override
  String get privacyLogStillOpen => 'रिपोर्ट करने से उनकी पहुँच खत्म नहीं होती।';

  @override
  String get privacyLogNotYou => 'यह आप नहीं थे? हमें बताएँ।';

  @override
  String get privacyLogReport => 'रिपोर्ट करें';

  @override
  String get privacyLogReportDone => 'रिपोर्ट हो गया। हम जाँच करेंगे';

  @override
  String get privacyLogAccess => 'उनकी पहुँच देखें';

  @override
  String get privacyLogWrite => 'हमें लिखें';

  @override
  String get privacyRules => 'कानून और नियम';

  @override
  String get privacyRulesNot => 'हम इस सूची के अनुसार बनाते हैं, यह सर्टिफ़िकेट नहीं';

  @override
  String privacyRuleTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'privacy': 'गोपनीयता',
      'records': 'रिकॉर्ड',
      'care': 'इलाज',
      'other': 'सुरक्षा',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleName(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'DPDP अधिनियम 2023',
      'abdm': 'ABDM',
      'fhir': 'HL7 FHIR R4',
      'telemedicine': 'टेलीमेडिसिन',
      'pharmacy': 'फ़ार्मेसी के नियम',
      'consumer': 'उपभोक्ता नियम',
      'nhcx': 'NHCX',
      'cert': 'IT अधिनियम और CERT-In',
      'other': 'WCAG 2.1 AA',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleFull(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'डिजिटल व्यक्तिगत डेटा संरक्षण अधिनियम',
      'abdm': 'आयुष्मान भारत डिजिटल मिशन',
      'fhir': 'Fast Healthcare Interoperability Resources',
      'telemedicine': 'टेलीमेडिसिन प्रैक्टिस गाइडलाइंस, भारत',
      'pharmacy': 'औषधि और प्रसाधन सामग्री अधिनियम, शेड्यूल H और H1',
      'consumer': 'उपभोक्ता संरक्षण (ई-कॉमर्स) नियम, 2020',
      'nhcx': 'नेशनल हेल्थ क्लेम्स एक्सचेंज',
      'cert': 'सूचना प्रौद्योगिकी अधिनियम, 2000, और CERT-In निर्देश, 2022',
      'other': 'वेब कंटेंट एक्सेसिबिलिटी गाइडलाइंस, और भारत का IS 17802',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleSay(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'भारत',
      'abdm': 'भारत का रिकॉर्ड नेटवर्क',
      'fhir': 'साझा फ़ाइल फ़ॉर्मेट',
      'telemedicine': 'ऑनलाइन परामर्श',
      'pharmacy': 'दवाओं की बिक्री',
      'consumer': 'कीमत और रिफ़ंड',
      'nhcx': 'बीमा क्लेम',
      'cert': 'साइबर हमले',
      'other': 'सबके इस्तेमाल लायक',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleWhat(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'भारत का डेटा सुरक्षा कानून।',
      'abdm': 'यह आपके रिकॉर्ड एक ABHA नंबर से जोड़ता है। वे सिर्फ़ आपकी सहमति से साझा होते हैं।',
      'fhir': 'स्वास्थ्य रिकॉर्ड का साझा फ़ॉर्मेट। ABDM भी यही इस्तेमाल करता है।',
      'telemedicine': 'ऑनलाइन डॉक्टर को दिखाने के भारत के नियम।',
      'pharmacy': 'दवाएँ कौन बेच सकता है, और किनके लिए पर्चा चाहिए।',
      'consumer': 'ऑनलाइन बेचने वालों के लिए भारत के नियम।',
      'nhcx': 'बीमा कंपनियों को क्लेम भेजने का भारत का साझा सिस्टम।',
      'cert': 'डिजिटल डेटा सुरक्षित रखने का भारत का कानून।',
      'other': 'ऐप, जिन्हें विकलांग लोग भी इस्तेमाल कर सकें।',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleAsks(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'पहले सीधी भाषा में सूचना\nसहमति वापस लेना उतना ही आसान\nदेखने, सुधारने और मिटाने के तरीके\nआपका चुना हुआ नॉमिनी\nडेटा लीक की खबर आपको और डेटा संरक्षण बोर्ड को\n18 से कम उम्र में माता-पिता की जाँची हुई सहमति',
      'abdm': 'ABHA बनाना, जोड़ना और जाँचना\nहर रिकॉर्ड अपनी मुलाकात से जुड़ा\nरिकॉर्ड सिर्फ़ सहमति से लाना',
      'fhir': 'रिकॉर्ड, जिन्हें दूसरे सिस्टम पढ़ सकें\nकॉपी, जिसे आप कहीं और ले जा सकें',
      'telemedicine': 'पंजीकृत डॉक्टर, नाम, डिग्री और नंबर के साथ\nपहले आपकी उम्र और पहचान की जाँच\nरिकॉर्डिंग से पहले आपकी सहमति\nशेड्यूल X या नशीली दवाएँ नहीं\nसलाह डॉक्टर से, AI से कभी नहीं',
      'pharmacy': 'बिक्री सिर्फ़ लाइसेंस वाली फ़ार्मेसी से\nहर ऑर्डर पर फ़ार्मासिस्ट की जाँच\nशेड्यूल H और H1 के लिए पर्चा\nजेनेरिक सिर्फ़ लाइसेंस वाले निर्माता से',
      'consumer': 'भुगतान से पहले टैक्स सहित पूरी कीमत\nबेचने वाले का नाम और रिफ़ंड की शर्तें\n48 घंटे में शिकायत की पुष्टि\nएक महीने में शिकायत का हल',
      'nhcx': 'क्लेम एक ही मानक रूप में\nबिना कागज़ कैशलेस मंज़ूरी\nक्लेम की स्थिति बीमा कंपनी से',
      'cert': 'हमले की रिपोर्ट 6 घंटे में\nलॉग 180 दिन तक भारत में\nहर साल बाहर से सुरक्षा ऑडिट',
      'other': 'हर शब्द पढ़ने लायक साफ़ रंग\nस्क्रीन रीडर के बोलने के लिए नाम\nअक्षर बड़े हों, फिर भी समाएँ',
    });
    return '$_temp0';
  }

  @override
  String privacyRuleDo(String rule) {
    String _temp0 = intl.Intl.selectLogic(rule, {
      'dpdp': 'अपने डेटा अधिकार देखें',
      'abdm': 'ABHA खोलें',
      'fhir': 'अपना डेटा एक्सपोर्ट करें',
      'telemedicine': 'डॉक्टर खोजें',
      'pharmacy': 'फ़ार्मेसी खोलें',
      'consumer': 'शिकायत करें',
      'other': 'अपने क्लेम देखें',
    });
    return '$_temp0';
  }

  @override
  String get privacyRuleAsksFor => 'यह क्या माँगता है';

  @override
  String get privacyRuleNoProof => 'यह सर्टिफ़िकेट नहीं है।';

  @override
  String get privacyRuleConsent => 'सहमति का रिकॉर्ड देखें';

  @override
  String get privacyYouCan => 'आप क्या कर सकते हैं';

  @override
  String get privacyNoticeTitle => 'गोपनीयता और शर्तें';

  @override
  String get privacyNoticeWhich => 'कौन सा पाठ';

  @override
  String get privacyNoticeTerms => 'शर्तें';

  @override
  String get privacyNoticeNever => 'कभी बेचा नहीं जाता। कोई विज्ञापन नहीं।';

  @override
  String privacyNoticePart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'what': 'हम क्या लेते हैं',
      'who': 'यह किसे मिलता है',
      'other': 'हम इसे कब तक रखते हैं',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeWord(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'पहचान',
      'health': 'स्वास्थ्य',
      'abha': 'ABHA',
      'visits': 'परामर्श',
      'orders': 'ऑर्डर',
      'payments': 'भुगतान',
      'location': 'लोकेशन',
      'other': 'डिवाइस',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeName(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'पहचान और संपर्क',
      'health': 'स्वास्थ्य रिकॉर्ड',
      'abha': 'ABHA विवरण',
      'visits': 'परामर्श',
      'orders': 'दवा ऑर्डर',
      'payments': 'भुगतान और बीमा',
      'location': 'लोकेशन',
      'other': 'डिवाइस और सुरक्षा लॉग',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeWhy(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'खाता बनाने और आपसे संपर्क के लिए',
      'health': 'संभालकर रखने और सिर्फ़ आपके चुने लोगों को दिखाने के लिए',
      'abha': 'सहमति से ABDM पर रिकॉर्ड लाने के लिए',
      'visits': 'ऑनलाइन परामर्श के लिए। रिकॉर्डिंग अलग सहमति से।',
      'orders': 'आपकी चुनी फ़ार्मेसी के साथ साझा',
      'payments': 'भुगतान लेने और क्लेम भेजने के लिए',
      'location': 'केवल SOS या पास की खोज में',
      'other': 'खाते की सुरक्षा के लिए। 1 वर्ष तक।',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeItems(String data) {
    String _temp0 = intl.Intl.selectLogic(data, {
      'identity': 'नाम, जन्म तिथि, लिंग, मोबाइल, ईमेल, पता',
      'health': 'रिपोर्ट, पर्चे, एलर्जी और बीमारियाँ, जो आप जोड़ें। माप सिर्फ़ तब, जब आप साझा करें।',
      'abha': 'ABHA नंबर और पता, जुड़े अस्पताल और लैब, सहमति रिकॉर्ड',
      'visits': 'बुकिंग, चैट, परामर्श नोट, ई-पर्चे',
      'orders': 'पर्चे, दवाएँ, डिलीवरी पता',
      'payments': 'भुगतान संदर्भ, कार्ड या UPI पिन कभी नहीं। पॉलिसी, क्लेम।',
      'location': 'SOS के दौरान या पास की खोज में आपकी जगह',
      'other': 'डिवाइस मॉडल, ऐप संस्करण, IP पता, एक्सेस लॉग',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeTo(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'care': 'डॉक्टर, फ़ार्मेसी, बीमा कंपनी',
      'abdm': 'अस्पताल और लैब',
      'contacts': 'आपातकालीन संपर्क',
      'assistants': 'AI असिस्टेंट',
      'other': 'प्रोसेसर',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeToWhen(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'care': 'केवल उतना जितना ज़रूरी',
      'abdm': 'केवल आपकी ABDM सहमति पर',
      'contacts': 'आपके शुरू किए SOS में',
      'assistants': 'सिर्फ़ जो आप चुनें, 7 दिन तक',
      'other': 'क्लाउड, ईमेल और भुगतान, हमारे लिए',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeKept(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'vault': 'आपके रिकॉर्ड',
      'visits': 'परामर्श',
      'invoices': 'बिल',
      'other': 'सुरक्षा लॉग',
    });
    return '$_temp0';
  }

  @override
  String privacyNoticeKeptFor(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {
      'vault': 'जब तक आप न हटाएँ',
      'visits': '3 वर्ष',
      'invoices': 'कर कानून अनुसार',
      'other': '1 वर्ष',
    });
    return '$_temp0';
  }

  @override
  String get privacyNoticeChoices => 'आपके विकल्प';

  @override
  String get privacyNoticeWithdraw => 'सहमति वापस लें';

  @override
  String get privacyNoticeAgain => 'नए उपयोग से पहले हम दोबारा पूछते हैं।';

  @override
  String privacyNoticeVersion(String version) {
    return 'सूचना $version, DPDP अधिनियम, 2023';
  }

  @override
  String privacyNoticeSayVersion(String version) {
    return 'पूरी सूचना पढ़ें, संस्करण $version, DPDP अधिनियम, 2023';
  }

  @override
  String get privacyTermsNoSos => 'यह आपातकालीन सेवा नहीं है';

  @override
  String privacyTermsName(String term) {
    String _temp0 = intl.Intl.selectLogic(term, {
      'doctors': 'डॉक्टर स्वतंत्र हैं',
      'pharmacies': 'लाइसेंसधारी फ़ार्मेसी से बिक्री',
      'diagnosis': 'ऐप बीमारी की पहचान नहीं करता',
      'fees': 'शुल्क भुगतान से पहले दिखता है',
      'other': '18 या अधिक',
    });
    return '$_temp0';
  }

  @override
  String privacyTermsSay(String term) {
    String _temp0 = intl.Intl.selectLogic(term, {
      'doctors': 'पंजीकृत चिकित्सक। ऑनलाइन परामर्श शारीरिक जाँच का विकल्प नहीं।',
      'pharmacies': 'कुछ दवाओं के लिए पर्चा ज़रूरी।',
      'diagnosis': 'किसी मान पर कुछ करने से पहले डॉक्टर से पूछें।',
      'fees': 'शुल्क और रिफ़ंड दोनों भुगतान से पहले दिखते हैं।',
      'other': 'बच्चे का खाता माता-पिता या अभिभावक संभालते हैं।',
    });
    return '$_temp0';
  }

  @override
  String get privacyTermsLaw => 'भारत के कानूनों के अधीन';

  @override
  String get privacyTermsFull => 'पूरी शर्तें पढ़ें';

  @override
  String get privacyRightsFree => 'मुफ़्त। इसका आपके इलाज पर कभी असर नहीं पड़ता।';

  @override
  String get privacyRightsComing => 'इस दिन तक आएगा';

  @override
  String get privacyRightsReady => 'तैयार';

  @override
  String privacyRequestKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'summary': 'डेटा का सार',
      'download': 'डेटा एक्सपोर्ट',
      'other': 'सुधार',
    });
    return '$_temp0';
  }

  @override
  String privacyRequestRef(String reference) {
    return 'संदर्भ $reference';
  }

  @override
  String privacyRequestSay(String kind, String day, String reference) {
    return '$kind, $day तक, संदर्भ $reference';
  }

  @override
  String get privacyRequestFiles => 'खोलने के लिए फ़ाइल दबाएँ।';

  @override
  String get privacyRequestAnswered => 'जवाब दिया गया';

  @override
  String get privacySee => 'देखें';

  @override
  String get privacySeeWhat => 'आपका डेटा';

  @override
  String get privacySaySee => 'अपना डेटा देखें: हमारे पास क्या है और किसे मिलता है';

  @override
  String get privacyDownload => 'डाउनलोड';

  @override
  String get privacyDownloadIn => '2 दिन में';

  @override
  String get privacySayDownload => 'अपना डेटा डाउनलोड करें, 2 दिन में, PDF और FHIR R4';

  @override
  String get privacyCorrect => 'सुधारें';

  @override
  String get privacyCorrectWhat => 'आपका विवरण';

  @override
  String get privacyWithdraw => 'वापस लें';

  @override
  String get privacyWithdrawWhat => 'एक सहमति';

  @override
  String get privacyNominee => 'नॉमिनी';

  @override
  String get privacyNomineeNone => 'नहीं चुना';

  @override
  String privacySayNominee(String name) {
    return 'नॉमिनी: $name। सिर्फ़ आपकी मृत्यु या असमर्थता पर';
  }

  @override
  String get privacyErase => 'मिटाएँ';

  @override
  String get privacyEraseWhat => 'हमेशा के लिए';

  @override
  String get privacySayErase => 'अपना डेटा हमेशा के लिए मिटाएँ। आपका खाता बंद होगा';

  @override
  String get privacyNotice => 'गोपनीयता सूचना';

  @override
  String privacyAnswerIn(int n) {
    return '$n दिनों में जवाब';
  }

  @override
  String get privacyHeldTitle => 'आपके बारे में हमारे पास क्या है';

  @override
  String get privacyHeldRecords => 'रिकॉर्ड';

  @override
  String get privacyHeldMedicines => 'दवाएँ';

  @override
  String get privacyHeldConsents => 'ABHA सहमति';

  @override
  String get privacyHeldProfile => 'प्रोफ़ाइल';

  @override
  String privacyHeldFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'name': 'नाम',
      'birthDate': 'जन्म तिथि',
      'sex': 'लिंग',
      'mobile': 'मोबाइल',
      'email': 'ईमेल',
      'other': 'पता',
    });
    return '$_temp0';
  }

  @override
  String privacyHeldAbha(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n अस्पताल और लैब जुड़े',
      one: '1 अस्पताल या लैब जुड़ा',
    );
    return '$_temp0';
  }

  @override
  String get privacyHeldNoAbha => 'नहीं जुड़ा';

  @override
  String get privacyHeldShared => 'किसके साथ साझा';

  @override
  String get privacyHeldNobody => 'अभी कोई नहीं';

  @override
  String get privacyHeldProcessors => 'प्रोसेसर';

  @override
  String get privacyHeldPhone => 'माप और खुराक इसी फ़ोन पर रहते हैं, जब तक आप साझा न करें।';

  @override
  String get privacyHeldCopy => 'मुझे पूरी कॉपी भेजें';

  @override
  String get privacyNomineeTitle => 'नॉमिनी चुनें';

  @override
  String get privacyNomineeWhat => 'आपकी मृत्यु या असमर्थता पर आपके डेटा अधिकार इस्तेमाल करते हैं। कभी भी बदलें।';

  @override
  String get privacyNomineeNever => 'अभी आपके रिकॉर्ड नहीं देख सकते।';

  @override
  String privacyNomineeChoose(String name) {
    return '$name को चुनें';
  }

  @override
  String get privacyNomineePick => 'अपना एक संपर्क चुनें';

  @override
  String privacyNomineeIs(String name) {
    return '$name आपके नॉमिनी हैं';
  }

  @override
  String privacyNomineeSet(String name) {
    return '$name अब आपके नॉमिनी हैं';
  }

  @override
  String get privacyNomineeRemove => 'नॉमिनी हटाएँ';

  @override
  String get privacyNomineeRemoved => 'नॉमिनी हटाया गया';

  @override
  String get privacyNomineeNoContacts => 'पहले एक आपातकालीन संपर्क जोड़ें';

  @override
  String get privacyNomineeAdd => 'संपर्क जोड़ें';

  @override
  String privacyRelation(String relation) {
    String _temp0 = intl.Intl.selectLogic(relation, {
      'spouse': 'पति या पत्नी',
      'parent': 'माता या पिता',
      'sibling': 'भाई या बहन',
      'child': 'बच्चा',
      'friend': 'दोस्त',
      'doctor': 'डॉक्टर',
      'other': 'पड़ोसी',
    });
    return '$_temp0';
  }

  @override
  String get privacyCorrectTitle => 'अपना डेटा सुधारें';

  @override
  String get privacyCorrectNow => 'नाम, फ़ोन, पता';

  @override
  String get privacyCorrectAtOnce => 'खुद बदलें';

  @override
  String get privacyCorrectElse => 'कुछ और, जैसे कोई रिकॉर्ड';

  @override
  String get privacyCorrectHint => 'क्या गलत है, और सही क्या है?';

  @override
  String get privacyCorrectMissing => 'लिखें कि क्या गलत है';

  @override
  String get privacyTooLong => '2,000 अक्षर तक';

  @override
  String get privacyCorrectSend => 'सुधारने को कहें';

  @override
  String privacyCorrectSent(String day) {
    return 'भेज दिया। $day तक जवाब';
  }

  @override
  String get privacySending => 'भेज रहे हैं…';

  @override
  String get privacyComplainYou => 'आप';

  @override
  String get privacyOfficer => 'शिकायत अधिकारी';

  @override
  String get privacyOfficerNone => 'जोड़ा जाना है';

  @override
  String privacySayOfficer(String name) {
    return 'आप भारत में हमारे शिकायत अधिकारी को लिखते हैं: $name';
  }

  @override
  String get privacyComplainFirst => 'पहले हमें लिखें';

  @override
  String get privacyComplainCare => 'इसका आपके इलाज पर कभी असर नहीं पड़ता।';

  @override
  String get privacyLatest => 'ज़्यादा से ज़्यादा';

  @override
  String get privacyLatestHours => 'घंटे';

  @override
  String get privacyLatestDays => 'दिन';

  @override
  String privacyLatestWhat(String what) {
    String _temp0 = intl.Intl.selectLogic(what, {'confirmed': 'पुष्टि', 'resolved': 'हल', 'other': 'डेटा अनुरोध'});
    return '$_temp0';
  }

  @override
  String privacySayLatest(String what, int n, String unit) {
    return '$what, $n $unit में';
  }

  @override
  String get privacyComplaints => 'आपकी शिकायतें';

  @override
  String privacyComplaintState(String state, String day) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'sent': 'भेजी गई, पुष्टि बाकी',
      'confirmed': 'पुष्टि हुई, $day तक जवाब',
      'other': 'जवाब मिल गया',
    });
    return '$_temp0';
  }

  @override
  String get privacyNotResolved => 'हल नहीं हुआ?';

  @override
  String privacyBody(String body) {
    String _temp0 = intl.Intl.selectLogic(body, {
      'board': 'डेटा संरक्षण बोर्ड',
      'abdm': 'ABDM शिकायत पोर्टल',
      'council': 'राज्य मेडिकल काउंसिल या NMC',
      'drugs': 'राज्य औषधि नियंत्रण',
      'insurance': 'IRDAI बीमा भरोसा',
      'other': 'राष्ट्रीय उपभोक्ता हेल्पलाइन',
    });
    return '$_temp0';
  }

  @override
  String privacyBodyFor(String body) {
    String _temp0 = intl.Intl.selectLogic(body, {
      'board': 'आपके डेटा का उपयोग',
      'abdm': 'ABHA और सहमति',
      'council': 'डॉक्टर',
      'drugs': 'फ़ार्मेसी या दवा',
      'insurance': 'बीमा क्लेम',
      'other': 'ऑर्डर और रिफ़ंड',
    });
    return '$_temp0';
  }

  @override
  String privacyCallNumber(String number) {
    return '$number पर कॉल करें';
  }

  @override
  String get privacyOfficerAlso => 'शिकायत अधिकारी डेटा सुरक्षा के लिए भी जवाबदेह हैं।';

  @override
  String get privacyComplainWrite => 'अपनी शिकायत लिखें';

  @override
  String get privacyComplainSignIn => 'लिखने के लिए साइन इन करें';

  @override
  String get privacyOfficerReach => 'शिकायत अधिकारी से कैसे मिलें';

  @override
  String get privacyOfficerName => 'नाम';

  @override
  String get privacyOfficerEmail => 'ईमेल';

  @override
  String get privacyOfficerPhone => 'फ़ोन';

  @override
  String get privacyOfficerAddress => 'पता';

  @override
  String get privacyOfficerWrite => 'ईमेल लिखें';

  @override
  String get privacyOfficerCall => 'कॉल करें';

  @override
  String get privacyOfficerMissing => 'अभी कोई तय नहीं है। ऐप में की गई शिकायत फिर भी मान्य है।';

  @override
  String get privacyComplainAbout => 'यह किस बारे में है?';

  @override
  String privacyComplainTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'dataUse': 'आपका डेटा',
      'abha': 'ABHA',
      'doctor': 'डॉक्टर',
      'pharmacy': 'फ़ार्मेसी',
      'insuranceClaim': 'बीमा',
      'payment': 'भुगतान',
      'other': 'कुछ और',
    });
    return '$_temp0';
  }

  @override
  String get privacyComplainTopicMissing => 'चुनें कि यह किस बारे में है';

  @override
  String get privacyComplainText => 'क्या हुआ?';

  @override
  String get privacyComplainTextMissing => 'लिखें कि क्या हुआ';

  @override
  String get privacyComplainAddFile => 'फ़ाइल जोड़ें';

  @override
  String get privacyComplainSend => 'शिकायत भेजें';

  @override
  String privacyComplainSent(String reference) {
    return 'भेज दी गई। संदर्भ $reference';
  }

  @override
  String privacyComplaintSent(String reference, String day) {
    return '$reference, $day को भेजी';
  }

  @override
  String privacyComplaintConfirmBy(String day) {
    return '$day तक पुष्टि';
  }

  @override
  String get privacyComplaintAnswer => 'हमारा जवाब';

  @override
  String get privacyComplaintNext => 'अगर हम हल न करें';

  @override
  String privacyAiFrom(String kinds) {
    return '$kinds';
  }

  @override
  String get privacyAiYours => 'आपका असिस्टेंट';

  @override
  String privacyAiMany(int n) {
    return '$n असिस्टेंट';
  }

  @override
  String get privacyAiNobody => 'कोई नहीं';

  @override
  String get privacyAiRecord => 'आपके रिकॉर्ड';

  @override
  String privacyAiCanRead(String who, String kinds) {
    return '$who पढ़ सकता है: $kinds';
  }

  @override
  String get privacyAiNone => 'कोई असिस्टेंट नहीं पढ़ सकता';

  @override
  String privacyAiManyRead(int n) {
    return '$n पढ़ सकते हैं';
  }

  @override
  String get privacyAiOnlyReads => 'सिर्फ़ पढ़ता है';

  @override
  String get privacyAiEndsItself => 'अपने आप खत्म';

  @override
  String get privacyAiSevenDays => '7 दिन बाद खत्म';

  @override
  String privacyAiLastRead(String when) {
    return '$when को पढ़ा';
  }

  @override
  String get privacyAiNotRead => 'अभी कुछ नहीं पढ़ा';

  @override
  String get privacyAiNotBack => 'जो इसने पढ़ लिया, वह वापस नहीं लिया जा सकता';

  @override
  String get privacyAiConnect => 'असिस्टेंट जोड़ें';

  @override
  String get privacyAiWaiting => 'आपके वहाँ साइन इन करने का इंतज़ार';

  @override
  String get privacyAiWaitingNothing => 'यह अभी कुछ नहीं पढ़ सकता।';

  @override
  String get privacyAiOpenAgain => 'पेज फिर खोलें';

  @override
  String get privacyAiRead => 'पढ़ सकता है';

  @override
  String get privacyAiCannot => 'नहीं कर सकता';

  @override
  String get privacyAiCannotWhat => 'साइन, भुगतान, साझा या हटाना';

  @override
  String get privacyAiLast => 'पिछली बार पढ़ा';

  @override
  String get privacyAiNothing => 'अभी कुछ नहीं';

  @override
  String get privacyAiEnds => 'खत्म';

  @override
  String get privacyAiReads => 'इसने क्या पढ़ा';

  @override
  String get privacyAiAllReads => 'आपके रिकॉर्ड किसने देखे';

  @override
  String get privacyAiNotChecked => 'हमने इसे नहीं जाँचा। यह डॉक्टर नहीं है।';

  @override
  String get privacyAiStop => 'पहुँच रोकें';

  @override
  String get privacyAiStopped => 'रोक दिया। अब यह नहीं पढ़ सकता';

  @override
  String get privacyAiGone => 'यह पहले ही खत्म हो चुका था';

  @override
  String get privacyAiPick => 'यह क्या पढ़ सकता है?';

  @override
  String get privacyAiPickPapers => 'कागज़ात में एलर्जी और मानसिक स्वास्थ्य के नोट भी हैं।';

  @override
  String get privacyAiPickFirst => 'कम से कम एक चुनें';

  @override
  String get privacyAiGoOn => 'सहमत, असिस्टेंट चुनें';

  @override
  String get privacyAiOpens => 'एक पेज खुलेगा। वहाँ आप साइन इन करेंगे।';

  @override
  String get privacyAiAdults => 'सिर्फ़ वयस्कों के लिए';

  @override
  String get privacyAiAdultsWhy => '18 से कम उम्र में असिस्टेंट नहीं जोड़ सकते।';

  @override
  String get privacyAiBorn => 'पहले अपनी जन्म तिथि जोड़ें';

  @override
  String get privacyAiBornWhy => 'असिस्टेंट सिर्फ़ वयस्कों के लिए हैं।';

  @override
  String get privacyAiBornAdd => 'आपका विवरण';

  @override
  String get privacyManage => 'संभालें';

  @override
  String get privacySayManage => 'कौन आपके रिकॉर्ड देखे, यह संभालें';

  @override
  String get privacyAiEvery => 'हर बार जब पढ़ा';

  @override
  String privacyAiReadToday(String time) {
    return 'आज $time पर पढ़ा';
  }

  @override
  String get profileLanguage => 'भाषा';

  @override
  String get profileLanguageBoth => 'English या हिन्दी';

  @override
  String get profileLanguageSet => 'ऐप अब हिन्दी में है';

  @override
  String get profileLanguageHere => 'सिर्फ़ इस फ़ोन पर बदली';

  @override
  String get profileTitle => 'आप';

  @override
  String profileSayEdit(String name, String end) {
    return '$name, नंबर के आखिरी अंक $end। अपनी जानकारी बदलें';
  }

  @override
  String get profileMedicalId => 'मेडिकल आईडी';

  @override
  String get profileIncomplete => 'अधूरी';

  @override
  String get profileAbha => 'ABHA';

  @override
  String get profileNotLinked => 'नहीं जुड़ा';

  @override
  String profileSayAbha(String end) {
    return 'ABHA, नंबर के आखिरी अंक $end';
  }

  @override
  String get profileContacts => 'संपर्क';

  @override
  String profileContactsOf(int n) {
    return 'संपर्क, $n';
  }

  @override
  String profileSayContacts(int n) {
    return 'आपातकालीन संपर्क, $n सेव';
  }

  @override
  String get profileNoneYet => 'अभी नहीं';

  @override
  String get profileInsurance => 'बीमा';

  @override
  String profileSayInsurance(String insurer) {
    return 'बीमा, $insurer';
  }

  @override
  String get profileMainDoctor => 'मेरे डॉक्टर';

  @override
  String profileSayMainDoctor(Object name) {
    return 'मेरे डॉक्टर, $name';
  }

  @override
  String get profileNotChosen => 'नहीं चुना';

  @override
  String get profileFamily => 'परिवार';

  @override
  String get profileSayFamily => 'परिवार और साझा रिकॉर्ड';

  @override
  String get profileSettings => 'सेटिंग';

  @override
  String get profilePrivacy => 'गोपनीयता';

  @override
  String get profileNotifications => 'सूचनाएँ';

  @override
  String get profileReminders => 'रिमाइंडर';

  @override
  String get profileDevices => 'डिवाइस';

  @override
  String get profileSayDevices => 'डिवाइस, माप कहाँ से आती है';

  @override
  String get profileThisPhone => 'यह फ़ोन';

  @override
  String get profileSayThisPhone => 'यह फ़ोन, इस पर क्या चलता है';

  @override
  String get profileLanguageName => 'हिन्दी';

  @override
  String get profileHelp => 'मदद';

  @override
  String get profileLaws => 'कानून';

  @override
  String get profileSayLaws => 'कानून और नियम जिनका हम ध्यान रखते हैं';

  @override
  String get profileSignOut => 'साइन आउट';

  @override
  String get profileSignOutAsk => 'साइन आउट करें?';

  @override
  String get profileSignOutSub => 'जो सिर्फ़ इस फ़ोन पर है, वह मिट जाएगा:';

  @override
  String get profileSignOutReadings => 'माप';

  @override
  String get profileSignOutDoses => 'ली हुई खुराकें';

  @override
  String get profileStay => 'साइन इन रहें';

  @override
  String get profileSignedOut => 'आप साइन आउट हो गए';

  @override
  String get profileDetails => 'आपकी जानकारी';

  @override
  String get profileName => 'पूरा नाम';

  @override
  String get profilePhone => 'फ़ोन नंबर';

  @override
  String get profileEmail => 'ईमेल';

  @override
  String get profileBirthDate => 'जन्म तारीख';

  @override
  String get profileSex => 'लिंग';

  @override
  String profileSexIs(String sex) {
    String _temp0 = intl.Intl.selectLogic(sex, {'male': 'पुरुष', 'female': 'महिला', 'other': 'अन्य'});
    return '$_temp0';
  }

  @override
  String get profileNotGiven => 'नहीं दिया';

  @override
  String get profileAddress => 'पता';

  @override
  String get profileUnchecked => 'जाँचा नहीं गया, इससे अभी साइन इन नहीं होगा';

  @override
  String profileFault(String field) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'name': 'अपना नाम लिखें',
      'phone': 'पूरा फ़ोन नंबर लिखें',
      'email': 'पूरा ईमेल पता लिखें',
      'birthDate': 'यह दिन अभी आया नहीं है',
      'other': 'इसे जाँचें',
    });
    return '$_temp0';
  }

  @override
  String get profileSave => 'सेव करें';

  @override
  String get profileSaved => 'आपकी जानकारी सेव हुई';

  @override
  String get profileSavedPhone => 'सेव हुआ। नया नंबर जाँचा नहीं गया है।';

  @override
  String get profileSavedEmail => 'सेव हुआ। नया ईमेल जाँचा नहीं गया है।';

  @override
  String get profileSavedBoth => 'सेव हुआ। नया नंबर और ईमेल जाँचे नहीं गए हैं।';

  @override
  String get profileLeaveAsk => 'बिना सेव किए जाएँ?';

  @override
  String get profileLeave => 'जाएँ';

  @override
  String get profileKeepEditing => 'बदलते रहें';

  @override
  String get profileCare => 'आपकी देखभाल';

  @override
  String get profileSos => 'SOS';

  @override
  String get profileAlwaysOn => 'हमेशा चालू';

  @override
  String get profileTestResults => 'जाँच के नतीजे';

  @override
  String get profileMedicines => 'दवाएँ';

  @override
  String get profileSayDoses => 'दवाएँ, खुराक के रिमाइंडर';

  @override
  String get profileVisits => 'मुलाकातें';

  @override
  String get profileSharedRecords => 'साझा रिकॉर्ड';

  @override
  String get profileNews => 'खबरें';

  @override
  String get profileHealthTips => 'सेहत के सुझाव';

  @override
  String get profileProductNews => 'ऐप की खबरें';

  @override
  String get profileNoneSet => 'कोई नहीं';

  @override
  String get profileNoDoseRings => 'किसी खुराक पर नहीं बजेगा';

  @override
  String profileSilenceAsk(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'खुराक के $n रिमाइंडर बंद करें?',
      one: 'खुराक का रिमाइंडर बंद करें?',
    );
    return '$_temp0';
  }

  @override
  String get profileSilenceSub => 'यह फ़ोन किसी भी खुराक पर नहीं बजेगा।';

  @override
  String get profileSilence => 'बंद करें';

  @override
  String get profileKeepRinging => 'चालू रखें';

  @override
  String get profileOnlyHere => 'सिर्फ़ इस फ़ोन पर';

  @override
  String get profileOnlyHereWhy => 'फ़ोन खोया तो आपकी माप भी चली जाएगी।';

  @override
  String profileSkill(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'trends': 'रुझान और चेतावनी',
      'readReports': 'लैब रिपोर्ट पढ़ना',
      'speech': 'हिन्दी और अंग्रेज़ी बोली',
      'plainWords': 'आसान शब्द',
      'other': '$skill',
    });
    return '$_temp0';
  }

  @override
  String get profileOn => 'चालू';

  @override
  String get profileOff => 'बंद';

  @override
  String get profileGet => 'लें';

  @override
  String profileSayGet(String what) {
    return '$what लें';
  }

  @override
  String get profileGetting => 'आ रहा है';

  @override
  String get profileWifiOnly => 'सिर्फ़ Wi-Fi पर डाउनलोड होता है';

  @override
  String profileRemoveAsk(String what) {
    return '$what हटाएँ?';
  }

  @override
  String get profileRemoveSub => 'आप इसे कभी भी फिर ले सकते हैं।';

  @override
  String get profileRemove => 'हटाएँ';

  @override
  String get profileIfYes => 'सिर्फ़ आपकी हाँ पर';

  @override
  String get profileBackup => 'लॉक बैकअप';

  @override
  String get profileNoCopy => 'अभी कोई कॉपी नहीं बनी';

  @override
  String get profileBackupAsk => 'लॉक बैकअप रखें?';

  @override
  String get profileBackupSub => 'आप इसे कभी भी बंद कर सकते हैं।';

  @override
  String get profileBackupWhat => 'माप, खुराकें, रिमाइंडर';

  @override
  String get profileBackupLeaves => 'एक कॉपी फ़ोन से बाहर जाएगी';

  @override
  String get profileBackupNoShare => 'किसी से साझा नहीं';

  @override
  String get profileBackupDo => 'बैकअप चालू करें';

  @override
  String get profileNotNow => 'अभी नहीं';

  @override
  String get profileBackupOffAsk => 'बैकअप बंद करें?';

  @override
  String get profileBackupOffSub => 'आपकी माप सिर्फ़ इस फ़ोन पर रहेगी।';

  @override
  String get profileBackupOff => 'बंद करें';

  @override
  String get profileBackupIsOff => 'बैकअप बंद है';

  @override
  String get profileLook => 'दिखावट';

  @override
  String get profileSayLook => 'दिखावट, हल्की या गहरी, और साफ़ किनारे';

  @override
  String get profileLookPhone => 'फ़ोन जैसी';

  @override
  String get profileLookLight => 'हल्की';

  @override
  String get profileLookDark => 'गहरी';

  @override
  String get profileClearEdges => 'साफ़ किनारे';

  @override
  String get profileClearEdgesWhy => 'तेज़ धूप के लिए';

  @override
  String get profileNoInternet => 'बिना इंटरनेट के';

  @override
  String get profileCopies => 'कॉपी रखें';

  @override
  String get profileCopiesOf => 'दवाएँ, मुलाकातें, रिकॉर्ड, कार्ड';

  @override
  String get profileCopiesOff => 'बंद, साझा फ़ोन के लिए';

  @override
  String profileToCheck(int n) {
    return '$n देखें';
  }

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
  String get recordsLog => 'माप लिखें';

  @override
  String get recordsNoReadings => 'अभी कोई माप नहीं';

  @override
  String get recordsNoReadingsWords => 'एक माप लिखें या कोई मशीन जोड़ें।';

  @override
  String get recordsAskDoctor => 'इसका मतलब अपने डॉक्टर से पूछें';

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
  String get recordsYouCheck => 'सेव करने से पहले आप खुद जाँचते हैं।';

  @override
  String get recordsLimits => 'JPG, PNG, HEIC, PDF. 20 पन्ने, 25 MB तक';

  @override
  String get recordsCameraOff => 'कैमरा बंद है';

  @override
  String get recordsCameraWhy => 'यह सिर्फ़ आपके कागज़ों की फ़ोटो के लिए है। सेव करने से पहले आप हर एक जाँचते हैं।';

  @override
  String get recordsHealthOff => 'सेहत का डेटा पढ़ना बंद है';

  @override
  String get recordsHealthWhy => 'अनुमति दें, फिर वाइटल्स, कदम और नींद अपने आप आते हैं।';

  @override
  String get recordsSettings => 'सेटिंग खोलें';

  @override
  String get recordsPhotoInstead => 'इसके बजाय फ़ोटो चुनें';

  @override
  String get recordsTypeInstead => 'माप खुद लिखें';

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
  String get recordsNotSaved => 'अभी कुछ सेव नहीं हुआ';

  @override
  String get recordsCancelled => 'रद्द किया। कुछ सेव नहीं हुआ';

  @override
  String get recordsLeft => 'कुछ सेव नहीं हुआ';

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
  String get recordsAsPaper => 'सिर्फ़ मूल कागज़ सेव करें';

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
  String get recordsCheckTitle => 'जाँचें और सेव करें';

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
  String get recordsTwinSub => 'इसे सेव करने पर दोनों रहेंगे।';

  @override
  String get recordsOpenSaved => 'सेव किया हुआ खोलें';

  @override
  String get recordsKeepBoth => 'दोनों रखें';

  @override
  String get recordsReadClearly => 'साफ़ पढ़ा गया';

  @override
  String get recordsOnPaper => 'कागज़ पर';

  @override
  String get recordsCheckedByYou => 'आपने जाँचा';

  @override
  String get recordsSavedWith => 'इसके साथ सेव करेंगे';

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
  String get recordsSaveUnder => 'कहाँ सेव करें';

  @override
  String get recordsSaveUnderSub => 'इससे कागज़ नहीं बदलता';

  @override
  String get recordsSave => 'अपने रिकॉर्ड में सेव करें';

  @override
  String recordsSaveOpen(String n) {
    return 'सेव करें, $n नहीं जाँचे';
  }

  @override
  String get recordsSaving => 'सेव हो रहा है…';

  @override
  String get recordsDraftsNote => 'बिना जाँचे मान ड्राफ़्ट रहेंगे';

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
  String get recordsCorrection => 'सुधार सेव करें';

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
  String get recordsDiscardAsk => 'बिना सेव किए जाएँ?';

  @override
  String get recordsDiscardSub => 'आपने जो जाँचा, वह चला जाएगा।';

  @override
  String get recordsStay => 'जाँचते रहें';

  @override
  String get recordsDiscarded => 'हटा दिया। कुछ सेव नहीं हुआ';

  @override
  String get recordsSaved => 'सेव हुआ';

  @override
  String recordsSavedWhere(String title, String category) {
    return '$title, मूल कागज़ के साथ, यहाँ है: $category.';
  }

  @override
  String get recordsPaperSaved => 'मूल कागज़ सेव हुआ';

  @override
  String recordsPaperSavedWhere(String category) {
    return 'यह सिर्फ़ कागज़ के रूप में यहाँ है: $category।';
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
  String recordsResults(int n, String all) {
    return '$all में से $n नतीजों पर ध्यान दें';
  }

  @override
  String get recordsCompare => 'कागज़ से मिलाकर देखें';

  @override
  String get recordsAlsoWatch => 'इन पर भी नज़र रखें';

  @override
  String get recordsNothingElse => 'और कुछ अलग नहीं दिखा';

  @override
  String recordsMoreToCompare(int n) {
    return '$n और को कागज़ से मिलाना है';
  }

  @override
  String recordsMax(String value) {
    return 'अधिकतम $value';
  }

  @override
  String recordsMin(String value) {
    return 'न्यूनतम $value';
  }

  @override
  String get recordsNoParts => 'अभी यहाँ कुछ नहीं';

  @override
  String get recordsNoPartsWords => 'यह आपकी लैब रिपोर्ट से भरता है।';

  @override
  String get recordsValuesNote => 'आपकी जाँचों और कागज़ों से। बीमारी की पहचान नहीं।';

  @override
  String get recordsAskList => 'डॉक्टर से पूछें';

  @override
  String get recordsAlsoAsk => 'इनके बारे में भी पूछें';

  @override
  String recordsValues(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n मान',
      one: '1 मान',
      zero: 'अभी कोई मान नहीं',
    );
    return '$_temp0';
  }

  @override
  String get recordsClinicCode => 'क्लिनिक का कोड';

  @override
  String get recordsToDo => 'क्या करना है';

  @override
  String get recordsDoctorWrote => 'डॉक्टर ने क्या लिखा';

  @override
  String get recordsGoToHospital => 'अस्पताल जाएँ';

  @override
  String get remindersTitle => 'रिमाइंडर';

  @override
  String get remindersAdd => 'रिमाइंडर जोड़ें';

  @override
  String get remindersEveryDay => 'हर दिन';

  @override
  String remindersEach(String day) {
    return 'हर $day';
  }

  @override
  String get remindersBrief => 'सुबह की झलक';

  @override
  String get remindersWeek => 'आपका हफ़्ता';

  @override
  String get remindersMedicines => 'दवाएँ';

  @override
  String get remindersOwn => 'रिमाइंडर';

  @override
  String remindersSay(String name, String time) {
    return '$name, $time, रिमाइंडर';
  }

  @override
  String get remindersQuiet => 'शांत समय';

  @override
  String get remindersQuietOn => 'शांत रखें';

  @override
  String get remindersStillRing => 'आपके अपने रिमाइंडर और SOS फिर भी बजेंगे';

  @override
  String remindersFromTo(String from, String to) {
    return '$from से $to';
  }

  @override
  String get remindersFrom => 'कब से';

  @override
  String get remindersTo => 'कब तक';

  @override
  String get remindersTime => 'समय';

  @override
  String get remindersDone => 'हो गया';

  @override
  String get remindersOpenBrief => 'झलक खोलें';

  @override
  String get remindersOpenWeek => 'अपना हफ़्ता खोलें';

  @override
  String get remindersOpenMeasure => 'अपनी माप देखें';

  @override
  String get remindersTest => 'इस फ़ोन पर जाँचें';

  @override
  String get remindersOffline => 'बिना इंटरनेट भी चलता है';

  @override
  String get remindersTestSoon => '10 सेकंड में जाँच की घंटी बजेगी';

  @override
  String get remindersTestRings => 'जाँच: आपके रिमाइंडर बजते हैं';

  @override
  String get remindersOff => 'बंद';

  @override
  String remindersTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'दिन में $n बार', one: 'दिन में एक बार');
    return '$_temp0';
  }

  @override
  String get researchTitle => 'नई खोज';

  @override
  String get researchTopics => 'विषय चुनें';

  @override
  String get researchTopicsStay => 'आपका चुनाव इसी फ़ोन पर रहता है।';

  @override
  String researchCondition(String condition) {
    String _temp0 = intl.Intl.selectLogic(condition, {
      'diabetes': 'मधुमेह',
      'bloodPressure': 'रक्तचाप',
      'other': 'दमा',
    });
    return '$_temp0';
  }

  @override
  String get researchDone => 'हो गया';

  @override
  String get researchOnPhone => 'इसी फ़ोन पर चुना गया। आप क्या पढ़ते हैं, हम नहीं देखते';

  @override
  String researchNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'आपके लिए $n नई');
    return '$_temp0';
  }

  @override
  String get researchAllRead => 'सब पढ़ लिया';

  @override
  String get researchNone => 'अभी आपके लिए कोई अध्ययन नहीं';

  @override
  String researchSample(String title) {
    return 'नमूना: $title';
  }

  @override
  String researchSure(String strength) {
    String _temp0 = intl.Intl.selectLogic(strength, {
      'early': 'शुरुआती संकेत',
      'moderate': 'कुछ प्रमाण',
      'strong': 'मज़बूत प्रमाण',
      'other': 'बहुत मज़बूत प्रमाण',
    });
    return '$_temp0';
  }

  @override
  String researchSaySure(String sure, int level, int levels) {
    return 'यह कितना पक्का है? $sure, $levels में से $level';
  }

  @override
  String get researchSafety => 'सुरक्षा सूचनाएँ';

  @override
  String get researchNoNotice => 'आपकी दवाओं के लिए कोई नहीं';

  @override
  String get researchCheckedNow => 'आज जाँचा गया';

  @override
  String get researchOpenNotice => 'सूचना खोलें';

  @override
  String get researchNeverAlone => 'दवा अकेले कभी न बदलें';

  @override
  String get researchStudy => 'अध्ययन';

  @override
  String get researchOpen => 'अध्ययन खोलें';

  @override
  String get researchGone => 'यह अध्ययन अब यहाँ नहीं है';

  @override
  String researchAsk(String doctor) {
    return '$doctor से पूछें';
  }

  @override
  String get researchFindDoctor => 'पूछने के लिए डॉक्टर खोजें';

  @override
  String researchStudies(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'अध्ययन');
    return '$_temp0';
  }

  @override
  String get researchPeople => 'लोग';

  @override
  String get researchIndia => 'भारत से';

  @override
  String researchOf(int n, int all) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$all में से $n', zero: 'कोई नहीं');
    return '$_temp0';
  }

  @override
  String get researchNotKnown => 'पता नहीं';

  @override
  String get researchCheckedBy => 'जाँचा';

  @override
  String get researchCheckedNobody => 'अभी किसी ने नहीं';

  @override
  String get researchInIndia => 'भारत में';

  @override
  String get researchNotSold => 'अभी नहीं बिकती';

  @override
  String get researchMore => 'ब्योरा';

  @override
  String get researchWho => 'किसने भाग लिया';

  @override
  String get researchKind => 'प्रकार';

  @override
  String researchDesign(String design) {
    String _temp0 = intl.Intl.selectLogic(design, {
      'review': 'कई अध्ययन एक साथ',
      'trial': 'एक परीक्षण',
      'other': 'लोगों को देखा गया',
    });
    return '$_temp0';
  }

  @override
  String get researchPublished => 'प्रकाशित';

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
  String get startEmailFixed => 'जाँचा हुआ, यहाँ नहीं बदल सकते';

  @override
  String get startNameEmail => 'आपका नाम और ईमेल';

  @override
  String get startSave => 'सेव करें';

  @override
  String get startUseNumber => 'यही नंबर रखें';

  @override
  String get startCollect => 'हम क्या लेंगे';

  @override
  String startCollectName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान',
      'health': 'रिकॉर्ड',
      'location': 'लोकेशन',
      'other': 'डिवाइस',
    });
    return '$_temp0';
  }

  @override
  String startCollectShort(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'आपसे संपर्क',
      'health': 'पूछकर ही साझा',
      'location': 'SOS, नज़दीकी खोज',
      'other': 'सुरक्षा, 1 साल',
    });
    return '$_temp0';
  }

  @override
  String startCollectTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'पहचान और संपर्क',
      'health': 'स्वास्थ्य रिकॉर्ड',
      'location': 'लोकेशन',
      'other': 'डिवाइस और सुरक्षा लॉग',
    });
    return '$_temp0';
  }

  @override
  String startCollectWhy(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'identity': 'खाता बनाने और आपसे संपर्क के लिए',
      'health': 'संभालकर रखने और सिर्फ़ आपके चुने लोगों को दिखाने के लिए',
      'location': 'सिर्फ़ SOS के दौरान या नज़दीकी खोज में',
      'other': 'खाते की सुरक्षा के लिए। 1 साल तक।',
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
  String get startAdultNote => '18 से कम? माता-पिता/अभिभावक खाता बनाएँ।';

  @override
  String get startHealthData => 'मेरे स्वास्थ्य डेटा का यह उपयोग मुझे स्वीकार है';

  @override
  String get startHealthDataNote => 'कभी भी वापस लें: गोपनीयता, खाता हटाएँ';

  @override
  String get startTips => 'सेहत के सुझाव, ज़रूरी नहीं';

  @override
  String get startTickFirst => 'पहले दो खाने चुनें।';

  @override
  String get startFullNotice => 'पूरी सूचना';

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
  String get startLanguage => 'भाषा';

  @override
  String get trackTitle => 'आपकी सेहत';

  @override
  String get trackLog => 'माप लिखें';

  @override
  String get trackEmpty => 'अभी कुछ मापा नहीं';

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
  String get trackWeek => 'आपका हफ़्ता';

  @override
  String get trackDoctor => 'आपके डॉक्टर के लिए';

  @override
  String get trackSources => 'डेटा कहाँ से आता है';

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
      'checks': 'चेक-अप',
      'heart': 'दिल',
      'sleep': 'नींद',
      'move': 'चलना-फिरना',
      'body': 'शरीर',
      'food': 'खाना',
      'mind': 'मन',
      'breath': 'साँस',
      'medicines': 'दवाएँ',
      'labs': 'जाँचें',
      'symptoms': 'लक्षण',
      'cycle': 'माहवारी',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get trackAddReport => 'लैब रिपोर्ट जोड़ें';

  @override
  String get trackNever => 'अभी तक मापा नहीं';

  @override
  String get trackNotThere => 'यह पेज नहीं है';

  @override
  String get trackNoDoses => 'कोई खुराक तय नहीं';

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
  String get trackAskDoctor => 'पूछें कि क्या करें';

  @override
  String get trackAskTest => 'नई जाँच के बारे में पूछें';

  @override
  String trackInARow(int n, String side) {
    String _temp0 = intl.Intl.selectLogic(side, {'above': 'लक्ष्य से ज़्यादा', 'other': 'लक्ष्य से कम'});
    return 'लगातार $n बार $_temp0';
  }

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
  String get trackSameWeek => 'पिछले हफ़्ते जितना ही';

  @override
  String trackThanWeek(String amount, String way) {
    String _temp0 = intl.Intl.selectLogic(way, {'more': 'ज़्यादा', 'less': 'कम', 'higher': 'ज़्यादा', 'other': 'कम'});
    return 'पिछले हफ़्ते से $amount $_temp0';
  }

  @override
  String trackReadings(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {'event': 'सभी दिन', 'choice': 'सभी जवाब', 'other': 'सभी माप'});
    return '$_temp0';
  }

  @override
  String get trackBodyMap => 'शरीर का नक्शा';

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
  String trackLogIt(String shape) {
    String _temp0 = intl.Intl.selectLogic(shape, {
      'event': 'दिन जोड़ें',
      'choice': 'जवाब जोड़ें',
      'other': 'माप लिखें',
    });
    return '$_temp0';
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
  String trackTellDoctor(String name) {
    return 'बंद। कृपया $name को बताएँ।';
  }

  @override
  String get trackFind => 'कोई भी माप खोजें';

  @override
  String get trackNotFound => 'ऐसा कोई माप नहीं';

  @override
  String trackAskedFor(String name) {
    return '$name ने कहा है';
  }

  @override
  String get trackOwn => 'आपने चुना';

  @override
  String get trackAlone => 'अपने आप';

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
    return '$n जोड़ी गईं';
  }

  @override
  String get trackTwice => 'अगर दो एक ही चीज़ गिनें';

  @override
  String trackFirst(String first, String second) {
    return 'पहले $first, फिर $second';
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
  String trackLate(int n) {
    return '$n देर से';
  }

  @override
  String get trackDone => 'हो गया';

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
  String get trackDoses => 'खुराकें';

  @override
  String get trackAtHome => 'घर पर मापा, जाँचा नहीं गया';

  @override
  String get trackTalk => 'इस पर बात करें';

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
  String get trackShareTitle => 'यह पन्ना साझा करें';

  @override
  String get trackShareIt => 'साझा करें';

  @override
  String trackShareWith(String name) {
    return '$name के साथ साझा करें';
  }

  @override
  String get trackCannotShareWith => 'इस डॉक्टर के साथ साझा नहीं कर सकते';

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
  String get trackSharedNow => 'अभी साझा है';

  @override
  String trackUntil(String when) {
    return '$when तक';
  }

  @override
  String get trackSendLink => 'लिंक भेजें';

  @override
  String get trackSendPdf => 'PDF भेजें';

  @override
  String get trackStop => 'साझा करना बंद करें';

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
    return '$name के साथ साझा करना बंद करें?';
  }

  @override
  String get trackStopped => 'साझा करना बंद हुआ';

  @override
  String get trackOnlyThis => 'सिर्फ़ यह पन्ना';

  @override
  String trackAim(String aim) {
    return 'लक्ष्य $aim';
  }

  @override
  String trackLooks(int n, int all) {
    return '$all में से $n विषयों पर ध्यान दें';
  }

  @override
  String get trackToLookAt => 'पर ध्यान दें';

  @override
  String get trackNoLook => 'ध्यान देने को कुछ नहीं';

  @override
  String get trackDoctorPage => 'डॉक्टर के लिए एक पन्ना';

  @override
  String get trackRecords => 'रिकॉर्ड';

  @override
  String trackLateCheck(String name) {
    return '$name में देरी';
  }

  @override
  String get trackLastNight => 'कल रात';

  @override
  String trackFrom(String source) {
    String _temp0 = intl.Intl.selectLogic(source, {
      'watch': 'आपकी घड़ी से',
      'phone': 'इस फ़ोन से',
      'meter': 'आपके शुगर मीटर से',
      'scale': 'आपकी वज़न मशीन से',
      'cuff': 'आपकी बीपी मशीन से',
      'lab': 'लैब रिपोर्ट से',
      'clinic': 'डॉक्टर के यहाँ से',
      'person': 'आपने लिखा',
      'other': '$source',
    });
    return '$_temp0';
  }

  @override
  String get trackInWords => 'शब्दों में';

  @override
  String trackInside(int n, int all) {
    return '$all में से $n लक्ष्य के अंदर';
  }

  @override
  String get trackWrong => 'गलत माप ठीक करने के लिए उसे दबाएँ';

  @override
  String trackRemoveAsk(String value) {
    return '$value हटाएँ?';
  }

  @override
  String get trackYourGoal => 'आपका लक्ष्य';

  @override
  String get trackSetGoal => 'लक्ष्य तय करें';

  @override
  String get trackChangeGoal => 'लक्ष्य बदलें';

  @override
  String get trackRemoveGoal => 'लक्ष्य हटाएँ';

  @override
  String get trackGoalRemoved => 'लक्ष्य हटा दिया गया';

  @override
  String trackDaysAWeek(int n) {
    return 'हफ़्ते में $n दिन';
  }

  @override
  String get trackEveryMorning => 'हर सुबह';

  @override
  String trackAdded(String name) {
    return '$name जोड़ दिया';
  }

  @override
  String get trackRemind => 'याद दिलाएँ';

  @override
  String trackRemindAt(String time) {
    return '$time का रिमाइंडर लगा';
  }

  @override
  String get trackBookTest => 'खून की जाँच बुक करें';

  @override
  String trackMonthsLate(int n) {
    return '$n महीने की देरी';
  }

  @override
  String get trackSame => 'उतना ही';

  @override
  String get trackADay => 'रोज़';

  @override
  String get trackAllReadings => 'आपकी सभी माप';

  @override
  String get trackQuestions => '3 छोटे सवाल';

  @override
  String get trackMedicines => 'आपकी दवाएँ';

  @override
  String get visitsBook => 'मुलाकात बुक करें';

  @override
  String get visitsMove => 'मुलाकात का समय बदलें';

  @override
  String visitsKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'वीडियो',
      'voice': 'फ़ोन',
      'inPerson': 'क्लिनिक',
      'chat': 'चैट',
      'other': '$kind',
    });
    return '$_temp0';
  }

  @override
  String get visitsType => 'मुलाकात का तरीका';

  @override
  String get visitsDays => 'दिन';

  @override
  String get visitsTimes => 'समय';

  @override
  String visitsDayFull(String day) {
    return '$day, सब भरा';
  }

  @override
  String visitsLength(String kind, Object n, Object place) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'video': 'वीडियो पर $n मिनट',
      'voice': 'फ़ोन पर $n मिनट',
      'inPerson': '$place में $n मिनट',
      'other': '$n मिनट',
    });
    return '$_temp0';
  }

  @override
  String visitsContinue(String amount) {
    return 'आगे बढ़ें, $amount';
  }

  @override
  String visitsSayContinue(Object amount, Object when) {
    return 'आगे बढ़ें, $amount, $when';
  }

  @override
  String get visitsHolding => 'आपका समय रख रहे हैं…';

  @override
  String get visitsPickTime => 'समय चुनें';

  @override
  String visitsClash(String name) {
    return 'उस समय आप $name से मिल रहे हैं।';
  }

  @override
  String get visitsClashOpen => 'वह मुलाकात खोलें';

  @override
  String visitsMoveTo(String when) {
    return '$when पर बदलें';
  }

  @override
  String get visitsMoving => 'समय बदल रहे हैं…';

  @override
  String get visitsSameTime => 'अभी यही आपका समय है';

  @override
  String visitsMoved(String when) {
    return 'नया समय: $when';
  }

  @override
  String get visitsNoTimes => 'इस हफ़्ते कोई समय खाली नहीं';

  @override
  String get visitsNoTimesWhy => 'दूसरा तरीका या दूसरा डॉक्टर देखें।';

  @override
  String get visitsOtherDoctors => 'दूसरे डॉक्टर देखें';

  @override
  String get visitsWritten => 'लिखकर जवाब';

  @override
  String visitsReplyAim(int n) {
    return '$n घंटे की कोशिश';
  }

  @override
  String visitsDaysTo(String first, String last) {
    return '$first से $last';
  }

  @override
  String get visitsNotUrgent => 'तुरंत की तकलीफ़ के लिए नहीं।';

  @override
  String visitsWhyNot(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'slot_taken': 'वह समय अभी भर गया। दूसरा चुनें।',
      'visit_clash': 'उस समय आपकी दूसरी मुलाकात है।',
      'kind_not_offered': 'यह डॉक्टर अभी ऐसे नहीं मिलते।',
      'doctor_not_verified': 'ये डॉक्टर अभी बुक नहीं हो सकते।',
      'too_late': 'अब यह मुलाकात बदली नहीं जा सकती।',
      'not_upcoming': 'यह मुलाकात हो चुकी है।',
      'other': 'अभी नहीं हो सकता।',
    });
    return '$_temp0';
  }

  @override
  String get visitsPayment => 'भुगतान';

  @override
  String get visitsNoFixedTime => 'कोई तय समय नहीं';

  @override
  String visitsAimsToReply(int n) {
    return '$n घंटे में जवाब की कोशिश';
  }

  @override
  String get visitsFees => 'फ़ीस और रिफ़ंड';

  @override
  String visitsInsuranceOff(String amount) {
    return '$amount बीमा';
  }

  @override
  String get visitsFeeDoctor => 'डॉक्टर';

  @override
  String get visitsFeeInsurance => 'बीमा देता है';

  @override
  String get visitsFeeTotal => 'आप देंगे';

  @override
  String visitsFreeUntil(int n) {
    return '$n घंटे पहले तक मुफ़्त में रद्द';
  }

  @override
  String get visitsFreeUntilAnswer => 'डॉक्टर के जवाब तक मुफ़्त में रद्द';

  @override
  String visitsRefundDays(int from, int to) {
    return 'रिफ़ंड $from से $to दिन में';
  }

  @override
  String get visitsRefundMissed => 'डॉक्टर न आएँ या कॉल न लगे तो पूरा रिफ़ंड';

  @override
  String visitsOrder(String number) {
    return 'ऑर्डर $number';
  }

  @override
  String get visitsInvoiceAfter => 'भुगतान के बाद बिल सेव कर सकते हैं';

  @override
  String visitsAgree(String kind, String number) {
    String _temp0 = intl.Intl.selectLogic(kind, {'video': 'वीडियो', 'voice': 'फ़ोन', 'chat': 'चैट', 'other': 'दूर से'});
    return 'मैं इस पंजीकृत डॉक्टर, $number, से $_temp0 मुलाकात के लिए सहमत हूँ। यह सामने की जाँच की जगह नहीं ले सकती।';
  }

  @override
  String visitsAgreePlain(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'video': 'वीडियो', 'voice': 'फ़ोन', 'chat': 'चैट', 'other': 'दूर से'});
    return 'मैं इस पंजीकृत डॉक्टर से $_temp0 मुलाकात के लिए सहमत हूँ। यह सामने की जाँच की जगह नहीं ले सकती।';
  }

  @override
  String get visitsAgreeFirst => 'पहले यहाँ सही लगाएँ';

  @override
  String visitsPay(String amount) {
    return '$amount दें';
  }

  @override
  String visitsTryAgain(String amount) {
    return 'फिर कोशिश करें, $amount';
  }

  @override
  String get visitsBookAtClinic => 'बुक करें, पैसे क्लिनिक में';

  @override
  String visitsPaying(String amount) {
    return '$amount दे रहे हैं';
  }

  @override
  String get visitsBooking => 'मुलाकात बुक हो रही है';

  @override
  String get visitsOneMoment => 'एक पल…';

  @override
  String get visitsChecking => 'देख रहे हैं…';

  @override
  String get visitsBankSlow => 'बैंक धीमा है, कृपया रुकें';

  @override
  String visitsBankUntil(String time) {
    return 'बैंक के पास $time तक का समय';
  }

  @override
  String visitsMoneyBack(int from, int to) {
    return 'बुक नहीं हुई? पैसे $from से $to दिन में वापस';
  }

  @override
  String get visitsStopPaying => 'यह भुगतान रद्द करें';

  @override
  String get visitsStopped => 'आपने भुगतान रद्द किया।';

  @override
  String get visitsNoneArrived => 'कोई भुगतान नहीं पहुँचा।';

  @override
  String get visitsGetHelp => 'मदद लें';

  @override
  String get visitsHoldOver => 'यह समय अब आपके लिए नहीं रखा है';

  @override
  String get visitsHoldOverWhy => 'कुछ बुक नहीं हुआ। समय फिर से चुनें।';

  @override
  String get visitsNoOrder => 'यह बुकिंग नहीं मिली';

  @override
  String get visitsBooked => 'मुलाकात बुक हो गई';

  @override
  String get visitsChatOpen => 'आपकी चैट खुल गई';

  @override
  String get visitsWriteAny => 'जब चाहें लिखें।';

  @override
  String visitsPaid(String kind, String amount) {
    return '$kind, $amount दिए';
  }

  @override
  String visitsPayThere(String kind, String amount) {
    return '$kind, $amount वहाँ देने हैं';
  }

  @override
  String get visitsView => 'मुलाकात देखें';

  @override
  String get visitsGoHome => 'होम पर जाएँ';

  @override
  String get visitsAppointments => 'मुलाकातें';

  @override
  String get visitsShow => 'दिखाएँ';

  @override
  String get visitsUpcoming => 'आगे की';

  @override
  String get visitsPast => 'पिछली';

  @override
  String get visitsNoneComing => 'आगे कोई मुलाकात नहीं';

  @override
  String get visitsNoneComingWhy => 'बुक की हुई मुलाकात यहाँ दिखेगी।';

  @override
  String get visitsFindDoctor => 'डॉक्टर खोजें';

  @override
  String get visitsNoPast => 'कोई पिछली मुलाकात नहीं';

  @override
  String get visitsNoPastWhy => 'मुलाकात होने के बाद यहाँ आ जाती है।';

  @override
  String get visitsJoin => 'कॉल से जुड़ें';

  @override
  String visitsOpenFrom(String from, String until) {
    return '$from से $until तक खुली';
  }

  @override
  String get visitsDirections => 'रास्ता देखें';

  @override
  String get visitsMessageDoctor => 'डॉक्टर को लिखें';

  @override
  String visitsMessage(String name) {
    return '$name को लिखें';
  }

  @override
  String get visitsFollowUp => 'अगली मुलाकात बुक करें';

  @override
  String get visitsBookAgain => 'फिर से बुक करें';

  @override
  String get visitsNotFound => 'यह मुलाकात नहीं मिली';

  @override
  String visitsAboutAt(String about, String place) {
    return '$about, $place में';
  }

  @override
  String get visitsChatAny => 'कोई तय समय नहीं। जब चाहें लिखें।';

  @override
  String get visitsTest => 'कॉल जाँचें';

  @override
  String get visitsCheckIn => 'चेक इन';

  @override
  String get visitsSayCheckIn => 'ABHA से चेक इन। काउंटर पर फ़ॉर्म नहीं भरने होंगे';

  @override
  String get visitsShare => 'रिकॉर्ड दिखाएँ';

  @override
  String visitsSharedUntil(String day) {
    return '$day तक साझा';
  }

  @override
  String visitsSayShared(String day) {
    return 'रिकॉर्ड दिखाएँ। डॉक्टर $day तक आपका साझा किया हुआ देख सकते हैं';
  }

  @override
  String get visitsChangeKey => 'बदलें या रद्द करें';

  @override
  String get visitsCancel => 'रद्द करें';

  @override
  String get visitsQuiet => 'शांत जगह';

  @override
  String get visitsInternet => 'अच्छा इंटरनेट';

  @override
  String get visitsDoctorCalls => 'डॉक्टर आपको कॉल करेंगे';

  @override
  String get visitsMedicines => 'दवाएँ पास रखें';

  @override
  String get visitsSummary => 'मुलाकात का सार';

  @override
  String get visitsPrescription => 'पर्चा';

  @override
  String get visitsNoNotes => 'डॉक्टर के लिखने पर नोट यहाँ आएँगे।';

  @override
  String get visitsYouCancelled => 'आपने यह मुलाकात रद्द की';

  @override
  String get visitsDidNotHappen => 'यह मुलाकात नहीं हुई';

  @override
  String get visitsNothingCharged => 'पैसा नहीं कटा।';

  @override
  String visitsRefundBy(String amount, String date) {
    return '$amount $date तक वापस आएँगे।';
  }

  @override
  String visitsRefundOnWay(String amount) {
    return '$amount आपको वापस मिलेंगे।';
  }

  @override
  String get visitsMore => 'और विकल्प';

  @override
  String get visitsCalendar => 'कैलेंडर में जोड़ें';

  @override
  String visitsWith(String name) {
    return '$name से मुलाकात';
  }

  @override
  String get visitsInvoice => 'बिल सेव करें';

  @override
  String get visitsInvoiceLater => 'अभी बिल नहीं है। भुगतान के बाद मिलेगा।';

  @override
  String get visitsChange => 'बदलें या रद्द करें?';

  @override
  String get visitsCancelChat => 'यह चैट रद्द करें?';

  @override
  String get visitsPickAnother => 'दूसरा समय चुनें';

  @override
  String visitsCancelIt(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'chat': 'चैट रद्द करें', 'other': 'यह मुलाकात रद्द करें'});
    return '$_temp0';
  }

  @override
  String get visitsCancelling => 'रद्द कर रहे हैं…';

  @override
  String get visitsKeep => 'रहने दें';

  @override
  String visitsFreeBoth(int n) {
    return 'दोनों $n घंटे पहले तक मुफ़्त';
  }

  @override
  String get visitsFreeAnswer => 'डॉक्टर के जवाब तक मुफ़्त';

  @override
  String visitsFullRefund(int from, int to) {
    return 'रद्द करने पर पूरा रिफ़ंड, $from से $to दिन में';
  }

  @override
  String get visitsTooLate => 'अब बदला नहीं जा सकता';

  @override
  String visitsTooLateWhy(String time) {
    return '$time तक बदलना या रद्द करना मुफ़्त था।';
  }

  @override
  String get visitsTestTitle => 'कैमरा और माइक जाँचें';

  @override
  String get visitsTestSub => 'एक एक करके चालू करें। कुछ भेजा नहीं जाता।';

  @override
  String get visitsNotYet => 'अभी समय नहीं हुआ';

  @override
  String get visitsNotYetSub => 'अभी कैमरा और माइक जाँच लें। कुछ भेजा नहीं जाता।';

  @override
  String get visitsCallOpens => 'कॉल खुलेगी';

  @override
  String get visitsReady => 'जुड़ने के लिए तैयार?';

  @override
  String get visitsAllOff => 'जब तक आप चालू न करें, सब बंद है।';

  @override
  String visitsOnlyYou(String name) {
    return '$name से जुड़ने तक यह सिर्फ़ आपको दिखता है।';
  }

  @override
  String get visitsOver => 'यह मुलाकात हो चुकी है';

  @override
  String visitsHeldUntil(String time) {
    return 'यह $time तक रखी गई थी। नया समय माँगें।';
  }

  @override
  String get visitsOwnPicture => 'आपके कैमरे की तस्वीर। सिर्फ़ आपको दिखती है';

  @override
  String get visitsCamera => 'कैमरा';

  @override
  String get visitsMicrophone => 'माइक';

  @override
  String get visitsAskingPhone => 'अनुमति माँग रहे हैं…';

  @override
  String get visitsBlocked => 'इस ऐप के लिए बंद है';

  @override
  String get visitsBlockedWhy => 'फ़ोन की सेटिंग में अनुमति दें। इसके बिना भी जुड़ सकते हैं।';

  @override
  String visitsMissing(String what) {
    return '$what नहीं मिला। एक जोड़ें';
  }

  @override
  String get visitsRecordConsent => 'मैं रिकॉर्डिंग के लिए सहमत हूँ';

  @override
  String get visitsSayRecordConsent => 'मैं रिकॉर्डिंग के लिए सहमत हूँ। ज़रूरी नहीं, मुलाकात वैसे भी होगी';

  @override
  String get visitsOptional => 'ज़रूरी नहीं';

  @override
  String visitsRecordWho(String name) {
    return 'शुरू और बंद आप करते हैं। इसे सिर्फ़ आप और $name खोल सकते हैं।';
  }

  @override
  String get visitsYou => 'आप';

  @override
  String visitsSayTwo(String name, String when) {
    return 'आप और $name, $when';
  }

  @override
  String get visitsOffline => 'आप ऑफ़लाइन हैं';

  @override
  String get visitsWaitingNet => 'कनेक्शन का इंतज़ार';

  @override
  String visitsJoinWith(String on) {
    String _temp0 = intl.Intl.selectLogic(on, {
      'camera_mic': 'कैमरा और माइक के साथ जुड़ें',
      'camera': 'माइक बंद रखकर जुड़ें',
      'mic': 'कैमरे के बिना जुड़ें',
      'other': 'कैमरा और माइक के बिना जुड़ें',
    });
    return '$_temp0';
  }

  @override
  String get visitsNotNow => 'अभी नहीं';

  @override
  String get visitsDone => 'हो गया';

  @override
  String get visitsVideo => 'वीडियो मुलाकात';

  @override
  String get visitsConnecting => 'जोड़ रहे हैं…';

  @override
  String get visitsWaiting => 'आप आ गए हैं। डॉक्टर जल्द आएँगे';

  @override
  String visitsTimeSound(String time) {
    return '$time, केवल आवाज़';
  }

  @override
  String get visitsCameraOn => 'आपका कैमरा चालू है';

  @override
  String get visitsCameraOff => 'आपका कैमरा बंद है';

  @override
  String get visitsRecording => 'रिकॉर्डिंग चालू';

  @override
  String get visitsNotRecording => 'रिकॉर्डिंग नहीं';

  @override
  String get visitsStart => 'शुरू करें';

  @override
  String get visitsStop => 'रोकें';

  @override
  String get visitsStartRecording => 'रिकॉर्डिंग शुरू करें';

  @override
  String get visitsStopRecording => 'रिकॉर्डिंग रोकें';

  @override
  String get visitsVideoAgain => 'फिर से वीडियो चलाएँ';

  @override
  String get visitsCaptions => 'कैप्शन';

  @override
  String get visitsTranslate => 'अनुवाद';

  @override
  String get visitsHindiEnglish => 'हिन्दी और अंग्रेज़ी';

  @override
  String get visitsChat => 'चैट';

  @override
  String get visitsCaptionsSoon => 'जुड़ने पर कैप्शन शुरू होंगे।';

  @override
  String get visitsAutoCaptions => 'अपने-आप बने कैप्शन, गलती हो सकती है';

  @override
  String get visitsAutoTranslation => 'अपने-आप हुआ अनुवाद, गलती हो सकती है';

  @override
  String get visitsWeak => 'कमज़ोर कनेक्शन';

  @override
  String get visitsWeakSub => 'वीडियो रुक सकता है। केवल आवाज़ से जारी रखें?';

  @override
  String get visitsKeepVideo => 'वीडियो रखें';

  @override
  String get visitsSoundOnly => 'केवल आवाज़';

  @override
  String get visitsOnceBack => 'कॉल लौटने पर';

  @override
  String get visitsCallMore => 'और, कैप्शन और चैट';

  @override
  String get visitsEndCall => 'कॉल खत्म करें';

  @override
  String get visitsCallEnded => 'कॉल खत्म हुई। डॉक्टर के लिखने पर नोट्स आएँगे';

  @override
  String get visitsLeftBefore => 'आप जुड़ने से पहले निकल गए';

  @override
  String get visitsReconnecting => 'फिर से जोड़ रहे हैं…';

  @override
  String visitsHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'हम आपका समय $n मिनट रोके रखेंगे।',
      zero: 'हम कोशिश कर रहे हैं।',
    );
    return '$_temp0';
  }

  @override
  String get visitsPaused => 'रिकॉर्डिंग रुक गई है। कुछ भी दर्ज नहीं हो रहा।';

  @override
  String get visitsLeaveCall => 'कॉल छोड़ें';

  @override
  String visitsRejoin(int n) {
    return 'आप $n मिनट के भीतर फिर जुड़ सकते हैं';
  }

  @override
  String get visitsNotConnected => 'नहीं जुड़ सका';

  @override
  String get visitsNothingCaptured => 'कैमरा और माइक्रोफ़ोन बंद हैं। कुछ भी दर्ज नहीं हुआ।';

  @override
  String get visitsLeave => 'छोड़ें';

  @override
  String get visitsCallAgain => 'फिर कोशिश करें';

  @override
  String visitsKeptUntil(String time) {
    return 'आपका समय $time तक रखा है।';
  }

  @override
  String get visitsNothingBooked => 'कुछ बुक नहीं हुआ।';

  @override
  String visitsBackBy(String date) {
    return '$date तक। कुछ बुक नहीं हुआ।';
  }

  @override
  String get visitsNotDone => 'भुगतान पूरा नहीं हुआ।';

  @override
  String visitsComeAt(Object time) {
    return '$time तक पहुँचें';
  }

  @override
  String get visitsStarts => 'शुरू';

  @override
  String visitsMinutes(Object n) {
    return '$n मिनट';
  }

  @override
  String get visitsYourNumber => 'आपका नंबर';

  @override
  String visitsTopic(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'followUp': 'दोबारा दिखाना',
      'newProblem': 'नई परेशानी',
      'report': 'रिपोर्ट दिखाना',
      'medicine': 'दवा',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get visitsWhy => 'किस बारे में है?';

  @override
  String get visitsWhySub => 'डॉक्टर मुलाकात से पहले इसे पढ़ेंगे।';

  @override
  String get visitsMayBeEmpty => 'खाली छोड़ सकते हैं';

  @override
  String get visitsOwnWords => 'अपने शब्दों में';

  @override
  String get visitsOwnWordsHint => 'सुबह चक्कर आते हैं';

  @override
  String get visitsCallClinic => 'क्लिनिक को फ़ोन करें';

  @override
  String get visitsOldReports => 'पुरानी रिपोर्ट';

  @override
  String get visitsYourMedicines => 'आपकी दवाएँ';

  @override
  String get visitsAbhaCard => 'ABHA कार्ड';

  @override
  String visitsPayThereRow(Object amount) {
    return 'क्लिनिक में $amount';
  }

  @override
  String get visitsQueue => 'लाइन में मेरी जगह';

  @override
  String get visitsYouAre => 'आपका नंबर';

  @override
  String get visitsInside => 'अभी अंदर';

  @override
  String get visitsAhead => 'आपसे पहले';

  @override
  String get visitsAboutThen => 'लगभग तब';

  @override
  String visitsAboutMinutes(num n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'लगभग $n मिनट', zero: 'बस अभी');
    return '$_temp0';
  }

  @override
  String visitsLate(Object n) {
    return 'डॉक्टर $n मिनट देर से हैं। ऊपर के समय में यह शामिल है।';
  }

  @override
  String visitsOpensAt(Object when) {
    return '$when को खुलेगी';
  }

  @override
  String get visitsYourTurn => 'आपकी बारी है। अंदर जाएँ';

  @override
  String get visitsCannotCome => 'मैं नहीं आ सकता या सकती';

  @override
  String get visitsNoQueue => 'इस मुलाकात की कोई लाइन नहीं है';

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
      'ml': 'mL',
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
      'sublingual': 'जीभ के नीचे',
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
      'ophthalmiceach': 'हर आँख में',
      'ophthalmicboth': 'दोनों आँखें',
      'ophthalmicleft': 'बाईं आँख',
      'ophthalmicright': 'दाईं आँख',
      'otic': 'कान में',
      'oticeach': 'हर कान में',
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
  String doseAlready(String day, String time) {
    String _temp0 = intl.Intl.selectLogic(day, {
      'today': 'आपने आज $time पर यह ली थी।',
      'other': 'आपने कल $time पर यह ली थी।',
    });
    return '$_temp0';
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
      'physiotherapy': 'फ़िज़ियोथेरेपी',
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
      'pharmacy': 'फ़ार्मेसी',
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
      'pharmacy': 'फ़ार्मेसी',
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
  String get payTimedOut => 'समय पर मंज़ूरी नहीं मिली।';

  @override
  String get payDeclined => 'आपके बैंक ने मना किया।';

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
  String get notTested => 'कभी नहीं हुई';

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

  @override
  String get doseOften => 'कितनी बार';

  @override
  String get doseNever => 'मैंने नहीं ली थी';

  @override
  String get doseRemoved => 'वह खुराक हटा दी गई';

  @override
  String switchKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'biosimilar': 'बायोसिमिलर', 'other': 'जेनेरिक'});
    return '$_temp0';
  }

  @override
  String switchUnknown(String what) {
    return 'पता नहीं: $what। यह बदलाव डॉक्टर ही मंज़ूर कर सकते हैं।';
  }

  @override
  String get switchBack => 'लिखी हुई दवा पर लौटें';

  @override
  String targetOfDoctor(String name, String aim) {
    return '$name का लक्ष्य, $aim';
  }

  @override
  String targetGoal(String aim) {
    return 'आपका लक्ष्य $aim';
  }

  @override
  String targetOfLab(String aim) {
    return 'लैब की सीमा, $aim';
  }

  @override
  String targetOwn(String aim) {
    return 'आपका लक्ष्य, $aim';
  }

  @override
  String get adultsTitle => 'आपकी सेहत';

  @override
  String get adultsWhen => 'आपका जन्म कब हुआ?';

  @override
  String get adultsBorn => 'जन्म की तारीख';

  @override
  String get adultsChoose => 'तारीख चुनें';

  @override
  String get adultsOnPhone => 'आपकी माप सिर्फ़ इस फ़ोन पर हैं। फ़ोन खो गया तो वे भी चली जाएँगी।';

  @override
  String get adultsOnly => 'सेहत पर नज़र सिर्फ़ बड़ों के लिए है';

  @override
  String get adultsStay => 'आपके रिकॉर्ड और दवाएँ यहीं रहेंगी।';

  @override
  String get adultsRecords => 'रिकॉर्ड';

  @override
  String get adultsMedicines => 'दवाएँ';

  @override
  String get visitCancelled => 'रद्द';

  @override
  String get visitMissed => 'नहीं हुई';

  @override
  String get visitNoTime => 'चैट, कोई तय समय नहीं';

  @override
  String get consentYou => 'आप';

  @override
  String get consentNothingYet => 'अभी कुछ साझा नहीं';

  @override
  String get consentNotVerified => 'पुष्टि नहीं हुई';

  @override
  String consentKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'opConsultation': 'डॉक्टर से मुलाकात',
      'diagnosticReport': 'जाँच रिपोर्ट',
      'prescription': 'पर्चा',
      'dischargeSummary': 'छुट्टी का कागज़',
      'immunization': 'टीका',
      'invoice': 'बिल',
      'wellness': 'सेहत का रिकॉर्ड',
      'other': 'सेहत का कागज़',
    });
    return '$_temp0';
  }

  @override
  String consentParty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'doctor': 'डॉक्टर',
      'hospital': 'अस्पताल या लैब',
      'insurer': 'बीमा कंपनी',
      'other': 'ऐप',
    });
    return '$_temp0';
  }

  @override
  String consentPurpose(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'देखभाल',
      'breakTheGlass': 'आपातकालीन पहुँच',
      'publicHealth': 'सार्वजनिक स्वास्थ्य',
      'healthcarePayment': 'इलाज का भुगतान',
      'diseaseResearch': 'बीमारी पर शोध',
      'other': 'आपका अपना अनुरोध',
    });
    return '$_temp0';
  }

  @override
  String consentWhy(String purpose) {
    String _temp0 = intl.Intl.selectLogic(purpose, {
      'careManagement': 'आपके चल रहे इलाज के लिए',
      'breakTheGlass': 'आपातकालीन इलाज के लिए',
      'publicHealth': 'सार्वजनिक स्वास्थ्य रिपोर्ट के लिए',
      'healthcarePayment': 'आपके बीमा क्लेम के लिए',
      'diseaseResearch': 'मेडिकल शोध के लिए',
      'other': 'आपके अपने अनुरोध पर',
    });
    return '$_temp0';
  }

  @override
  String consentAsksFor(String who, int n) {
    return '$who $n तरह के रिकॉर्ड देखना चाहते हैं';
  }

  @override
  String consentCanSee(String who, int n) {
    return '$who $n तरह के रिकॉर्ड देख सकते हैं';
  }

  @override
  String consentCanSeeFacts(String who) {
    return '$who आपकी आपातकालीन जानकारी देख सकते हैं';
  }

  @override
  String consentViewDated(String dates) {
    return 'केवल देखना, $dates के रिकॉर्ड';
  }

  @override
  String consentDates(String from, String to) {
    return '$from से $to';
  }

  @override
  String consentUnit(String unit, int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'घंटे', one: 'घंटा');
    String _temp1 = intl.Intl.pluralLogic(n, locale: localeName, other: 'महीने', one: 'महीना');
    String _temp2 = intl.Intl.selectLogic(unit, {'hour': '$_temp0', 'month': '$_temp1', 'year': 'साल', 'other': 'दिन'});
    return '$_temp2';
  }

  @override
  String get consentLeft => 'बाकी';

  @override
  String get consentIfYes => 'आपकी हाँ पर';

  @override
  String consentSayLeft(String time) {
    return '$time बाकी, फिर पहुँच अपने आप बंद';
  }

  @override
  String consentSayIfYes(String time) {
    return 'आपकी हाँ पर $time, फिर पहुँच अपने आप बंद';
  }

  @override
  String consentSayAsks(String who) {
    return '$who आपके रिकॉर्ड देखना चाहते हैं। अभी कुछ साझा नहीं हुआ।';
  }

  @override
  String consentSaySees(String who) {
    return 'आपके रिकॉर्ड इनके लिए खुले हैं: $who';
  }

  @override
  String consentDoctorChecked(String day) {
    return 'NMC से पुष्टि हुई, $day';
  }

  @override
  String get consentPlaceChecked => 'ABDM की अस्पताल सूची से पुष्टि हुई';

  @override
  String get consentNotChecked => 'किसी सरकारी सूची से इनकी पुष्टि नहीं हुई।';

  @override
  String get consentGone => 'यह सहमति अब उपलब्ध नहीं है';

  @override
  String emergencyFact(String fact) {
    String _temp0 = intl.Intl.selectLogic(fact, {
      'bloodGroup': 'ब्लड ग्रुप',
      'allergies': 'एलर्जी',
      'currentMedicines': 'चल रही दवाएँ',
      'activeConditions': 'मौजूदा बीमारियाँ',
      'other': 'आपातकालीन सारांश',
    });
    return '$_temp0';
  }

  @override
  String get deleteTitle => 'अपना खाता हटाएँ?';

  @override
  String get deleteSub => 'आपके रिकॉर्ड, दवाएँ और संपर्क हट जाएँगे।';

  @override
  String get deleteAfter => '14 दिन बाद मिटेगा';

  @override
  String get deleteLaw => 'कानून कुछ रिकॉर्ड रखता है';

  @override
  String get deleteAbha => 'आपका ABHA रहेगा';

  @override
  String get deleteTick => 'मैं समझता/समझती हूँ: 14 दिन बाद यह वापस नहीं होगा';

  @override
  String get deleteTickFirst => 'पहले खाना चुनें';

  @override
  String get deleteDo => 'अपना खाता हटाएँ';

  @override
  String get deleteBusy => 'आपका खाता बंद हो रहा है…';

  @override
  String get deleteKeep => 'अपना खाता रखें';

  @override
  String get deleteCopyFirst => 'पहले अपना डेटा डाउनलोड करें';

  @override
  String deleteCopyWait(String day) {
    return 'आपकी कॉपी $day तक आएगी। हटाने से पहले उसका इंतज़ार करें।';
  }

  @override
  String get deleteCopyReady => 'आपकी कॉपी \"आपके डेटा अधिकार\" में तैयार है।';

  @override
  String get deleteMeans => 'इसका मतलब';

  @override
  String get deleteMeansClose => 'यह अभी बंद होगा और 14 दिन बाद मिटेगा। रखना हो तो उससे पहले साइन इन करें।';

  @override
  String get deleteMeansLaw => 'कानून के लिए बंद रखे जाते हैं: परामर्श 3 वर्ष, बिल, लॉग 1 वर्ष।';

  @override
  String get deleteMeansAbha => 'आपका ABHA NHA के पास रहता है। हम सिर्फ़ उसे अलग करते हैं।';

  @override
  String get deleteMeansShares => 'सभी साझेदारी, सहमति और स्वास्थ्य डेटा का उपयोग खत्म। वे खत्म ही रहेंगे।';

  @override
  String get deleteMeansPhone => 'इस फ़ोन पर रखे माप और खुराक अभी हटेंगे, चाहे आप लौट आएँ।';

  @override
  String deleteDone(String day, String reference) {
    return 'खाता बंद हुआ। $day को मिटेगा, संदर्भ $reference';
  }

  @override
  String get deleteUnsure => 'जवाब नहीं आया। कनेक्शन देखें और फिर कोशिश करें';

  @override
  String copyComing(String day) {
    return 'आपका डेटा $day तक आएगा';
  }

  @override
  String get copyAlready => 'यह पहले से आ रहा है';

  @override
  String newsResult(String name) {
    return '$name आ गई';
  }

  @override
  String get newsVisit => 'मुलाकात पक्की';

  @override
  String newsAsked(String who) {
    return '$who रिकॉर्ड माँग रहे हैं';
  }

  @override
  String newsSeen(String who) {
    return '$who ने देखा';
  }

  @override
  String get newsSynced => 'रिकॉर्ड अपडेट हैं';

  @override
  String get newsEmergency => 'आपातकालीन पहुँच का उपयोग';

  @override
  String newsBody(String part) {
    return '$part में बदलाव';
  }

  @override
  String get newsCopy => 'आपके डेटा की कॉपी तैयार है';

  @override
  String get notifyBlocked => 'यह फ़ोन हमारी सूचनाएँ रोकता है';

  @override
  String get notifySettings => 'सेटिंग';

  @override
  String dosesTakenOf(int taken, int all) {
    return '$all में से $taken खुराक ली';
  }

  @override
  String get worksOffline => 'ये अब भी चलते हैं';

  @override
  String get worksOfflineMedicines => 'दवाएँ';

  @override
  String get worksOfflineMedicalId => 'मेडिकल आईडी';

  @override
  String get worksOfflineCall => '112 पर कॉल करें';

  @override
  String get moneyYou => 'आप';

  @override
  String get moneyNotCharged => 'पैसा नहीं कटा';

  @override
  String get moneyNotSent => 'कुछ नहीं भेजा गया';

  @override
  String moneyGoingBack(String amount) {
    return '$amount वापस आ रहे हैं';
  }

  @override
  String get moneyUnknown => 'भुगतान हुआ या नहीं, अभी पता नहीं';

  @override
  String get moneyCheckFirst => 'दोबारा देने से पहले देख लें।';

  @override
  String get moneyBankShows => 'बैंक ने पैसा काटा';

  @override
  String get moneyHelp => 'मदद लें';

  @override
  String moneyBankTook(String amount) {
    return 'अगर बैंक ने $amount काटे';
  }

  @override
  String get moneyComesBack => 'पैसे अपने आप वापस आते हैं।';

  @override
  String get moneyBackBy => 'कब तक';

  @override
  String get moneyAfter => 'उसके बाद, बैंक की ओर से';

  @override
  String moneyPerDay(String amount) {
    return 'रोज़ $amount';
  }

  @override
  String get moneyAskBank => 'अपने बैंक से पूछें';

  @override
  String get moneyRule => 'UPI और कार्ड के लिए रिज़र्व बैंक का नियम';

  @override
  String get moneyRuleNone => 'कितना समय लगेगा, यह बैंक तय करता है।';

  @override
  String get moneyAskAgain => 'भुगतान फिर देखें';

  @override
  String logMessage(String name) {
    return '$name को संदेश भेजें';
  }

  @override
  String get logFindDoctor => 'डॉक्टर खोजें';

  @override
  String get logRemove => 'हटाएँ';

  @override
  String get logUndo => 'वापस लें';

  @override
  String logRemoved(String name) {
    return '$name हटाया गया';
  }

  @override
  String get logIsRight => 'क्या यह सही है?';

  @override
  String get logYesSave => 'हाँ, सेव करें';

  @override
  String get logChangeIt => 'बदलें';

  @override
  String get logAgain => 'फिर से मापें';

  @override
  String careItem(String item) {
    String _temp0 = intl.Intl.selectLogic(item, {
      'doses': 'आज की दवाएँ',
      'missedDose': 'छूटी खुराक',
      'visits': 'अगली मुलाकात',
      'lowStock': 'कम बची दवाएँ',
      'readings': 'माप',
      'sos': 'SOS',
      'other': '$item',
    });
    return '$_temp0';
  }

  @override
  String careTaken(int n, int all) {
    return '$all में से $n ली';
  }

  @override
  String careNotMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n खुराकों का निशान नहीं',
      one: '1 खुराक का निशान नहीं',
    );
    return '$_temp0';
  }

  @override
  String get careNoNews => 'अभी कोई खबर नहीं';

  @override
  String careSos(String time) {
    return 'SOS भेजा, $time';
  }

  @override
  String careSayPerson(String name, String state) {
    return '$name, $state';
  }

  @override
  String newsCarerJoined(String who) {
    return '$who अब आपका ध्यान रखते हैं';
  }

  @override
  String newsCarerLeft(String who) {
    return '$who अब आपका ध्यान नहीं रखते';
  }

  @override
  String newsCareEnded(String who) {
    return 'अब आप $who का ध्यान नहीं रखते';
  }

  @override
  String careSosOf(String who) {
    return '$who ने SOS भेजा';
  }

  @override
  String get careCallNow => 'अभी फ़ोन करें';

  @override
  String doctorKm(Object km) {
    return '$km किमी';
  }
}
