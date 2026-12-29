import 'package:emd_core/emd_core.dart';

/// One value a day up to today, oldest first, at the same time each day.
List<Reading> _daily(
  Day today,
  String id,
  int minute,
  List<num> values, {
  List<num>? low,
  Source source = Source.person,
}) => [
  for (final (i, v) in values.indexed)
    Reading(measure: id, at: today.add(i - values.length + 1).at(minute), value: v, low: low?[i], source: source),
];

Reading _once(Day day, String id, num value, {int minute = 600, Source source = Source.person, String? record}) =>
    Reading(measure: id, at: day.at(minute), value: value, source: source, recordId: record);

/// Two weeks of made-up readings of the made-up person.
List<Reading> sampleReadings(DateTime now) {
  final today = now.indiaDay;
  return [
    ..._daily(today, 'hr', 560, [74, 72, 75, 71, 73, 70, 69, 72, 70, 68, 71, 67, 69, 68], source: Source.watch),
    ..._daily(
      today,
      'bp',
      485,
      [131, 128, 130, 127, 126, 129, 125, 127, 124, 126, 123, 125, 124, 124],
      low: [84, 82, 83, 81, 82, 80, 81, 80, 79, 80, 78, 80, 79, 79],
      source: Source.cuff,
    ),
    ..._daily(today, 'glucose', 460, [
      121,
      118,
      124,
      115,
      117,
      112,
      119,
      114,
      116,
      109,
      108,
      116,
      113,
      112,
    ], source: Source.meter),
    ..._daily(today, 'steps', 780, [
      5200,
      7100,
      6400,
      4800,
      8200,
      7600,
      3900,
      6800,
      7200,
      5900,
      6100,
      8400,
      7000,
      6420,
    ], source: Source.watch),
    // the phone counts them too, and misses those without it
    ..._daily(today, 'steps', 780, [
      4900,
      6700,
      6100,
      4300,
      7800,
      7300,
      3500,
      6600,
      6900,
      5200,
      5800,
      7900,
      6500,
      6050,
    ], source: Source.phone),
    ..._daily(today, 'activeMinutes', 780, [
      18,
      35,
      30,
      12,
      42,
      38,
      8,
      32,
      36,
      25,
      28,
      45,
      34,
      31,
    ], source: Source.watch),
    ..._daily(today, 'temp', 480, [36.7, 36.8, 36.6, 36.9, 36.8, 36.7, 36.8, 37.0, 36.8, 36.7, 36.8, 36.9, 36.7, 36.8]),
    ..._daily(today, 'sleep', 411, [
      366,
      432,
      408,
      354,
      444,
      474,
      390,
      372,
      426,
      414,
      438,
      384,
      420,
      402,
    ], source: Source.watch),
    ..._daily(today, 'sleepDeep', 411, [58, 82, 74, 51, 88, 96, 66, 60, 80, 78, 85, 62, 79, 70], source: Source.watch),
    ..._daily(today, 'oxygen', 411, [97, 98, 97, 96, 97, 98, 97], source: Source.watch),
    ..._daily(today, 'breaths', 411, [15, 14, 15, 16, 15, 14, 15], source: Source.watch),
    // once a week, on the scale, and this week not yet
    for (final (i, kg) in [80.2, 80.0, 79.6, 79.8, 79.4, 79.1, 79.2, 78.8, 78.9, 78.5, 78.4, 78.2, 78.1, 78.0].indexed)
      _once(today.add((i - 13) * 7 - 9), 'weight', kg, minute: 420, source: Source.scale),
    for (final (i, mood) in [0, 1, 0, 0, 1].indexed) _once(today.add(i - 5), 'mood', mood, minute: 450),
    for (final (i, energy) in [1, 1, 0, 0, 1].indexed) _once(today.add(i - 5), 'energy', energy, minute: 450),
    _once(today.add(-1), 'sleepSaid', 1, minute: 450),
    _once(today.add(-20), 'waist', 94),
    _once(today.add(-9), 'glucoseAfter', 156, minute: 840, source: Source.meter),
    // from the lab reports in the records
    _once(Day(2026, 2, 11), 'hba1c', 6.4, source: Source.lab, record: 'a1c-february'),
    _once(Day(2026, 6, 10), 'ldl', 92, source: Source.lab, record: 'lipid'),
    _once(Day(2026, 3, 18), 'vitaminD', 18, source: Source.lab, record: 'vitd'),
    _once(Day(2026, 1, 14), 'ecg', 1, source: Source.clinic, record: 'ecg'),
    _once(Day(2026, 2, 16), 'eyeCheck', 1, source: Source.clinic, record: 'eye-exam'),
    _once(Day(2026, 3, 24), 'dentist', 1, source: Source.clinic, record: 'dental-cleaning'),
    _once(Day(2025, 10, 9), 'fluShot', 1, source: Source.clinic, record: 'influenza'),
    _once(Day(2025, 2, 20), 'footCheck', 1, source: Source.clinic),
  ]..sort((a, b) => a.at.compareTo(b.at));
}

/// Made-up targets. A clinician has to set the real ones for each person.
Map<String, Target> sampleTargets(DateTime now) => {
  'glucose': const Target(low: 80, high: 110, fasting: true, setBy: 'Dr. Amita Rao'),
  'glucoseAfter': const Target(high: 180, setBy: 'Dr. Amita Rao'),
  'hba1c': const Target(high: 7, setBy: 'Dr. Amita Rao'),
  'bp': const Target(low: 90, high: 130, secondHigh: 85, setBy: 'Dr. Amita Rao'),
  'hr': const Target(low: 60, high: 100, atRest: true),
  'oxygen': const Target(low: 94),
  'temp': const Target(low: 36.1, high: 37.2),
  'ldl': const Target(high: 100),
  'vitaminD': const Target(low: 30, high: 100),
  'weight': Target(goal: 75, goalBy: DateTime.utc(now.year, 8)),
  'steps': const Target(goal: 8000),
  'activeMinutes': const Target(goal: 30),
  'sleep': const Target(goal: 450),
};
