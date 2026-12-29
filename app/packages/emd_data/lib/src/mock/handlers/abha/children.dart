import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'link.dart';

final Map<String, Handler> abhaChildrenHandlers = {
  'listAbhaChildren': ifLinked(
    (c) => [
      for (final child in _children(c))
        if (_isChild(c, child)) child,
    ],
  ),
  'addAbhaChild': ifActive(_add),
  'createChildAbha': ifActive(_handIn),
};

/// The first 28 days of life, as the WHO counts them. ABDM does not say how long it means: for a clinician to confirm.
const _newbornDays = 28;
const _mostBytes = 25 * 1024 * 1024;
const _papers = {'image/jpeg', 'image/png', 'image/heic', 'application/pdf'};

List<Json> _children(MockCall c) => c.server.list('listAbhaChildren');
Day _born(Json child) => Day.parse(child['birthDate'] as String);

/// Under 18 today.
bool _isChild(MockCall c, Json child) {
  final born = _born(child);
  return Day(born.year + 18, born.month, born.day) > c.now.indiaDay;
}

Object? _add(MockCall c) {
  final name = '${c.body['name'] ?? ''}'.trim();
  final fields = {if (name.isEmpty) 'name': 'required', if (_born(c.body) > c.now.indiaDay) 'birthDate': 'in_future'};
  if (fields.isNotEmpty) throw No('details_invalid', status: 422, fields: fields);
  if (!_isChild(c, c.body)) throw const No('not_a_child');
  if (activeAbha(c)['identityCheck'] == null) throw const No('guardian_not_checked');
  final child = <String, dynamic>{
    'id': c.server.newId('child'),
    'name': name,
    'relation': c.body['relation'],
    'birthDate': c.body['birthDate'],
    'status': 'no_abha',
  };
  _children(c).add(child);
  return child;
}

/// A paper is always found to be right in the end. No sample child gets `paper_refused`.
Object? _handIn(MockCall c) {
  final child = c.server.find(_children(c), c.path['childId']), file = c.body['file'] as Json;
  if (!_isChild(c, child)) throw const No('not_a_child');
  if (child['status'] == 'created') throw const No('abha_exists');
  if (_isCourtOrder(c) && c.now.indiaDay.since(_born(child)) < _newbornDays) throw const No('paper_not_accepted');
  if (file['bytes'] == 0 || !_papers.contains(file['mime'])) throw const No('file_unreadable', status: 422);
  if (file['bytes'] as int > _mostBytes) throw const No('file_too_large', status: 413);
  c.server.later(const Duration(seconds: 6), () {
    child
      ..['status'] = 'created'
      ..['abhaNumber'] ??= '91-5502-1187-${4416 + _children(c).indexOf(child)}';
  });
  return child..['status'] = 'checking_paper';
}

/// The client sends every field of this form as a small file, and of a file only the size arrives here.
bool _isCourtOrder(MockCall c) => switch (c.body['paperKind']) {
  {'bytes': final int size} => size == 'court_order'.length,
  final kind => kind == 'court_order',
};
