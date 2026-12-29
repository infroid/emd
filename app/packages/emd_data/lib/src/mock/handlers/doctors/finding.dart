import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart' show mergeSort;

import '../../mock_server.dart';
import 'week.dart';

/// Doctors: the search, one of them, when they are free, the saved ones and the main one.
final Map<String, Handler> findingHandlers = {
  'searchDoctors': _search,
  'getDoctor': (c) => _shown(c, doctorOf(c, c.path['doctorId'])),
  'setDoctorSaved': (c) => _shown(c, doctorOf(c, c.path['doctorId'])..['saved'] = c.body['saved']),
  'listFreeTimes': (c) {
    final doctor = doctorOf(c, c.path['doctorId']);
    return freeDays(c, doctor, feeOf(c, doctor, c.ask('kind')));
  },
  'setMainDoctor': (c) => c.server.live<Json>('getPerson')['mainDoctor'] = refOf(verified(c, c.body['doctorId'])),
};

Json doctorOf(MockCall c, Object? id) => c.server.find(c.server.list('searchDoctors'), id as String?);

/// The doctor, for something that only a doctor from the register may do.
Json verified(MockCall c, Object? id) {
  final doctor = doctorOf(c, id);
  return doctor['registration'] == null ? throw const No('doctor_not_verified') : doctor;
}

/// The doctor, named on something else.
Json refOf(Json doctor) => {
  for (final key in const ['id', 'name', 'speciality', 'hospital']) key: doctor[key],
  'verified': doctor['registration'] != null,
};

/// What this kind of visit costs and how long it is.
Json feeOf(MockCall c, Json doctor, Object? kind) =>
    _fees(c, doctor).firstWhere((fee) => fee['kind'] == kind, orElse: () => throw const No('kind_not_offered'));

/// Only visits at the clinic, until doctors can take calls and chats.
List<Json> _fees(MockCall c, Json doctor) => [
  for (final fee in (doctor['fees'] as List).cast<Json>())
    if (c.server.switches.remoteVisits || fee['kind'] == 'in_person') fee,
];
List<String> _cities(MockCall c) => {for (final d in c.server.list('searchDoctors')) ?_city(d)}.toList();

/// Where the search looks. Null: everywhere.
String? _where(MockCall c) {
  final asked = c.ask('city'), home = '${c.server.live<Json>('getPerson')['address']}';
  if (asked != null || c.asked('savedOnly')) return asked == 'all' ? null : asked;
  return _cities(c).where(home.contains).firstOrNull;
}

String? _city(Json doctor) => (doctor['place'] as Json?)?['city'] as String?;
bool _hasHome(MockCall c) => c.server.live<Json>('getPerson')['address'] != null;

/// A doctor as the person sees them now: the next free time moves on with the clock and with what is booked.
Json _shown(MockCall c, Json doctor) {
  final fees = _fees(c, doctor), next = nextFree(c, doctor, fees.first);
  return {
    for (final MapEntry(:key, :value) in doctor.entries)
      if (key != 'nextFreeAt' && (key != 'distanceMetres' || _hasHome(c))) key: key == 'fees' ? fees : value,
    if (next != null) 'nextFreeAt': stamp(next),
  };
}

Object? _search(MockCall c) {
  if (c.ask('sort') == 'nearest' && !_hasHome(c)) throw const No('no_home_address');
  final words = {for (final s in c.server.list('listSpecialities')) s['id']: '${s['name']}\n${s['searchWords']}'};
  final found = [
    for (final d in c.server.list('searchDoctors'))
      if (_fits(c, d, words)) _shown(c, d),
  ];
  final free = [
    for (final d in found)
      if (_freeToday(c, d)) d,
  ];
  final all = c.asked('freeToday') ? free : found;
  mergeSort(all, compare: (a, b) => _rank(c, a).compareTo(_rank(c, b)));
  return {
    ...pageOf(c, all),
    'total': all.length,
    'freeTodayCount': free.length,
    'cities': _cities(c),
    'city': ?_where(c),
  };
}

bool _freeToday(MockCall c, Json doctor) => switch (doctor['nextFreeAt']) {
  final String at => DateTime.parse(at).indiaDay == c.now.indiaDay,
  _ => false,
};

/// Every filter that was asked for fits, but for `freeToday`.
bool _fits(MockCall c, Json d, Map<Object?, String> words) {
  num? least(String name) => num.tryParse(c.ask(name) ?? '');
  bool anyOf(String name, Iterable<Object?> has) => c.query[name]?.any(has.contains) ?? true;
  final kind = c.ask('kind'), where = _where(c);
  final texts = [d['name'], d['hospital'], ...?d['focusAreas'] as List?, words[d['speciality']]];
  return findsWords(c.ask('q') ?? '', texts.cast<String?>()) &&
      anyOf('speciality', [d['speciality']]) &&
      (where == null || _city(d) == where) &&
      anyOf('gender', [d['gender']]) &&
      anyOf('language', d['languages'] as List) &&
      anyOf('degree', (d['degrees'] as List).cast<Json>().map((degree) => degree['name'])) &&
      (kind == null || _fees(c, d).any((fee) => fee['kind'] == kind)) &&
      (!c.asked('verifiedOnly') || d['registration'] != null) &&
      (!c.asked('savedOnly') || d['saved'] == true) &&
      _fee(c, d) <= (least('maxFeePaise') ?? double.infinity) &&
      (d['yearsOfPractice'] as num) >= (least('minYears') ?? 0);
}

/// For the kind that was asked for, or the one that a list shows.
num _fee(MockCall c, Json d) =>
    _fees(c, d).firstWhere((fee) => fee['kind'] == c.ask('kind'), orElse: () => _fees(c, d).first)['feePaise'] as num;

/// Small comes first. The best match is the order of the sample.
num _rank(MockCall c, Json d) => switch (c.ask('sort')) {
  'soonest_free' => DateTime.tryParse('${d['nextFreeAt']}')?.millisecondsSinceEpoch ?? double.infinity,
  'nearest' => d['distanceMetres'] as num? ?? double.infinity,
  'lowest_fee' => _fee(c, d),
  'most_experience' => -(d['yearsOfPractice'] as num),
  _ => 0,
};

/// One page of a long list. The cursor is the id that the page starts with, so a new item on top moves nothing.
Json pageOf(MockCall c, List<Json> all, [int size = 20]) {
  final cursor = c.ask('cursor'), from = cursor == null ? 0 : all.indexWhere((x) => x['id'] == cursor);
  final rest = from < 0 ? const <Json>[] : all.sublist(from);
  return {'items': rest.take(size).toList(), if (rest.length > size) 'next': rest[size]['id']};
}
