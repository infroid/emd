import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'day.dart';
import 'follow_ups.dart';

/// The patient's side: what to take, how it goes, and who can see what.
final Map<String, Handler> myVisitHandlers = {
  'getMyVisit': _visit,
  'sendCheckIn': _checkIn,
  'getMyVisitSharing': (c) => {..._sharing(c), 'shares': _shares(c)},
  'changeMyVisitShare': _changeShare,
  'withdrawMyVisitShare': (c) {
    final share = _share(c);
    jsons(_sharing(c)['shares']).remove(share);
    return {...share, 'withdrawnAt': stamp(c.now)};
  },
  'setFollowUpConsent': (c) => (_sharing(c)['followUp'] as Json)..['agreed'] = c.body['agreed'],
  'getSampleChat': (c) => c.server.sample('getSampleChat', c.path['chatKind'] == 'follow_up' ? 'follow_up' : ''),
};

/// The visits that patients can open. Sunita's is there from the start, so her side can be tried without signing first.
Map<String, Json> _visits(MockCall c) =>
    c.server.keep('myVisits', () => {'v-sunita': c.server.sample('getMyVisit') as Json});
Map<String, Json> _sharings(MockCall c) =>
    c.server.keep('myVisitSharings', () => {'v-sunita': c.server.sample('getMyVisitSharing') as Json});

Json _visit(MockCall c) => _visits(c)[c.path['visitId']] ?? (throw const No.notFound('visit_not_found'));
Json _sharing(MockCall c) => _sharings(c)[_visit(c)['id']]!;

/// Only what is open now.
List<Json> _shares(MockCall c) => [
  for (final s in jsons(_sharing(c)['shares']))
    if (c.now.isBefore(DateTime.parse(s['until'] as String))) s,
];
Json _share(MockCall c) => c.server.find(_shares(c), c.path['shareId'], 'share_not_found');

Object? _checkIn(MockCall c) {
  final mine = _visit(c), checkIn = mine['checkIn'] as Json;
  checkIn['answer'] = {...c.body, 'sentAt': stamp(c.now)};
  addReply(c, visitsOf(c)[mine['id']]!, mine, checkIn['answer'] as Json);
  return checkIn;
}

Object? _changeShare(MockCall c) {
  final share = _share(c), kinds = c.body['kinds'] as List, asked = share['askedKinds'] as List? ?? const [];
  if (kinds.isEmpty) throw const No('kinds_empty', status: 422);
  if (!kinds.every(asked.contains)) throw const No('more_than_asked', status: 422);
  return share
    ..['kinds'] = [
      for (final kind in asked)
        if (kinds.contains(kind)) kind,
    ];
}

/// The patient let the clinic of this visit see records, and has not withdrawn it.
bool clinicMaySee(MockCall c, String visitId) =>
    jsons(_sharings(c)[visitId]?['shares'] ?? <Json>[]).any((s) => s['purpose'] == 'treatment');

/// The patient wants no more messages of the clinic.
bool messagesStopped(MockCall c, String? visitId) => switch (_sharings(c)[visitId]) {
  {'followUp': {'agreed': false}} => true,
  _ => false,
};

/// What the patient gets with the signature. [place] is where the visit was in the queue.
void sendToPatient(MockCall c, Json visit, Json place) {
  final id = visit['id'] as String, draft = visit['draft'] as Json, today = c.now.indiaDay;
  final sample = c.server.sample('getMyVisit') as Json, startsAt = DateTime.parse(place['startsAt'] as String);
  final tests = draft['tests'] as List, months = draft['testsInMonths'] as int?;
  final advice = words(draft['advice']), known = sample['advice'] as Json, days = draft['nextVisitInDays'] as int?;
  _visits(c)[id] = {
    'id': id,
    'doctor': visit['doctor'],
    'clinicPhone': sample['clinicPhone'],
    'visitedOn': today.iso,
    'medicines': [
      for (final compared in ['new', 'changed', 'same'])
        for (final line in jsons(draft['medicines']))
          if (line['comparedToLast'] == compared) {'medicine': line['medicine'], 'comparedToLast': compared},
    ],
    if (days != null) 'nextVisitAt': stamp(startsAt.add(Duration(days: days))),
    'tests': tests,
    if (tests.isNotEmpty && months != null) 'testsDueOn': Day(today.year, today.month + months, today.day).iso,
    // Only the advice of the sample has a translation.
    if (advice == (known['words'] as Json)['original'])
      'advice': known
    else if (advice.isNotEmpty)
      'advice': {
        'words': {'original': advice, 'originalLanguage': 'und'},
      },
    'checkIn': {'dueOn': today.add(3).iso, 'symptoms': (sample['checkIn'] as Json)['symptoms']},
    'prescription': {
      ...sample['prescription'] as Json,
      'id': 'f-rx-$id',
      'name': 'prescription-${today.iso}.pdf',
      'url': 'https://files.example/f-rx-$id',
    },
  };
  // Who booked over WhatsApp has said yes to messages there.
  _sharings(c)[id] ??= {
    'shares': <Json>[],
    'followUp': {'agreed': place['bookedBy'] == 'whatsapp', 'until': '${today.add(days ?? 14).iso}T18:29:59Z'},
  };
}
