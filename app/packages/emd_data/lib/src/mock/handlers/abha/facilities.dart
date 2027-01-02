import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import '../doctors/queue.dart';
import '../doctors/visits.dart';
import 'link.dart';

/// Hospitals, labs, what they sent, and the counter with its queue.
final Map<String, Handler> abhaFacilityHandlers = {
  'listAbhaFacilities': ifLinked((c) {
    int records(Json f) => f['recordCount'] as int? ?? -1;
    return _linked(c)..sort((a, b) => records(b) - records(a));
  }),
  'linkAbhaFacility': ifActive(_link),
  'unlinkAbhaFacility': ifLinked(
    (c) => dropFacility(c, c.server.find(_linked(c), c.path['facilityId'], 'facility_not_linked')),
  ),
  'listNearbyAbhaFacilities': ifLinked((c) {
    if (c.ask('latitude') != null) return _nearby(c);
    return [..._nearby(c)]..sort((a, b) => '${a['name']}'.compareTo('${b['name']}'));
  }),
  'listAbhaRecords': ifLinked((c) => c.server.live<Json>('listAbhaRecords')),
  'findAbhaCounter': ifLinked(_findCounter),
  'shareAtCounter': ifActive(_shareAtCounter),
  'getCounterToken': ifLinked(_token),
};

/// How many records each one finds. The corner clinic finds none.
const _found = {'lakeside': 14, 'bluebird': 9, 'maple': 6, 'orchid': 4, 'willow': 3, 'cityhealth': 2, 'cedar': 1};

/// Those that are linked and those that were asked.
List<Json> _linked(MockCall c) => c.server.list('listAbhaFacilities');
List<Json> _nearby(MockCall c) => c.server.list('listNearbyAbhaFacilities');

Object? _link(MockCall c) {
  final id = c.body['facilityId'] as String?;
  if (_linked(c).any((f) => f['id'] == id)) throw const No('already_linked');
  final facility = c.server.find(_nearby(c), id, 'facility_not_found');
  _nearby(c).remove(facility);
  _linked(c).add(facility..['link'] = 'asked');
  const wait = Duration(seconds: 6);
  final answeredAt = stamp(c.now.add(wait));
  c.server.later(wait, () {
    if (facility['link'] != 'asked') return;
    facility.addAll({'link': 'linked', 'recordCount': _found[id] ?? 0, 'updatedAt': answeredAt});
  });
  return facility;
}

/// It can be linked again. Records that came in from it stay.
Json dropFacility(MockCall c, Json facility) {
  _linked(c).remove(facility);
  facility
    ..remove('recordCount')
    ..remove('updatedAt')
    ..['link'] = 'not_linked';
  _nearby(c).add(facility);
  return facility;
}

// ── The counter ──

Map<String, Json> _tokens(MockCall c) => c.server.keep('abha.tokens', () => <String, Json>{});

/// The code at a counter is a link of ABDM: `https://…/share-profile?hip-id=…&counter-id=…`. Every one of them is the
/// same counter here.
Object? _findCounter(MockCall c) {
  final code = c.ask('qrContent');
  if (code != null && !code.contains('/share-profile?')) throw const No('not_a_counter_code');
  return c.server.live<Json>('findAbhaCounter');
}

Object? _shareAtCounter(MockCall c) {
  final counter = c.server.live<Json>('findAbhaCounter');
  if (c.body['counterId'] != counter['id']) throw const No.notFound('counter_not_found');
  final id = c.server.newId('token'), token = c.server.sample('shareAtCounter') as Json;
  final ahead = token['aheadCount'] as int, minutesEach = (token['waitMinutes'] as int) ~/ ahead;
  for (var called = 1; called <= ahead; called++) {
    c.server.later(Duration(seconds: 20 * called), () {
      token.addAll({'aheadCount': ahead - called, 'waitMinutes': (ahead - called) * minutesEach});
    });
  }
  // who has booked here for today keeps the number of the visit
  if (_visitToday(c, counter['facilityName'] as String) case final visit?) {
    visit['checkedInAt'] ??= stamp(c.now);
    token.addAll({
      'visitId': visit['id'],
      'token': visit['token'] ?? tokenAt(startOf(visit)),
      'department': (visit['doctor'] as Json)['speciality'],
    });
  }
  return _tokens(c)[id] = token
    ..['id'] = id
    ..['shares'] = c.body['shares']
    ..['sharedAt'] = stamp(c.now)
    ..['expiresAt'] = stamp(c.now.add(const Duration(hours: 1)));
}

Json? _visitToday(MockCall c, String facility) => c.server
    .list('listVisits')
    .where(
      (v) =>
          v['status'] == 'booked' &&
          v['kind'] == 'in_person' &&
          (v['doctor'] as Json)['hospital'] == facility &&
          startOf(v).indiaDay == c.now.indiaDay,
    )
    .firstOrNull;

Object? _token(MockCall c) {
  final token = _tokens(c)[c.path['tokenId']];
  if (token == null || !c.now.isBefore(DateTime.parse(token['expiresAt'] as String))) throw const No('token_expired');
  return token;
}
