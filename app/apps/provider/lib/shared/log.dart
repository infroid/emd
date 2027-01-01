import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'money_book.dart';
import 'sample_desk.dart';

enum LogKind {
  records,
  money,
  access,

  /// Machines and orders of a hospital.
  house,
}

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

/// What was done since the app was opened, the newest first. `Busy.attempt` writes here in the same step as the act itself, so that an act
/// without its line cannot happen. With a real server the line is written there.
final loggedProvider = NotifierProvider.family<Logged, List<LogLine>, Firm>(Logged.new);

class Logged extends Notifier<List<LogLine>> {
  Logged(this.firm);
  final Firm firm;

  @override
  List<LogLine> build() => const [];
  void add(LogLine line) => state = [line, ...state];
}

/// What the log held before.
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
          for (var day = 8; day > 0; day--)
            if (Day(2026, 6, day).weekday != DateTime.sunday) ..._usual(day),
        ];

  /// What a day without surprises leaves in the log. The newest is on top.
  static List<LogLine> _usual(int day) => [
    LogLine(_at(day, 20, day), 'Sana Shaikh', LogKind.money, 'Closed the day', where: 'Front desk'),
    LogLine(_at(day, 18, 10 + day), 'Tara Gokhale', LogKind.money, 'Took ₹${300 + day * 50}, UPI', where: 'Counter 2'),
    LogLine(_at(day, 16, 40 - day), 'Dr. Neha Sheikh', LogKind.records, 'Signed a prescription', where: 'Room 2'),
    LogLine(_at(day, 12, 20 + day), 'Dr. Arjun Kulkarni', LogKind.records, 'Opened record A$day', where: 'Room 1'),
    LogLine(_at(day, 11, 5 + day), 'Reshma Pawar', LogKind.records, 'Wrote vitals of A$day', where: 'Nurse room'),
    LogLine(_at(day, 10, 30 - day), 'Sana Shaikh', LogKind.money, 'Took ₹500 cash, A$day', where: 'Front desk'),
    LogLine(_at(day, 9, day), 'Sana Shaikh', LogKind.access, 'Signed in', where: 'Front desk'),
  ];
  @override
  List<LogLine> empty() => const [];
}
