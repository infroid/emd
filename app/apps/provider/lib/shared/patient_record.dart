import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';

import 'allergies.dart';
import 'reports.dart';
import 'signed_rx.dart';

/// One number that is followed over time, with the values of the last visits.
typedef Followed = ({String name, String value, String unit, List<double> values, double? lo, double? hi, bool high});

/// One medicine that somebody takes. [from]: the day of an older prescription, when the newest one does not have it.
typedef Taken = ({PrescribedMedicine medicine, Day? from});

/// Something that happened: a visit, a report, a stay. It opens the signed prescription [rx], the [report], the values [results] or [note].
@immutable
class RecordLine {
  const RecordLine(this.obj, this.title, this.sub, this.at, {this.results = const [], this.note})
    : rx = null,
      report = null;
  RecordLine.visit(SignedRx this.rx)
    : obj = Obj.stethoscope,
      title = rx.what,
      sub = rx.doctor,
      at = rx.versions.first.signedAt,
      results = const [],
      note = null,
      report = null;
  RecordLine.report(NewReport this.report)
    : obj = Obj.lab,
      title = report.name,
      sub = '',
      at = report.at,
      results = report.results,
      note = report.did,
      rx = null;
  final Obj obj;
  final String title, sub;
  final DateTime at;
  final SignedRx? rx;
  final NewReport? report;
  final String? note;
  final List<LabResult> results;
}

/// A patient of this doctor, as the clinic knows them. What is kept here is only what no other part holds: the allergies, the signed
/// prescriptions and the reports come from where they were written, so that every page says the same.
@immutable
class PatientRecord {
  const PatientRecord(
    this.id,
    this.name,
    this.age,
    this.sex, {
    required this.phone,
    this.last,
    this.about = const [],
    this.medicines = const [],
    this.stops = const [],
    this.followed = const [],
    this.lines = const [],
    this.back,
    this.shares = false,
    this.allergies = allergiesNotAsked,
    this.taken = const [],
    this.waiting = const [],
    this.lateBack = false,
  });
  final String id, name, sex, phone;
  final int age;

  /// Null: never here before.
  final Day? last;

  /// Written down by a doctor, never guessed.
  final List<String> about;

  /// What they took before the first prescription that is kept, and what a doctor has stopped since.
  final List<PrescribedMedicine> medicines;
  final List<(String medicine, DateTime at)> stops;
  final List<Followed> followed;

  /// The newest first.
  final List<RecordLine> lines;

  /// When they should come back, and whether that day has passed.
  final Day? back;
  final bool lateBack;

  /// Shares the page they track themselves.
  final bool shares;

  final PatientAllergies allergies;
  final List<Taken> taken;

  /// Reports that no doctor has read yet, the dangerous ones first.
  final List<NewReport> waiting;
  bool get isChild => age < 18;
  NewReport? get danger => waiting.where((r) => r.urgent).firstOrNull;

  /// Whether this medicine, or a brand of it, is one that they take.
  bool takes(String medicine) => taken.any((t) => sameMedicine(t.medicine.name, medicine));

  /// By name, by any part of the phone number, or by illness.
  bool answersTo(String typed) {
    final text = typed.trim().toLowerCase(), digits = text.replaceAll(RegExp(r'[\s+-]'), '');
    if (text.isEmpty) return true;
    if (RegExp(r'^\d+$').hasMatch(digits)) return phone.replaceAll(' ', '').contains(digits);
    return [name, ...about].any((t) => t.toLowerCase().contains(text));
  }

  PatientRecord stopped(String medicine, DateTime at) => _copy(stops: [...stops, (medicine, at)], back: back);

  /// With all that was written in other places. [signed] has the newest first.
  PatientRecord joined(PatientAllergies allergies, List<SignedRx> signed, List<NewReport> reports, Day today) {
    final newest = signed.firstOrNull, visit = newest?.versions.first.signedAt.indiaDay;
    final next = newest?.now.nextVisitInDays, due = newest == null ? back : (next == null ? null : visit!.add(next));
    return _copy(
      last: visit ?? last,
      allergies: allergies,
      back: due,
      lateBack: due != null && due < today,
      taken: _takenNow(signed, today),
      followed: [for (final f in followed) _withReports(f, reports)],
      waiting: [...reports.where((r) => r.open)]..sort((a, b) => (b.urgent ? 1 : 0) - (a.urgent ? 1 : 0)),
      lines: [
        for (final rx in signed) RecordLine.visit(rx),
        for (final r in reports)
          if (!r.open) RecordLine.report(r),
        ...lines,
      ]..sort((a, b) => b.at.compareTo(a.at)),
    );
  }

  /// The newest prescription, and what goes on from before without being on it. Left out: a course that is over, and what a doctor has
  /// stopped or taken off. When a medicine counts as taken: for a clinician to confirm.
  List<Taken> _takenNow(List<SignedRx> signed, Day today) {
    var now = <(PrescribedMedicine, DateTime?)>[for (final m in medicines) (m, null)];
    for (final rx in signed.reversed) {
      final at = rx.now.signedAt, fresh = rx.now.medicines;
      now = [
        for (final m in fresh)
          if (m.days == null || at.indiaDay.add(m.days!) > today) (m, at),
        for (final old in now)
          if (!fresh.any((m) => sameMedicine(m.name, old.$1.name))) old,
      ];
    }
    final newest = signed.firstOrNull?.now.signedAt;
    return [
      for (final (m, since) in now)
        if (!stops.any((s) => sameMedicine(s.$1, m.name) && (since == null || s.$2.isAfter(since))))
          (medicine: m, from: since == newest ? null : since?.indiaDay),
    ];
  }

  static Followed _withReports(Followed f, List<NewReport> reports) {
    final since = [
      for (final r in reports.reversed)
        for (final v in r.results)
          if (v.name == f.name) v.value,
    ];
    if (since.isEmpty) return f;
    final high = f.hi != null && since.last > f.hi!;
    return (
      name: f.name,
      value: '${since.last}',
      unit: f.unit,
      values: [...f.values, ...since],
      lo: f.lo,
      hi: f.hi,
      high: high,
    );
  }

  PatientRecord _copy({
    Day? last,
    List<(String, DateTime)>? stops,
    PatientAllergies? allergies,
    Day? back,
    bool lateBack = false,
    List<Taken>? taken,
    List<Followed>? followed,
    List<NewReport>? waiting,
    List<RecordLine>? lines,
  }) => PatientRecord(
    id,
    name,
    age,
    sex,
    phone: phone,
    last: last ?? this.last,
    about: about,
    medicines: medicines,
    stops: stops ?? this.stops,
    followed: followed ?? this.followed,
    lines: lines ?? this.lines,
    back: back,
    lateBack: lateBack,
    shares: shares,
    allergies: allergies ?? this.allergies,
    taken: taken ?? this.taken,
    waiting: waiting ?? this.waiting,
  );
}
