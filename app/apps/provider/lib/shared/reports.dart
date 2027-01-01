import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// A report that came in and that nobody has read yet.
@immutable
class NewReport {
  const NewReport(
    this.id,
    this.person,
    this.patient,
    this.name,
    this.at,
    this.results, {
    this.seen = false,
    this.did,
    this.by,
    this.doneAt,
    this.told = false,
  });

  /// The id of the report, and of the patient.
  final String id, person;
  final String patient, name;
  final DateTime at;
  final List<LabResult> results;
  final bool seen;

  /// What the doctor did about a dangerous value, in words. It stays open until this is written.
  final String? did;

  /// The doctor who has read it, when, and whether the patient was told.
  final String? by;
  final DateTime? doneAt;
  final bool told;

  int get off => results.where((r) => r.off).length;
  LabResult? get danger => results.where((r) => r.urgent).firstOrNull;
  bool get urgent => danger != null;

  /// Still in front of the doctor.
  bool get open => urgent ? did == null : !seen;

  NewReport _done(String by, DateTime at, {String? did, bool told = false}) =>
      NewReport(id, person, patient, name, this.at, results, seen: true, did: did, by: by, doneAt: at, told: told);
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
  List<NewReport> filled() => [
    NewReport('r1', 'rohit', 'Rohit Joshi', 'Potassium, kidney', DateTime.utc(2026, 6, 12, 6, 54), const [
      LabResult('Potassium', 6.2, 'mmol/L', 3.5, 5.1, urgent: true),
      LabResult('Creatinine', 1.6, 'mg/dL', .7, 1.3),
      LabResult('Sodium', 138, 'mmol/L', 135, 145),
    ]),
    NewReport('r2', 'sunita', 'Sunita Deshmukh', 'Sugar, HbA1c', DateTime.utc(2026, 6, 12, 5, 35), const [
      LabResult('Fasting sugar', 162, 'mg/dL', 70, 100),
      LabResult('HbA1c', 8.1, '%', 4, 5.6),
    ]),
    NewReport('r3', 'meena', 'Meena Joshi', 'Thyroid', DateTime.utc(2026, 6, 12, 5, 10), const [
      LabResult('TSH', 3.1, 'mIU/L', .4, 4.5),
    ]),
  ];
  @override
  List<NewReport> empty() => const [];

  /// [by] has read it. It goes to the file of the patient.
  Future<void> read(String id, {required String by, bool told = false}) {
    final now = ref.read(clockProvider).now();
    return change((all) => all.withOne((r) => r.id == id, (r) => r._done(by, now, told: told)));
  }

  /// Closes a dangerous one with what was done.
  Future<void> answer(String id, String did, {required String by}) {
    final now = ref.read(clockProvider).now();
    return change((all) => all.withOne((r) => r.id == id, (r) => r._done(by, now, did: did)));
  }
}
