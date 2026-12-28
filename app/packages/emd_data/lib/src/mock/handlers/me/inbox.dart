import '../../mock_server.dart';

/// Notifications and search. What happened lately is the plain sample.
final Map<String, Handler> inboxHandlers = {
  'listNotifications': _inbox,
  'readNotification': (c) => c.server.find(_notifications(c), c.path['notificationId'])..['read'] = true,
  'readAllNotifications': (c) {
    final all = _notifications(c), newest = c.server.find(all, c.body['newestId'] as String?);
    for (final n in all.skip(all.indexOf(newest))) {
      n['read'] = true;
    }
    return _inbox(c);
  },
  'search': _search,
};

List<Json> _notifications(MockCall c) => c.server.list('listNotifications');

Json _inbox(MockCall c) =>
    c.server.live<Json>('listNotifications')..['unread'] = _notifications(c).where((n) => n['read'] != true).length;

// ── Search ──

/// Everyday words that neither the specialities nor the body parts have. For a clinician to confirm.
const _everyday = {
  'dentistry': 'teeth',
  'dermatology': 'skin hair',
  'endocrinology': 'diabetes hormones',
  'orthopedics': 'bones joints',
  'pediatrics': 'children kids',
};

Object? _search(MockCall c) {
  final words = _plain(c.ask('q') ?? '').split(' ').where((w) => w.isNotEmpty).toList(), only = c.ask('kind');
  if (words.isEmpty) return {'groups': <Json>[]};
  final found = _find(c, (texts) {
    final text = ' ${_plain(texts.nonNulls.join(' '))}';
    return words.every((w) => text.contains(' $w'));
  });
  bool wanted(String kind) => only == null || kind == only || (kind == 'speciality' && only == 'doctor');
  bool starts(Json hit) =>
      _plain('${(hit['thing'] as Json)['name'] ?? ''}').replaceFirst('dr ', '').startsWith(words.join(' '));
  return {
    'groups': [
      for (final MapEntry(key: kind, value: hits) in found.entries)
        if (wanted(kind) && hits.isNotEmpty)
          {
            'kind': kind,
            'total': hits.length,
            'hits': [...hits.where(starts), ...hits.where((h) => !starts(h))].take(only == null ? 3 : 100).toList(),
          },
    ],
  };
}

/// Small letters and single spaces, so that `Prescription, Metformin` has the word `metformin`.
String _plain(String text) => text.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ').trim();

/// Everything that fits, by kind and in the order of SearchKind. [fits] says whether some texts have what was typed.
Map<String, List<Json>> _find(MockCall c, bool Function(List<Object?> texts) fits) {
  final parts = c.server.list('listBodyParts').where((p) => fits([p['id']])).toList();
  // A body part brings its doctors: heart finds cardiology.
  final specialities = {
    for (final s in c.server.list('listSpecialities'))
      if (fits([s['name'], _everyday[s['id']], ...s['searchWords'] as List])) s['id'],
    for (final p in parts) p['speciality'],
  };
  return {
    'record': [
      for (final r in c.server.list('listRecords'))
        if (fits([r['title'], _from(r)])) _recordHit(r),
    ],
    'doctor': [
      for (final d in c.server.list('searchDoctors'))
        if (specialities.contains(d['speciality']) || fits([d['name'], d['hospital'], ...?d['focusAreas'] as List?]))
          {..._hit('doctor', d, d['name']), 'who': d['hospital'], 'speciality': d['speciality']},
    ],
    'medicine': [
      for (final m in c.server.list('listMedicines'))
        if (fits([m['name']]))
          {
            ..._hit('medicine', m, [m['name'], ?m['strength']].join(' ')),
            'who': ?(m['prescriber'] as Json?)?['name'],
            'form': m['form'],
          },
    ],
    'speciality': [
      for (final id in specialities) _hit('speciality', {'id': id}),
    ],
    'body_part': [for (final p in parts) _hit('body_part', p)],
  };
}

/// Where a record came from. In a family history: whose it is.
Object? _from(Json record) => record[record['category'] == 'family_history' ? 'detail' : 'issuer'];

Json _hit(String kind, Json thing, [Object? name]) => {
  'thing': {'kind': kind, 'id': thing['id'], 'name': ?name},
};

Json _recordHit(Json r) => {
  ..._hit('record', r, r['title']),
  'who': ?_from(r),
  'date': ?r['date'],
  'recordKind': r['kind'],
};
