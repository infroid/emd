import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bills.dart';
import 'money_book.dart';
import 'prices.dart';
import 'queue.dart';
import 'role.dart';
import 'sample_desk.dart';

enum AskKind {
  refund(Obj.cash),
  discount(Obj.pricetag),
  access(Obj.key),
  stock(Obj.box),
  copy(Obj.records),
  price(Obj.pricetag);

  const AskKind(this.obj);
  final Obj obj;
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
    this.about = '',
    this.no = '',
    this.way = PayWay.upi,
    this.yes,
    this.saidAt,
  });

  /// [about]: whose money or record it is, or which price. [no]: the token or the bill.
  final String id, who, what, why, about, no;
  final AskKind kind;
  final StaffRole role;
  final DateTime at;

  /// In rupees.
  final int? sum;

  /// How it was paid, for money that goes back.
  final PayWay way;

  /// Null: still open.
  final bool? yes;
  final DateTime? saidAt;
  bool get open => yes == null;

  OwnerAsk said({required bool yes, required DateTime at}) => OwnerAsk(
    id,
    kind,
    who,
    role,
    what,
    why,
    at: this.at,
    sum: sum,
    about: about,
    no: no,
    way: way,
    yes: yes,
    saidAt: at,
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

  /// A yes does it at once: the money goes back, the bill is smaller, the price is new.
  Future<void> answer(String id, {required bool yes}) async {
    final ask = state.requireValue.firstWhere((a) => a.id == id);
    await change((all) => all.withOne((a) => a.id == id, (a) => a.said(yes: yes, at: ref.read(clockProvider).now())));
    if (!yes) return;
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
  }
}
