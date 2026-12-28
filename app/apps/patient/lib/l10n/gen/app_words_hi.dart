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
}
