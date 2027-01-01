import '../../mock_server.dart';
import '../abha/link.dart';

/// The records themselves, with their counts and files, and the body map.
final Map<String, Handler> recordListHandlers = {
  'getRecordOverview': _overview,
  'refreshRecords': ifActive(_refresh),
  'listRecords': _list,
  'getRecord': _record,
  'getRecordFile': _file,
  'getBodyPart': _bodyPart,
  'listBodyParts': (c) => [for (final part in c.server.list('listBodyParts')) _seen(c, part)],
  'trackBodyPart': (c) {
    c.server.find(c.server.list('listBodyParts'), c.path['bodyPartId'])['tracked'] = c.body['tracked'];
    return _bodyPart(c);
  },
};

List<Json> allRecords(MockCall c) => c.server.list('listRecords');
Json _record(MockCall c) => c.server.find(allRecords(c), c.path['recordId']);
Json _bodyPart(MockCall c) => _seen(c, c.server.find(c.server.list('listBodyParts'), c.path['bodyPartId']));

/// Without the score and the state as long as no clinician has approved how they are worked out. A new account has the body, and nothing
/// in it yet.
Json _seen(MockCall c, Json part) {
  final empty = c.server.switches.empty;
  return {
    for (final MapEntry(:key, :value) in part.entries)
      if ((key != 'score' && key != 'state') || (c.server.switches.scores && !empty)) key: value,
    if (empty) ...{'values': const <Json>[], 'records': const <Json>[]},
  };
}

/// The originals of the papers that were added here, by record.
Map<String, Json> originals(MockCall c) => c.server.keep('recordOriginals', () => {});

/// A record, named on something else.
Json refTo(Json record) => {
  for (final key in const ['id', 'title', 'kind', 'issuer', 'date'])
    if (record[key] != null) key: record[key],
};

/// One page of a long list. The cursor counts what came before it.
Json pageOf(MockCall c, Iterable<Json> all) {
  const size = 30;
  final before = int.tryParse(c.ask('cursor') ?? '') ?? 0, end = before + size;
  return {'items': all.skip(before).take(size).toList(), if (end < all.length) 'next': '$end'};
}

Object? _list(MockCall c) {
  final category = c.ask('category');
  final found = [
    for (final r in allRecords(c))
      if (category == null || r['category'] == category) r,
  ];
  if (c.ask('sort') == 'title') found.sort((a, b) => _title(a).compareTo(_title(b)));
  return pageOf(c, found);
}

String _title(Json record) => '${record['title']}'.toLowerCase();

Json _overview(MockCall c) {
  final kept = c.server.live<Json>('getRecordOverview'), all = allRecords(c);
  int count(String key, Object? value) => all.where((r) => r[key] == value).length;
  return {
    'groups': [
      for (final group in (kept['groups'] as List).cast<Json>())
        {
          'id': group['id'],
          'categories': [
            for (final k in (group['categories'] as List).cast<Json>())
              {'id': k['id'], if (k['count'] != null) 'count': count('category', k['id'])},
          ],
        },
    ],
    'abhaCount': count('source', 'abha'),
    'newestResult': ?_newestResult(all),
    'lastSyncedAt': ?kept['lastSyncedAt'],
  };
}

/// Of two from the same day, the one that came in last.
Json? _newestResult(List<Json> all) {
  String day(Json r) => '${r['date'] ?? r['addedAt']}';
  return all
      .where((r) => r['labReport'] != null)
      .fold(null, (best, r) => best == null || day(r).compareTo(day(best)) > 0 ? r : best);
}

/// Nothing new comes in, only the moment moves. Put `abdm` or the id of a facility into the memory `notAnswering` to see that they do
/// not answer.
Object? _refresh(MockCall c) {
  final asked = c.body['facilityId'], silent = c.server.keep('notAnswering', () => <String>{});
  if (silent.contains('abdm')) throw const No('abdm_unreachable');
  final facilities = [
    for (final f in c.server.list('listAbhaFacilities'))
      if (f['link'] == 'linked' && (asked == null || f['id'] == asked)) f['id'],
  ];
  if (asked != null && facilities.isEmpty) throw const No('facility_not_linked');
  if (facilities.any(silent.contains)) throw const No('facility_not_answering');
  c.server.live<Json>('getRecordOverview')['lastSyncedAt'] = stamp(c.now);
  return _overview(c);
}

Object? _file(MockCall c) {
  final record = _record(c), id = record['id'];
  if (c.ask('format') == 'pdf') {
    _logExport(c, record);
    final name = [record['title'], ?record['date']].join(', ');
    return {
      ...c.server.sample('getRecordFile') as Json,
      'id': '$id-pdf',
      'name': '$name.pdf',
      'url': 'https://files.example.com/$id.pdf',
    };
  }
  if (originals(c)[id] case final added?) return added;
  // In the samples, what has no day was typed in or has no result yet.
  if (record['date'] == null) throw const No('no_original');
  final lab = record['labReport'] as Json?;
  return {
    ...c.server.sample('getRecordFile', 'original') as Json,
    'id': '$id-original',
    'name': '${lab?['reference'] ?? record['title']}.pdf',
    'url': 'https://files.example.com/$id-original.pdf',
  };
}

/// The person's own downloads are in the log like every other opening.
void _logExport(MockCall c, Json record) {
  c.server.list('listRecordAccesses').insert(0, {
    'id': c.server.newId('v'),
    'viewerName': c.server.live<Json>('getPerson')['name'],
    'viewerKind': 'you',
    'action': 'exported',
    'kinds': [record['kind']],
    'record': refTo(record),
    'at': stamp(c.now),
    'allowedBy': 'yourself',
  });
}
