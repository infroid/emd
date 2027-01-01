import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' show clockProvider;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';
import 'stock_controller.dart';

/// Who sells. It stands on every bill. Made up, like everything else here.
const seller = (name: 'Asha Pharmacy', address: 'Lakshmi Road, Pune', licence: 'MH-00-000000');

/// One medicine out of one batch. Two batches are two lines, so that a batch that is called back can be found.
typedef BilledMedicine = ({String name, int count, String batch, String ends, int rupees});

/// The bill for medicines. Retail supply needs one with a running number, the seller and its licence, name and amount of each medicine
/// (Drugs Rules 1945, rule 65 (4) (3)). Batch and expiry are on it so that a medicine can be called back. For a lawyer and an accountant
/// to confirm: what else has to be on it, such as the tax, and how long it is kept.
@immutable
class MedicineBill {
  const MedicineBill(this.no, this.at, this.who, this.lines, this.way, this.by, {this.doctor = ''});
  final String no, who, by;

  /// Empty for what is sold without a prescription.
  final String doctor;
  final DateTime at;
  final List<BilledMedicine> lines;
  final PayWay way;
  int get sum => lines.fold(0, (n, l) => n + l.rupees);
}

extension BilledItem on StockItem {
  /// The lines of a bill for what was taken [from] each batch. The last line has the rupee that is left over from rounding.
  List<BilledMedicine> billed(Map<String, int> from, int rupees) {
    final all = from.values.fold(0, (a, b) => a + b), lines = <BilledMedicine>[];
    var left = rupees;
    for (final b in batches) {
      final n = from[b.no] ?? 0;
      if (n == 0) continue;
      final last = lines.length + 1 == from.values.where((n) => n > 0).length, now = last ? left : rupees * n ~/ all;
      lines.add((name: name, count: n, batch: b.no, ends: b.ends, rupees: now));
      left -= now;
    }
    return lines;
  }
}

final medicineBillsProvider = AsyncNotifierProvider<MedicineBillsKeeper, List<MedicineBill>>(MedicineBillsKeeper.new);

/// The bills of the pharmacy, the newest first. A bill is never changed: what comes back is a payment below zero.
class MedicineBillsKeeper extends SampleDesk<List<MedicineBill>> {
  static DateTime _at(int hour, int minute) => Day(2026, 6, 12).at(hour * 60 + minute);

  @override
  List<MedicineBill> filled() => [
    MedicineBill(
      'M2042',
      _at(12, 38),
      'Hema Dixit',
      const [(name: 'Cefixime 200 mg', count: 10, batch: 'CX0931', ends: 'Oct 2027', rupees: 120)],
      PayWay.upi,
      'Vaishali More',
      doctor: 'Dr. Nitin Rege, 12345',
    ),
    MedicineBill(
      'M2041',
      _at(12, 20),
      '',
      const [(name: 'Paracetamol 650 mg', count: 15, batch: 'PC8841', ends: 'Mar 2028', rupees: 30)],
      PayWay.cash,
      'Vaishali More',
    ),
  ];
  @override
  List<MedicineBill> empty() => const [];

  /// Writes the bill and takes the money into the book of the hospital under the same number. It answers with that number.
  Future<String> add(
    String who,
    List<BilledMedicine> lines,
    PayWay way, {
    required String by,
    required String what,
    String doctor = '',
  }) async {
    final last = [for (final b in await future) int.parse(b.no.substring(1))].fold(2040, (a, b) => a > b ? a : b);
    final bill = MedicineBill('M${last + 1}', ref.read(clockProvider).now(), who, lines, way, by, doctor: doctor);
    await change((all) => [bill, ...all]);
    if (bill.sum > 0) {
      await ref
          .read(moneyProvider(Firm.hospital).notifier)
          .take(who.isEmpty ? what : who, what, bill.sum, way, by: by, no: bill.no, part: Part.pharmacy);
    }
    return bill.no;
  }
}
