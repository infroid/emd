import 'package:emd_core/emd_core.dart';

import '../mock_server.dart';
import 'me/person.dart' show phoneFault;

/// Looking after somebody, both sides of it.
final Map<String, Handler> familyHandlers = {
  'listCarers': _carers,
  'inviteCarer': _invite,
  'changeCarer': (c) {
    final carer = c.server.find(_carers(c), c.path['carerId']);
    if (c.body['items'] case final List<dynamic> items) carer['items'] = _some(items);
    if (c.body['length'] case final String length) carer['endsAt'] = _end(c, length);
    return carer;
  },
  'confirmCarer': (c) {
    final carer = c.server.find(_carers(c), c.path['carerId']);
    if (carer['state'] != 'accepted') throw const No('not_accepted');
    return carer
      ..['state'] = 'active'
      ..remove('acceptedBy')
      ..remove('linkUntil');
  },
  'stopCarer': (c) => _carers(c)..remove(c.server.find(_carers(c), c.path['carerId'])),
  'sendCareDay': (c) {
    if (_carers(c).every((x) => x['state'] != 'active')) throw const No('no_carer');
    return c.server.keep<Json>('careDay', () => {})
      ..clear()
      ..addAll(c.body);
  },
  'getCareInvite': _offer,
  'acceptCareInvite': (c) {
    final offer = _offer(c), person = _person(c, offer);
    _used(c).add(offer['code']);
    _people(c).add(person);
    _confirmLater(c, person);
    return person;
  },
  'declineCareInvite': (c) {
    final offer = _offer(c);
    _used(c).add(offer['code']);
    return offer;
  },
  'listCaredPeople': (c) =>
      [for (final p in _people(c)) _withSos(c, p)]
        ..sort((a, b) => (a['sosAt'] == null ? 1 : 0) - (b['sosAt'] == null ? 1 : 0)),
  'getCaredDay': _day,
  'leaveCaredPerson': (c) => _people(c)..remove(c.server.find(_people(c), c.path['personId'])),
};

List<Json> _carers(MockCall c) => c.server.list('listCarers')..removeWhere((x) => !_lasts(c, x));
List<Json> _people(MockCall c) => c.server.list('listCaredPeople')..removeWhere((x) => !_lasts(c, x));
Set<Object?> _used(MockCall c) => c.server.keep('usedCareInvites', () => <Object?>{});

/// Nobody stays unconfirmed for longer than the link would have worked.
bool _lasts(MockCall c, Json x) => DateTime.parse((x['linkUntil'] ?? x['endsAt']) as String).isAfter(c.now);

List<dynamic> _some(List<dynamic> items) => items.isEmpty ? throw const No('no_items', status: 422) : items;

/// The last minute of the day, so that a date on the screen is the whole day.
String _end(MockCall c, String length) => stamp(
  c.now.indiaDay
      .add(switch (length) {
        'thirty_days' => 30,
        'six_months' => 182,
        _ => 365,
      })
      .at(1439),
);

Object? _invite(MockCall c) {
  final phone = c.body['phone'], fault = phoneFault(phone);
  if (fault != null) throw No.fields({'phone': fault});
  if (phone == c.server.live<Json>('getPerson')['phone']) throw const No('own_number');
  if (_carers(c).any((x) => x['phone'] == phone)) throw const No('already_carer');
  final id = c.server.newId('carer');
  final carer = <String, dynamic>{
    'id': id,
    for (final fact in ['name', 'relation', 'phone']) fact: c.body[fact],
    'state': 'invited',
    'items': _some(c.body['items'] as List),
    'endsAt': _end(c, c.body['length'] as String),
    'link': 'https://app.example.com/care/$id',
    'linkUntil': stamp(c.now.add(const Duration(days: 7))),
  };
  _carers(c).insert(0, carer);
  _acceptLater(c, carer);
  return carer;
}

/// The other one opens the link after a while and accepts. The person has to say that it is them.
void _acceptLater(MockCall c, Json carer) {
  const wait = Duration(seconds: 30);
  final at = stamp(c.now.add(wait));
  c.server.later(wait, () {
    if (!c.server.list('listCarers').contains(carer)) return;
    final name = carer['name'] as String;
    carer
      ..['state'] = 'accepted'
      ..['acceptedBy'] = {'name': name, 'email': '${name.toLowerCase().replaceAll(' ', '.')}@example.com', 'at': at}
      ..remove('link');
    c.server.list('listNotifications').insert(0, {
      'id': c.server.newId('n'),
      'kind': 'carer_joined',
      'at': at,
      'read': false,
      'about': {'kind': 'carer', 'id': carer['id']},
      'who': carer['name'],
    });
  });
}

/// Two people of the samples ask to be looked after. Any other code is too old, and one was made for somebody else.
Json _offer(MockCall c) {
  final code = c.path['code'];
  if (code == 'NOTYOU') throw const No('invite_other_number', status: 403);
  for (final of in ['', 'parent']) {
    final offer = c.server.sample('getCareInvite', of) as Json;
    if (offer['code'] == code && !_used(c).contains(code)) return offer;
  }
  throw const No('invite_over');
}

Json _person(MockCall c, Json offer) => {
  'id': 'cared-${offer['code']}'.toLowerCase(),
  'name': offer['name'],
  'state': 'waiting',
  'items': offer['items'],
  'endsAt': offer['endsAt'],
};

/// After a while the one who asked says that it is them. The father of the samples has a phone that already sends his day.
void _confirmLater(MockCall c, Json person) => c.server.later(const Duration(seconds: 30), () {
  final known = (c.server.sample('listCaredPeople') as List).cast<Json>().first;
  person.addAll(
    known['name'] == person['name'] ? ({...known}..remove('id')) : {'state': 'active', 'phone': '+910000000023'},
  );
});

Json _withSos(MockCall c, Json person) => {
  ...person,
  if (c.server.switches.relativeSos && person['state'] == 'active' && (person['items'] as List).contains('sos'))
    'sosAt': stamp(c.now.subtract(const Duration(minutes: 4))),
};

Object? _day(MockCall c) {
  final gone = !_people(c).any((p) => p['id'] == c.path['personId']);
  if (gone) throw const No('care_ended');
  final person = _withSos(c, c.server.find(_people(c), c.path['personId']));
  if (person['state'] == 'waiting') throw const No('not_confirmed');
  final sample = c.server.sample('getCaredDay') as Json;
  final sends = person['madeAt'] != null;
  return {'person': person, if (sends) 'day': sample['day'], if (sends) 'visit': sample['visit']};
}
