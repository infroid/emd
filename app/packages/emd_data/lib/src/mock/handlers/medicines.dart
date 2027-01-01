import '../mock_server.dart';

/// Medicines, cheaper versions, and what goes to the diet partner.
final Map<String, Handler> medicinesHandlers = {
  'getMedicine': _medicine,
  'addMedicine': _add,
  'changeMedicine': (c) {
    final m = _medicine(c);
    _check(c.body);
    m.removeWhere((k, _) => !_kept.contains(k));
    return m..addAll(c.body);
  },
  'deleteMedicine': (c) {
    _all(c).remove(_medicine(c));
    return null;
  },
  'setMedicineStatus': (c) => _medicine(c)..['status'] = c.body['status'],
  'listGenericOffers': (c) => [
    for (final o in c.server.list('listGenericOffers'))
      if (_active(c, o['medicineId'])) o,
  ],
  'chooseGeneric': _choose,
  'previewDietShare': _forDiet,
  'shareForDiet': _shareForDiet,
};

/// What only the server knows. The form does not send it.
const _kept = {'id', 'status', 'refillsLeft', 'pack', 'addedAt'};

List<Json> _all(MockCall c) => c.server.list('listMedicines');
Json _medicine(MockCall c) => c.server.find(_all(c), c.path['medicineId'], 'medicine_not_found');
bool _active(MockCall c, Object? id) => _all(c).any((m) => m['id'] == id && m['status'] == 'active');

/// What a meal plan depends on: the conditions, every allergy but those to a medicine, and the medicines that change what or when one eats.
Json _forDiet(MockCall c) {
  final medicalId = c.server.live<Json>('getMedicalId');
  bool has(Object? text, List<String> words) => words.any('$text'.toLowerCase().contains);
  return {
    ...c.server.live<Json>('previewDietShare'),
    'conditions': medicalId['conditions'],
    'allergies': [
      for (final a in medicalId['allergies'] as List)
        if (!has(a, _allergyToMedicine)) a,
    ],
    'medicines': [
      for (final m in _all(c))
        if (m['status'] == 'active' && has(m['name'], _dietMatters)) {'medicineId': m['id'], 'name': m['name']},
    ],
  };
}

/// Samples. For a clinician to confirm.
const _allergyToMedicine = [
  'cillin',
  'sulfa',
  'sulpha',
  'aspirin',
  'ibuprofen',
  'diclofenac',
  'cephal',
  'iodine',
  'पेनिसिलिन',
  'सल्फा',
  'एस्पिरिन', //
];
const _dietMatters = [
  'insulin',
  'metformin',
  'glimepiride',
  'gliclazide',
  'gliptin',
  'gliflozin',
  'warfarin',
  'acenocoumarol',
  'thyroxine', //
  'spironolactone', 'prednisolone',
];

Object? _add(MockCall c) {
  _check(c.body);
  final all = _all(c),
      added = <String, dynamic>{
        'id': c.server.newId('med'),
        'status': 'active',
        ...c.body,
        'addedAt': c.now.toUtc().toIso8601String(),
      };
  all.insert(all.lastIndexWhere((m) => m['status'] == 'active') + 1, added);
  return added;
}

void _check(Json m) {
  final fields = {
    if ('${m['name'] ?? ''}'.trim().isEmpty) 'name': 'required',
    if (m['form'] == null) 'form': 'pick_one',
    if (m['schedule'] == null) 'schedule': 'pick_one',
    if ('${m['strength'] ?? '1 mg'}' case final s when !RegExp(r'\d+.*[a-zA-Z%]').hasMatch(s))
      'strength': 'number_and_unit_needed',
    if (m['courseDays'] case final int days when days < 1 || days > 3650) 'courseDays': 'out_of_range',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
}

/// Nobody can switch in the samples: there is no approval record for any of them.
Object? _choose(MockCall c) {
  final offer = c.server.find(c.server.list('listGenericOffers'), c.path['offerId'], 'offer_not_found');
  if (!_active(c, offer['medicineId'])) throw const No.notFound('offer_not_found');
  if (c.body['useGeneric'] != true) return offer..['inUse'] = false;
  final differs = (offer['comparison'] as Json).containsValue('differs');
  throw No(differs ? 'product_differs' : 'no_approval_record');
}

Object? _shareForDiet(MockCall c) {
  if (c.body['agreed'] != true) throw const No('consent_missing', status: 422);
  final now = _forDiet(c);
  final same =
      c.body['recipientId'] == (now['recipient'] as Json)['id'] &&
      _sameList(c.body['conditions'], now['conditions']) &&
      _sameList(c.body['allergies'], now['allergies']) &&
      _sameList(c.body['medicineIds'], [for (final m in now['medicines'] as List) (m as Json)['medicineId']]);
  if (!same) throw const No('details_changed');
  return {
    ...c.server.sample('shareForDiet') as Json,
    for (final what in const ['conditions', 'allergies', 'medicines']) what: now[what],
    'sharedAt': stamp(c.now),
    'endsAt': stamp(c.now.add(Duration(minutes: now['collectMinutes'] as int))),
  };
}

bool _sameList(Object? a, Object? b) => '$a' == '$b';
