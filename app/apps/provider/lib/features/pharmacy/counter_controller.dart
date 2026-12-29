import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';
import 'register_controller.dart';
import 'stock_controller.dart';

/// One medicine of a prescription at the counter.
@immutable
class RxLine {
  const RxLine(
    this.name,
    this.times,
    this.need,
    this.rupees, {
    this.scanned = 0,
    this.pack = 15,
    this.atHome = false,
    this.h1 = false,
    this.part = false,
  });
  final String name;

  /// "1-0-1", as the doctor has written it.
  final String times;
  final int need, rupees, scanned, pack;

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

  RxLine copyWith({int? scanned, bool? atHome, bool? part}) => RxLine(
    name,
    times,
    need,
    rupees,
    scanned: scanned ?? this.scanned,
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
    this.name,
    this.age,
    this.doctor,
    this.lines, {
    this.allergy,
    this.waits = 0,
    this.given = false,
    this.paper = false,
    this.address = '',
  });

  /// [address]: only for the register, when a medicine of it is given.
  final String token, name, doctor, address;
  final int age, waits;
  final String? allergy;
  final List<RxLine> lines;
  final bool given;

  /// The prescription came on paper, from a doctor outside.
  final bool paper;

  bool get whole => lines.every((l) => l.whole);
  int get sum => lines.fold(0, (a, l) => a + l.now);
  bool get h1 => lines.any((l) => l.h1 && !l.atHome);

  CounterVisit copyWith({List<RxLine>? lines, bool? given, String? address}) => CounterVisit(
    token,
    name,
    age,
    doctor,
    lines ?? this.lines,
    allergy: allergy,
    waits: waits,
    given: given ?? this.given,
    paper: paper,
    address: address ?? this.address,
  );
}

final counterProvider = AsyncNotifierProvider<CounterKeeper, List<CounterVisit>>(CounterKeeper.new);

class CounterKeeper extends SampleDesk<List<CounterVisit>> {
  @override
  List<CounterVisit> filled() => const [
    CounterVisit(
      'A9',
      'Vikas Patil',
      68,
      'Dr. Neha Sheikh',
      [
        RxLine('Metformin 500 mg', '1-0-1', 60, 120, scanned: 60),
        RxLine('Telmisartan 40 mg', '1-0-0', 30, 210, scanned: 15),
        RxLine('Atorvastatin 10 mg', '0-0-1', 30, 95, atHome: true),
      ],
      allergy: 'Sulfa',
      waits: 6,
    ),
    CounterVisit('B5', 'Leena Joseph', 41, 'Dr. Neha Sheikh', [
      RxLine('Pregabalin 75 mg', '0-0-1', 30, 340, h1: true, pack: 10),
      RxLine('Paracetamol 650 mg', '1-1-1', 15, 30),
    ], waits: 4),
    CounterVisit(
      'C7',
      'Aarav Rao',
      7,
      'Dr. Priya Joseph',
      [RxLine('Cetirizine syrup', '5 ml at night', 1, 60, pack: 1)],
      allergy: 'Peanut',
      waits: 1,
    ),
  ];
  @override
  List<CounterVisit> empty() => const [];

  Future<void> line(String token, String name, RxLine Function(RxLine l) to) => change(
    (all) => all.withOne((v) => v.token == token, (v) => v.copyWith(lines: v.lines.withOne((l) => l.name == name, to))),
  );

  /// The bag goes over the counter: the shelf has less, the book has the money, and the register writes its own line.
  Future<void> give(String token, PayWay way, {required String by, String address = ''}) async {
    final v = state.requireValue.firstWhere((v) => v.token == token).copyWith(address: address);
    await change((all) => all.withOne((o) => o.token == token, (_) => v.copyWith(given: true)));
    await ref.read(stockProvider.future);
    for (final l in v.lines) {
      if (!l.atHome) await ref.read(stockProvider.notifier).use(l.name, l.scanned, l.days ?? 0);
    }
    await ref.read(registerProvider.future);
    await ref.read(registerProvider.notifier).write(v);
    if (v.sum > 0) {
      await ref
          .read(moneyProvider(Firm.hospital).notifier)
          .take(v.name, 'Medicines', v.sum, way, by: by, no: token, part: Part.pharmacy);
    }
  }

  /// A prescription on paper from a doctor outside. It answers with its number at the counter.
  Future<String> paper(String name, int age, String doctor, List<RxLine> lines, {String address = ''}) async {
    final no = 'P${(await future).where((v) => v.paper).length + 1}';
    await change((all) => [...all, CounterVisit(no, name, age, doctor, lines, paper: true, address: address)]);
    return no;
  }
}

enum RefillState { asked, packed, toDoctor }

/// Somebody asks for more of a medicine in the patient app.
@immutable
class Refill {
  const Refill(
    this.id,
    this.name,
    this.medicine,
    this.asks,
    this.allowed,
    this.given,
    this.until, {
    this.state = RefillState.asked,
    this.phone = '90000 05512',
  });
  final String id, name, medicine, until, phone;

  /// Tablets: what the doctor allows in all, what was given, what is asked now.
  final int asks, allowed, given;
  final RefillState state;
  bool get fits => given + asks <= allowed;

  Refill to(RefillState state) => Refill(id, name, medicine, asks, allowed, given, until, state: state, phone: phone);
}

final refillsProvider = AsyncNotifierProvider<RefillsKeeper, List<Refill>>(RefillsKeeper.new);

class RefillsKeeper extends SampleDesk<List<Refill>> {
  @override
  List<Refill> filled() => const [
    Refill('r1', 'Sunil More', 'Metformin 500 mg', 60, 180, 60, '12 Aug'),
    Refill('r2', 'Sunita Deshmukh', 'Telmisartan 20 mg', 30, 90, 90, '29 May'),
    Refill('r3', 'Rohit Joshi', 'Ramipril 5 mg', 30, 90, 30, '20 Aug', state: RefillState.packed),
  ];
  @override
  List<Refill> empty() => const [];

  Future<void> set(String id, RefillState state) => change((all) => all.withOne((r) => r.id == id, (r) => r.to(state)));
}
