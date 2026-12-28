import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import '../abha/consents.dart';
import '../abha/link.dart';
import 'lists.dart';

/// Sharing with a doctor, and who saw what.
final Map<String, Handler> recordShareHandlers = {
  'listShareDoctors': _doctors,
  'listRecordShares': (c) => [
    for (final s in _shares(c))
      if (_works(c, s)) s,
  ],
  'shareRecords': _share,
  'stopRecordShare': _stop,
  'listRecordAccesses': (c) => pageOf(c, _accesses(c)),
  'reportRecordAccess': (c) {
    final access = c.server.find(_accesses(c), c.path['accessId']);
    if (access['viewerKind'] == 'you') throw const No('own_access');
    return access..['reportedAt'] ??= stamp(c.now);
  },
};

const _days = {'one_day': 1, 'seven_days': 7, 'thirty_days': 30};

List<Json> _accesses(MockCall c) => c.server.list('listRecordAccesses');

List<Json> _shares(MockCall c) => c.server.list('listRecordShares');
bool _works(MockCall c, Json share) => DateTime.parse(share['endsAt'] as String).isAfter(c.now);

Object? _share(MockCall c) {
  final doctor = _doctor(c), kinds = c.body['kinds'] as List, asked = c.body['dates'] as Json;
  final today = c.now.indiaDay.iso, from = asked['from'] as String;
  // Never the days to come: what is not there yet cannot be agreed to.
  final to = today.compareTo(asked['to'] as String) < 0 ? today : asked['to'] as String;
  bool covers(Json r) {
    final day = (r['date'] ?? today) as String;
    return kinds.contains(r['kind']) && day.compareTo(from) >= 0 && day.compareTo(to) <= 0;
  }

  if (!allRecords(c).any(covers)) throw const No('nothing_to_share');
  final share = <String, dynamic>{
    'id': c.server.newId('share'),
    'doctor': doctor,
    'kinds': kinds,
    'dates': {'from': from, 'to': to},
    'startedAt': stamp(c.now),
    'endsAt': stamp(c.now.add(Duration(days: _days[c.body['endsAfter']]!))),
  };
  _shares(c).insert(0, share);
  if (linkedAbha(c)?['status'] == 'active') consentsNow(c).insert(0, _consent(c, share));
  return share;
}

/// The main doctor and everyone with a visit that was not cancelled.
List<Json> _doctors(MockCall c) {
  final main = c.server.live<Json>('getPerson')['mainDoctor'] as Json?;
  final met = [
    for (final visit in c.server.list('listVisits'))
      if (visit['status'] != 'cancelled') visit['doctor'] as Json,
  ];
  return {
    for (final doctor in [?main, ...met]) doctor['id']: doctor,
  }.values.toList();
}

Json _doctor(MockCall c) {
  final id = c.body['doctorId'] as String, known = _doctors(c).where((d) => d['id'] == id).firstOrNull;
  final doctor = known ?? c.server.find(c.server.list('searchDoctors'), id, 'doctor_not_found');
  if (known?['verified'] != true && doctor['registration'] == null) throw const No('doctor_not_verified');
  return {
    for (final key in const ['id', 'name', 'speciality', 'hospital']) key: doctor[key],
    'verified': true,
  };
}

/// The same share, as the area abha shows it.
Json _consent(MockCall c, Json share) {
  final doctor = share['doctor'] as Json;
  final inRegister = c.server.list('searchDoctors').where((d) => d['id'] == doctor['id']).firstOrNull;
  final registration = inRegister?['registration'] as Json?;
  return {
    'id': share['id'],
    'artefactId': c.server.newId('artefact'),
    'to': {
      'name': doctor['name'],
      'kind': 'doctor',
      'organisation': doctor['hospital'],
      if (registration != null)
        'registryCheck': {
          'registry': 'doctor_register',
          'registrationId': registration['number'],
          'council': registration['council'],
          'checkedOn': registration['checkedOn'],
        },
    },
    'purpose': 'self_requested',
    'kinds': share['kinds'],
    'recordDates': share['dates'],
    'givenAt': share['startedAt'],
    'endsAt': share['endsAt'],
    'openings': <Json>[],
  };
}

/// Stopping one that is over answers with it. The area abha also puts the shares it ended into `stoppedShares`.
Object? _stop(MockCall c) {
  final id = c.path['shareId'], over = c.server.keep('stoppedShares', () => <Json>[]);
  final share = c.server.find([..._shares(c), ...over], id);
  if (share['stoppedAt'] != null || !_works(c, share)) return share;
  final consent = consentsNow(c).where((x) => x['id'] == id).firstOrNull;
  if (consent != null) {
    endConsent(c, consent, 'stopped');
  } else {
    _shares(c).remove(share);
    over.add(share..['stoppedAt'] = stamp(c.now));
  }
  return share;
}
