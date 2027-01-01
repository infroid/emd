import '../../medicine_check.dart';
import '../../mock_server.dart';
import 'day.dart';

/// The prescription before it is signed: what changed against the last one, and what stops the signature.
/// Every rule and every group of medicines here is a sample, for a clinician to confirm.
final Map<String, Handler> draftHandlers = {'saveVisitDraft': _save};

/// What makes a dose. How long it goes on is not part of it.
const _dose = ['strength', 'amount', 'unit', 'times', 'food', 'instructions'];

Object? _save(MockCall c) {
  final visit = openVisitOf(c), before = visit['draft'] as Json;
  final fields = {
    for (final (i, line) in jsons(c.body['medicines']).indexed)
      if (words((line['medicine'] as Json)['name']).isEmpty) 'medicines.$i.name': 'required',
    for (final (i, diagnosis) in jsons(c.body['diagnoses']).indexed)
      if (words(diagnosis['name']).isEmpty) 'diagnoses.$i.name': 'required',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
  final lines = [for (final line in jsons(c.body['medicines'])) _line(c, visit, line)],
      were = jsons(before['medicines']);
  for (final line in lines) {
    // a yes to a double counts while both lines are as they were on the screen
    if (line['bothOnPurpose'] == true && _double(lines, line) != _double(were, line)) line.remove('bothOnPurpose');
  }
  visit['draft'] = {
    ...c.body,
    'version': (before['version'] as int) + 1,
    'medicines': lines,
    'uncheckedSeen': c.body['uncheckedSeen'] == true && '${_names(lines)}' == '${_names(were)}',
  };
  checkDraft(visit);
  return visit['draft'];
}

/// One line as the doctor sent it. A yes to a change only counts for the line that was on the screen.
Json _line(MockCall c, Json visit, Json sent) {
  final before = jsons((visit['draft'] as Json)['medicines']).where((l) => l['id'] == sent['id']).firstOrNull;
  final now = sent['medicine'] as Json, last = _lastTime(visit, now), change = _change(c, before, last, now);
  final seen = before != null && _same(['name', ..._dose, 'days', 'ongoing'], before['medicine'] as Json, now);
  final reason = words(sent['allergyReason']), sameName = (before?['medicine'] as Json?)?['name'] == now['name'];
  final high = words(sent['doseReason']);
  return {
    'id': before?['id'] ?? c.server.newId('dm'),
    'medicine': now,
    'source': before?['source'] ?? 'typed',
    'said': ?before?['said'],
    'comparedToLast': last == null ? 'new' : (_same(_dose, last, now) ? 'same' : 'changed'),
    if (change != null) 'change': {...change, 'confirmed': seen && sent['changeConfirmed'] == true},
    if (reason.isNotEmpty && sameName) 'allergyReason': reason,
    if (high.isNotEmpty && seen) 'doseReason': high,
    if (!medicineIsKnown('${now['name']}')) 'notKnown': true,
    if (seen && sent['bothOnPurpose'] == true) 'bothOnPurpose': true,
  };
}

String _nameOf(Json line) => '${(line['medicine'] as Json)['name']}';
List<String> _names(List<Json> lines) => [for (final l in lines) _nameOf(l)];

/// All lines with the medicine of this one, as they stand.
String _double(List<Json> lines, Json line) => [
  for (final l in lines)
    if (sameMedicine(_nameOf(l), _nameOf(line)))
      [
        for (final f in ['name', ..._dose]) (l['medicine'] as Json)[f],
      ],
].join();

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
  final names = (allergies['names'] as List).cast<String>();
  final unchecked = lines.isEmpty ? <String>[] : [...names.where((a) => !allergyIsOnList(a))];
  draft['uncheckedAllergies'] = unchecked;
  // a line that is warned of already needs no second question
  final notKnown = [
    for (final l in lines)
      if (names.isNotEmpty && l['notKnown'] == true && !names.any((a) => allergyHits(a, _nameOf(l)))) l,
  ];
  draft['uncheckedSeen'] = draft['uncheckedSeen'] == true && (unchecked.isNotEmpty || notKnown.isNotEmpty);
  draft['problems'] = [
    if (nothing) {'code': 'nothing_written'},
    for (final l in lines)
      if (!_complete(l['medicine'] as Json)) {'code': 'line_incomplete', 'draftMedicineId': l['id']},
    for (final l in lines)
      if (l['change'] case {'confirmed': false}) {'code': 'change_not_confirmed', 'draftMedicineId': l['id']},
    for (final l in lines)
      if (l['allergyReason'] == null)
        for (final allergy in names)
          if (allergyHits(allergy, _nameOf(l))) {'code': 'allergy_hit', 'draftMedicineId': l['id'], 'allergy': allergy},
    for (final (i, l) in lines.indexed)
      if (l['bothOnPurpose'] != true)
        if (lines.take(i).where((o) => sameMedicine(_nameOf(o), _nameOf(l))).firstOrNull case final other?)
          {
            'code': 'medicine_twice',
            'draftMedicineId': l['id'],
            'otherMedicineId': other['id'],
            'perDay': ?_together(other['medicine'] as Json, l['medicine'] as Json),
          },
    if (draft['uncheckedSeen'] != true) ...[
      for (final allergy in unchecked) {'code': 'allergy_not_checked', 'allergy': allergy},
      for (final l in notKnown) {'code': 'medicine_not_checked', 'draftMedicineId': l['id']},
    ],
    if (lines.isNotEmpty && allergies['status'] == 'not_asked') {'code': 'allergies_not_asked'},
  ];
}

/// What two lines come to in a day. Null when one of them is not certain, or when they are not one and the same medicine.
Json? _together(Json a, Json b) {
  final one = _perDay(a), two = _perDay(b);
  if (one == null ||
      two == null ||
      one['unit'] != two['unit'] ||
      '${ingredientsOf('${a['name']}')}' != '${ingredientsOf('${b['name']}')}') {
    return null;
  }
  return {'amount': (one['amount'] as num) + (two['amount'] as num), 'unit': one['unit']};
}

bool _complete(Json m) =>
    words(m['strength']).isNotEmpty &&
    ((m['times'] as List? ?? const []).isNotEmpty || words(m['instructions']).isNotEmpty) &&
    (m['days'] != null || m['ongoing'] == true);
