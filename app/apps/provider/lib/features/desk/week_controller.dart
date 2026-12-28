import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// One place in the timetable of a doctor. Free while [name] is null.
@immutable
class Slot {
  const Slot(this.day, this.line, this.at, {this.name, this.from = ''});
  final int day, at;
  final String line;
  final String? name;

  /// Where the booking came from: the poster, the app, the desk.
  final String from;
}

@immutable
class DeskWeek {
  const DeskWeek(this.slots);
  final List<Slot> slots;

  /// [day] counts from today.
  List<Slot> of(int day, String line) => [
    for (final s in slots)
      if (s.day == day && s.line == line) s,
  ];
}

final weekProvider = AsyncNotifierProvider<WeekKeeper, DeskWeek>(WeekKeeper.new);

class WeekKeeper extends SampleDesk<DeskWeek> {
  static const _names = {
    'A': ['Meena Joshi', 'Vikas Shinde', 'Lata Pawar', 'Ramesh Thorat', 'Usha Naik'],
    'B': ['Sameer Gaikwad', 'Anita Bhosale', 'Pooja Deshpande'],
    'C': ['Aarohi Patil', 'Kabir Sawant', 'Ishaan Rao', 'Tara Mane'],
  };
  static const _sources = ['App', 'Poster', 'Desk'];

  @override
  DeskWeek filled() => DeskWeek([
    for (var day = 0; day < 6; day++)
      for (final line in _names.keys) ..._slots(day, line),
  ]);

  static List<Slot> _slots(int day, String line) {
    final names = _names[line]!,
        times = [
          for (var at = day == 0 ? 13 * 60 + 30 : 10 * 60; at < 13 * 60; at += 30) at,
          for (var at = 17 * 60; at < 20 * 60; at += 30) at,
        ];
    return [
      for (final (i, at) in times.indexed)
        (i * 7 + day * 3) % 5 < (day == 0 ? 3 : 2)
            ? Slot(day, line, at, name: names[(i + day) % names.length], from: _sources[(i + day) % 3])
            : Slot(day, line, at),
    ];
  }

  @override
  DeskWeek empty() => DeskWeek([
    for (var day = 0; day < 6; day++)
      for (var at = 17 * 60; at < 20 * 60; at += 30) Slot(day, 'A', at),
  ]);

  Future<void> book(Slot slot, String? name, {String from = 'Desk'}) => change(
    (week) => DeskWeek(
      week.slots.withOne(
        (s) => s.day == slot.day && s.line == slot.line && s.at == slot.at,
        (s) => Slot(s.day, s.line, s.at, name: name, from: from),
      ),
    ),
  );
}
