import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum Shift { morning, evening, night }

/// The nurses of one ward today: how many are here, and how many it needs.
typedef DutyRow = ({String ward, Map<Shift, (int here, int need)> shifts});

@immutable
class Duty {
  const Duty(this.rows, {this.asked = false});
  final List<DutyRow> rows;

  /// The free nurses were asked to fill the gap.
  final bool asked;
  Iterable<(String, Shift)> get gaps => [
    for (final r in rows)
      for (final MapEntry(:key, :value) in r.shifts.entries)
        if (value.$1 < value.$2) (r.ward, key),
  ];
}

final dutyProvider = AsyncNotifierProvider<DutyKeeper, Duty>(DutyKeeper.new);

class DutyKeeper extends SampleDesk<Duty> {
  static const _m = Shift.morning, _e = Shift.evening, _n = Shift.night;

  /// Trained for the ICU, off today and rested for eleven hours.
  static const free = ['Joel Mathew', 'Rita Dsouza', 'Nikhil Jadhav'];

  @override
  Duty filled() => const Duty([
    (ward: 'ER', shifts: {_m: (3, 3), _e: (3, 3), _n: (2, 2)}),
    (ward: 'General', shifts: {_m: (5, 5), _e: (4, 4), _n: (3, 3)}),
    (ward: 'Ward 3', shifts: {_m: (4, 4), _e: (4, 4), _n: (3, 3)}),
    (ward: 'ICU', shifts: {_m: (4, 4), _e: (4, 4), _n: (3, 4)}),
    (ward: 'Theatre', shifts: {_m: (5, 5), _e: (3, 3), _n: (1, 1)}),
  ]);
  @override
  Duty empty() => const Duty([]);

  Future<void> ask() => change((d) => Duty(d.rows, asked: true));
}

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
  });
  final String id, name, place;

  /// Days to the next due date. Under zero it is late.
  final int days;
  final MachineWhy why;
  final MachineState state;
  final String? booked;
  final Obj obj;

  Machine copyWith({MachineState? state, String? booked}) =>
      Machine(id, name, place, days, why, state: state ?? this.state, booked: booked ?? this.booked, obj: obj);
}

enum MachineWhy { pressure, calibration, contract, broken, daily }

final machinesProvider = AsyncNotifierProvider<MachinesKeeper, List<Machine>>(MachinesKeeper.new);

class MachinesKeeper extends SampleDesk<List<Machine>> {
  @override
  List<Machine> filled() => const [
    Machine(
      'autoclave',
      'Autoclave 1',
      'Theatre',
      -2,
      MachineWhy.pressure,
      state: MachineState.stopped,
      obj: Obj.thermometer,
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
    ),
    Machine('ventilator', 'Ventilator 2', 'ICU', 3, MachineWhy.calibration, booked: '14 Jun', obj: Obj.lungs),
    Machine('lift', 'Lift B', 'House', 12, MachineWhy.contract, obj: Obj.hospital),
    Machine('defibrillator', 'Defibrillator', 'ICU', 74, MachineWhy.daily),
  ];
  @override
  List<Machine> empty() => const [];

  Future<void> book(String id) => change((all) => all.withOne((m) => m.id == id, (m) => m.copyWith(booked: '13 Jun')));
  Future<void> set(String id, MachineState state) =>
      change((all) => all.withOne((m) => m.id == id, (m) => m.copyWith(state: state)));
}
