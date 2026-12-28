import 'package:emd_api/emd_api.dart' show Day;
import 'package:meta/meta.dart';

import 'india_time.dart';

/// On which weekdays something happens. 1 is Monday, 7 is Sunday.
const everyDay = {1, 2, 3, 4, 5, 6, 7};
const weekdays = {1, 2, 3, 4, 5}, weekend = {6, 7};

/// One measure the person wants to keep an eye on, or was asked to.
@immutable
class TrackItem {
  const TrackItem({
    required this.measure,
    this.on = true,
    this.askedBy,
    this.days = everyDay,
    this.at,
    this.inBrief = false,
    this.byItself = false,
  });
  final String measure;
  final bool on;

  /// The doctor who asked for it. Null: the person's own choice.
  final String? askedBy;
  final Set<int> days;

  /// When to measure, in minutes since midnight.
  final int? at;

  /// It is asked in the morning brief, so it needs no reminder of its own.
  final bool inBrief;

  /// A watch or the phone counts it.
  final bool byItself;

  bool dueOn(Day day) => on && !byItself && !inBrief && days.contains(day.weekday);

  TrackItem copyWith({bool? on, Set<int>? days, int? at}) => TrackItem(
    measure: measure,
    on: on ?? this.on,
    askedBy: askedBy,
    days: days ?? this.days,
    at: at ?? this.at,
    inBrief: inBrief,
    byItself: byItself,
  );
}

enum ReminderKind { brief, measure, medicine, weekly, own }

/// One reminder on this phone. Nothing about it reaches a server.
@immutable
class Reminder {
  const Reminder({
    required this.id,
    required this.kind,
    required this.at,
    this.days = everyDay,
    this.on = true,
    this.about,
    this.label,
    this.insists = false,
  });
  final String id;
  final ReminderKind kind;

  /// Minutes since midnight.
  final int at;
  final Set<int> days;
  final bool on;

  /// The id of the measure or the medicine.
  final String? about;

  /// The person's own name for it.
  final String? label;

  /// Rings like an alarm, also in the quiet hours.
  final bool insists;

  bool ringsOn(Day day) => on && days.contains(day.weekday);

  /// A reminder without a day never rings, so it is off.
  Reminder copyWith({int? at, Set<int>? days, bool? on, String? label, bool? insists}) {
    final when = days ?? this.days;
    return Reminder(
      id: id,
      kind: kind,
      at: at ?? this.at,
      days: when,
      on: (on ?? this.on) && when.isNotEmpty,
      about: about,
      label: label ?? this.label,
      insists: insists ?? this.insists,
    );
  }
}

/// From when to when only what insists may ring. It can run over midnight.
@immutable
class QuietHours {
  const QuietHours({required this.from, required this.to, this.on = true});
  final int from, to;
  final bool on;

  bool covers(DateTime moment) {
    final m = moment.minuteOfDay;
    return on && (from <= to ? m >= from && m < to : m >= from || m < to);
  }
}

/// One thing to do that came out of a doctor's advice, an alert or a late check-up.
@immutable
class Step {
  const Step({required this.id, required this.title, this.from, this.by, this.doneOn, this.measure});
  final String id;

  /// As the doctor wrote it, or as the person did.
  final String title;

  /// The doctor it came from. Null: from the check-ups.
  final String? from;
  final Day? by, doneOn;
  final String? measure;

  bool get done => doneOn != null;
  bool lateOn(Day today) => !done && by != null && by! < today;
}
