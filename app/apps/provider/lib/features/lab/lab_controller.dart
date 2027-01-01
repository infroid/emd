import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'lab_lines.dart';

export 'lab_lines.dart';

/// The way of a tube through the lab.
enum TubeStage { collected, received, running, checked, released }

/// One value of a report, with the range for this age and sex, and the limits past which a doctor is called at once.
@immutable
class LabValue {
  const LabValue(this.name, this.value, this.unit, this.lo, this.hi, {this.last, this.critLo, this.critHi});
  final String name, unit;
  final double value, lo, hi;

  /// The value of the time before.
  final double? last;

  /// The limits of this lab. Null: it has none on that side.
  final double? critLo, critHi;

  /// So far out that a doctor is called at once.
  bool get critical => (critLo != null && value < critLo!) || (critHi != null && value > critHi!);
  bool get off => value < lo || value > hi;

  LabLine get line => LabLine(name, unit, lo, hi, critLo: critLo, critHi: critHi);
  LabValue withValue(double value) => line.withValue(value, last: last);
}

/// A report that was sent and then found wrong. It stays beside the new one.
@immutable
class OldReport {
  const OldReport(this.name, this.was, this.why, this.by, this.at);
  final String name, why, by;
  final double was;
  final DateTime at;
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
    this.comment,
    this.old = const [],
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

  /// What the pathologist says about the values.
  final String? comment;

  /// The latest first.
  final List<OldReport> old;

  bool get critical => values.any((v) => v.critical);

  /// Values, or words for a test without numbers.
  bool get hasResult => values.isNotEmpty || comment != null;
  int get off => values.where((v) => v.off).length;

  Tube copyWith({
    TubeStage? stage,
    List<LabValue>? values,
    bool? called,
    String? by,
    String? where,
    String? comment,
    List<OldReport>? old,
    bool fresh = false,
  }) => Tube(
    id,
    name,
    age,
    sex,
    tests,
    stage ?? this.stage,
    due,
    where: fresh ? null : where ?? this.where,
    trouble: fresh ? null : trouble,
    late: late,
    values: values ?? this.values,
    called: called ?? this.called,
    by: by ?? this.by,
    comment: comment ?? this.comment,
    old: old ?? this.old,
  );
}

final tubesProvider = AsyncNotifierProvider<TubesKeeper, List<Tube>>(TubesKeeper.new);

/// Ranges and limits are samples. Each lab sets its own. For a clinician to confirm.
class TubesKeeper extends SampleDesk<List<Tube>> {
  static const kidney = [
    LabValue('Potassium', 6.4, 'mmol/L', 3.5, 5.1, last: 4.6, critLo: 2.5, critHi: 6),
    LabValue('Creatinine', 1.9, 'mg/dL', .7, 1.3, last: 1.2),
    LabValue('Urea', 58, 'mg/dL', 17, 43, last: 36),
    LabValue('Sodium', 134, 'mmol/L', 135, 145, last: 139, critLo: 120, critHi: 160),
  ];
  static const _blood = [
    LabValue('Haemoglobin', 11.2, 'g/dL', 12, 15.5, last: 11.6, critLo: 7),
    LabValue('White cells', 7.4, '10³/µL', 4, 11, last: 6.9),
    LabValue('Platelets', 238, '10³/µL', 150, 410, last: 251, critLo: 50),
  ];
  static const _sugar = [
    LabValue('Fasting sugar', 162, 'mg/dL', 70, 100, last: 148, critLo: 50, critHi: 400),
    LabValue('HbA1c', 8.1, '%', 4, 5.6, last: 7.4),
  ];
  static const _thyroid = [LabValue('TSH', 6.1, 'mIU/L', .4, 4.5, last: 5.2)];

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
      where: 'Machine 3',
      values: _blood,
    ),
    Tube('4475', 'Aarohi Kale', 6, 'female', 'Blood count', TubeStage.received, 770, trouble: 'clotted', late: true),
    Tube('4476', 'Vikas More', 29, 'male', 'Liver panel', TubeStage.received, 840, where: 'Rack B, 7'),
    Tube('4459', 'Imran Shaikh', 45, 'male', 'Thyroid', TubeStage.running, 1080, where: 'Suvidha Lab'),
    Tube('4479', 'Kavita Joshi', 61, 'female', 'Sputum', TubeStage.collected, 900, where: 'Ward 3'),
    Tube('4462', 'Meena Joshi', 45, 'female', 'Thyroid', TubeStage.released, 700, values: _thyroid, by: 'Nilesh Gore'),
  ];
  @override
  List<Tube> empty() => const [];

  Future<void> _one(String id, Tube Function(Tube t) to) => change((all) => all.withOne((t) => t.id == id, to));

  Future<void> move(String id, TubeStage stage, {String? where}) =>
      _one(id, (t) => t.copyWith(stage: stage, where: where));

  /// The blood has to be taken once more, under the same number.
  Future<void> again(String id) => _one(id, (t) => t.copyWith(stage: TubeStage.collected, fresh: true));

  /// The first of the two checks: the technician's.
  Future<void> firstCheck(String id, List<LabValue> values, String by, {String? inWords}) =>
      _one(id, (t) => t.copyWith(stage: TubeStage.checked, values: values, by: by, comment: inWords));
  Future<void> called(String id) => _one(id, (t) => t.copyWith(called: true));
  Future<void> comment(String id, String text) => _one(id, (t) => t.copyWith(comment: text));

  /// A new version of a report that is out already. The old value stays to be read, with the reason.
  Future<void> correct(String id, LabValue value, double to, String why, {required String by, required DateTime at}) =>
      _one(
        id,
        (t) => t.copyWith(
          values: t.values.withOne((v) => v.name == value.name, (v) => v.withValue(to)),
          old: [OldReport(value.name, value.value, why, by, at), ...t.old],
          called: false,
        ),
      );

  /// Somebody who came to the counter of the lab: one tube for each test, because not every machine does every test. Which tests share a tube is
  /// for the lab to say.
  Future<void> register(
    String name,
    int age,
    String sex,
    Iterable<String> tests, {
    required int due,
    required String where,
  }) => change((all) {
    final last = all.fold(4479, (n, t) => (int.tryParse(t.id) ?? 0) > n ? int.parse(t.id) : n);
    return [
      for (final (i, test) in tests.indexed)
        Tube('${last + 1 + i}', name, age, sex, test, TubeStage.collected, due, where: where),
      ...all,
    ];
  });
}
