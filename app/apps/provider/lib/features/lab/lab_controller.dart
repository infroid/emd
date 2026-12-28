import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// The way of a tube through the lab.
enum TubeStage { collected, received, running, checked, released }

/// One value of a report, with the range for this age and sex.
@immutable
class LabValue {
  const LabValue(this.name, this.value, this.unit, this.lo, this.hi, {this.last, this.critical = false});
  final String name, unit;
  final double value, lo, hi;

  /// The value of the time before.
  final double? last;

  /// So far out that a doctor is called at once.
  final bool critical;
  bool get off => value < lo || value > hi;

  LabValue withValue(double value) => LabValue(name, value, unit, lo, hi, last: last, critical: critical);
}

@immutable
class Tube {
  const Tube(
    this.id,
    this.name,
    this.age,
    this.sex,
    this.tests,
    this.stage,
    this.due, {
    this.where,
    this.trouble,
    this.late = false,
    this.values = const [],
    this.called = false,
    this.by,
  });
  final String id, name, sex, tests;
  final int age, due;
  final TubeStage stage;

  /// "Machine 1", "rack B, 7".
  final String? where;

  /// What stops it: clotted, too little.
  final String? trouble;
  final bool late;
  final List<LabValue> values;

  /// The doctor was reached about a critical value.
  final bool called;

  /// Who did the first check.
  final String? by;

  bool get critical => values.any((v) => v.critical);
  int get off => values.where((v) => v.off).length;

  Tube copyWith({TubeStage? stage, List<LabValue>? values, bool? called, String? by}) => Tube(
    id,
    name,
    age,
    sex,
    tests,
    stage ?? this.stage,
    due,
    where: where,
    trouble: trouble,
    late: late,
    values: values ?? this.values,
    called: called ?? this.called,
    by: by ?? this.by,
  );
}

final tubesProvider = AsyncNotifierProvider<TubesKeeper, List<Tube>>(TubesKeeper.new);

/// Ranges and limits are samples. Each lab sets its own. For a clinician to confirm.
class TubesKeeper extends SampleDesk<List<Tube>> {
  static const kidney = [
    LabValue('Potassium', 6.4, 'mmol/L', 3.5, 5.1, last: 4.6, critical: true),
    LabValue('Creatinine', 1.9, 'mg/dL', .7, 1.3, last: 1.2),
    LabValue('Urea', 58, 'mg/dL', 17, 43, last: 36),
    LabValue('Sodium', 134, 'mmol/L', 135, 145, last: 139),
  ];
  static const _blood = [
    LabValue('Haemoglobin', 11.2, 'g/dL', 12, 15.5, last: 11.6),
    LabValue('White cells', 7.4, '10³/µL', 4, 11, last: 6.9),
    LabValue('Platelets', 238, '10³/µL', 150, 410, last: 251),
  ];
  static const _sugar = [
    LabValue('Fasting sugar', 162, 'mg/dL', 70, 100, last: 148),
    LabValue('HbA1c', 8.1, '%', 4, 5.6, last: 7.9),
  ];

  @override
  List<Tube> filled() => const [
    Tube(
      '4471',
      'Prakash Jadhav',
      61,
      'male',
      'Kidney panel',
      TubeStage.checked,
      780,
      values: kidney,
      by: 'Nilesh Gore',
    ),
    Tube('4468', 'Sunita Deshmukh', 52, 'female', 'Sugar', TubeStage.checked, 800, values: _sugar, by: 'Nilesh Gore'),
    Tube(
      '4473',
      'Rekha Patil',
      52,
      'female',
      'Blood count',
      TubeStage.running,
      810,
      where: 'Machine 2',
      values: _blood,
    ),
    Tube('4475', 'Aarohi Kale', 6, 'female', 'Blood count', TubeStage.received, 770, trouble: 'clotted', late: true),
    Tube('4476', 'Vikas More', 29, 'male', 'Liver panel', TubeStage.received, 840, where: 'Rack B, 7'),
    Tube('4459', 'Imran Shaikh', 45, 'male', 'Thyroid', TubeStage.running, 1080, where: 'Suvidha Lab'),
    Tube('4479', 'Kavita Joshi', 61, 'female', 'Sputum', TubeStage.collected, 900, where: 'Ward B'),
    Tube('4462', 'Meena Joshi', 45, 'female', 'Thyroid', TubeStage.released, 700),
  ];
  @override
  List<Tube> empty() => const [];

  Future<void> _one(String id, Tube Function(Tube t) to) => change((all) => all.withOne((t) => t.id == id, to));

  Future<void> move(String id, TubeStage stage) => _one(id, (t) => t.copyWith(stage: stage));

  /// The first of the two checks: the technician's.
  Future<void> firstCheck(String id, List<LabValue> values, String by) =>
      _one(id, (t) => t.copyWith(stage: TubeStage.checked, values: values, by: by));
  Future<void> called(String id) => _one(id, (t) => t.copyWith(called: true));
}

/// Somebody the technician goes to with the box.
@immutable
class Collection {
  const Collection(this.id, this.name, this.age, this.place, this.at, this.tubes, {this.note, this.done = 0});

  /// The bed, or `h1` for a home.
  final String id, name, place;
  final int age, at, done;
  final List<(String colour, String test)> tubes;
  final String? note;

  bool get isDone => done == tubes.length;
}

final roundProvider = AsyncNotifierProvider<RoundKeeper, List<Collection>>(RoundKeeper.new);

class RoundKeeper extends SampleDesk<List<Collection>> {
  static const _yellow = ('yellow', 'Kidney panel'), _purple = ('purple', 'Blood count'), _grey = ('grey', 'Sugar');

  @override
  List<Collection> filled() => const [
    Collection('301', 'Deepa Sawant', 44, 'Ward B', 780, [_purple], done: 1),
    Collection('314', 'Sara Fernandes', 31, 'Ward B', 790, [_yellow, _purple], note: 'bleeds'),
    Collection('320', 'Salim Qazi', 55, 'Ward B', 800, [_grey]),
    Collection('h1', 'Shanta Bapat', 74, 'Kothrud, 1.8 km', 870, [_yellow, _purple]),
    Collection('h2', 'Mohan Rane', 66, 'Karve Nagar, 3.1 km', 900, [_grey]),
  ];
  @override
  List<Collection> empty() => const [];

  Future<void> took(String id) => change(
    (all) => all.withOne(
      (c) => c.id == id,
      (c) => Collection(c.id, c.name, c.age, c.place, c.at, c.tubes, note: c.note, done: c.done + 1),
    ),
  );
}
