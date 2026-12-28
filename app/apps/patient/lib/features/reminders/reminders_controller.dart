import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart' show DayPart;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One line of the list: one reminder, or all the medicines of one part of the day together.
class Ring {
  const Ring(this.all);
  final List<Reminder> all;

  Reminder get first => all.first;
  ReminderKind get kind => first.kind;

  /// The times it rings at, in minutes, in the order of the day.
  List<int> get times => {for (final r in all) r.at}.toList()..sort();
  bool get on => all.any((r) => r.on);

  /// The medicines it is about.
  Set<String> get about => {for (final r in all) ?r.about};
}

/// The rings that share their days, in the order of the day.
typedef RingDays = ({Set<int> days, List<Ring> rings});

/// Every reminder of this phone: what rings each day first, then the ones of single days.
final ringDaysProvider = Provider.autoDispose<List<RingDays>>((ref) {
  final groups = <String, List<Reminder>>{};
  for (final r in ref.watch(remindersProvider)) {
    final days = (r.days.toList()..sort()).join();
    final what = r.kind == ReminderKind.medicine ? 'medicine ${DayPart.of(r.at).name}' : r.id;
    (groups['$days $what'] ??= []).add(r);
  }
  final byDays = <String, RingDays>{};
  for (final all in groups.values) {
    final days = all.first.days, key = (days.toList()..sort()).join();
    (byDays[key] ??= (days: days, rings: [])).rings.add(Ring(all));
  }
  return [...byDays.values.where((d) => d.days.length == 7), ...byDays.values.where((d) => d.days.length != 7)];
});

final reminderKeeper = Provider(ReminderKeeper.new);

class ReminderKeeper {
  ReminderKeeper(this._ref);
  final Ref _ref;
  Reminders get _all => _ref.read(remindersProvider.notifier);

  /// All of a line goes on or off together.
  void turn(Ring ring, {required bool on}) {
    for (final r in ring.all) {
      _all.set(r.copyWith(on: on));
    }
  }

  void move(Reminder reminder, int at) => _all.set(reminder.copyWith(at: at));
}
