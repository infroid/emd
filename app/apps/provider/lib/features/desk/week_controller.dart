import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide Person;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/people.dart';
import '../../shared/sample_desk.dart';
import '../../shared/without_internet.dart';

/// One place in the timetable of a doctor. Free while [name] is null.
@immutable
class Slot {
  const Slot(this.day, this.line, this.at, {this.name, this.phone = '', this.from = ''});

  /// Days from today, and minutes since midnight.
  final int day, at;
  final String line;
  final String? name;

  /// Where the clinic calls when something changes.
  final String phone;

  /// Where the booking came from: the poster, the app, the desk.
  final String from;
  String get id => '$day-$line-$at';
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

  /// The open booking of somebody. There is never more than one.
  Slot? openFor(String name, String phone) => slots
      .where((s) => s.name == name && (phone.isEmpty || s.phone.isEmpty || _digits(s.phone) == _digits(phone)))
      .firstOrNull;
  static String _digits(String words) => words.replaceAll(RegExp(r'\D'), '');
}

final weekProvider = AsyncNotifierProvider<WeekKeeper, DeskWeek>(WeekKeeper.new);

/// The bookings can be read without internet. A new one needs it: the app gives away the same times.
class WeekKeeper extends SampleDesk<DeskWeek> with OnDevice {
  /// "Come again in three months" has to fit.
  static const days = 92;
  static const _lines = ['A', 'B', 'C'];
  static const _first = ['Asmita', 'Bharat', 'Chitra', 'Dilip', 'Ekta', 'Farah', 'Girish', 'Hina', 'Irfan', 'Jyoti'];
  static const _last = ['Apte', 'Bane', 'Chavan', 'Dhole', 'Ekbote', 'Fernandes', 'Gore', 'Hegde', 'Inamdar', 'Jain'];
  static const _sources = ['App', 'Poster', 'Desk'];

  @override
  DeskWeek filled() => DeskWeek(_all(booked: true));
  @override
  DeskWeek empty() => DeskWeek(_all(booked: false));

  /// Closed on a Sunday. Every person of the samples stands here once.
  List<Slot> _all({required bool booked}) {
    final today = ref.read(clockProvider).now().indiaDay;
    var n = 0;
    return [
      for (var day = 0; day < days; day++)
        if (today.add(day).weekday != DateTime.sunday)
          for (final line in booked ? _lines : const ['A'])
            for (final (i, at) in _times(day).indexed)
              if (booked && day == 1 && line == 'A' && i == 1)
                Slot(day, line, at, name: 'Ramesh Thorat', phone: '90000 02275', from: 'App')
              else if (booked && day == 1 && line == 'A' && i == 2)
                Slot(day, line, at, name: 'Usha Naik', phone: '90000 05561', from: 'Desk')
              else if (booked && n < 100 && (i * 7 + day * 3) % 5 < (day < 6 ? 2 : (day < 20 ? 1 : 0)))
                Slot(
                  day,
                  line,
                  at,
                  name: '${_first[n % 10]} ${_last[(n ~/ 10 + n) % 10]}',
                  phone: '90000 1${'${n++}'.padLeft(4, '0')}',
                  from: _sources[(i + day) % 3],
                )
              else
                Slot(day, line, at),
    ];
  }

  static List<int> _times(int day) => [
    for (var at = day == 0 ? 13 * 60 + 30 : 10 * 60; at < 13 * 60; at += 30) at,
    for (var at = 17 * 60; at < 20 * 60; at += 30) at,
  ];

  /// Takes the slot for somebody. An open booking of the same person moves here: there is never a second one.
  Future<void> book(Slot slot, String name, String phone, {String from = 'Desk'}) => change((week) {
    final old = week.openFor(name, phone);
    return DeskWeek([
      for (final s in week.slots)
        if (s.id == slot.id)
          Slot(s.day, s.line, s.at, name: name, phone: phone, from: from)
        else if (s.id == old?.id)
          Slot(s.day, s.line, s.at)
        else
          s,
    ]);
  });

  Future<void> cancel(Slot slot) =>
      change((week) => DeskWeek(week.slots.withOne((s) => s.id == slot.id, (s) => Slot(s.day, s.line, s.at))));
}

/// Whom the desk is booking for, taken along from the page of the person. Null: nobody yet.
final bookingForProvider = NotifierProvider<BookingFor, Person?>(BookingFor.new);

class BookingFor extends Notifier<Person?> {
  @override
  Person? build() => null;
  void take(Person? person) => state = person;
}
