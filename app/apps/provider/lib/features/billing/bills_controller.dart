import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum PayWay { upi, cash, card }

enum BillFrom { doctor, lab, room, nurse, pharmacy }

/// One line of a bill. It comes from the visit, the lab or the pharmacy: nobody types it again.
typedef BillLine = ({String name, BillFrom from, int rupees});

typedef Payment = ({int rupees, PayWay way, String at});

@immutable
class Bill {
  const Bill(
    this.no,
    this.name,
    this.age,
    this.at,
    this.lines, {
    this.off = 0,
    this.payments = const [],
    this.back = 0,
  });
  final String no, name, at;
  final int age;
  final List<BillLine> lines;

  /// The discount in percent. On services only, never on medicines.
  final int off;
  final List<Payment> payments;

  /// Asked back, and waiting for a second person.
  final int back;

  int get services => lines.where((l) => l.from != BillFrom.pharmacy).fold(0, (a, l) => a + l.rupees);
  int get sum => lines.fold(0, (a, l) => a + l.rupees);
  int get less => (services * off / 100).round();
  int get total => sum - less;
  int get paid => payments.fold(0, (a, p) => a + p.rupees);
  int get due => total - paid;

  Bill copyWith({int? off, List<Payment>? payments, int? back}) => Bill(
    no,
    name,
    age,
    at,
    lines,
    off: off ?? this.off,
    payments: payments ?? this.payments,
    back: back ?? this.back,
  );
}

final billsProvider = AsyncNotifierProvider<BillsKeeper, List<Bill>>(BillsKeeper.new);

class BillsKeeper extends SampleDesk<List<Bill>> {
  static const _fee = (name: 'Consultation', from: BillFrom.doctor, rupees: 600);

  @override
  List<Bill> filled() => const [
    Bill(
      '4127',
      'Vikas Patil',
      68,
      '12:52 PM',
      [
        _fee,
        (name: 'HbA1c', from: BillFrom.lab, rupees: 450),
        (name: 'ECG', from: BillFrom.room, rupees: 350),
        (name: 'Dressing, small', from: BillFrom.nurse, rupees: 250),
        (name: 'Metformin 500 mg, 60', from: BillFrom.pharmacy, rupees: 120),
        (name: 'Telmisartan 40 mg, 30', from: BillFrom.pharmacy, rupees: 210),
      ],
      off: 10,
      payments: [(rupees: 600, way: PayWay.upi, at: '11 Jun'), (rupees: 800, way: PayWay.upi, at: '12:54 PM')],
    ),
    Bill(
      '4126',
      'Leena Joseph',
      41,
      '12:47 PM',
      [
        _fee,
        (name: 'Pregabalin 75 mg, 30', from: BillFrom.pharmacy, rupees: 340),
        (name: 'Paracetamol 650 mg, 15', from: BillFrom.pharmacy, rupees: 30),
      ],
      payments: [(rupees: 600, way: PayWay.upi, at: '11:58 AM')],
    ),
    Bill('4098', 'Kavya Rao', 34, '10:39 AM', [_fee, (name: 'Ear cleaning', from: BillFrom.room, rupees: 200)]),
    Bill('4125', 'Sunil More', 52, '12:31 PM', [_fee], payments: [(rupees: 600, way: PayWay.cash, at: '12:31 PM')]),
    Bill(
      '4124',
      'Prakash Jagtap',
      60,
      '12:10 PM',
      [_fee, (name: 'Lipid profile', from: BillFrom.lab, rupees: 600)],
      payments: [(rupees: 1200, way: PayWay.card, at: '12:11 PM')],
    ),
  ];
  @override
  List<Bill> empty() => const [];

  Future<void> _on(String no, Bill Function(Bill b) to) => change((all) => all.withOne((b) => b.no == no, to));
  Future<void> discount(String no, int percent) => _on(no, (b) => b.copyWith(off: percent));
  Future<void> pay(String no, PayWay way) =>
      _on(no, (b) => b.copyWith(payments: [...b.payments, (rupees: b.due, way: way, at: '1:05 PM')]));
  Future<void> giveBack(String no) => _on(no, (b) => b.copyWith(back: b.paid));
}

/// The bill of somebody on a ward, while it still grows.
@immutable
class StayBill {
  const StayBill(
    this.bed,
    this.name,
    this.age,
    this.day,
    this.why,
    this.payer,
    this.limit,
    this.lines, {
    this.asked = false,
  });

  /// [payer]: null when the family pays. [limit]: what is approved, or what was paid ahead.
  final String bed, name, why;
  final String? payer;
  final int age, day, limit;
  final List<(StayPart, int)> lines;
  final bool asked;
  int get sum => lines.fold(0, (a, l) => a + l.$2);
  double get used => sum / limit;
  bool get tight => used > .85;

  StayBill get ask => StayBill(bed, name, age, day, why, payer, limit, lines, asked: true);
}

enum StayPart { room, theatre, implant, medicines, tests }

final staysProvider = AsyncNotifierProvider<StaysKeeper, List<StayBill>>(StaysKeeper.new);

class StaysKeeper extends SampleDesk<List<StayBill>> {
  @override
  List<StayBill> filled() => const [
    StayBill('318', 'Arun Tambe', 58, 5, 'Hip', 'Insurer A', 210000, [
      (StayPart.room, 40000),
      (StayPart.theatre, 92000),
      (StayPart.implant, 38000),
      (StayPart.medicines, 14700),
      (StayPart.tests, 8500),
    ]),
    StayBill('307', 'Kavita Joshi', 61, 3, 'Chest', null, 40000, [
      (StayPart.room, 18000),
      (StayPart.medicines, 7900),
      (StayPart.tests, 9400),
    ]),
    StayBill('310', 'Lata Mane', 47, 1, 'Gall bladder', 'TPA C', 64000, [
      (StayPart.room, 6000),
      (StayPart.theatre, 14000),
      (StayPart.tests, 1500),
    ]),
    StayBill('317', 'Usha Gore', 64, 6, 'Fever', 'PM-JAY', 25000, [
      (StayPart.room, 11000),
      (StayPart.medicines, 4100),
      (StayPart.tests, 2900),
    ]),
  ];
  @override
  List<StayBill> empty() => const [];

  Future<void> ask(String bed) => change((all) => all.withOne((s) => s.bed == bed, (s) => s.ask));
}
