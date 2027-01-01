import 'package:emd_core/emd_core.dart';

/// What somebody in danger types. [body]: call 112. [mind]: thoughts of ending their life, so Tele-MANAS stands first and 112 next to it.
enum Warning { body, mind }

/// Words that belong together in one entry, in any order: "pain in my chest" has both of `chest pain`. A word also finds longer ones:
/// `breath` finds "breathe". With a full stop it has to be the whole word: `fits.` does not find "fitness".
///
/// For a clinician to confirm: every entry, and what is missing. For a Hindi reader: the spellings.
const _body = [
  'chest pain', 'chest tight', 'chest pressure', 'heart attack', 'cardiac', 'heart stop', //
  'सीने दर्द',
  'सीने जकड़न',
  'छाती दर्द',
  'दिल दौरा',
  'हार्ट अटैक',
  'seene dard',
  'chhati dard',
  'chati dard',
  'dil daura', //
  'stroke',
  'paralys',
  'face droop',
  'slurred',
  'one side weak',
  'sudden weak',
  'sudden blind',
  'लकवा',
  'स्ट्रोक',
  'पक्षाघात',
  'lakwa', //
  'breathless',
  'short breath',
  'trouble breath',
  'difficult breath',
  'hard breath',
  'cant breath',
  'can. t. breath',
  'cannot breath', //
  'not breath',
  'chok',
  'suffocat',
  'साँस फूल',
  'साँस तकलीफ',
  'साँस दिक्कत',
  'साँस नहीं',
  'साँस अटक',
  'दम घुट',
  'saans phool',
  'saans nahi', //
  'heavy bleed', 'lot bleed', 'bleeding stop', 'vomit blood', 'cough blood', 'pregnan bleed', //
  'बहुत खून', 'खून बह', 'खून उल्टी', 'खून नहीं रुक', 'khoon beh', 'khoon ulti', //
  'unconscious',
  'faint',
  'collaps',
  'not waking',
  'बेहोश',
  'behosh',
  'seizure',
  'convuls',
  'fits.',
  'दौरा पड़',
  'दौरे पड़',
  'mirgi daura', //
  'poison', 'overdos', 'snake bite', 'snakebite', 'ज़हर', 'साँप काट', 'साँप डस', 'zeher', 'saanp', //
  'anaphyla', 'swollen tongue', 'swollen throat', 'throat swell', 'tongue swell', //
  'electric shock',
  'drown',
  'severe burn',
  'badly burn',
  'accident',
  'करंट लग',
  'डूब',
  'जल गया',
  'जल गई',
  'दुर्घटना',
  'एक्सीडेंट', //
  'emergency', 'आपातकाल', 'इमरजेंसी',
];
const _mind = [
  'suicid', 'kill myself', 'end my life', 'want to die', 'wanna die', 'harm myself', 'hurt myself', 'self harm', //
  'आत्महत्या', 'खुदकुशी', 'मरना चाह', 'मर जाना', 'जीना नहीं', 'khudkushi', 'marna chah', 'jeena nahi',
];

List<List<String>> _entries(List<String> all) => [
  for (final entry in all)
    [for (final word in entry.split(' ')) word.endsWith('.') ? '${searchable(word)} ' : searchable(word)],
];
final _words = {Warning.mind: _entries(_mind), Warning.body: _entries(_body)};

/// Whether [typed] sounds like danger. Null for everything else. Worked out on the phone, so it is there before the search and offline.
Warning? warningIn(String typed) {
  final text = ' ${searchable(typed)} ';
  for (final MapEntry(:key, :value) in _words.entries) {
    if (value.any((entry) => entry.every((word) => text.contains(' $word')))) return key;
  }
  return null;
}
