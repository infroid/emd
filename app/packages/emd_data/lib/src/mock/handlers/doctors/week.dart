import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';
import 'visits.dart';

/// The next 7 days of a doctor. Every doctor keeps the hours of Dr. Rao's sample week, from their own first free time
/// on. None at all while the doctor is not verified.
Iterable<(Day, List<DateTime>)> _week(MockCall c, Json doctor) sync* {
  final opens = DateTime.tryParse('${doctor['nextFreeAt']}'), now = c.now;
  if (opens == null) return;
  final hours = {
    for (final day in c.server.list('listFreeTimes'))
      Day.parse(day['date'] as String).weekday: [
        for (final time in (day['times'] as List).cast<Json>()) DateTime.parse(time['startsAt'] as String).minuteOfDay,
      ],
  };
  for (var i = 0; i <= 7; i++) {
    final day = now.indiaDay.add(i), minutes = hours[day.weekday];
    if (minutes == null) continue;
    final times = [if (opens.indiaDay == day) opens, ...minutes.map(day.at).where((at) => at.isAfter(opens))];
    yield (day, times.where((at) => at.isAfter(now)).toList());
  }
}

List<Json> freeDays(MockCall c, Json doctor, Json fee) {
  if (fee['kind'] == 'chat') throw const No('kind_not_offered');
  return [
    for (final (day, times) in _week(c, doctor))
      {
        'date': day.iso,
        'times': [
          for (final at in times) {'startsAt': stamp(at), 'clash': ?clashAt(c, at, fee['minutes'] as int?)},
        ],
      },
  ];
}

/// The first time that the person can really book.
DateTime? nextFree(MockCall c, Json doctor, Json fee) {
  for (final (_, times) in _week(c, doctor)) {
    for (final at in times) {
      if (clashAt(c, at, fee['minutes'] as int?) == null) return at;
    }
  }
  return null;
}

/// The time that was asked for, if it can be booked.
DateTime takeTime(MockCall c, Json doctor, Json fee) {
  final asked = DateTime.tryParse('${c.body['startsAt']}');
  final free = _week(c, doctor).any((day) => day.$2.contains(asked));
  if (asked == null || !free) throw const No('slot_taken');
  if (clashAt(c, asked, fee['minutes'] as int?) != null) throw const No('visit_clash');
  return asked;
}

/// The person's own visit that lies over this time.
Json? clashAt(MockCall c, DateTime from, int? minutes) {
  final to = from.add(Duration(minutes: minutes ?? 0));
  for (final visit in visitsOf(c)) {
    if (visit['status'] != 'booked' || visit['startsAt'] == null) continue;
    if (from.isBefore(endOf(visit)) && to.isAfter(startOf(visit))) {
      return {'visitId': visit['id'], 'doctorName': (visit['doctor'] as Json)['name']};
    }
  }
  return null;
}
