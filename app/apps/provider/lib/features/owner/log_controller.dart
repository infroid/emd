import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/money_book.dart';
import '../../shared/sample_desk.dart';

enum LogKind { records, money, access }

@immutable
class LogLine {
  const LogLine(this.at, this.who, this.kind, this.what, {this.watch = false, this.where = '', this.more = const []});
  final DateTime at;

  /// [where]: the device or the counter.
  final String who, what, where;
  final LogKind kind;

  /// Worth a second look.
  final bool watch;

  /// The parts of the line: which files were opened. Numbers of files, never names.
  final List<String> more;
}

final logProvider = AsyncNotifierProvider.family<LogKeeper, List<LogLine>, Firm>(LogKeeper.new);

class LogKeeper extends SampleDesk<List<LogLine>> {
  LogKeeper(this.firm);
  final Firm firm;
  static DateTime _at(int day, int hour, int minute) => Day(2026, 6, day).at(hour * 60 + minute);

  @override
  List<LogLine> filled() => firm == Firm.own
      ? [
          LogLine(_at(12, 12, 40), 'Dr. Meera Nair', LogKind.records, 'Opened record 0207', where: 'Phone'),
          LogLine(_at(12, 11, 34), 'Ramesh Patil', LogKind.money, 'Took ₹400, UPI', where: 'Front desk'),
          LogLine(_at(12, 9, 5), 'Ramesh Patil', LogKind.access, 'Signed in', where: 'Front desk'),
          LogLine(_at(11, 19, 58), 'Ramesh Patil', LogKind.money, 'Closed the day', where: 'Front desk'),
          LogLine(_at(11, 17, 12), 'Dr. Meera Nair', LogKind.records, 'Signed a prescription', where: 'Phone'),
        ]
      : [
          LogLine(_at(12, 12, 58), 'Dr. Arjun Kulkarni', LogKind.records, 'Opened record A11', where: 'Room 1'),
          LogLine(_at(12, 12, 51), 'Tara Gokhale', LogKind.money, 'Prepared refund, ₹500', where: 'Counter 2'),
          LogLine(_at(12, 12, 40), 'Sana Shaikh', LogKind.access, 'Moved B7 up', where: 'Front desk'),
          LogLine(
            _at(12, 12, 12),
            'Omkar Jagtap',
            LogKind.access,
            'Looked up 31 people',
            watch: true,
            where: 'Own phone, outside of duty',
            more: const ['0101 to 0118, one after the other', '0207, 0208, 0113, 0166', '9 more'],
          ),
          LogLine(_at(12, 11, 30), 'Reshma Pawar', LogKind.records, 'Wrote vitals of C8', where: 'Nurse room'),
          LogLine(_at(12, 10, 2), 'Sana Shaikh', LogKind.money, 'Took ₹500 cash, A4', where: 'Front desk'),
          LogLine(_at(12, 9, 20), 'Dr. Neha Sheikh', LogKind.access, 'Signed in, new phone', where: 'Phone'),
          LogLine(_at(11, 20, 4), 'Sana Shaikh', LogKind.money, 'Closed the day', where: 'Front desk'),
          LogLine(_at(11, 10, 2), 'Dr. Arjun Kulkarni', LogKind.money, 'Said no to a new price', where: 'Phone'),
          LogLine(_at(10, 17, 40), 'Dr. Arjun Kulkarni', LogKind.records, 'Allowed a record copy', where: 'Phone'),
          LogLine(_at(9, 16, 25), 'Omkar Jagtap', LogKind.access, 'Asked to join with a new phone', where: 'Own phone'),
        ];
  @override
  List<LogLine> empty() => const [];
}
