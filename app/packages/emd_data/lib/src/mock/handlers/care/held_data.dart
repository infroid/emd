import '../../mock_server.dart';
import 'basics.dart';

/// Counted from what the other areas hold now, so it is never out of step with them.
final Map<String, Handler> heldDataHandlers = {
  'getHeldData': (c) {
    final person = c.server.live<Json>('getPerson'), consents = _open(c, 'listConsents');
    return {
      'profileFacts': [
        for (final MapEntry(key: field, value: fact) in _facts.entries)
          if (person[field] != null) fact,
      ],
      'recordCount': c.server.list('listRecords').length,
      'medicineCount': c.server.list('listMedicines').length,
      if (c.server.live<Json>('getAbha')['account'] != null) ...{
        'abhaFacilityCount': c.server.list('listAbhaFacilities').where((f) => f['link'] == 'linked').length,
        'abhaConsentCount': consents.length,
      },
      'receivers': _receivers(c, consents),
    };
  },
};

/// The fields of a person, and what this area calls them.
const _facts = {
  'name': 'name',
  'birthDate': 'birth_date',
  'sex': 'sex',
  'phone': 'mobile',
  'email': 'email',
  'address': 'address',
};

List<Json> _open(MockCall c, String operation) => c.server.list(operation).where((x) => lasts(c, x)).toList();

List<Json> _receivers(MockCall c, List<Json> consents) {
  final asConsent = {for (final x in consents) x['id']};
  final others = (c.server.live<Json>('getHeldData')['receivers'] as List).cast<Json>();
  return [
    for (final x in consents) _receiver((x['to'] as Json)['name'], (x['to'] as Json)['kind'], x['kinds'], x),
    for (final x in _open(c, 'listRecordShares'))
      if (!asConsent.contains(x['id'])) _receiver((x['doctor'] as Json)['name'], 'doctor', x['kinds'], x),
    for (final x in _open(c, 'listDoctorViews'))
      _receiver((x['doctor'] as Json)['name'], 'doctor', const ['wellness'], x),
    for (final x in _open(c, 'listAiAssistants')) _receiver(x['name'], 'ai_assistant', x['recordKinds'], x),
    for (final x in others)
      if (const {'insurer', 'pharmacy', 'processor'}.contains(x['kind']) && x['endsAt'] == null) x,
  ];
}

Json _receiver(Object? name, Object? kind, Object? recordKinds, Json until) => {
  'name': name,
  'kind': kind,
  'recordKinds': recordKinds,
  'endsAt': until['endsAt'],
};
