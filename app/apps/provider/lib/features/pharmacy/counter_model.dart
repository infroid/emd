import 'package:emd_data/emd_data.dart' show AllergyStatus, PatientAllergies;
import 'package:flutter/foundation.dart';

import '../../shared/allergies.dart';
import 'register_controller.dart' show houseAddress;

/// One medicine of a prescription at the counter.
@immutable
class RxLine {
  const RxLine(
    this.name,
    this.times,
    this.need,
    this.rupees, {
    this.from = const {},
    this.pack = 15,
    this.atHome = false,
    this.h1 = false,
    this.part = false,
  });
  final String name;

  /// "1-0-1", as the doctor has written it.
  final String times;
  final int need, rupees, pack;

  /// What was scanned so far, out of which batch. A course can come out of two.
  final Map<String, int> from;
  int get scanned => from.values.fold(0, (a, b) => a + b);

  /// The patient has enough of it.
  final bool atHome;

  /// On the list of medicines that go into a register (Schedule H1).
  final bool h1;

  /// Only what was scanned is given now. The rest stays open on the prescription.
  final bool part;
  bool get whole => atHome || scanned >= need || (part && scanned > 0);

  /// What it costs now, in rupees.
  int get now => atHome ? 0 : (part && scanned < need ? (rupees * scanned / need).round() : rupees);

  /// How many days it lasts. Null: it cannot be read from [times].
  int? get days {
    final each = [for (final n in times.split('-')) int.tryParse(n)];
    if (each.length != 3 || each.contains(null)) return null;
    final aDay = each.fold(0, (a, b) => a + b!);
    return aDay == 0 ? null : (need / aDay).ceil();
  }

  RxLine copyWith({Map<String, int>? from, bool? atHome, bool? part}) => RxLine(
    name,
    times,
    need,
    rupees,
    from: from ?? this.from,
    pack: pack,
    atHome: atHome ?? this.atHome,
    h1: h1,
    part: part ?? this.part,
  );
}

@immutable
class CounterVisit {
  const CounterVisit(
    this.token,
    this.person,
    this.name,
    this.age,
    this.doctor,
    this.lines, {
    this.allergies = allergiesNotAsked,
    this.waits = 0,
    this.given = false,
    this.paper = false,
    this.refill,
    this.address = houseAddress,
  });

  /// [person]: the id of the patient. Somebody with a paper from outside has none yet, and goes by the number at the counter.
  /// [address]: of the doctor, for the H1 register.
  final String token, person, name, doctor, address;
  final int age, waits;

  /// Three answers: to what, none known, and not asked. They come from the record of the patient (`atCounterProvider`).
  final PatientAllergies allergies;
  final List<RxLine> lines;
  final bool given;

  /// The prescription came on paper, from a doctor outside.
  final bool paper;

  /// The request from the patient app that this bag was packed for.
  final String? refill;

  bool get whole => lines.every((l) => l.whole);
  bool get asked => allergies.status != AllergyStatus.notAsked;
  int get sum => lines.fold(0, (a, l) => a + l.now);
  bool get h1 => lines.any((l) => l.h1 && !l.atHome);

  CounterVisit copyWith({List<RxLine>? lines, bool? given, PatientAllergies? allergies}) => CounterVisit(
    token,
    person,
    name,
    age,
    doctor,
    lines ?? this.lines,
    allergies: allergies ?? this.allergies,
    waits: waits,
    given: given ?? this.given,
    paper: paper,
    refill: refill,
    address: address,
  );
}
