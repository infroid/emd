import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum LogKind { records, money, access }

@immutable
class LogLine {
  const LogLine(this.at, this.who, this.kind, this.what, {this.watch = false});

  /// Minutes since midnight.
  final int at;
  final String who, what;
  final LogKind kind;

  /// Worth a second look.
  final bool watch;
}

final logProvider = AsyncNotifierProvider<LogKeeper, List<LogLine>>(LogKeeper.new);

class LogKeeper extends SampleDesk<List<LogLine>> {
  @override
  List<LogLine> filled() => const [
    LogLine(12 * 60 + 58, 'Dr. Arjun Kulkarni', LogKind.records, 'Opened the record of A11'),
    LogLine(12 * 60 + 51, 'Tara Gokhale', LogKind.money, 'Prepared a refund of ₹500'),
    LogLine(12 * 60 + 40, 'Sana Shaikh', LogKind.access, 'Moved B7 up: feels unwell'),
    LogLine(12 * 60 + 12, 'Omkar Jagtap', LogKind.access, 'Looked up 31 people today, 2 had a visit', watch: true),
    LogLine(11 * 60 + 30, 'Priya Jadhav', LogKind.records, 'Wrote the vitals of C8'),
    LogLine(10 * 60 + 2, 'Sana Shaikh', LogKind.money, 'Took ₹500 in cash for A4'),
    LogLine(9 * 60 + 20, 'Dr. Neha Sheikh', LogKind.access, 'Signed in on a new phone'),
  ];
  @override
  List<LogLine> empty() => const [];
}
