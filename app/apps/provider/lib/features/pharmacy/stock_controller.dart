import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

@immutable
class Batch {
  const Batch(this.no, this.ends, this.months, this.have, {this.held = false});
  final String no, ends;

  /// Until it expires.
  final int months, have;

  /// Taken off the shelf: expired or called back. It cannot be billed.
  final bool held;
}

@immutable
class StockItem {
  const StockItem(
    this.id,
    this.name,
    this.aDay,
    this.batches, {
    this.shelf = 'B3',
    this.ordered = 0,
    this.obj = Obj.tablet,
  });
  final String id, name, shelf;
  final Obj obj;

  /// Sold on a usual day.
  final double aDay;
  final List<Batch> batches;
  final int ordered;

  int get have => batches.where((b) => !b.held).fold(0, (a, b) => a + b.have);
  int get days => aDay == 0 ? 999 : (have / aDay).floor();
  bool get low => days < 7;

  /// A batch that ends before it can be sold.
  bool get ending => batches.any((b) => !b.held && b.months <= 2);

  StockItem copyWith({List<Batch>? batches, int? ordered}) =>
      StockItem(id, name, aDay, batches ?? this.batches, shelf: shelf, ordered: ordered ?? this.ordered, obj: obj);
}

final stockProvider = AsyncNotifierProvider<StockKeeper, List<StockItem>>(StockKeeper.new);

class StockKeeper extends SampleDesk<List<StockItem>> {
  @override
  List<StockItem> filled() => const [
    StockItem('ors', 'ORS sachets', 14, [], shelf: 'A1', obj: Obj.water),
    StockItem('metformin', 'Metformin 500 mg', 60, [Batch('MT2207', 'Nov 2027', 17, 240)]),
    StockItem('telmisartan', 'Telmisartan 40 mg', 15, [
      Batch('TL4102', 'Jun 2026', 0, 15),
      Batch('TL4409', 'Aug 2026', 2, 15),
      Batch('TL5120', 'Feb 2028', 20, 60),
    ]),
    StockItem('pantoprazole', 'Pantoprazole 40 mg', 1, [Batch('PN3307', 'Jul 2026', 1, 45)], shelf: 'B1'),
    StockItem(
      'insulin',
      'Insulin glargine pen',
      .1,
      [Batch('IG7745', 'Aug 2026', 2, 6)],
      shelf: 'Fridge',
      obj: Obj.injection,
    ),
    StockItem('amlodipine', 'Amlodipine 5 mg', 4, [Batch('AM1190', 'Jul 2027', 13, 120)]),
    StockItem('paracetamol', 'Paracetamol 650 mg', 22, [Batch('PC8841', 'Mar 2028', 21, 900)], shelf: 'A2'),
  ];
  @override
  List<StockItem> empty() => const [];

  Future<void> order(Iterable<String> ids) =>
      change((all) => all.withOne((s) => ids.contains(s.id), (s) => s.copyWith(ordered: (s.aDay * 30).ceil())));
  Future<void> hold(String id, String batch) => change(
    (all) => all.withOne(
      (s) => s.id == id,
      (s) => s.copyWith(
        batches: s.batches.withOne((b) => b.no == batch, (b) => Batch(b.no, b.ends, b.months, b.have, held: true)),
      ),
    ),
  );
}

/// A line of the register for medicines of Schedule H1. Kept for three years. For a lawyer to confirm.
typedef H1Line = ({int no, String day, String patient, String medicine, int count, String doctor, bool whole});

final registerProvider = AsyncNotifierProvider<RegisterKeeper, List<H1Line>>(RegisterKeeper.new);

class RegisterKeeper extends SampleDesk<List<H1Line>> {
  @override
  List<H1Line> filled() => const [
    (
      no: 412,
      day: '12 Jun',
      patient: 'Imran Shaikh',
      medicine: 'Tramadol 50 mg',
      count: 10,
      doctor: 'Dr. Arjun Kulkarni',
      whole: true,
    ),
    (
      no: 411,
      day: '12 Jun',
      patient: 'Hema Dixit',
      medicine: 'Cefixime 200 mg',
      count: 10,
      doctor: 'Dr. Neha Sheikh',
      whole: false,
    ),
    (
      no: 410,
      day: '11 Jun',
      patient: 'Javed Ansari',
      medicine: 'Alprazolam 0.25 mg',
      count: 15,
      doctor: 'Dr. Neha Sheikh',
      whole: true,
    ),
    (
      no: 409,
      day: '11 Jun',
      patient: 'Usha Gore',
      medicine: 'Zolpidem 5 mg',
      count: 10,
      doctor: 'Dr. Arjun Kulkarni',
      whole: true,
    ),
    (
      no: 408,
      day: '10 Jun',
      patient: 'Vinod Hegde',
      medicine: 'Cefpodoxime 200 mg',
      count: 14,
      doctor: 'Dr. Arjun Kulkarni',
      whole: true,
    ),
  ];
  @override
  List<H1Line> empty() => const [];
}

/// What a ward asks for: by bed, or for its cupboard.
typedef WardAsk = ({String id, String ward, String who, String at, bool urgent, List<(String, int)> lines, bool sent});

final wardAsksProvider = AsyncNotifierProvider<WardAsksKeeper, List<WardAsk>>(WardAsksKeeper.new);

class WardAsksKeeper extends SampleDesk<List<WardAsk>> {
  @override
  List<WardAsk> filled() => const [
    (
      id: 'w1',
      ward: 'Bed 307',
      who: 'Reshma Pawar',
      at: '12:58 PM',
      urgent: true,
      lines: [('Salbutamol nebules', 6), ('Azithromycin 500 mg', 3)],
      sent: false,
    ),
    (
      id: 'w2',
      ward: 'ICU',
      who: 'Anil Thomas',
      at: '12:40 PM',
      urgent: false,
      lines: [('Noradrenaline', 10), ('Midazolam', 5), ('Saline 500 ml', 24)],
      sent: false,
    ),
    (
      id: 'w3',
      ward: 'Ward A',
      who: 'Rita Dsouza',
      at: '11:15 AM',
      urgent: false,
      lines: [('Paracetamol 650 mg', 60)],
      sent: true,
    ),
  ];
  @override
  List<WardAsk> empty() => const [];

  Future<void> send(String id) => change(
    (all) => all.withOne(
      (a) => a.id == id,
      (a) => (id: a.id, ward: a.ward, who: a.who, at: a.at, urgent: a.urgent, lines: a.lines, sent: true),
    ),
  );
}
