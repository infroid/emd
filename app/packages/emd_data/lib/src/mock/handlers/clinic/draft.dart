import '../../mock_server.dart';
import 'day.dart';

/// The prescription before it is signed: what changed against the last one, and what stops the signature.
/// Every rule and every group of medicines here is a sample, for a clinician to confirm.
final Map<String, Handler> draftHandlers = {'saveVisitDraft': _save};

/// What makes a dose. How long it goes on is not part of it.
const _dose = ['strength', 'amount', 'unit', 'times', 'food', 'instructions'];

/// Names that belong to one family. Somebody who is allergic to one of them is warned of all.
final _allergyGroups = [RegExp('cillin|augmentin|amoxyclav|co-amoxiclav', caseSensitive: false)];

Object? _save(MockCall c) {
  final visit = openVisitOf(c), before = visit['draft'] as Json;
  final fields = {
    for (final (i, line) in jsons(c.body['medicines']).indexed)
      if (words((line['medicine'] as Json)['name']).isEmpty) 'medicines.$i.name': 'required',
    for (final (i, diagnosis) in jsons(c.body['diagnoses']).indexed)
      if (words(diagnosis['name']).isEmpty) 'diagnoses.$i.name': 'required',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
  visit['draft'] = {
    ...c.body,
    'version': (before['version'] as int) + 1,
    'medicines': [for (final line in jsons(c.body['medicines'])) _line(c, visit, line)],
  };
  checkDraft(visit);
  return visit['draft'];
}

/// One line as the doctor sent it. A yes to a change only counts for the line that was on the screen.
Json _line(MockCall c, Json visit, Json sent) {
  final before = jsons((visit['draft'] as Json)['medicines']).where((l) => l['id'] == sent['id']).firstOrNull;
  final now = sent['medicine'] as Json, last = _lastTime(visit, now), change = _change(c, before, last, now);
  final seen = before != null && _same(['name', ..._dose, 'days', 'ongoing'], before['medicine'] as Json, now);
  return {
    'id': before?['id'] ?? c.server.newId('dm'),
    'medicine': now,
    'source': before?['source'] ?? 'typed',
    'said': ?before?['said'],
    'comparedToLast': last == null ? 'new' : (_same(_dose, last, now) ? 'same' : 'changed'),
    if (change != null) 'change': {...change, 'confirmed': seen && sent['changeConfirmed'] == true},
  };
}

/// The same medicine on the last prescription of this clinic.
Json? _lastTime(Json visit, Json medicine) {
  final name = words(medicine['name']).toLowerCase(), history = visit['history'] as Json?;
  return jsons(history?['medicines'] ?? <Json>[]).where((m) => words(m['name']).toLowerCase() == name).firstOrNull;
}

Json? _change(MockCall c, Json? before, Json? last, Json now) {
  // What was heard, or taken over from last time, is kept: a second change is held against it too.
  final first = before == null || before['source'] == 'typed'
      ? null
      : c.server.keep('clinicLine ${before['id']}', () => before['medicine'] as Json);
  final edited = first != null && !_same(['name', ..._dose], first, now);
  final was = edited ? first : (last != null && !_same(_dose, last, now) ? last : null);
  if (was == null) return null;
  final wasPerDay = _perDay(was), nowPerDay = _perDay(now);
  final sure = wasPerDay != null && nowPerDay != null && was['name'] == now['name'];
  return {
    'against': edited && before!['source'] == 'dictated' ? 'draft' : 'last_prescription',
    'was': was,
    if (sure) ...{'wasPerDay': wasPerDay, 'nowPerDay': nowPerDay},
  };
}

bool _same(List<String> fields, Json a, Json b) => fields.every((f) => a[f] == b[f] || '${a[f]}' == '${b[f]}');

/// All of one medicine in a day. Null when that is not certain, as for a syrup or with free instructions.
Json? _perDay(Json medicine) {
  final strength = RegExp(r'^(\d+(?:\.\d+)?)\s*(mg|mcg|g)$').firstMatch(words(medicine['strength']).toLowerCase());
  if (strength == null || medicine['instructions'] != null) return null;
  if (medicine case {'amount': final num each, 'unit': 'tablet' || 'capsule', 'times': final List<dynamic> times}) {
    final total = num.parse(strength[1]!) * each * times.length;
    return {'amount': total is int ? total : num.parse(total.toStringAsFixed(3)), 'unit': strength[2]};
  }
  return null;
}

/// Writes down what stops the signature, in the order in which signing answers it.
void checkDraft(Json visit) {
  final draft = visit['draft'] as Json, lines = jsons(draft['medicines']), allergies = visit['allergies'] as Json;
  final nothing = lines.isEmpty && (draft['tests'] as List).isEmpty && words(draft['advice']).isEmpty;
  draft['problems'] = [
    if (nothing) {'code': 'nothing_written'},
    for (final l in lines)
      if (!_complete(l['medicine'] as Json)) {'code': 'line_incomplete', 'draftMedicineId': l['id']},
    for (final l in lines)
      if (l['change'] case {'confirmed': false}) {'code': 'change_not_confirmed', 'draftMedicineId': l['id']},
    for (final l in lines)
      for (final allergy in (allergies['names'] as List).cast<String>())
        if (_hits(allergy, '${(l['medicine'] as Json)['name']}'))
          {'code': 'allergy_hit', 'draftMedicineId': l['id'], 'allergy': allergy},
    if (lines.isNotEmpty && allergies['status'] == 'not_asked') {'code': 'allergies_not_asked'},
  ];
}

bool _complete(Json m) =>
    words(m['strength']).isNotEmpty &&
    ((m['times'] as List? ?? const []).isNotEmpty || words(m['instructions']).isNotEmpty) &&
    (m['days'] != null || m['ongoing'] == true);

/// Only names are compared, not what is in a brand.
bool _hits(String allergy, String medicine) =>
    medicine.toLowerCase().contains(allergy.toLowerCase()) ||
    _allergyGroups.any((group) => group.hasMatch(allergy) && group.hasMatch(medicine));
