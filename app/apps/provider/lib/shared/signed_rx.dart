import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'people.dart';
import 'sample_desk.dart';
import 'signed_samples.dart';
import 'vitals.dart';

/// What was signed once. It never changes: a correction is a version of its own.
@immutable
class RxVersion {
  const RxVersion(
    this.number,
    this.signedAt, {
    required this.medicines,
    this.diagnoses = const [],
    this.tests = const [],
    this.testsInMonths,
    this.advice,
    this.nextVisitInDays,
    this.why,
  });
  final int number;
  final DateTime signedAt;
  final List<PrescribedMedicine> medicines;
  final List<VisitDiagnosis> diagnoses;
  final List<String> tests;
  final int? testsInMonths, nextVisitInDays;
  final String? advice;

  /// What was wrong with the version before. Null: the first one.
  final String? why;
}

/// A signed prescription with all its versions, as it is opened again, printed and corrected.
@immutable
class SignedRx {
  const SignedRx(
    this.id,
    this.person,
    this.name, {
    this.age,
    this.sex,
    required this.doctor,
    required this.registration,
    required this.clinic,
    required this.allergies,
    this.vitals = const {},
    this.complaint = '',
    this.found = '',
    required this.versions,
    this.openedByPharmacy,
  });

  factory SignedRx.of(ClinicVisit v, {Map<Vital, double> vitals = const {}, String complaint = '', String found = ''}) {
    final d = v.draft;
    return SignedRx(
      v.id,
      personOf(v.patientId) ?? v.id,
      v.name,
      age: v.age,
      sex: v.sex,
      doctor: v.doctor.name,
      registration: v.registrationNumber,
      clinic: v.doctor.hospital,
      allergies: v.allergies,
      vitals: vitals,
      complaint: complaint,
      found: found,
      versions: [
        RxVersion(
          1,
          v.signedAt!,
          medicines: [for (final m in d.medicines) m.medicine],
          diagnoses: d.diagnoses,
          tests: d.tests,
          testsInMonths: d.testsInMonths,
          advice: d.advice,
          nextVisitInDays: d.nextVisitInDays,
        ),
      ],
    );
  }
  final String id, person, doctor, registration, clinic, complaint, found;
  final String? name;
  final int? age;
  final PatientSex? sex;
  final PatientAllergies allergies;
  final Map<Vital, double> vitals;

  /// The oldest first.
  final List<RxVersion> versions;

  /// A pharmacy has worked with it. Then a correction needs a call too.
  final DateTime? openedByPharmacy;
  RxVersion get now => versions.last;
  DateTime get signedAt => versions.first.signedAt;

  /// Why they came, or what it turned out to be.
  String get what => complaint.isEmpty ? now.diagnoses.firstOrNull?.name ?? '' : complaint;

  SignedRx corrected(RxVersion v) => SignedRx(
    id,
    person,
    name,
    age: age,
    sex: sex,
    doctor: doctor,
    registration: registration,
    clinic: clinic,
    allergies: allergies,
    vitals: vitals,
    complaint: complaint,
    found: found,
    versions: [...versions, v],
    openedByPharmacy: openedByPharmacy,
  );
}

final signedRxProvider = AsyncNotifierProvider<SignedRxKeeper, List<SignedRx>>(SignedRxKeeper.new);

class SignedRxKeeper extends SampleDesk<List<SignedRx>> {
  @override
  List<SignedRx> filled() => signedSamples;
  @override
  List<SignedRx> empty() => const [];

  /// A visit was signed just now.
  Future<void> add(SignedRx rx) => change(
    (all) => [
      rx,
      for (final o in all)
        if (o.id != rx.id) o,
    ],
  );

  Future<void> correct(String id, RxVersion version) =>
      change((all) => all.withOne((r) => r.id == id, (r) => r.corrected(version)));
}
