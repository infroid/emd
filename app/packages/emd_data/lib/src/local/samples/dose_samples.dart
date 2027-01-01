import 'package:emd_core/emd_core.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../net/api.dart' show mockServerProvider, usesMock;

/// The made-up history belongs to the made-up person of the mock. With a real server, or for a new account, the phone starts empty.
final samplesProvider = Provider<bool>((ref) => usesMock && !ref.watch(mockServerProvider).switches.empty);

/// The alert is in days, for med3, med5 and med7 in the unit of the pack.
final sampleStock = <String, Stock>{
  'med1': const Stock(left: 18, alert: 7),
  'med2': const Stock(left: 12, alert: 7),
  'med3': const Stock(left: 9, alert: 12),
  'med4': const Stock(left: 7, alert: 7),
  'med5': const Stock(left: 1, alert: 20),
  'med6': const Stock(left: 14, alert: 7),
  'med7': const Stock(left: 22, alert: 12),
  'med8': const Stock(left: 7, alert: 5),
  'med9': const Stock(left: 40, alert: 7),
  for (final n in [10, 11, 12, 13, 14]) 'med$n': const Stock(left: 0),
};

/// Medicine, due times, and how many days ago a dose was missed.
const _plan = {
  'med1': (['08:00', '20:00'], {5, 12}),
  'med9': (['09:00'], {3, 8, 11}),
  'med2': (['12:30'], {2}),
  'med3': (['21:00'], {4, 9}),
  'med4': (['21:00'], {2, 10}),
  'med6': (['21:00'], <int>{}),
};

/// Four weeks of doses with a few missed ones, and two of today: 8:06 AM and 9:10 AM.
List<TakenDose> sampleTaken(DateTime now) {
  final today = now.indiaDay;
  TakenDose dose(String id, Day day, int minute, int nth) =>
      TakenDose(medicineId: id, at: day.at(minute), planned: '$id@${day.iso}#$nth');
  return [
    for (var ago = 28; ago > 0; ago--)
      for (final MapEntry(key: id, value: (times, missed)) in _plan.entries)
        for (final (i, time) in times.indexed)
          if (!(missed.contains(ago) && i == times.length - 1)) dose(id, today.add(-ago), minutesOf(time) + 4, i + 1),
    dose('med1', today, 486, 1),
    dose('med9', today, 550, 1),
  ]..sort((a, b) => a.at.compareTo(b.at));
}
