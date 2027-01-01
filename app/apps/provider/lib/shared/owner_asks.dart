import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide ordersProvider;
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bills.dart';
import 'emd_look.dart';
import 'log.dart';
import 'money_book.dart';
import 'prices.dart';
import 'queue.dart';
import 'role.dart';
import 'sample_desk.dart';
import 'stock_fixes.dart';
import 'store_orders.dart';

enum AskKind {
  refund(Obj.cash),
  discount(Obj.pricetag),
  access(Obj.key),
  stock(Obj.box),
  copy(Obj.records),
  price(Obj.pricetag),

  /// Of the store, above its limit.
  order(Obj.box);

  const AskKind(this.obj);
  final Obj obj;

  /// Where the answer stands in the log.
  LogKind get log => switch (this) {
    access => LogKind.access,
    copy => LogKind.records,
    order => LogKind.house,
    _ => LogKind.money,
  };
}

/// Something that only the owner may say yes to. Whoever prepared it can never release it. A decision stays in the list for good.
@immutable
class OwnerAsk {
  const OwnerAsk(
    this.id,
    this.kind,
    this.who,
    this.role,
    this.what,
    this.why, {
    required this.at,
    this.sum,
    this.count = 0,
    this.about = '',
    this.no = '',
    this.way = PayWay.upi,
    this.yes,
    this.saidAt,
    this.by = '',
  });

  /// [about]: whose money or record it is, which price, or which medicine. [no]: the token, the bill, or the orders with commas.
  final String id, who, what, why, about, no;
  final AskKind kind;
  final StaffRole role;
  final DateTime at;

  /// In rupees.
  final int? sum;

  /// How many more a stock has after a yes. Below zero: less.
  final int count;

  /// How it was paid, for money that goes back.
  final PayWay way;

  /// Null: still open.
  final bool? yes;
  final DateTime? saidAt;

  /// Who answered in place of the owner.
  final String by;
  bool get open => yes == null;

  OwnerAsk said({required bool yes, required DateTime at, String by = ''}) => OwnerAsk(
    id,
    kind,
    who,
    role,
    what,
    why,
    at: this.at,
    sum: sum,
    count: count,
    about: about,
    no: no,
    way: way,
    yes: yes,
    saidAt: at,
    by: by,
  );
}

final asksProvider = AsyncNotifierProvider.family<AsksKeeper, List<OwnerAsk>, Firm>(AsksKeeper.new);

extension OpenAsks on List<OwnerAsk> {
  List<OwnerAsk> get open => [
    for (final a in this)
      if (a.open) a,
  ];
  List<OwnerAsk> get decided => [
    for (final a in this)
      if (!a.open) a,
  ]..sort((a, b) => b.saidAt!.compareTo(a.saidAt!));

  /// The newest request for a copy of [name]'s record.
  OwnerAsk? copyOf(String name) => ([
    for (final a in this)
      if (a.kind == AskKind.copy && a.about == name) a,
  ]..sort((a, b) => b.at.compareTo(a.at))).firstOrNull;
}

class AsksKeeper extends SampleDesk<List<OwnerAsk>> {
  AsksKeeper(this.firm);
  final Firm firm;
  static DateTime _at(int day, int hour, int minute) => Day(2026, 6, day).at(hour * 60 + minute);

  /// A doctor alone prepares and decides everything. Only EMD itself still has to ask.
  @override
  List<OwnerAsk> filled() => [
    OwnerAsk(
      '1',
      AskKind.access,
      'Neha Kulkarni',
      StaffRole.console,
      'One prescription, 30 minutes, read only',
      'Ticket 2291: the PDF shows the wrong dose',
      at: _at(12, 12, 20),
    ),
    if (firm != Firm.own) ...[
      OwnerAsk(
        '2',
        AskKind.refund,
        'Tara Gokhale',
        StaffRole.billing,
        'Visit on 11 Jun, paid by UPI',
        'The doctor was away, the visit did not happen',
        about: 'Ajay Naik',
        sum: 500,
        at: _at(12, 12, 51),
      ),
      OwnerAsk(
        '3',
        AskKind.stock,
        'Vaishali More',
        StaffRole.pharmacy,
        '2 strips of Amlodipine 5 mg less than counted',
        'Broken in the box',
        about: 'Amlodipine 5 mg',
        count: -20,
        at: _at(12, 11, 40),
      ),
      OwnerAsk(
        '4',
        AskKind.copy,
        'Sana Shaikh',
        firm == Firm.hospital ? StaffRole.hospitalDesk : StaffRole.desk,
        'Record copy for Sushma Kadam',
        'She asked at the desk. Due by Sunday',
        about: 'Sushma Kadam',
        at: _at(12, 10, 15),
      ),
      OwnerAsk(
        '5',
        AskKind.refund,
        'Tara Gokhale',
        StaffRole.billing,
        'Visit on 10 Jun, paid by UPI',
        'Paid twice',
        about: 'Pooja Kale',
        sum: 500,
        at: _at(11, 11, 9),
        yes: true,
        saidAt: _at(11, 11, 15),
      ),
      OwnerAsk(
        '6',
        AskKind.price,
        'Vaishali More',
        StaffRole.pharmacy,
        'ECG for ₹300',
        'Others nearby ask ₹450',
        about: 'ECG',
        sum: 400,
        at: _at(11, 9, 50),
        yes: false,
        saidAt: _at(11, 10, 2),
      ),
      OwnerAsk(
        '7',
        AskKind.copy,
        'Sana Shaikh',
        StaffRole.desk,
        'Record copy for Rohan Kadam',
        'Asked by phone',
        about: 'Rohan Kadam',
        at: _at(10, 17, 20),
        yes: true,
        saidAt: _at(10, 17, 40),
      ),
      if (firm == Firm.hospital)
        OwnerAsk(
          '8',
          AskKind.order,
          'Ganesh Salvi',
          StaffRole.store,
          'Deccan Linen ₹28,800',
          '120 bed sheets for Ward 3',
          no: '1190',
          sum: 28800,
          at: _at(12, 12, 40),
        ),
    ],
  ];
  @override
  List<OwnerAsk> empty() => const [];

  Future<void> add(
    AskKind kind,
    String who,
    StaffRole role,
    String what,
    String why, {
    String about = '',
    String no = '',
    int? sum,
    PayWay way = PayWay.upi,
  }) async {
    await future;
    await change(
      (all) => [
        OwnerAsk(
          '${all.length + 1}',
          kind,
          who,
          role,
          what,
          why,
          about: about,
          no: no,
          sum: sum,
          way: way,
          at: ref.read(clockProvider).now(),
        ),
        ...all,
      ],
    );
  }

  /// A yes does it at once: the money goes back, the bill is smaller, the price is new, the stock is right, EMD can look. The copy of a
  /// record goes out from the server, so here only the answer is kept. [by]: who answered in place of the owner.
  Future<void> answer(String id, {required bool yes, String by = ''}) async {
    final ask = state.requireValue.firstWhere((a) => a.id == id);
    await change(
      (all) => all.withOne((a) => a.id == id, (a) => a.said(yes: yes, at: ref.read(clockProvider).now(), by: by)),
    );
    // the store hears a no too: its things go back into the basket
    if (ask.kind == AskKind.order) await ref.read(ordersProvider.notifier).answer({...ask.no.split(',')}, yes: yes);
    if (yes) await _do(ask);
  }

  Future<void> _do(OwnerAsk ask) async {
    final sum = ask.sum;
    if (ask.kind == AskKind.refund && sum != null) {
      await ref
          .read(moneyProvider(firm).notifier)
          .giveBack(ask.about, ask.what, sum, ask.way, by: ask.who, no: ask.no, why: ask.why);
    }
    if (ask.kind == AskKind.discount && sum != null) {
      firm == Firm.hospital
          ? await ref.read(billsProvider.notifier).lessBy(ask.no, sum)
          : await ref.read(deskProvider.notifier).discount(ask.no, sum);
    }
    if (ask.kind == AskKind.price && sum != null) await ref.read(pricesProvider(firm).notifier).set(ask.about, sum);
    if (ask.kind == AskKind.access) ref.read(emdLookProvider(firm).notifier).open();
    if (ask.kind == AskKind.stock) {
      ref.read(stockFixesProvider.notifier).add((name: ask.about, count: ask.count, why: ask.why));
    }
  }
}
