import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// A vaccine on the card of a child.
@immutable
class Vaccine {
  const Vaccine(this.id, this.name, this.when, {this.due = false, this.givenAt, this.batch});
  final String id, name;

  /// "At 10 years", "At birth".
  final String when;
  final bool due;
  final DateTime? givenAt;
  final String? batch;
}

/// Somebody under 18: who answers for them, how they grow, their vaccines. Every range and every vaccine is a sample, for a clinician to
/// confirm. Who may agree for a child, and how that is checked, is for a lawyer to confirm.
@immutable
class ChildFile {
  const ChildFile(
    this.id,
    this.visitId,
    this.name,
    this.age, {
    required this.guardian,
    required this.relation,
    required this.phone,
    required this.weights,
    required this.weightRange,
    required this.heightRange,
    required this.vaccines,
    required this.given,
  });
  final String id, visitId, name, guardian, relation, phone;
  final int age;

  /// Of each year, in kg, the newest last.
  final List<double> weights;

  /// What is usual at this age, in kg and in cm.
  final (double lo, double hi) weightRange, heightRange;
  final List<Vaccine> vaccines;

  /// How many vaccines are on the card already.
  final int given;

  ChildFile withVaccine(Vaccine v) => ChildFile(
    id,
    visitId,
    name,
    age,
    guardian: guardian,
    relation: relation,
    phone: phone,
    weights: weights,
    weightRange: weightRange,
    heightRange: heightRange,
    vaccines: vaccines.withOne((o) => o.id == v.id, (_) => v),
    given: given + 1,
  );
}

final childrenProvider = AsyncNotifierProvider<ChildrenKeeper, List<ChildFile>>(ChildrenKeeper.new);

class ChildrenKeeper extends SampleDesk<List<ChildFile>> {
  @override
  List<ChildFile> filled() => const [
    ChildFile(
      'kavya',
      'v-kavya',
      'Kavya Rao',
      8,
      guardian: 'Asha Rao',
      relation: 'mother',
      phone: '90000 03318',
      weights: [15.8, 17.6, 19.4, 21.7, 24.5],
      weightRange: (20, 31),
      heightRange: (117, 137),
      given: 14,
      vaccines: [
        Vaccine('typhoid', 'Typhoid', 'Not on the card', due: true),
        Vaccine('hpv', 'HPV', 'From 9 years'),
        Vaccine('tdap', 'Tdap', 'At 10 years'),
      ],
    ),
  ];
  @override
  List<ChildFile> empty() => const [];

  Future<void> give(String child, Vaccine v, {required String batch}) => change(
    (all) => all.withOne(
      (c) => c.id == child,
      (c) => c.withVaccine(Vaccine(v.id, v.name, v.when, givenAt: ref.read(clockProvider).now(), batch: batch)),
    ),
  );
}
