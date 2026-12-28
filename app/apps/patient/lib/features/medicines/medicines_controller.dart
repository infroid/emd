import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The medicines taken now, first what runs low, and the past ones.
typedef Shelf = ({List<Medicine> now, List<Medicine> low, List<Medicine> past});

final shelfProvider = Provider.autoDispose<AsyncValue<Shelf>>((ref) {
  final stocks = ref.watch(stockProvider);
  Stock of(Medicine m) => stocks[m.id] ?? unknownStock;
  return ref.watch(medicinesProvider).whenData((all) {
    final active = [...all.where((m) => m.status == MedicineStatus.active)];
    final low = [...active.where((m) => of(m).low)]..sort((a, b) => of(a).left.compareTo(of(b).left));
    return (
      now: [...low, ...active.where((m) => !low.contains(m))],
      low: low,
      past: [...all.where((m) => m.status != MedicineStatus.active)],
    );
  });
});

/// One medicine of the list. Null: it is not there, or the list is not loaded.
final medicineProvider = Provider.autoDispose.family<Medicine?, String>(
  (ref, id) => ref.watch(medicinesProvider).value?.where((m) => m.id == id).firstOrNull,
);

/// One full day of the plan. [share] is null when nothing was due yet, so such a day never counts as missed.
typedef DosesOfDay = ({Day day, int planned, int taken, double? share});

List<DosesOfDay> dosesByDay(DoseHistory history) => [
  for (final d in history.days)
    (day: d.day, planned: d.planned, taken: d.taken, share: d.planned == 0 ? null : d.taken / d.planned),
];

/// The last seven full days of everything with fixed times. Today is not over, so it is not in it.
final weekProvider = Provider.autoDispose<List<DosesOfDay>>(
  (ref) => dosesByDay(ref.watch(allDosesHistoryProvider)).skip(7).toList(),
);

/// The reminders of one medicine: those on this phone, and one that is off for each time it is due and has none.
final medicineRemindersProvider = Provider.autoDispose.family<List<Reminder>, String>((ref, id) {
  final own = [...ref.watch(remindersProvider).where((r) => r.about == id)];
  final times = ref.watch(medicineProvider(id))?.schedule?.times ?? const <MedicineTime>[];
  return [
    ...own,
    for (final (i, t) in times.indexed)
      if (!own.any((r) => r.id == _dueId(id, i))) _due(id, i, t, on: false),
  ]..sort((a, b) => a.at - b.at);
});

String _dueId(String id, int i) => '$id-${i + 1}';
Reminder _due(String id, int i, MedicineTime t, {required bool on, Set<int> days = everyDay}) => Reminder(
  id: _dueId(id, i),
  kind: ReminderKind.medicine,
  about: id,
  at: minutesOf(t.at),
  days: days,
  on: on,
  insists: true,
);

/// A reminder the person adds. It starts at noon, and is kept once they save it.
Reminder newReminderFor(String id, String label) => Reminder(
  id: '$id-own-${newKey()}',
  kind: ReminderKind.medicine,
  about: id,
  at: 12 * 60,
  label: label,
  insists: true,
);

/// Only what the person added can be taken away. The others belong to the times of the medicine and are switched off.
bool isOwnReminder(Reminder r) => r.id.startsWith('${r.about}-own-');

final medicineActions = Provider(MedicineActions.new);

/// Changes that touch both the server and what this phone keeps about a medicine. The server goes first: if it says no, nothing changes.
class MedicineActions {
  MedicineActions(this._ref);
  final Ref _ref;
  MedicinesRepository get _server => _ref.read(medicinesRepository);
  Reminders get _reminders => _ref.read(remindersProvider.notifier);

  /// A medicine that is no longer taken must not ring. For a clinician to confirm.
  Future<void> finish(Medicine m) async {
    await _server.setStatus(m.id, MedicineStatus.finished);
    for (final r in _ref.read(remindersProvider).where((r) => r.about == m.id)) {
      _reminders.set(r.copyWith(on: false));
    }
  }

  Future<void> takeAgain(Medicine m) => _server.setStatus(m.id, MedicineStatus.active);

  Future<void> delete(Medicine m) async {
    await _server.delete(m.id);
    _ref.read(stockProvider.notifier).forget(m.id);
    _ref.read(takenDosesProvider.notifier).forget(m.id);
    _reminders.forget(m.id);
  }

  /// Sets a reminder for each time [m] is due. After a change from [was], one whose dose did not move stays as the person set it, and one
  /// whose dose did keeps its days and its switch. False: the phone does not allow notifications, so the new ones are off.
  Future<bool> remindOf(Medicine m, {Medicine? was}) async {
    final times = m.schedule?.times ?? const <MedicineTime>[], before = was?.schedule?.times ?? const <MedicineTime>[];
    final rings = times.isEmpty || await mayRing(), had = {for (final r in _ref.read(remindersProvider)) r.id: r};
    for (final (i, t) in times.indexed) {
      final old = had[_dueId(m.id, i)];
      if (old != null && i < before.length && before[i].at == t.at) continue;
      _reminders.set(_due(m.id, i, t, on: old?.on ?? rings, days: old?.days ?? everyDay));
    }
    for (var i = times.length; had.containsKey(_dueId(m.id, i)); i++) {
      _reminders.remove(_dueId(m.id, i));
    }
    return rings;
  }

  Future<bool> mayRing() => _ref.read(phoneToolsProvider).allow(PhonePermission.notifications);
}

/// The five things that are compared before a switch.
Map<String, GenericMatch> comparisonOf(GenericOffer o) => {
  'strength': o.comparison.strength,
  'form': o.comparison.form,
  'route': o.comparison.route,
  'device': o.comparison.device,
  'pack': o.comparison.pack,
};

/// A switch needs an approval record, and nothing that differs or is unknown. The same salt, strength or price is not a proof. The server
/// checks it again.
bool maySwitch(GenericOffer o) => o.approval != null && comparisonOf(o).values.every((m) => m == GenericMatch.same);

/// How much cheaper the full pack is, in percent.
int savingOf(GenericOffer o) => (100 * (1 - o.pricePaise / o.prescribedPricePaise)).round();
