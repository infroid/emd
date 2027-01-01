import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';
import 'counter_model.dart';

enum RefillState { asked, packed, toDoctor, given }

/// Somebody asks for more of a medicine in the patient app.
@immutable
class Refill {
  const Refill(
    this.id,
    this.name,
    this.age,
    this.medicine,
    this.times,
    this.asks,
    this.allowed,
    this.given,
    this.until, {
    this.doctor = 'Dr. Arjun Kulkarni',
    this.state = RefillState.asked,
  });
  final String id, name, medicine, times, until, doctor;
  final int age;

  /// Tablets: what the doctor allows in all, what was given, what is asked now.
  final int asks, allowed, given;
  final RefillState state;
  bool get fits => given + asks <= allowed;

  /// Its number at the counter.
  String get token => id.toUpperCase();

  /// How long it has to last.
  int get days => RxLine(medicine, times, asks, 0).days ?? 0;

  Refill to(RefillState state) => Refill(
    id,
    name,
    age,
    medicine,
    times,
    asks,
    allowed,
    // what went over the counter counts as given
    state == RefillState.given ? given + asks : given,
    until,
    doctor: doctor,
    state: state,
  );
}

final refillsProvider = AsyncNotifierProvider<RefillsKeeper, List<Refill>>(RefillsKeeper.new);

class RefillsKeeper extends SampleDesk<List<Refill>> {
  @override
  List<Refill> filled() => const [
    Refill('r1', 'Sunil More', 52, 'Metformin 500 mg', '1-0-1', 60, 180, 60, '12 Aug'),
    Refill('r2', 'Sunita Deshmukh', 62, 'Telmisartan 40 mg', '1-0-0', 30, 90, 90, '29 May'),
    Refill('r3', 'Rohit Joshi', 61, 'Ramipril 5 mg', '1-0-0', 30, 90, 30, '20 Aug', state: RefillState.packed),
  ];
  @override
  List<Refill> empty() => const [];

  Future<void> set(String id, RefillState state) async {
    await future;
    await change((all) => all.withOne((r) => r.id == id, (r) => r.to(state)));
  }
}
