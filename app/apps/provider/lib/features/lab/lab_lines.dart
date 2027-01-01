import 'package:flutter/foundation.dart';

import 'lab_controller.dart';

/// One line of a report before its value is known: the unit, the usual range, and the limits past which a doctor is called at once.
@immutable
class LabLine {
  const LabLine(this.name, this.unit, this.lo, this.hi, {this.critLo, this.critHi});
  final String name, unit;
  final double lo, hi;

  /// The limits of this lab. Null: it has none on that side.
  final double? critLo, critHi;

  LabValue withValue(double value, {double? last}) =>
      LabValue(name, value, unit, lo, hi, last: last, critLo: critLo, critHi: critHi);
}

/// What a person who walks in can ask for. The list is a sample: each lab has its own.
const labTests = ['Blood count', 'Sugar', 'Kidney panel', 'Liver panel', 'Thyroid'];

/// The lines of a test, for a grown-up. Empty: its result is written in words, such as a culture. Ranges and limits are samples, as each lab sets
/// its own, also for children. For a clinician to confirm.
List<LabLine> linesOf(String test, {required String sex}) {
  final man = sex == 'male';
  return switch (test) {
    'Blood count' => [
      LabLine('Haemoglobin', 'g/dL', man ? 13 : 12, man ? 17 : 15.5, critLo: 7),
      const LabLine('White cells', '10³/µL', 4, 11),
      const LabLine('Platelets', '10³/µL', 150, 410, critLo: 50),
    ],
    'Sugar' => const [
      LabLine('Fasting sugar', 'mg/dL', 70, 100, critLo: 50, critHi: 400),
      LabLine('HbA1c', '%', 4, 5.6),
    ],
    'Kidney panel' => [
      const LabLine('Potassium', 'mmol/L', 3.5, 5.1, critLo: 2.5, critHi: 6),
      LabLine('Creatinine', 'mg/dL', man ? .7 : .6, man ? 1.3 : 1.1),
      const LabLine('Urea', 'mg/dL', 17, 43),
      const LabLine('Sodium', 'mmol/L', 135, 145, critLo: 120, critHi: 160),
    ],
    'Liver panel' => const [
      LabLine('Bilirubin', 'mg/dL', .3, 1.2),
      LabLine('ALT', 'U/L', 7, 55),
      LabLine('AST', 'U/L', 8, 48),
      LabLine('Alkaline phosphatase', 'U/L', 40, 129),
      LabLine('Albumin', 'g/dL', 3.5, 5),
    ],
    'Thyroid' => const [LabLine('TSH', 'mIU/L', .4, 4.5)],
    _ => const [],
  };
}
