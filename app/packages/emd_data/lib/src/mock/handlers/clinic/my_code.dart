import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import '../doctors/queue.dart';

/// The code that a patient gets at the clinic, typed or scanned in the app.
final Map<String, Handler> myCodeHandlers = {'lookUpVisitCode': _look, 'takeVisitCode': _take};

/// The code of the samples that belongs to the person who is signed in, and one that belongs to somebody else.
const _mine = 'K7Q248', _others = '7K2M9Q';

Json _look(MockCall c) {
  final code = '${c.path['code']}'.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
  if (code == _others) throw const No('not_yours');
  if (code != _mine || c.server.keep('codeTaken', () => <String>{}).contains(code)) throw const No('code_ended');
  final today = c.now.indiaDay;
  return c.server.sample('lookUpVisitCode') as Json..addAll({'visitedOn': today.iso, 'nextVisitOn': today.add(14).iso});
}

Object? _take(MockCall c) {
  final found = _look(c), taken = c.server.sample('takeVisitCode') as Json, today = c.now.indiaDay, now = stamp(c.now);
  c.server.keep('codeTaken', () => <String>{}).add(_mine);
  final doctor = found['doctor'] as Json, home = c.server.find(c.server.list('searchDoctors'), doctor['id'] as String);
  final next = today.add(14).at(10 * 60 + 15);
  c.server.list('listRecords').insert(0, {
    'id': taken['recordId'],
    'category': 'visit_notes',
    'kind': 'op_consultation',
    'title': 'Visit at ${found['clinicName']}',
    'issuer': doctor['name'],
    'date': today.iso,
    'state': 'signed',
    'source': 'sent_by_clinic',
    'addedAt': now,
    'note': _note,
  });
  c.server.list('listMedicines').insert(0, _medicine..['addedAt'] = now);
  final there = {
    'doctor': doctor,
    'kind': 'in_person',
    'minutes': 15,
    for (final key in const ['place', 'location']) key: home[key],
  };
  c.server.list('listVisits').addAll([
    {
      ...there,
      'id': taken['visitId'],
      'status': 'done',
      'startsAt': stamp(c.now.subtract(const Duration(hours: 1))),
      'payment': {'method': 'at_clinic', 'state': 'paid', 'amountPaise': 50000, 'chargedPaise': 50000},
      'summaryRecordId': taken['recordId'],
      'prescription': {
        'medicineIds': ['med-asha'],
        'note': 'Telmisartan is new',
      },
    },
    {
      ...there,
      'id': 'v-asha-next',
      'status': 'booked',
      'topic': 'follow_up',
      'startsAt': stamp(next),
      'token': tokenAt(next),
      'payment': {'method': 'at_clinic', 'state': 'waiting', 'amountPaise': 50000, 'chargedPaise': 0},
      'refundRule': {'freeUntil': stamp(next.subtract(const Duration(hours: 2))), 'minDays': 3, 'maxDays': 5},
    },
  ]);
  return taken;
}

/// Made up. For a clinician to confirm.
Json get _note => {
  'summary': 'Your blood pressure is still too high. One new tablet, and a visit in 14 days.',
  'steps': [
    {'kind': 'medicine', 'title': 'Telmisartan 40 mg', 'detail': '1 in the morning, new'},
    {'kind': 'measure', 'title': 'Blood pressure', 'detail': 'Every morning'},
    {'kind': 'test', 'title': 'Creatinine, potassium', 'detail': 'Before the next visit'},
    {'kind': 'next_visit', 'title': 'Dr. Arjun Kulkarni', 'detail': 'In 14 days'},
  ],
  'findings': [
    {'name': 'Came for', 'value': 'Headache, 5 days'},
    {'name': 'Blood pressure', 'value': '152/94'},
    {'name': 'Diagnosis', 'value': 'High blood pressure'},
  ],
  'warning': 'if you have chest pain, weakness on one side, or faint',
};

Json get _medicine => {
  'id': 'med-asha',
  'status': 'active',
  'name': 'Telmisartan',
  'form': 'tablet',
  'strength': '40 mg',
  'amountPerDose': {'amount': 1, 'unit': 'tablet'},
  'route': 'oral',
  'schedule': {
    'kind': 'times_of_day',
    'times': [
      {'partOfDay': 'morning', 'at': '08:00'},
    ],
  },
  'prescriber': {'name': 'Dr. Arjun Kulkarni', 'doctorId': 'arjun-kulkarni'},
  'refillsLeft': 1,
  'pack': {'amount': 30, 'unit': 'tablet'},
};
