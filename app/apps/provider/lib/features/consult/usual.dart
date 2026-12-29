import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Medicines that a doctor often writes together, under a name of their own.
@immutable
class Usual {
  const Usual(this.name, this.medicines);
  final String name;
  final List<PrescribedMedicine> medicines;
}

final usualProvider = AsyncNotifierProvider<UsualKeeper, List<Usual>>(UsualKeeper.new);

/// The doctor makes them, the app offers none of its own. The two here are samples with made-up doses. For a clinician to confirm.
class UsualKeeper extends SampleDesk<List<Usual>> {
  static const _adults = [
    Usual('Sugar, adult', [
      PrescribedMedicine(
        name: 'Metformin',
        strength: '500 mg',
        amount: 1,
        unit: PrescribedUnit.tablet,
        times: [PrescribedTime.morning, PrescribedTime.night],
        food: PrescribedFood.afterFood,
        days: 30,
        ongoing: false,
      ),
    ]),
    Usual('Fever, adult', [
      PrescribedMedicine(
        name: 'Paracetamol',
        strength: '650 mg',
        amount: 1,
        unit: PrescribedUnit.tablet,
        times: [PrescribedTime.morning, PrescribedTime.midday, PrescribedTime.night],
        food: PrescribedFood.afterFood,
        days: 3,
        ongoing: false,
      ),
      PrescribedMedicine(
        name: 'ORS',
        strength: '21 g',
        days: 3,
        ongoing: false,
        instructions: 'As written on the packet',
      ),
    ]),
  ];

  @override
  List<Usual> filled() => _adults;
  @override
  List<Usual> empty() => const [];

  /// Keeps one. The same name again takes the place of the old one.
  Future<void> keep(Usual usual) => change((all) => [...all.where((u) => u.name != usual.name), usual]);

  Future<void> drop(String name) => change((all) => [...all.where((u) => u.name != name)]);
}
