/// What the pretend server knows of medicines when it checks a prescription: families, brands and ingredients. The real server gets a list
/// that is licensed and kept up to date. **Every line here is a sample, for a clinician to confirm.** What is not on the list was not
/// checked, and the apps say so. They never say that there is no clash.
library;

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

/// What a medicine holds, as far as the list knows: "Dolo 650" holds paracetamol. A name that is not on the list holds itself.
Set<String> ingredientsOf(String medicine) {
  final name = medicine.toLowerCase().trim();
  final known = {
    for (final MapEntry(key: brand, value: inside) in _brands.entries)
      if (RegExp('\\b$brand\\b').hasMatch(name)) ...inside,
  };
  if (known.isNotEmpty) return known;
  return {
    for (final part in name.split(RegExp(r'\s*\+\s*|\s+and\s+|\s*/\s*')))
      if (part.replaceFirst(RegExp(r'\s*\d.*$'), '').trim() case final one when one.isNotEmpty) one,
  };
}

/// Whether two lines hold the same medicine, also when one of them is a brand.
bool sameMedicine(String a, String b) => ingredientsOf(a).intersection(ingredientsOf(b)).isNotEmpty;
