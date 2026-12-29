import '../mock_server.dart';

/// SOS, test alerts, shared positions, and who may read a few facts in an emergency.
final Map<String, Handler> emergencyHandlers = {
  'startEmergencyRequest': _start,
  'getEmergencyRequest': _request,
  'retryEmergencyRequest': _retry,
  'cancelEmergencyRequest': _cancel,
  'updateEmergencyLocation': _locate,
  'runTestAlert': _test,
  'shareLocation': _share,
  'endLocationShare': (c) {
    final share = _request(c, 'location_share');
    return share['state'] == 'ended' ? share : _endShare(share, c.now, 'sharing_stopped');
  },
  'turnOnEmergencyAccess': _turnOn,
  'turnOffEmergencyAccess': (c) {
    final access = _access(c);
    return access['enabled'] == true ? _switchOff(access, c.now, 'turned_off') : access;
  },
  'getEmergencyAuthorisation': (c) =>
      c.server.find([c.server.live<Json>('getEmergencyAuthorisation')], c.path['authorisationId']),
};

// ── Requests ──

List<Json> _all(MockCall c) => c.server.list('listEmergencyRequests');

/// The request of the path. One of another [kind] is not found.
Json _request(MockCall c, [String? kind]) =>
    c.server.find([..._all(c).where((r) => kind == null || r['kind'] == kind)], c.path['requestId']);
bool _over(Json r) => r['state'] == 'cancelled' || r['state'] == 'ended';

Json _event(DateTime at, String event, [Object? name]) => {'at': stamp(at), 'event': event, 'name': ?name};
void _happened(Json r, DateTime at, String event, [Object? name]) =>
    (r['timeline'] as List).add(_event(at, event, name));

Object? _start(MockCall c) {
  final sos = <String, dynamic>{
    'id': c.server.newId('sos'),
    'kind': 'sos',
    'startedAt': stamp(c.now),
    'timeline': [_event(c.now, 'started')],
  };
  _all(c).insert(0, sos);
  return _send(c, sos, 1);
}

Object? _retry(MockCall c) {
  final sos = _request(c, 'sos');
  if (_over(sos)) throw const No('request_closed');
  if (sos['state'] != 'not_sent') throw const No('already_sent');
  _happened(sos, c.now, 'tried_again');
  return _send(c, sos, ((sos['attempt'] as Json)['number'] as int) + 1);
}

/// One attempt. It takes the place of the attempt before, so an old answer is never shown again.
Json _send(MockCall c, Json sos, int number) {
  const takes = Duration(milliseconds: 1600);
  final arrives = c.now.add(takes), outcome = c.server.switches.sos;
  c.server.later(takes, () {
    if (sos['state'] == 'sending') _arrive(c.server, sos, outcome, arrives);
  });
  return sos
    ..remove('answer')
    ..addAll({
      'state': 'sending',
      'attempt': {'number': number, 'startedAt': stamp(c.now)},
      'includes': _included(c),
      'contacts': [for (final p in _contacts(c)) _notice(p)],
    });
}

/// How the attempt went, as the tester chose it in `MockSwitches.sos`.
void _arrive(MockServer server, Json sos, String outcome, DateTime at) {
  if (outcome == 'notSent') {
    for (final p in sos['contacts'] as List) {
      (p as Json)['state'] = 'failed';
    }
    sos['state'] = 'not_sent';
    return _happened(sos, at, 'delivery_failed');
  }
  (sos['attempt'] as Json)['deliveredAt'] = stamp(at);
  sos['state'] = 'waiting';
  _happened(sos, at, 'delivered');
  if (outcome == 'waiting') return;

  final answer = (server.sample('getEmergencyRequest', outcome) as Json)['answer'] as Json;
  sos['state'] = 'answered';
  sos['answer'] = answer
    ..addAll({
      'answeredAt': stamp(at),
      'accepted': [...sos['includes'] as List],
    });
  _happened(sos, at, 'answered', answer['service']);
  if (answer['crew'] case final Json crew) {
    crew['confirmedAt'] = stamp(at);
    _happened(sos, at, 'crew_named', crew['unit']);
  }
}

/// What goes with an SOS. It never fails because something is missing: that part just stays out.
List<String> _included(MockCall c) => [
  if (_usable(c.body['location'])) 'location',
  'medical_id',
  if (_contacts(c).isNotEmpty && (c.server.live<Json>('getMedicalId')['shown'] as Json)['contacts'] == true)
    'contact_list',
  if (_access(c)['enabled'] == true && _hasAbha(c)) 'abha_facts',
];

/// The person's own contacts. A brand new account has none.
List<Json> _contacts(MockCall c) => c.server.switches.empty ? const [] : c.server.list('listContacts');
Json _notice(Json contact) => {'contactId': contact['id'], 'name': contact['name'], 'state': 'unconfirmed'};

bool _usable(Object? location) => switch (location) {
  {'point': {'latitude': final num north, 'longitude': final num east}} => north.abs() <= 90 && east.abs() <= 180,
  _ => false,
};

Object? _cancel(MockCall c) {
  final sos = _request(c, 'sos');
  if (sos['state'] == 'cancelled') return sos;
  if (_over(sos)) throw const No('request_closed');
  _happened(sos, c.now, 'cancelled');
  return sos..['state'] = 'cancelled';
}

/// The position itself is not kept, only that there is one.
Object? _locate(MockCall c) {
  final r = _request(c), includes = r['includes'] as List;
  if (_over(r)) throw const No('request_closed');
  if (!_usable(c.body)) throw const No('invalid_location', status: 422);
  if (!includes.contains('location')) includes.insert(0, 'location');
  return r;
}

Object? _test(MockCall c) {
  final test = <String, dynamic>{
    'id': c.server.newId('test'),
    'kind': 'test',
    'state': 'ended',
    'startedAt': stamp(c.now),
    'includes': <String>[],
    'contacts': <Json>[],
    'timeline': [_event(c.now, 'test_started'), _event(c.now, 'test_finished')],
  };
  _all(c).insert(0, test);
  c.server.list('listActivity').insert(0, {
    'id': c.server.newId('a'),
    'kind': 'emergency_test',
    'at': stamp(c.now),
    'about': {'kind': 'emergency_request', 'id': test['id']},
  });
  return test;
}

Object? _share(MockCall c) {
  final ids = {...c.body['contactIds'] as List}, end = DateTime.parse(c.body['endsAt'] as String);
  final people = [for (final id in ids) c.server.find(_contacts(c), '$id', 'contact_not_found')];
  if (people.isEmpty) throw const No.notFound('contact_not_found');
  if (!end.isAfter(c.now)) throw const No('end_not_in_future', status: 422);
  if (!_usable(c.body['location'])) throw const No('invalid_location', status: 422);
  final share = <String, dynamic>{
    'id': c.server.newId('share'),
    'kind': 'location_share',
    'state': 'sharing',
    'startedAt': stamp(c.now),
    'endsAt': stamp(end),
    'includes': ['location'],
    'contacts': [for (final p in people) _notice(p)],
    'timeline': [_event(c.now, 'sharing_started')],
  };
  _all(c).insert(0, share);
  c.server.later(end.difference(c.now), () {
    if (share['state'] == 'sharing') _endShare(share, end, 'sharing_expired');
  });
  return share;
}

Json _endShare(Json share, DateTime at, String event) {
  _happened(share, at, event);
  return share..addAll({'state': 'ended', 'endsAt': stamp(at)});
}

// ── Emergency access through ABHA ──

Json _access(MockCall c) => c.server.live<Json>('getEmergencyAccess');

/// Nothing can be read through an ABHA that is switched off, so it counts as none.
bool _hasAbha(MockCall c) {
  final abha = c.server.live<Json>('getAbha', c.server.switches.empty ? 'notLinked' : '');
  return (abha['account'] as Json?)?['status'] == 'active';
}

Object? _turnOn(MockCall c) {
  if (!_hasAbha(c)) throw const No('abha_not_linked');
  final access = _access(c), lasts = c.body['lasts'], end = lasts == 'until_date' ? _until(c) : null;
  final choice = <String, dynamic>{'lasts': lasts, if (end != null) 'until': stamp(end)};
  _log(access, {'at': stamp(c.now), 'change': 'turned_on', ...choice});
  if (end != null) {
    c.server.later(end.difference(c.now), () {
      if (access['until'] == choice['until']) _switchOff(access, end, 'expired');
    });
  }
  return access
    ..remove('until')
    ..addAll({'enabled': true, ...choice});
}

DateTime _until(MockCall c) {
  final until = c.body['until'] as String?;
  if (until == null) throw const No('until_missing', status: 422);
  final end = DateTime.parse(until);
  if (!end.isAfter(c.now)) throw const No('until_not_in_future', status: 422);
  return end;
}

/// Keeps the last choice of `lasts`. An end date without access says nothing, so it goes.
Json _switchOff(Json access, DateTime at, String change) {
  _log(access, {'at': stamp(at), 'change': change});
  return access
    ..remove('until')
    ..['enabled'] = false;
}

void _log(Json access, Json change) {
  final log = (access['log'] as List)..insert(0, change);
  if (log.length > 20) log.removeLast();
}
