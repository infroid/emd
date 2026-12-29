import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'lists.dart';

/// Adding a paper. It is always the same lab report that is read.
///
/// The name of the file chooses how that goes, to see each case: with `unreadable` in it the first reading fails, with `clear` in it
/// there is nothing to check, and with any other name two fields are unsure.
final Map<String, Handler> recordDraftHandlers = {
  'createRecordDraft': _create,
  'getRecordDraft': (c) => _draft(c).shown,
  'readRecordDraft': _read,
  'saveRecordDraft': _save,
  'discardRecordDraft': (c) {
    final draft = _draft(c);
    if (draft.recordId != null) throw const No('already_saved');
    draftsOf(c.server).remove(draft.shown['id']);
    return null;
  },
};

/// A paper on its way in: what the app sees of it, and what only the server knows.
class Draft {
  Draft(this.shown, this.fileName);
  final Json shown;
  final String fileName;
  int pages = 0, readings = 0;

  /// The record it became.
  String? recordId;
}

Map<String, Draft> draftsOf(MockServer server) => server.keep('recordDrafts', () => {});
Draft _draft(MockCall c) => draftsOf(c.server)[c.path['draftId']] ?? (throw const No.notFound());

/// What can be saved, and the kind it is in a share. The other categories have a page of their own.
const _kinds = {
  'lab_reports': 'diagnostic_report',
  'imaging': 'diagnostic_report',
  'biopsies': 'diagnostic_report',
  'prescriptions': 'prescription',
  'visit_notes': 'op_consultation',
  'discharge_summaries': 'discharge_summary',
  'admissions': 'discharge_summary',
  'surgeries': 'discharge_summary',
  'vaccinations': 'immunization',
  'mental_health': 'health_document',
  'therapy': 'health_document',
  'dental_and_vision': 'health_document',
  'allergies': 'health_document',
  'family_history': 'health_document',
  'directives': 'health_document',
  'consent_forms': 'health_document',
};

void _checkFile(Object? mime, Object? bytes) {
  const types = {'image/jpeg', 'image/png', 'image/heic', 'application/pdf'};
  if (!types.contains(mime)) throw const No('file_type_not_supported');
  if ((bytes as int) > 25 * 1024 * 1024) throw const No('file_too_large');
}

Object? _create(MockCall c) {
  _checkFile(c.body['mime'], c.body['bytes']);
  final id = c.server.newId('draft');
  final shown = <String, dynamic>{
    'id': id,
    'state': 'waiting_for_file',
    'uploadUrl': 'https://upload.example.com/$id',
    'fields': <Json>[],
  };
  draftsOf(c.server)[id] = Draft(shown, c.body['fileName'] as String);
  return shown;
}

Object? _read(MockCall c) {
  final draft = _draft(c), shown = draft.shown, file = shown['file'] as Json?;
  if (draft.recordId != null) throw const No('already_saved');
  if (file == null) throw const No('file_missing');
  _checkFile(file['mime'], file['bytes']);
  if (draft.pages > 20) throw const No('too_many_pages');
  if (shown['state'] == 'reading') return shown;
  shown
    ..removeWhere((key, _) => const {'uploadUrl', 'suggestedCategory', 'possibleDuplicate'}.contains(key))
    ..addAll({'state': 'reading', 'progress': 0, 'pages': draft.pages, 'fields': <Json>[]});
  draft.readings++;
  const seconds = 4;
  for (var s = 1; s < seconds; s++) {
    c.server.later(Duration(seconds: s), () => shown['progress'] = s / seconds);
  }
  c.server.later(const Duration(seconds: seconds), () => _finish(c, draft));
  return shown;
}

void _finish(MockCall c, Draft draft) {
  final shown = draft.shown..remove('progress'), name = draft.fileName.toLowerCase();
  if (name.contains('unreadable') && draft.readings == 1) {
    shown['state'] = 'failed';
    return;
  }
  final seen = c.server.sample('getRecordDraft', name.contains('clear') ? 'readClearly' : '') as Json;
  final fields = (seen['fields'] as List).cast<Json>();
  Object? read(String kind) => fields.firstWhere((f) => f['kind'] == kind)['value'];
  final same = allRecords(c).where((r) => r['title'] == read('title') && r['date'] == read('date')).firstOrNull;
  shown.addAll({
    'state': 'read',
    'suggestedCategory': seen['suggestedCategory'],
    'possibleDuplicate': ?(same == null ? null : refTo(same)),
    'fields': fields,
  });
}

Object? _save(MockCall c) {
  final draft = _draft(c), state = draft.shown['state'], originalOnly = c.body['originalOnly'] == true;
  if (draft.recordId case final id?) return c.server.find(allRecords(c), id);
  if (state != 'read' && !(state == 'failed' && originalOnly)) throw const No('not_read_yet');
  final fields = _checked(c, draft), category = c.body['category'], date = fields.of('date');
  final wrong = {
    if (_kinds[category] == null) 'category': 'pick_one',
    if (date?.value case final day?) date!.field['id'] as String: ?_wrongDay(c, day),
  };
  if (wrong.isNotEmpty) throw No.fields(wrong);
  final id = draft.recordId = c.server.newId('own'), withValues = category == 'lab_reports' && !originalOnly;
  final record = <String, dynamic>{
    'id': id,
    'category': category,
    'kind': _kinds[category],
    'title': fields.of('title')?.value ?? draft.fileName.replaceFirst(RegExp(r'\.\w+$'), ''),
    'issuer': ?fields.of('issuer')?.value,
    'date': ?date?.value,
    'state': originalOnly ? 'original_only' : 'on_file',
    'source': 'added_by_you',
    'addedAt': stamp(c.now),
    if (withValues) 'labReport': _labReport(c, fields),
  };
  originals(c)[id] = draft.shown['file'] as Json;
  allRecords(c).insert(0, record);
  return record;
}

String? _wrongDay(MockCall c, String day) {
  // Day turns 31 February into 3 March.
  if (!RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(day) || Day.parse(day).iso != day) return 'not_a_date';
  return Day.parse(day) > c.now.indiaDay ? 'date_in_future' : null;
}

/// One field as it is saved, and how its value got here.
typedef _Checked = ({Json field, String? value, String entry});

extension on List<_Checked> {
  _Checked? of(String kind) => where((f) => f.field['kind'] == kind).firstOrNull;
}

List<_Checked> _checked(MockCall c, Draft draft) {
  final checks = {for (final x in (c.body['checks'] as List).cast<Json>()) x['fieldId']: x};
  _Checked look(Json field) {
    final read = field['value'] as String?, typed = '${checks[field['id']]?['value'] ?? ''}'.trim();
    final untouched = !checks.containsKey(field['id']);
    final entry = switch (untouched) {
      true => field['unsure'] == null ? 'as_reported' : 'not_checked',
      false when typed.isEmpty => 'left_blank',
      false => typed == read ? 'as_reported' : 'corrected_by_you',
    };
    return (field: field, value: untouched ? read : (typed.isEmpty ? null : typed), entry: entry);
  }

  return [for (final f in (draft.shown['fields'] as List).cast<Json>()) look(f)];
}

/// Only a value that is saved as the lab printed it keeps the flag of the lab. For a clinician to confirm.
Json _labReport(MockCall c, List<_Checked> fields) {
  final paper = (c.server.sample('getRecord') as Json)['labReport'] as Json, note = fields.of('note');
  final printed = {for (final v in (paper['values'] as List).cast<Json>()) v['name']: v};
  return {
    'speciality': 'general_medicine',
    'patientName': ?fields.of('patient')?.value,
    'note': ?note?.value,
    'noteEntry': ?note?.entry,
    'values': [
      for (final (:field, :value, :entry) in fields)
        if (field['kind'] == 'lab_value')
          {
            ...printed[field['name']]!..remove('value'),
            'value': ?value,
            'flag': entry == 'as_reported' ? printed[field['name']]!['flag'] : 'not_reviewed',
            'entry': entry,
          },
    ],
  };
}
