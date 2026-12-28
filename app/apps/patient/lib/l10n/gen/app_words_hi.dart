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
