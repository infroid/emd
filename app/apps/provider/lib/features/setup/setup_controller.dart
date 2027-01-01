import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';

/// What has to be done before a clinic can see its first patient, in this order. The last three can wait.
enum SetupStep {
  you('suYou', 3),
  clinic('suClinic', 2),
  hours('suHours', 3),
  fee('suFee', 2),
  poster('suPoster', 3),
  helper('suHelper', 2),
  patients('suImport', 4);

  const SetupStep(this.page, this.minutes);
  final String page;
  final int minutes;

  bool get needed => index <= fee.index;
}

/// Morning or evening, in minutes since midnight. Null: closed then.
typedef Opening = ({int from, int to});

@immutable
class ClinicSetup {
  const ClinicSetup({
    this.done = const {},
    this.doctor = '',
    this.council = '',
    this.number = '',
    this.degree = '',
    this.field = '',
    this.photo = false,
    this.name = '',
    this.city = '',
    this.address = '',
    this.days = const {1, 2, 3, 4, 5, 6},
    this.morning = const (from: 9 * 60 + 30, to: 13 * 60),
    this.evening = const (from: 17 * 60, to: 20 * 60),
    this.minutes = 15,
    this.walkIns = true,
    this.freeDays = 7,
    this.upi = '',
    this.helper = '',
  });

  /// The places of the samples, for everybody who opens a step from the settings later on.
  static ClinicSetup sampleOf(Firm firm) => firm == Firm.own ? _nair : _asha;

  static const _asha = ClinicSetup(
    done: {...SetupStep.values},
    doctor: 'Dr. Arjun Kulkarni',
    council: 'Maharashtra Medical Council',
    number: '00001',
    degree: 'MBBS, MD',
    field: 'General medicine',
    photo: true,
    name: 'Asha Clinic',
    city: 'Pune',
    address: '12 Baner Road',
    upi: 'ashaclinic@example',
    helper: 'Sana Shaikh',
  );
  static const _nair = ClinicSetup(
    done: {...SetupStep.values},
    doctor: 'Dr. Meera Nair',
    council: 'Maharashtra Medical Council',
    number: '00000',
    degree: 'MBBS, MD',
    field: 'General medicine',
    photo: true,
    name: 'Nair Family Clinic',
    city: 'Pune',
    address: 'Shop 4, Lakshmi Road',
    upi: 'nairclinic@example',
    helper: 'Ramesh Patil',
  );

  final Set<SetupStep> done;
  final String doctor, council, number, degree, field, name, city, address, upi, helper;
  final bool photo, walkIns;
  final Set<int> days;
  final Opening? morning, evening;

  /// How long one visit is.
  final int minutes;

  /// A second visit within so many days is free. What the first one costs stands in the price list.
  final int freeDays;

  bool get canOpen => SetupStep.values.every((s) => !s.needed || done.contains(s));
  SetupStep? get nextStep => SetupStep.values.where((s) => !done.contains(s)).firstOrNull;

  /// Places in one day, from the hours and the length of a visit.
  int get places => [
    for (final o in [morning, evening])
      if (o != null) (o.to - o.from) ~/ minutes,
  ].fold(0, (a, b) => a + b);

  ClinicSetup copyWith({
    Set<SetupStep>? done,
    String? doctor,
    String? council,
    String? number,
    String? degree,
    String? field,
    bool? photo,
    String? name,
    String? city,
    String? address,
    Set<int>? days,
    Opening? Function()? morning,
    Opening? Function()? evening,
    int? minutes,
    bool? walkIns,
    int? freeDays,
    String? upi,
    String? helper,
  }) => ClinicSetup(
    done: done ?? this.done,
    doctor: doctor ?? this.doctor,
    council: council ?? this.council,
    number: number ?? this.number,
    degree: degree ?? this.degree,
    field: field ?? this.field,
    photo: photo ?? this.photo,
    name: name ?? this.name,
    city: city ?? this.city,
    address: address ?? this.address,
    days: days ?? this.days,
    morning: morning == null ? this.morning : morning(),
    evening: evening == null ? this.evening : evening(),
    minutes: minutes ?? this.minutes,
    walkIns: walkIns ?? this.walkIns,
    freeDays: freeDays ?? this.freeDays,
    upi: upi ?? this.upi,
    helper: helper ?? this.helper,
  );
}

/// The set-up of one place. The one of a doctor alone begins empty, because the door fills the same one: see [draftOf].
final setupProvider = AsyncNotifierProvider.family<SetupKeeper, ClinicSetup, Firm>(SetupKeeper.new);

class SetupKeeper extends SampleDesk<ClinicSetup> {
  SetupKeeper(this.firm);
  final Firm firm;

  @override
  ClinicSetup filled() => firm == Firm.own ? const ClinicSetup() : ClinicSetup.sampleOf(firm);
  @override
  ClinicSetup empty() => const ClinicSetup();

  /// Saves one step and ticks it. Somebody who [isNew] begins with nothing, see [draftOf].
  Future<void> finish(SetupStep step, ClinicSetup Function(ClinicSetup now) next, {required bool isNew}) =>
      change((saved) {
        final after = next(draftOf(saved, firm, isNew: isNew));
        return after.copyWith(done: {...after.done, step});
      });
}

/// The set-up as somebody opens it: what they saved, or the sample of their place when they came from its settings.
ClinicSetup draftOf(ClinicSetup? saved, Firm firm, {required bool isNew}) =>
    !isNew && (saved?.done.isEmpty ?? true) ? ClinicSetup.sampleOf(firm) : saved ?? const ClinicSetup();
