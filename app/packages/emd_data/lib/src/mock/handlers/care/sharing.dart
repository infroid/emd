import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'basics.dart';
import 'files.dart';

/// AI assistants that may read the record, and the one page for a doctor.
final Map<String, Handler> sharingHandlers = {
  'listAiAssistants': _assistants,
  'connectAiAssistant': _connect,
  'stopAiAssistant': (c) => _stop(c, _assistants(c), c.path['assistantId'], 'assistant_not_found'),
  'listDoctorViews': _views,
  'shareDoctorView': _share,
  'getDoctorView': _view,
  'stopDoctorView': (c) => _stop(c, _views(c), c.path['viewId'], 'view_not_found'),
};

List<Json> _assistants(MockCall c) => c.server.list('listAiAssistants')..removeWhere((a) => !lasts(c, a));
List<Json> _views(MockCall c) => c.server.list('listDoctorViews')..removeWhere((v) => !lasts(c, v));

/// When the person stopped all sharing. The area `me` adds to it.
List<DateTime> stopsOfSharing(MockCall c) => c.server.keep('stopsOfSharing', () => <DateTime>[]);

/// Every page the person has ever shared, by id. The pages themselves are gone when they end.
Set<Object?> _shared(MockCall c) => c.server.keep('sharedDoctorViews', () => <Object?>{});

Object? _stop(MockCall c, List<Json> all, String? id, String missing) {
  final one = c.server.find(all, id, missing);
  all.remove(one);
  return one..['stoppedAt'] = stamp(c.now);
}

Object? _connect(MockCall c) {
  final kinds = c.body['recordKinds'] as List;
  if (kinds.isEmpty) throw const No('no_kinds', status: 422);
  // Meanwhile the person signs in to the assistant in the browser. If they stop all sharing in between, nothing comes of it.
  const wait = Duration(seconds: 10);
  final id = c.server.newId('ai'), asked = c.now, at = asked.add(wait);
  c.server.later(wait, () {
    if (stopsOfSharing(c).any((stopped) => !stopped.isBefore(asked))) return;
    c.server.list('listAiAssistants').insert(0, {
      'id': id,
      'name': 'Your AI assistant',
      'recordKinds': kinds,
      'connectedAt': stamp(at),
      'endsAt': stamp(at.add(const Duration(days: 7))),
    });
  });
  return {
    'url': 'https://connect.example.com/assistants/$id',
    'validUntil': stamp(c.now.add(const Duration(minutes: 10))),
  };
}

Object? _share(MockCall c) {
  final hours = c.body['hours'] as int, page = c.body['page'] as Json;
  if (hours < 1 || hours > 720) throw const No.fields({'hours': 'out_of_range'});
  if ((page['measures'] as List).isEmpty && (page['notes'] as List).isEmpty) {
    throw const No('page_empty', status: 422);
  }
  final doctor = _doctor(c), id = c.server.newId('dv'), link = c.body['format'] == 'link';
  final view = <String, dynamic>{
    'id': id,
    'doctor': doctor,
    'patient': _patient(c),
    'format': c.body['format'],
    'page': page,
    'startedAt': stamp(c.now),
    'endsAt': stamp(c.now.add(Duration(hours: hours))),
    if (link)
      'link': 'https://share.example.com/p/$id'
    else
      'file': fileRef('f-$id', 'One page for ${doctor['name']}.pdf', 'application/pdf', 65536),
  };
  _views(c).insert(0, view);
  _shared(c).add(id);
  if (link) _openLater(c, view);
  return view;
}

Json _doctor(MockCall c) {
  final doctor = c.server.find(c.server.list('searchDoctors'), c.body['doctorId'] as String?, 'doctor_not_found');
  if (doctor['registration'] == null) throw const No('doctor_not_verified');
  return {
    for (final fact in ['id', 'name', 'speciality', 'hospital']) fact: doctor[fact],
    'verified': true,
  };
}

/// What the doctor gets besides the page. Age and sex are left out when the person has not entered them.
Json _patient(MockCall c) {
  final person = c.server.live<Json>('getPerson'), born = person['birthDate'] as String?;
  return {
    'name': person['name'],
    if (born != null) 'age': ageOn(c.now.indiaDay, Day.parse(born)),
    'sex': ?person['sex'],
    'allergies': c.server.live<Json>('getMedicalId')['allergies'] ?? const <String>[],
  };
}

/// The doctor opens the link after a while, and the log of who saw the records gets a line.
void _openLater(MockCall c, Json view) {
  const wait = Duration(minutes: 5);
  final doctor = view['doctor'] as Json, at = stamp(c.now.add(wait)), id = c.server.newId('v');
  c.server.later(wait, () {
    if (!c.server.list('listDoctorViews').contains(view)) return;
    c.server.list('listRecordAccesses').insert(0, {
      'id': id,
      'viewerName': doctor['name'],
      'viewerKind': 'doctor',
      'organisation': doctor['hospital'],
      'action': 'viewed',
      'kinds': ['wellness'],
      'at': at,
      'allowedBy': 'consent',
      'accessEndsAt': view['endsAt'],
    });
  });
}

/// The person looks at their own page, or a doctor in the clinic at the one of a patient. That one is the sample.
Object? _view(MockCall c) {
  final id = c.path['viewId'], patients = c.server.live<Json>('getDoctorView');
  final open = [..._views(c), if (lasts(c, patients)) patients];
  final view = open.where((v) => v['id'] == id).firstOrNull;
  if (view != null) return view;
  throw id == patients['id'] || _shared(c).contains(id) ? const No('view_ended') : const No.notFound('view_not_found');
}
