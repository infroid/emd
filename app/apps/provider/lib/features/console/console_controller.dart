import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/emd_look.dart';
import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';

/// What the register of a medical council says about somebody who wants to sign prescriptions.
enum RegisterSays { same, initials, missing }

enum CheckState { open, allowed, asked, called }

@immutable
class DoctorCheck {
  const DoctorCheck(
    this.id,
    this.name,
    this.council,
    this.number,
    this.says,
    this.waits, {
    this.found,
    this.state = CheckState.open,
  });
  final String id, name, council, number;
  final RegisterSays says;

  /// The name in the register, where there is one.
  final String? found;

  /// In minutes. The promise is under an hour in the daytime.
  final int waits;
  final CheckState state;

  DoctorCheck to(CheckState state) => DoctorCheck(id, name, council, number, says, waits, found: found, state: state);
}

final checksProvider = AsyncNotifierProvider<ChecksKeeper, List<DoctorCheck>>(ChecksKeeper.new);

class ChecksKeeper extends SampleDesk<List<DoctorCheck>> {
  static const _mh = 'Maharashtra Medical Council';

  @override
  List<DoctorCheck> filled() => const [
    DoctorCheck('d1', 'Dr. Meera Nair', _mh, '00000', RegisterSays.same, 27, found: 'Meera Nair'),
    DoctorCheck('d2', 'Dr. Imran Shaikh', _mh, '00001', RegisterSays.initials, 19, found: 'Shaikh I. A.'),
    DoctorCheck('d3', 'Dr. Pooja Rane', 'Goa Medical Council', '00002', RegisterSays.missing, 8),
  ];
  @override
  List<DoctorCheck> empty() => const [];

  Future<void> say(String id, CheckState state) => change((all) => all.withOne((d) => d.id == id, (d) => d.to(state)));
}

enum ClinicState { active, trial, late }

/// A clinic as EMD sees it: its settings and its counts. No patient stands in here.
@immutable
class Clinic {
  const Clinic(
    this.id,
    this.name,
    this.city,
    this.doctors,
    this.state, {
    this.ticket,
    this.setUp = 7,
    this.days,
    this.visits = 0,
  });
  final String id, name, city;
  final int doctors, setUp, visits;
  final ClinicState state;

  /// What the clinic wrote to us, in one line.
  final ({String no, String words})? ticket;

  /// Left of the trial.
  final int? days;
}

final clinicsProvider = AsyncNotifierProvider<ClinicsKeeper, List<Clinic>>(ClinicsKeeper.new);

class ClinicsKeeper extends SampleDesk<List<Clinic>> {
  @override
  List<Clinic> filled() => const [
    Clinic(
      'asha',
      'Asha Clinic',
      'Pune',
      4,
      ClinicState.active,
      visits: 212,
      ticket: (no: '2291', words: 'Wrong dose on a PDF'),
    ),
    Clinic(
      'kale',
      'Kale Clinic',
      'Satara',
      2,
      ClinicState.late,
      visits: 96,
      ticket: (no: '2288', words: 'Card failed twice'),
    ),
    Clinic('nair', 'Nair Family Clinic', 'Pune', 1, ClinicState.trial, setUp: 5, days: 13),
    Clinic('joshi', 'Joshi Skin Clinic', 'Nashik', 1, ClinicState.active, visits: 74),
  ];
  @override
  List<Clinic> empty() => const [];
}

/// EMD asks to see one record, for one ticket. It opens only with the owner's yes, shuts by itself, and stands in the log of the patient.
enum GlassStep { reason, waiting, open, shut }

final glassProvider = AsyncNotifierProvider<GlassKeeper, GlassStep>(GlassKeeper.new);

class GlassKeeper extends SampleDesk<GlassStep> {
  /// The clinic of the sample ticket.
  static final _look = emdLookProvider(Firm.clinic);

  @override
  GlassStep filled() => ref.read(_look) == null ? GlassStep.reason : GlassStep.open;
  @override
  GlassStep empty() => filled();

  /// The owner opens it and can end it at any moment.
  @override
  Future<GlassStep> build() {
    ref.listen(_look, (_, until) => state = AsyncData(until == null ? GlassStep.shut : GlassStep.open));
    return super.build();
  }

  Future<void> go(GlassStep step) => change((_) {
    if (step == GlassStep.shut) ref.read(_look.notifier).end();
    return step;
  });
}
