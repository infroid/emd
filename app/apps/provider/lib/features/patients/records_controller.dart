import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// One number that is followed over time, with the values of the last visits.
typedef Followed = ({String name, String value, String unit, List<double> values, double? lo, double? hi, bool high});

/// Something that happened: a visit, a report, a stay.
typedef RecordLine = ({Obj obj, String title, String sub, String when});

/// A patient of this doctor, as the clinic knows them.
@immutable
class PatientRecord {
  const PatientRecord(
    this.id,
    this.name,
    this.age,
    this.sex, {
    required this.last,
    this.about = const [],
    this.allergy,
    this.medicines = const [],
    this.followed = const [],
    this.lines = const [],
    this.back,
    this.lateBack = false,
    this.shares = false,
  });
  final String id, name, sex, last;
  final int age;

  /// Written down by a doctor, never guessed.
  final List<String> about;

  /// Null: asked, and there is none.
  final String? allergy;
  final List<(String name, String how)> medicines;
  final List<Followed> followed;
  final List<RecordLine> lines;

  /// When they should come back, and whether that day has passed.
  final String? back;
  final bool lateBack;

  /// Shares the page they track themselves.
  final bool shares;
}

final recordsProvider = AsyncNotifierProvider<RecordsKeeper, List<PatientRecord>>(RecordsKeeper.new);

class RecordsKeeper extends SampleDesk<List<PatientRecord>> {
  @override
  List<PatientRecord> filled() => const [
    PatientRecord(
      'sunita',
      'Sunita Deshmukh',
      52,
      'female',
      last: '29 May',
      about: ['Diabetes', 'High BP'],
      allergy: 'Penicillin',
      back: '12 Jun',
      shares: true,
      medicines: [('Telmisartan 20 mg', '1 in the morning'), ('Metformin 500 mg', '1 after breakfast, 1 after dinner')],
      followed: [
        (
          name: 'BP',
          value: '148/92',
          unit: 'mmHg',
          values: [138, 142, 139, 146, 151, 148],
          lo: 90,
          hi: 140,
          high: true,
        ),
        (name: 'HbA1c', value: '8.1', unit: '%', values: [7.2, 7.4, 7.9, 8.1], lo: 4, hi: 7, high: true),
        (name: 'Weight', value: '68', unit: 'kg', values: [70, 69.5, 69, 68.4, 68], lo: null, hi: null, high: false),
      ],
      lines: [
        (obj: Obj.stethoscope, title: 'Visit, dizzy in the morning', sub: 'Dr. Meera Nair', when: '29 May'),
        (obj: Obj.lab, title: 'HbA1c, sugar', sub: '2 above the range', when: '27 May'),
        (obj: Obj.stethoscope, title: 'Visit, BP check', sub: 'Dr. Meera Nair', when: '2 Mar'),
        (obj: Obj.xray, title: 'ECG', sub: 'No change', when: '14 Jan'),
      ],
    ),
    PatientRecord(
      'arjun',
      'Arjun Mehta',
      34,
      'male',
      last: '3 Jun',
      about: ['Asthma'],
      back: '1 Jun',
      lateBack: true,
      medicines: [('Budesonide inhaler', '2 puffs, morning and night')],
      followed: [
        (name: 'Peak flow', value: '410', unit: 'L/min', values: [380, 390, 405, 410], lo: 400, hi: 600, high: false),
      ],
      lines: [(obj: Obj.stethoscope, title: 'Visit, cough at night', sub: 'Dr. Meera Nair', when: '3 Jun')],
    ),
    PatientRecord(
      'kavya',
      'Kavya Rao',
      29,
      'female',
      last: '8 Jun',
      lines: [(obj: Obj.stethoscope, title: 'Visit, fever', sub: 'Dr. Meera Nair', when: '8 Jun')],
    ),
    PatientRecord(
      'rohit',
      'Rohit Joshi',
      61,
      'male',
      last: '20 May',
      about: ['Heart failure', 'High BP'],
      back: '5 Jun',
      lateBack: true,
      medicines: [('Furosemide 40 mg', '1 in the morning'), ('Ramipril 5 mg', '1 at night')],
      followed: [
        (name: 'Weight', value: '81.6', unit: 'kg', values: [79.8, 80.1, 80.0, 81.6], lo: null, hi: 80.5, high: true),
      ],
      lines: [(obj: Obj.stethoscope, title: 'Visit, swollen feet', sub: 'Dr. Meera Nair', when: '20 May')],
    ),
    PatientRecord('meena', 'Meena Joshi', 45, 'female', last: '5 Jun', about: ['Thyroid']),
  ];
  @override
  List<PatientRecord> empty() => const [];
}

/// A report that came in and that nobody has read yet.
@immutable
class NewReport {
  const NewReport(this.id, this.patient, this.name, this.when, this.results, {this.seen = false});
  final String id, patient, name, when;
  final List<LabResult> results;
  final bool seen;

  int get off => results.where((r) => r.off).length;
  bool get urgent => results.any((r) => r.urgent);
}

/// One value with the range that the lab has printed beside it.
@immutable
class LabResult {
  const LabResult(this.name, this.value, this.unit, this.lo, this.hi, {this.urgent = false});
  final String name, unit;
  final double value, lo, hi;

  /// The lab called because of it.
  final bool urgent;
  bool get off => value < lo || value > hi;
}

final reportsProvider = AsyncNotifierProvider<ReportsKeeper, List<NewReport>>(ReportsKeeper.new);

class ReportsKeeper extends SampleDesk<List<NewReport>> {
  @override
  List<NewReport> filled() => const [
    NewReport('r1', 'Rohit Joshi', 'Potassium, kidney', '12:20 PM', [
      LabResult('Potassium', 6.2, 'mmol/L', 3.5, 5.1, urgent: true),
      LabResult('Creatinine', 1.6, 'mg/dL', .7, 1.3),
      LabResult('Sodium', 138, 'mmol/L', 135, 145),
    ]),
    NewReport('r2', 'Sunita Deshmukh', 'Sugar, HbA1c', '11:05 AM', [
      LabResult('Fasting sugar', 162, 'mg/dL', 70, 100),
      LabResult('HbA1c', 8.1, '%', 4, 5.6),
    ]),
    NewReport('r3', 'Meena Joshi', 'Thyroid', '10:40 AM', [LabResult('TSH', 3.1, 'mIU/L', .4, 4.5)]),
  ];
  @override
  List<NewReport> empty() => const [];

  Future<void> read(String id) => change(
    (all) => all.withOne((r) => r.id == id, (r) => NewReport(r.id, r.patient, r.name, r.when, r.results, seen: true)),
  );
}
