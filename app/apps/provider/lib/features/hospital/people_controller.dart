import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum MachineState { ready, stopped, repair }

@immutable
class Machine {
  const Machine(
    this.id,
    this.name,
    this.place,
    this.days,
    this.why, {
    this.state = MachineState.ready,
    this.booked,
    this.obj = Obj.heartmonitor,
    this.past = const [],
  });
  final String id, name, place;

  /// Days to the next due date. Under zero it is late.
  final int days;
  bool get late => days < 0;

  /// Somebody took it out of use, and nothing says that it is unsafe. After a repair or with a late check only an engineer brings it back.
  /// For a clinician to confirm: whether a late yearly contract counts like a late test.
  bool get mayReturn => state == MachineState.stopped && !late;
  final MachineWhy why;
  final MachineState state;
  final String? booked;
  final Obj obj;

  /// What was done to it, the newest first.
  final List<MachineDone> past;

  Machine copyWith({
    MachineState? state,
    String? Function()? booked,
    int? days,
    MachineWhy? why,
    List<MachineDone>? past,
  }) => Machine(
    id,
    name,
    place,
    days ?? this.days,
    why ?? this.why,
    state: state ?? this.state,
    booked: booked == null ? this.booked : booked(),
    obj: obj,
    past: past ?? this.past,
  );
}

/// "12 Jun 2025, pressure test, Kaveri Engineering". [paper]: the number on the certificate, empty for a repair.
typedef MachineDone = ({Day day, MachineWhy why, String by, String paper, bool passed});

enum MachineWhy { pressure, calibration, contract, broken, daily }

final machinesProvider = AsyncNotifierProvider<MachinesKeeper, List<Machine>>(MachinesKeeper.new);

class MachinesKeeper extends SampleDesk<List<Machine>> {
  @override
  List<Machine> filled() => [
    Machine(
      'autoclave',
      'Autoclave 1',
      'Theatre',
      -2,
      MachineWhy.pressure,
      state: MachineState.stopped,
      obj: Obj.thermometer,
      past: [
        (day: Day(2025, 6, 10), why: MachineWhy.pressure, by: 'Kaveri Engineering', paper: 'KE 1907', passed: true),
        (day: Day(2024, 6, 12), why: MachineWhy.pressure, by: 'Kaveri Engineering', paper: 'KE 1644', passed: true),
      ],
    ),
    Machine(
      'suction',
      'Suction pump',
      'Ward 3',
      0,
      MachineWhy.broken,
      state: MachineState.repair,
      booked: '12:25 PM',
      obj: Obj.nebulizer,
      past: [(day: Day(2026, 2, 3), why: MachineWhy.broken, by: 'Biocare Service', paper: '', passed: true)],
    ),
    const Machine('ventilator', 'Ventilator 2', 'ICU', 3, MachineWhy.calibration, booked: '14 Jun', obj: Obj.lungs),
    const Machine('lift', 'Lift B', 'House', 12, MachineWhy.contract, obj: Obj.door),
    const Machine('defibrillator', 'Defibrillator', 'ICU', 74, MachineWhy.daily),
  ];
  @override
  List<Machine> empty() => const [];

  Future<void> book(String id) =>
      change((all) => all.withOne((m) => m.id == id, (m) => m.copyWith(booked: () => '13 Jun')));
  Future<void> set(String id, MachineState state) =>
      change((all) => all.withOne((m) => m.id == id, (m) => m.copyWith(state: state)));

  /// The engineer was here. What has passed is ready, and the next check is a year after this one. What has not stays out of use. Answers
  /// how many machines still have a late check.
  Future<int> serviced(String id, MachineDone done) async {
    var late = 0;
    await change((all) {
      final next = _sorted(all.withOne((m) => m.id == id, (m) => done.passed ? _passed(m, done) : _failed(m, done)));
      late = next.where((m) => m.late).length;
      return next;
    });
    return late;
  }

  static Machine _failed(Machine m, MachineDone done) =>
      m.copyWith(state: MachineState.stopped, booked: () => null, past: [done, ...m.past]);

  Machine _passed(Machine m, MachineDone done) {
    final broken = m.why == MachineWhy.broken, ago = ref.read(clockProvider).now().indiaDay.since(done.day);
    return m.copyWith(
      state: MachineState.ready,
      booked: () => null,
      days: (broken ? 90 : 365) - ago,
      why: broken ? MachineWhy.calibration : m.why,
      past: [done, ...m.past],
    );
  }

  Future<void> add(String name, String place, int days, MachineWhy why) =>
      change((all) => _sorted([...all, Machine('m${all.length + 1}', name, place, days, why, obj: Obj.wrench)]));

  static List<Machine> _sorted(List<Machine> all) => [...all]..sort((a, b) => a.days.compareTo(b.days));
}

/// One round of waste: the kilograms of each bag, and the slip of the van.
typedef WasteRound = ({Day day, Map<WasteBag, double> kilos});

enum WasteBag { yellow, red, white, blue }

extension Kilos on WasteRound {
  double get sum => kilos.values.fold(0, (a, b) => a + b);
}

/// The rounds so far, the newest first. For a lawyer to confirm: how long they are kept, and what goes to the pollution board.
final wasteProvider = AsyncNotifierProvider<WasteKeeper, List<WasteRound>>(WasteKeeper.new);

class WasteKeeper extends SampleDesk<List<WasteRound>> {
  static WasteRound _of(int day, double yellow, double red, double white, double blue) => (
    day: Day(2026, 6, day),
    kilos: {WasteBag.yellow: yellow, WasteBag.red: red, WasteBag.white: white, WasteBag.blue: blue},
  );

  @override
  List<WasteRound> filled() => [
    _of(11, 18.4, 9.2, 0.8, 3.1),
    _of(10, 17.9, 8.6, 0.6, 2.8),
    _of(9, 21.3, 10.1, 0.9, 3.4),
    _of(8, 16.2, 8.8, 0.7, 2.9),
  ];
  @override
  List<WasteRound> empty() => const [];

  Future<void> add(Map<WasteBag, double> kilos) => change(
    (all) => [
      (day: ref.read(clockProvider).now().indiaDay, kilos: {...kilos}),
      ...all,
    ],
  );
}
