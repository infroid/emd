import 'dart:math';

import '../../mock_server.dart';
import 'day.dart';
import 'draft.dart';
import 'my_visits.dart';

/// One visit from the first question to the signature, and the page that the patient shares before it.
final Map<String, Handler> visitHandlers = {
  'getClinicVisit': visitOf,
  'setRecordingConsent': _setRecordingConsent,
  'draftFromRecording': _draftFromRecording,
  'identifyPatient': _identify,
  'recordAllergies': _recordAllergies,
  'signPrescription': _sign,
  'getSharedPatientPage': _sharedPage,
};

Object? _setRecordingConsent(MockCall c) {
  final visit = openVisitOf(c), agreed = c.body['agreed'] == true, by = words(c.body['agreedBy']);
  if (agreed && by.isEmpty && visit['age'] is int && (visit['age'] as int) < 18) {
    throw const No.fields({'agreedBy': 'required'});
  }
  if (!agreed) {
    visit
      ..['transcript'] = <Json>[]
      ..['recordedSeconds'] = 0;
  }
  return visit
    ..['recordingConsent'] = {
      'agreed': agreed,
      'asked': 'in_the_visit',
      if (agreed && by.isNotEmpty) 'agreedBy': by,
      'answeredAt': stamp(c.now),
      'until': '${dayOf(c)['date']}T18:29:59Z',
    };
}

const _mostBytes = 50 * 1024 * 1024;

/// About what a second of speech takes. Nobody plays the audio here, so its length is a guess.
const _bytesOfOneSecond = 4000;

Object? _draftFromRecording(MockCall c) {
  final visit = openVisitOf(c), consent = visit['recordingConsent'] as Json?;
  final agreed = consent?['agreed'] == true && c.now.isBefore(DateTime.parse(consent!['until'] as String));
  if (!agreed) throw const No('recording_not_agreed');
  final audio = c.body['audio'] as Json, bytes = audio['bytes'] as int;
  if (bytes > _mostBytes) throw const No('file_too_big', status: 413);
  if (!RegExp(r'^audio/(mp4|x-m4a|ogg|wav|x-wav)$').hasMatch('${audio['mime']}')) {
    throw const No('file_type_not_accepted', status: 415);
  }
  visit['recordedSeconds'] = (visit['recordedSeconds'] as int) + max(1, bytes ~/ _bytesOfOneSecond);
  // Only Sunita has words in the samples. Everybody else was not understood, and never gets her lines.
  final heard = c.server.sample('draftFromRecording') as Json;
  if (visit['id'] == heard['id'] && (visit['transcript'] as List).isEmpty) _writeDown(visit, heard);
  return visit;
}

/// Lines that are on the draft already stay as the doctor left them.
void _writeDown(Json visit, Json heard) {
  visit['transcript'] = heard['transcript'];
  final draft = visit['draft'] as Json, lines = jsons(draft['medicines']), known = {for (final l in lines) l['id']};
  final added = [
    for (final l in jsons((heard['draft'] as Json)['medicines']))
      if (!known.contains(l['id'])) l,
  ];
  if (added.isEmpty) return;
  lines.addAll(added);
  draft['version'] = (draft['version'] as int) + 1;
  checkDraft(visit);
}

Object? _identify(MockCall c) {
  final visit = openVisitOf(c), name = words(c.body['name']), age = c.body['age'] as int?;
  if (visit['patientId'] != null) throw const No('patient_known');
  final fields = {if (name.isEmpty) 'name': 'required', if (age == null || age < 0 || age > 120) 'age': 'invalid'};
  if (fields.isNotEmpty) throw No.fields(fields);
  final who = {'patientId': ?c.body['patientId'], 'name': name, 'age': age, 'sex': c.body['sex']};
  final file = onFileOf(c, c.body['patientId']), asked = (visit['allergies'] as Json)['status'] != 'not_asked';
  visit
    ..addAll(file..removeWhere((fact, _) => fact == 'allergies' && asked))
    ..addAll(who);
  jsons(dayOf(c)['queue']).where((v) => v['id'] == visit['id']).firstOrNull?.addAll(who);
  checkDraft(visit);
  return visit;
}

Object? _recordAllergies(MockCall c) {
  final visit = openVisitOf(c), status = c.body['status'];
  final names = [
    for (final name in c.body['names'] as List)
      if (words(name).isNotEmpty) words(name),
  ];
  if (status == 'not_asked') throw const No.fields({'status': 'pick_one'});
  if (status == 'known' && names.isEmpty) throw const No.fields({'names': 'required'});
  if ('${(visit['allergies'] as Json)['names']}' != '$names') {
    // what was said about another allergy does not count for this one
    final draft = visit['draft'] as Json..['uncheckedSeen'] = false;
    for (final line in jsons(draft['medicines'])) {
      line.remove('allergyReason');
    }
  }
  visit['allergies'] = {'status': status, 'names': status == 'known' ? names : <String>[]};
  checkDraft(visit);
  return visit;
}

Object? _sign(MockCall c) {
  final visit = openVisitOf(c), draft = visit['draft'] as Json;
  if (c.body['version'] != draft['version']) throw const No('draft_changed');
  if (words(visit['name']).isEmpty || visit['age'] == null) throw const No('patient_not_known');
  if (jsons(draft['problems']).firstOrNull case {'code': final String code}) throw No(code);
  final day = dayOf(c), queue = jsons(day['queue']);
  final place = c.server.find(queue, visit['id'] as String, 'visit_not_found');
  visit['signedAt'] = stamp(c.now);
  if (visit['recordedSeconds'] != 0) visit['audioDeletedAt'] = stamp(c.now);
  queue.remove(place);
  day['seen'] = (day['seen'] as int) + 1;
  sendToPatient(c, visit, place);
  return visit;
}

Object? _sharedPage(MockCall c) {
  final page = c.server.live<Json>('getSharedPatientPage'), visit = visitsOf(c)[page['visitId']]!;
  final open = clinicMaySee(c, '${page['visitId']}') && c.now.isBefore(DateTime.parse(page['sharedUntil'] as String));
  if (c.path['patientId'] != page['patientId'] || !open) throw const No.notFound('page_not_shared');
  final seen = {...page, 'allergies': visit['allergies']};
  if (visit['signedAt'] != null) seen.remove('visitId');
  return seen;
}
