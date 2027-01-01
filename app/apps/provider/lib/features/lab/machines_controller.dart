import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// A machine of the lab, or a lab outside that does the rare tests.
@immutable
class LabMachine {
  const LabMachine(
    this.name,
    this.tests,
    this.does, {
    this.passed,
    this.failed,
    this.control = const [],
    this.outside = false,
  });
  final String name, tests;

  /// The tests by name. No other tube goes on it.
  final Set<String> does;

  /// When the control of today passed or failed, in minutes since midnight. Both null: it was not run yet.
  final int? passed, failed;

  /// The last controls. The first one is what it should be.
  final List<double> control;
  final bool outside;

  /// No tube of a patient runs before the control has passed.
  bool get mayRun => passed != null;
  double get lo => control.first - .5;
  double get hi => control.first + .5;
}

final machinesProvider = AsyncNotifierProvider<MachinesKeeper, List<LabMachine>>(MachinesKeeper.new);

/// Before patients' tubes, each machine runs a control whose value is known. Limits are samples. For a clinician to confirm.
class MachinesKeeper extends SampleDesk<List<LabMachine>> {
  @override
  List<LabMachine> filled() => const [
    LabMachine(
      'Machine 1',
      'Sugar, kidney, liver',
      {'Sugar', 'Kidney panel', 'Liver panel'},
      passed: 485,
      control: [4.0, 4.1, 3.9, 4.0, 4.2, 4.1],
    ),
    LabMachine('Machine 2', 'Blood count', {'Blood count'}, control: [12.1, 12.0, 12.3, 12.2, 12.4]),
    LabMachine('Machine 3', 'Blood count', {'Blood count'}, passed: 490, control: [12.0, 12.1, 11.9, 12.2, 12.0]),
    LabMachine('Suvidha Lab', 'Thyroid, rare tests', {'Thyroid', 'Sputum'}, passed: 500, outside: true),
  ];
  @override
  List<LabMachine> empty() => const [];

  /// The value that the control gave. Outside the limits the machine stands still.
  Future<void> ran(String name, double value, int at) => change(
    (all) => all.withOne((m) => m.name == name, (m) {
      final fits = value >= m.lo && value <= m.hi;
      return LabMachine(
        m.name,
        m.tests,
        m.does,
        passed: fits ? at : null,
        failed: fits ? null : at,
        control: [...m.control, value],
      );
    }),
  );
}
