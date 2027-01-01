import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'money_book.dart';
import 'prices.dart';
import 'sample_desk.dart';
import 'without_internet.dart';

enum BillFrom { doctor, lab, room, nurse, pharmacy, papers }

/// One line of a bill. It comes from the visit, the lab or the pharmacy: nobody types it again.
typedef BillLine = ({String name, BillFrom from, int rupees});

typedef Payment = ({int rupees, PayWay way, DateTime at});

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
  final String no, name;
  final int age;
  final DateTime at;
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

  Bill copyWith({List<BillLine>? lines, int? off, List<Payment>? payments, int? back}) => Bill(
    no,
    name,
    age,
    at,
    lines ?? this.lines,
    off: off ?? this.off,
    payments: payments ?? this.payments,
    back: back ?? this.back,
  );
}

final billsProvider = AsyncNotifierProvider<BillsKeeper, List<Bill>>(BillsKeeper.new);

class BillsKeeper extends SampleDesk<List<Bill>> with OnDevice {
  static const _fee = (name: 'First visit', from: BillFrom.doctor, rupees: 600);
  static DateTime _at(int hour, int minute, {int day = 12}) => Day(2026, 6, day).at(hour * 60 + minute);

  @override
  List<Bill> filled() => [
    Bill(
      '4127',
      'Vikas Patil',
      68,
      _at(12, 52),
      [
        _fee,
        (name: 'HbA1c', from: BillFrom.lab, rupees: 450),
        (name: 'ECG', from: BillFrom.room, rupees: 350),
        (name: 'Dressing, small', from: BillFrom.nurse, rupees: 250),
        (name: 'Metformin 500 mg, 60', from: BillFrom.pharmacy, rupees: 120),
        (name: 'Telmisartan 40 mg, 30', from: BillFrom.pharmacy, rupees: 210),
      ],
      off: 10,
      payments: [
        (rupees: 600, way: PayWay.upi, at: _at(17, 20, day: 11)),
        (rupees: 800, way: PayWay.upi, at: _at(12, 54)),
      ],
    ),
    Bill(
      '4126',
      'Leena Joseph',
      41,
      _at(12, 47),
      [
        _fee,
        (name: 'Pregabalin 75 mg, 30', from: BillFrom.pharmacy, rupees: 340),
        (name: 'Paracetamol 650 mg, 15', from: BillFrom.pharmacy, rupees: 30),
      ],
      payments: [(rupees: 600, way: PayWay.upi, at: _at(11, 58))],
    ),
    Bill('4098', 'Kavya Rao', 8, _at(10, 39), [_fee, (name: 'Ear cleaning', from: BillFrom.room, rupees: 200)]),
    Bill('4125', 'Sunil More', 52, _at(12, 31), [_fee], payments: [(rupees: 600, way: PayWay.cash, at: _at(12, 31))]),
    Bill(
      '4124',
      'Prakash Jagtap',
      60,
      _at(12, 10),
      [_fee, (name: 'Lipid profile', from: BillFrom.lab, rupees: 600)],
      payments: [(rupees: 1200, way: PayWay.card, at: _at(12, 11))],
    ),
  ];
  @override
  List<Bill> empty() => const [];

  Future<void> _on(String no, Bill Function(Bill b) to) => change((all) => all.withOne((b) => b.no == no, to));
  Future<void> discount(String no, int percent) => _on(no, (b) => b.copyWith(off: percent));

  /// The same in rupees, after the owner said yes.
  Future<void> lessBy(String no, int rupees) async {
    await future;
    await _on(no, (b) => b.services == 0 ? b : b.copyWith(off: (rupees * 100 / b.services).round()));
  }

  /// All of what is due, or a part. It goes into the book of the hospital in the same step.
  Future<void> pay(String no, int rupees, PayWay way, {required String by}) async {
    final who = state.requireValue.firstWhere((b) => b.no == no).name;
    List<Bill> paid(List<Bill> all) => all.withOne((b) => b.no == no, (b) => _with(b, rupees, way));
    await (way == PayWay.cash ? write(paid, waits: 'cash $no') : change(paid));
    await ref.read(moneyProvider(Firm.hospital).notifier).take(who, 'Bill $no', rupees, way, by: by, no: no);
  }

  /// Money that is in the book already belongs to this bill.
  Future<void> arrived(String no, int rupees, PayWay way) => _on(no, (b) => _with(b, rupees, way));
  Bill _with(Bill b, int rupees, PayWay way) =>
      b.copyWith(payments: [...b.payments, (rupees: rupees, way: way, at: _now)]);

  /// Asked back. The owner says yes first.
  Future<void> giveBack(String no, int rupees) => _on(no, (b) => b.copyWith(back: rupees));

  Future<void> addLine(String no, Price price) => _on(no, (b) => b.copyWith(lines: [...b.lines, price.line]));

  /// Only while nobody has paid for it.
  Future<void> takeOut(String no, BillLine line) => _on(no, (b) => b.copyWith(lines: [...b.lines]..remove(line)));

  /// A new bill. It answers with its number.
  Future<String> start(String name, int age, List<Price> prices) async {
    final all = await future, last = all.map((b) => int.parse(b.no)).fold(4127, (a, b) => a > b ? a : b);
    final no = '${last + 1}';
    await change(
      (all) => [
        Bill(no, name, age, _now, [for (final p in prices) p.line]),
        ...all,
      ],
    );
    return no;
  }

  DateTime get _now => ref.read(clockProvider).now();
}

extension LineOfBill on Price {
  BillLine get line => (
    name: name,
    from: switch (group) {
      PriceGroup.visits => BillFrom.doctor,
      PriceGroup.tests => BillFrom.lab,
      PriceGroup.papers => BillFrom.papers,
      PriceGroup.care || PriceGroup.beds || PriceGroup.theatre || PriceGroup.packages => BillFrom.room,
    },
    rupees: price,
  );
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
    this.closed = false,
    this.relative = '',
    this.phone = '',
    this.police = false,
  });

  /// [payer]: null when the family pays. [limit]: what is approved, or what was paid ahead. Zero: nothing yet.
  final String bed, name, why;
  final String? payer;
  final int age, day, limit;
  final List<(StayPart, int)> lines;
  final bool asked;

  /// The final bill is made. Nothing is added any more.
  final bool closed;

  /// Who is with them, and the number to call. Empty: not written down yet.
  final String relative, phone;

  /// The police have to hear of it, and the doctor writes the note. For a lawyer to confirm: which cases, and by when.
  final bool police;
  int get sum => lines.fold(0, (a, l) => a + l.$2);
  double get used => limit == 0 ? (sum == 0 ? 0 : 1) : sum / limit;
  bool get tight => used > .85;

  /// What the family still pays. Below zero: they get something back.
  int get left => sum - limit;

  StayBill copyWith({String? bed, int? limit, bool? asked, bool? closed}) => StayBill(
    bed ?? this.bed,
    name,
    age,
    day,
    why,
    payer,
    limit ?? this.limit,
    lines,
    asked: asked ?? this.asked,
    closed: closed ?? this.closed,
    relative: relative,
    phone: phone,
    police: police,
  );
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

  Future<void> _on(String bed, StayBill Function(StayBill s) to) =>
      change((all) => all.withOne((s) => s.bed == bed, to));
  Future<void> ask(String bed) => _on(bed, (s) => s.copyWith(asked: true));
  Future<void> move(String from, String to) => _on(from, (s) => s.copyWith(bed: to));

  Future<void> start(
    String bed,
    String name,
    int age,
    String why, {
    String? payer,
    String relative = '',
    String phone = '',
    bool police = false,
  }) async {
    await future;
    await change(
      (all) => [
        ...all,
        StayBill(bed, name, age, 1, why, payer, 0, const [], relative: relative, phone: phone, police: police),
      ],
    );
  }

  /// The family pays something ahead. It goes into the book of the hospital in the same step.
  Future<void> ahead(String bed, int rupees, PayWay way, {required String by}) async {
    final s = (await future).firstWhere((s) => s.bed == bed);
    await _on(bed, (s) => s.copyWith(limit: s.limit + rupees, asked: false));
    await ref
        .read(moneyProvider(Firm.hospital).notifier)
        .take(s.name, 'Bed $bed', rupees, way, by: by, no: bed, part: Part.stays);
  }

  /// The final bill is made and paid, or the insurer has it.
  Future<void> close(String bed) => _on(bed, (s) => s.copyWith(closed: true));
}
