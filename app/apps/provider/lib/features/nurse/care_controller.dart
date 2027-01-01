import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/calls.dart';
import '../../shared/sample_desk.dart';
import '../../shared/vitals.dart';

/// Something to do at a bed in this shift.
@immutable
class WardTask {
  const WardTask(this.id, this.bed, this.what, this.at, {this.late = false, this.done = false, this.fluids = false});
  final String id, bed, what;
  final int at;
  final bool late, done;

  /// It is done on the fluid chart, not with a tick.
  final bool fluids;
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
    WardTask('t6', '306', 'Fluid chart', 14 * 60, fluids: true),
  ];
  @override
  List<WardTask> empty() => const [];

  Future<void> set(String id, {required bool done}) => change(
    (all) => all.withOne(
      (t) => t.id == id,
      (t) => WardTask(t.id, t.bed, t.what, t.at, late: t.late, done: done, fluids: t.fluids),
    ),
  );
}

/// The end of a shift: written by the one who leaves, then read and taken by the one who comes. Only the second one ends it.
enum HandoverStep { writing, waiting, taken }

typedef Handover = ({HandoverStep step, String note, DateTime? takenAt});

final handoverProvider = AsyncNotifierProvider<HandoverKeeper, Handover>(HandoverKeeper.new);

class HandoverKeeper extends SampleDesk<Handover> {
  /// Who comes next on this ward.
  static const next = 'Rita Dsouza';

  @override
  Handover filled() => (step: HandoverStep.writing, note: '', takenAt: null);
  @override
  Handover empty() => filled();

  Future<void> write(String note) => change((h) => (step: h.step, note: note, takenAt: null));
  Future<void> give() => change((h) => (step: HandoverStep.waiting, note: h.note, takenAt: null));
  Future<void> undo() => change((h) => (step: HandoverStep.writing, note: h.note, takenAt: null));
  Future<void> take() =>
      change((h) => (step: HandoverStep.taken, note: h.note, takenAt: ref.read(clockProvider).now()));
}

/// What is new since the last handover, made from the chart.
const handoverNews = [
  ('307', true, 'Oxygen 91%, 2 litres'),
  ('310', false, 'Theatre at 2:30 PM'),
  ('306', false, 'Two doses held'),
  ('309', false, 'Goes home at 3:00 PM'),
];

/// Somebody of the clinic's queue whose vitals the doctor wants first.
@immutable
class Waiting {
  const Waiting(this.token, this.name, this.age, this.asks, this.at, this.doctor, this.room, {this.done = false});
  final String token, name, doctor;
  final int age, at, room;

  /// What the doctor asked for.
  final List<Vital> asks;
  final bool done;

  Waiting copyWith({bool? done}) => Waiting(token, name, age, asks, at, doctor, room, done: done ?? this.done);
}

final waitingProvider = AsyncNotifierProvider<WaitingKeeper, List<Waiting>>(WaitingKeeper.new);

class WaitingKeeper extends SampleDesk<List<Waiting>> {
  static const _kulkarni = 'Dr. Arjun Kulkarni', _pressure = [Vital.upper, Vital.lower];

  @override
  List<Waiting> filled() => const [
    Waiting('A12', 'Meena Joshi', 45, [..._pressure, Vital.pulse], 12 * 60 + 50, _kulkarni, 1),
    Waiting('C9', 'Kabir Sawant', 1, [Vital.weight, Vital.height], 12 * 60 + 55, 'Dr. Priya Joseph', 3),
    Waiting('A13', 'Farhan Qureshi', 28, [Vital.heat, Vital.pulse], 13 * 60, _kulkarni, 1),
    Waiting('A14', 'Lata Pawar', 59, [..._pressure, Vital.sugar], 13 * 60, _kulkarni, 1),
    Waiting('B8', 'Anita Bhosale', 47, _pressure, 12 * 60 + 40, 'Dr. Neha Sheikh', 2, done: true),
  ];
  @override
  List<Waiting> empty() => const [];

  Future<void> finish(String token) =>
      change((all) => all.withOne((p) => p.token == token, (p) => p.copyWith(done: true)));
}

/// Whose dangerous value no doctor has heard of yet. They stay on top of the queue, also when the page was closed.
final untoldProvider = Provider<Set<String>>((ref) {
  final all = ref.watch(vitalsProvider).value ?? const <String, Measured>{};
  final calls = ref.watch(callsProvider).value ?? const <DoctorCall>[];
  return {
    for (final p in ref.watch(waitingProvider).value ?? const <Waiting>[])
      if (all[p.token] case Measured(at: final at?, :final fresh)
          when fresh.entries.any((e) => e.key.alarm(e.value, p.age)) &&
              !calls.any((c) => c.id == p.token && !c.at.isBefore(at)))
        p.token,
  };
});

/// Something that a doctor of the clinic has asked the nurse to do for somebody.
@immutable
class ClinicJob {
  const ClinicJob(
    this.id,
    this.what,
    this.obj,
    this.person,
    this.age,
    this.token,
    this.doctor, {
    this.needle = false,
    this.batch,
    this.used = const {},
    this.withWhom,
    this.doneAt,
  });
  final String id, what, person, token, doctor;
  final Obj obj;
  final int age;

  /// Goes under the skin: name, allergy and batch are checked, and the place is written down.
  final bool needle;

  /// Scanned from the pack: its number and until when it is good.
  final String? batch;

  /// What it usually takes.
  final Map<(String, Obj), int> used;

  /// Who is with a child.
  final String? withWhom;
  final DateTime? doneAt;

  ClinicJob endedAt(DateTime at) => ClinicJob(
    id,
    what,
    obj,
    person,
    age,
    token,
    doctor,
    needle: needle,
    batch: batch,
    used: used,
    withWhom: withWhom,
    doneAt: at,
  );
}

final jobsProvider = AsyncNotifierProvider<JobsKeeper, List<ClinicJob>>(JobsKeeper.new);

class JobsKeeper extends SampleDesk<List<ClinicJob>> {
  static const _syringe = ('Syringe 5 ml', Obj.injection), _gloves = ('Gloves, pair', Obj.gloves);
  static const _kulkarni = 'Dr. Arjun Kulkarni';

  @override
  List<ClinicJob> filled() => [
    const ClinicJob(
      'tetanus',
      'Tetanus injection',
      Obj.injection,
      'Farhan Qureshi',
      28,
      'A13',
      _kulkarni,
      needle: true,
      batch: 'T118, March 2028',
      used: {_syringe: 1, _gloves: 1},
    ),
    const ClinicJob(
      'dressing',
      'Dressing, left foot',
      Obj.bandage,
      'Sushma Kadam',
      52,
      'A15',
      _kulkarni,
      used: {('Dressing', Obj.bandage): 1, _gloves: 1},
    ),
    const ClinicJob(
      'typhoid',
      'Typhoid vaccine',
      Obj.vial,
      'Tanvi More',
      6,
      'C11',
      'Dr. Priya Joseph',
      needle: true,
      batch: 'TCV 2214, March 2028',
      used: {_syringe: 1, _gloves: 1},
      withWhom: 'Pooja More',
    ),
    ClinicJob(
      'ecg',
      'ECG',
      Obj.heartmonitor,
      'Vikas Shinde',
      38,
      'A11',
      _kulkarni,
      doneAt: ref.read(clockProvider).now().subtract(const Duration(minutes: 45)),
    ),
  ];
  @override
  List<ClinicJob> empty() => const [];

  Future<void> finish(String id) =>
      change((all) => all.withOne((j) => j.id == id, (j) => j.endedAt(ref.read(clockProvider).now())));
}
