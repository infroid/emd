import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// How a dose of the round ended. Held and refused need a reason.
enum DoseEnd { open, given, held, refused }

/// One dose that is due at a bed.
@immutable
class DueDose {
  const DueDose(
    this.bed,
    this.name,
    this.strength,
    this.how,
    this.at, {
    this.obj = Obj.tablet,
    this.end = DoseEnd.open,
  });
  final String bed, name, strength, how;

  /// Minutes since midnight.
  final int at;
  final Obj obj;
  final DoseEnd end;

  DueDose ended(DoseEnd end) => DueDose(bed, name, strength, how, at, obj: obj, end: end);
}

final dosesProvider = AsyncNotifierProvider<DosesKeeper, List<DueDose>>(DosesKeeper.new);

/// The medicines of the 1 PM round. Samples, for a clinician to confirm.
class DosesKeeper extends SampleDesk<List<DueDose>> {
  static const _one = 13 * 60;

  @override
  List<DueDose> filled() => const [
    DueDose('306', 'Ondansetron', '4 mg', 'Into the drip', _one, obj: Obj.injection, end: DoseEnd.given),
    DueDose('306', 'Pantoprazole', '40 mg', 'By mouth', _one, end: DoseEnd.held),
    DueDose('307', 'Azithromycin', '500 mg', '1 tablet, by mouth', _one),
    DueDose('307', 'Salbutamol', '2.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
    DueDose('308', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given),
    DueDose('309', 'Paracetamol', '650 mg', '1 tablet, by mouth', _one, end: DoseEnd.given),
    DueDose('311', 'Prednisolone', '20 mg', '1 tablet, after food', _one),
    DueDose('311', 'Budesonide', '0.5 mg', 'Nebuliser', _one, obj: Obj.nebulizer),
  ];
  @override
  List<DueDose> empty() => const [];

  Future<void> end(DueDose dose, DoseEnd end) =>
      change((all) => all.withOne((d) => d.bed == dose.bed && d.name == dose.name, (d) => d.ended(end)));
}

/// Something to do at a bed in this shift.
@immutable
class WardTask {
  const WardTask(this.id, this.bed, this.what, this.at, {this.late = false, this.done = false});
  final String id, bed, what;
  final int at;
  final bool late, done;
}

final tasksProvider = AsyncNotifierProvider<TasksKeeper, List<WardTask>>(TasksKeeper.new);

class TasksKeeper extends SampleDesk<List<WardTask>> {
  @override
  List<WardTask> filled() => const [
    WardTask('t1', '307', 'Vitals again', 13 * 60, late: true),
    WardTask('t2', '307', 'Sputum sample', 13 * 60 + 30),
    WardTask('t3', '307', 'Change the IV line', 16 * 60),
    WardTask('t4', '310', 'Ready for theatre', 14 * 60 + 10),
    WardTask('t5', '309', 'Remove the IV line', 14 * 60 + 45),
    WardTask('t6', '306', 'Fluid chart', 14 * 60),
  ];
  @override
  List<WardTask> empty() => const [];

  Future<void> set(String id, {required bool done}) => change(
    (all) => all.withOne((t) => t.id == id, (t) => WardTask(t.id, t.bed, t.what, t.at, late: t.late, done: done)),
  );
}

/// A line of the vitals with the range of this ward. Outside of it the doctor is called. For a clinician to confirm.
enum Vital {
  oxygen('%', 94, 100, 50, Obj.lungs),
  pulse('', 60, 100, 20, Obj.heart),
  breaths('', 12, 20, 4, Obj.nose),
  heat('°C', 36, 37.5, 30, Obj.thermometer),
  upper('mmHg', 100, 140, 50, Obj.cuff),
  lower('mmHg', 60, 90, 25, Obj.cuff);

  const Vital(this.unit, this.lo, this.hi, this.least, this.obj);
  final String unit;
  final double lo, hi;

  /// Below this it is a slip of the finger.
  final double least;
  final Obj obj;
  bool off(double value) => value < lo || value > hi;
}

/// The last vitals of somebody, by bed or by token.
final vitalsProvider = NotifierProvider<VitalsKeeper, Map<String, Map<Vital, double>>>(VitalsKeeper.new);

class VitalsKeeper extends Notifier<Map<String, Map<Vital, double>>> {
  static const _usual = {
    Vital.oxygen: 97.0,
    Vital.pulse: 78.0,
    Vital.breaths: 16.0,
    Vital.heat: 36.8,
    Vital.upper: 122.0,
    Vital.lower: 78.0,
  };

  @override
  Map<String, Map<Vital, double>> build() => const {
    '307': {Vital.oxygen: 91, Vital.pulse: 112, Vital.breaths: 24, Vital.heat: 38.4, Vital.upper: 104, Vital.lower: 62},
  };

  Map<Vital, double> of(String id) => state[id] ?? _usual;
  void save(String id, Map<Vital, double> values) => state = {...state, id: values};
}

/// Somebody of the clinic's queue whose vitals the doctor wants first.
@immutable
class Waiting {
  const Waiting(this.token, this.name, this.age, this.why, this.at, {this.done = false});
  final String token, name, why;
  final int age, at;
  final bool done;
}

final waitingProvider = AsyncNotifierProvider<WaitingKeeper, List<Waiting>>(WaitingKeeper.new);

class WaitingKeeper extends SampleDesk<List<Waiting>> {
  @override
  List<Waiting> filled() => const [
    Waiting('A12', 'Meena Joshi', 45, 'BP, pulse', 12 * 60 + 50),
    Waiting('C9', 'Kabir Sawant', 1, 'Weight, height', 12 * 60 + 55),
    Waiting('A13', 'Farhan Qureshi', 28, 'Temperature', 13 * 60),
    Waiting('B8', 'Anita Bhosale', 47, 'BP, sugar', 12 * 60 + 40, done: true),
    Waiting('A14', 'Lata Pawar', 59, 'BP, sugar', 13 * 60),
  ];
  @override
  List<Waiting> empty() => const [];

  Future<void> finish(String token) => change(
    (all) => all.withOne((p) => p.token == token, (p) => Waiting(p.token, p.name, p.age, p.why, p.at, done: true)),
  );
}
