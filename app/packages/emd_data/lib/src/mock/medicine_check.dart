/// What the pretend server knows of medicines when it checks a prescription: families, brands and ingredients. The real server gets a list
/// that is licensed and kept up to date. **Every line here is a sample, for a clinician to confirm.** What is not on the list was not
/// checked, and the apps say so. They never say that there is no clash.
library;

import 'medicine_names.dart';

/// One family of medicines. [allergy] finds it in the words of the patient, [medicine] finds what somebody with that allergy is warned of.
/// The second one is wider where families are close, as with penicillin and the cephalosporins.
typedef _Family = ({RegExp allergy, RegExp medicine});

RegExp _any(String names) => RegExp(names, caseSensitive: false);

const _penicillins = 'cillin|augmentin|clavam|clavulan|amoxyclav|amoxiclav|moxikind|novamox|tazobactam',
    _cephalosporins = r'\bcef|\bceph|taxim|zifi|monocef|cepodem|ceftum|sporidex',
    _sulfas = 'sulfa|sulpha|sulfon|cotrimoxazole|co-trimoxazole|trimoxazole|septran|bactrim|saaz',
    _painkillers =
        'nsaid|pain ?killer|aspirin|ecosprin|disprin|ibuprofen|brufen|combiflam|diclofenac|voveran|naproxen|naprosyn|mefenamic|meftal|'
        'aceclofenac|zerodol|ketorolac|piroxicam|nimesulide|nise|etoricoxib|indomethacin',
    _quinolones = 'quinolone|floxacin|ciplox|cifran|zenflox|oflox|levoflox',
    _macrolides = 'macrolide|thromycin|azithral|azee|althrocin',
    _tetracyclines = 'cycline|doxy|minoz',
    _paracetamols = 'paracetamol|acetaminophen|crocin|calpol|dolo\\b|combiflam';

final List<_Family> _families = [
  (allergy: _any(_penicillins), medicine: _any('$_penicillins|$_cephalosporins')),
  (allergy: _any(_cephalosporins), medicine: _any('$_cephalosporins|$_penicillins')),
  (allergy: _any(_sulfas), medicine: _any(_sulfas)),
  (allergy: _any(_painkillers), medicine: _any(_painkillers)),
  (allergy: _any(_quinolones), medicine: _any(_quinolones)),
  (allergy: _any(_macrolides), medicine: _any(_macrolides)),
  (allergy: _any(_tetracyclines), medicine: _any(_tetracyclines)),
  (allergy: _any(_paracetamols), medicine: _any(_paracetamols)),
];

/// What is inside a brand.
const _brands = {
  'dns': ['glucose', 'sodium chloride'],
  'dextrose saline': ['glucose', 'sodium chloride'],
  'crocin': ['paracetamol'],
  'calpol': ['paracetamol'],
  'dolo': ['paracetamol'],
  'combiflam': ['paracetamol', 'ibuprofen'],
  'brufen': ['ibuprofen'],
  'ecosprin': ['aspirin'],
  'disprin': ['aspirin'],
  'augmentin': ['amoxicillin'],
  'moxikind': ['amoxicillin'],
  'novamox': ['amoxicillin'],
  'glycomet': ['metformin'],
  'glucophage': ['metformin'],
  'amaryl': ['glimepiride'],
  'telma': ['telmisartan'],
  'asthalin': ['salbutamol'],
  'septran': ['cotrimoxazole'],
  'bactrim': ['cotrimoxazole'],
};

/// Whether somebody with this [allergy] is warned of this [medicine].
bool allergyHits(String allergy, String medicine) =>
    medicine.toLowerCase().contains(allergy.trim().toLowerCase()) ||
    _families.any((f) => f.allergy.hasMatch(allergy) && f.medicine.hasMatch(medicine));

/// Whether the list has a family for this [allergy]. Without one, nothing was compared but the name.
bool allergyIsOnList(String allergy) => _families.any((f) => f.allergy.hasMatch(allergy));

/// Other words for one ingredient.
const _sameAs = {
  'acetylsalicylic acid': 'aspirin',
  'acetaminophen': 'paracetamol',
  'frusemide': 'furosemide',
  'co-trimoxazole': 'cotrimoxazole',
  'saline': 'sodium chloride',
  'normal saline': 'sodium chloride',
  'ns': 'sodium chloride',
  'rl': 'ringer lactate',
  "ringer's lactate": 'ringer lactate',
  'dextrose': 'glucose',
  'kcl': 'potassium chloride',
  'ors': 'oral rehydration salts',
  'human insulin': 'insulin',
  'regular insulin': 'insulin',
};

/// A name without its strength, its form and its salt: "Diclofenac sodium SR 100 mg" is diclofenac.
String _bare(String name) {
  final clean = name.toLowerCase().trim().replaceAll(RegExp(r'\b\d[\d.,]*\s*(?:%|(?:mcg|mg|ml|g|iu)?\b)'), ' ');
  final all = clean.split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
  final whole = all.join(' ');
  if (knownNames.contains(whole)) return whole;
  return all.where((w) => !neutralWords.contains(w)).join(' ');
}

/// The parts of a name. When somebody has written what is inside, as in "Mox 500 (amoxicillin)", only that counts.
List<String> _partsOf(String medicine) {
  final said = RegExp(r'\(([^)]+)\)').firstMatch(medicine)?[1];
  return [
    for (final part in (said ?? medicine).split(RegExp(r'\s*\+\s*|\s+and\s+|\s*/\s*')))
      if (_bare(part) case final one when one.isNotEmpty) ..._apart(one),
  ];
}

/// "Piperacillin tazobactam" without a sign between them: two parts, as long as the list has both.
List<String> _apart(String name) {
  final words = name.split(' ');
  return !_isListed(name) && words.every(_isListed) ? words : [name];
}

bool _isListed(String name) => knownNames.contains(name) || _sameAs.containsKey(name);

/// Whether the list can say what this is. Every word has to be known: a part that is not may hold anything. Of a name that is not known
/// nothing was compared, and nobody may read that as "no clash".
bool medicineIsKnown(String medicine) {
  final parts = _partsOf(medicine);
  return parts.isNotEmpty &&
      parts.every((p) => _isListed(p) || _brands.containsKey(p) || _families.any((f) => _isAll(f.medicine, p)));
}

/// The whole word is a name of this family, such as "ceftum".
bool _isAll(RegExp family, String word) => !word.contains(' ') && family.hasMatch(word);

/// What a medicine holds, as far as the list knows: "Dolo 650" holds paracetamol. A name that is not on the list holds itself.
Set<String> ingredientsOf(String medicine) => {
  for (final part in _partsOf(medicine)) ...(_insideBrand(part) ?? [_sameAs[part] ?? part]),
};

List<String>? _insideBrand(String part) {
  for (final MapEntry(key: brand, value: inside) in _brands.entries) {
    if (RegExp('\\b$brand\\b').hasMatch(part)) return inside;
  }
  return null;
}

/// Whether two lines hold the same medicine, also when one of them is a brand.
bool sameMedicine(String a, String b) => ingredientsOf(a).intersection(ingredientsOf(b)).isNotEmpty;
