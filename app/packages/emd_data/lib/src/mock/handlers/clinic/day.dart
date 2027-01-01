import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import '../me/person.dart' show phoneFault;

/// Who is next, who comes after, and who walked in.
final Map<String, Handler> dayHandlers = {'getClinicDay': dayOf, 'addWalkIn': _addWalkIn, 'takeNext': _takeNext};

const _slot = Duration(minutes: 15);

/// The day as it is now. A free time that has gone by is not free any more.
Json dayOf(MockCall c) {
  final day = c.server.live<Json>('getClinicDay');
  var free = DateTime.parse(day['nextFreeAt'] as String);
  while (free.isBefore(c.now)) {
    free = free.add(_slot);
  }
  return day..['nextFreeAt'] = stamp(free);
}

/// Every visit the clinic can open, by its id.
Map<String, Json> visitsOf(MockCall c) => c.server.keep('clinicVisits', () {
  final cases = ['', 'v-arjun', 'v-kavya', 'v-rohit', 'v-walkin', 'v-meena-june'];
  final visits = [for (final of in cases) c.server.sample('getClinicVisit', of) as Json];
  return {for (final v in visits) v['id'] as String: v};
});

Json visitOf(MockCall c) => visitsOf(c)[c.path['visitId']] ?? (throw const No.notFound('visit_not_found'));

/// The visit, as long as something can still change in it.
Json openVisitOf(MockCall c) {
  final visit = visitOf(c);
  if (visit['signedAt'] != null) throw const No('visit_signed');
  return visit;
}

/// Gives away the next free time.
String takeTime(MockCall c) {
  final day = dayOf(c), time = day['nextFreeAt'] as String;
  day['nextFreeAt'] = stamp(DateTime.parse(time).add(_slot));
  return time;
}

/// A new visit at the end of the queue. [onFile] is what the clinic knows of the patient already.
Json queueUp(MockCall c, Json place, {Json onFile = const {}}) {
  final id = c.server.newId('v'), queued = {'id': id, ...place};
  visitsOf(c)[id] = {
    ...c.server.sample('getClinicVisit', 'v-walkin') as Json,
    ...onFile,
    'id': id,
    for (final fact in ['name', 'age', 'sex', 'reason']) fact: ?place[fact],
  };
  jsons(dayOf(c)['queue']).add(queued);
  return queued;
}

/// What the clinic knows of a patient, from their newest visit: who it is, the allergies, and what the last signed prescription holds.
Json onFileOf(MockCall c, Object? patientId) {
  final all = patientId == null ? const <Json>[] : [...visitsOf(c).values.where((v) => v['patientId'] == patientId)];
  final last = all.lastOrNull, signed = all.where((v) => v['signedAt'] != null).lastOrNull, before = last?['history'];
  return {
    'patientId': ?patientId,
    'allergies': ?last?['allergies'],
    if (signed != null)
      'history': {
        'conditions': <String>[],
        'readings': <Json>[],
        ...?before as Json?,
        'lastVisitOn': DateTime.parse(signed['signedAt'] as String).indiaDay.iso,
        'medicines': [for (final m in jsons((signed['draft'] as Json)['medicines'])) m['medicine']],
      }
    else
      'history': ?before,
  };
}

Object? _addWalkIn(MockCall c) {
  final name = words(c.body['name']), reason = words(c.body['reason']), guardian = words(c.body['guardian']);
  final phone = c.body['phone'], age = c.body['age'] as int?;
  final fields = {
    if (name.isEmpty) 'name': 'required',
    if (phone != null) 'phone': ?phoneFault(phone),
    if (age != null && (age < 0 || age > 120)) 'age': 'invalid',
  };
  if (fields.isNotEmpty) throw No.fields(fields);
  return queueUp(c, onFile: onFileOf(c, c.body['patientId']), {
    'patientId': ?c.body['patientId'],
    'startsAt': takeTime(c),
    'name': name,
    'phone': ?phone,
    'age': ?age,
    'sex': ?c.body['sex'],
    if (guardian.isNotEmpty) 'guardian': guardian,
    if (reason.isNotEmpty) 'reason': reason,
    'bookedBy': 'walk_in',
    'fee': {'amountPaise': 40000, 'state': 'waiting'},
    'here': true,
  });
}

Object? _takeNext(MockCall c) {
  final visit = openVisitOf(c), day = dayOf(c), queue = jsons(day['queue']);
  final place = c.server.find(queue, visit['id'] as String, 'visit_not_found');
  if (place['here'] != true) throw const No('not_here_yet');
  queue
    ..remove(place)
    ..insert(0, place);
  return day;
}

List<Json> jsons(Object? list) => (list! as List).cast<Json>();

/// What was typed, without the empty space around it. Empty when nothing was.
String words(Object? typed) => '${typed ?? ''}'.trim();
