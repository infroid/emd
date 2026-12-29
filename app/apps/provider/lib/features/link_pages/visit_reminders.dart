import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/prescription_words.dart';

/// One dose of the day that can have a reminder.
@immutable
class VisitDose {
  const VisitDose(this.id, this.medicine, this.part);
  final String id;
  final PrescribedMedicine medicine;
  final DayPart part;

  /// The hour a reminder starts with. The doctor said "morning", not a time, so the patient can change it. For a clinician to confirm.
  int get usualTime => switch (part) {
    DayPart.morning => 8 * 60,
    DayPart.midday => 13 * 60,
    DayPart.evening => 18 * 60,
    DayPart.night => 21 * 60,
  };
}

/// Every dose of a visit, in the order of the day.
List<VisitDose> dosesOf(MyVisit visit) => [
  for (final part in DayPart.values)
    for (final m in visit.medicines)
      if (m.medicine.parts.contains(part))
        VisitDose('${visit.id}/${m.medicine.fullName}/${part.name}', m.medicine, part),
];

/// The reminders of one visit by the id of their dose. They live on this phone, and there is none until the patient asks for one.
final visitRemindersProvider = Provider.autoDispose.family<Map<String, Reminder>, String>(
  (ref, visitId) => {
    for (final r in ref.watch(remindersProvider))
      if (r.id.startsWith('$visitId/')) r.id: r,
  },
);

final visitRemindersKeeper = Provider(VisitRemindersKeeper.new);

class VisitRemindersKeeper {
  const VisitRemindersKeeper(this._ref);
  final Ref _ref;

  /// False when the phone may not show notifications: then nothing was switched on.
  Future<bool> setOn(VisitDose dose, {required bool on}) async {
    if (on && !await _ref.read(phoneToolsProvider).allow(PhonePermission.notifications)) return false;
    _set(dose, on: on);
    return true;
  }

  void setTime(VisitDose dose, int at) => _set(dose, at: at);

  void _set(VisitDose dose, {int? at, bool? on}) {
    final all = _ref.read(remindersProvider), old = all.where((r) => r.id == dose.id).firstOrNull;
    final start =
        old ??
        Reminder(
          id: dose.id,
          kind: ReminderKind.medicine,
          at: dose.usualTime,
          on: false,
          about: dose.id,
          label: dose.medicine.fullName,
        );
    _ref.read(remindersProvider.notifier).set(start.copyWith(at: at, on: on));
  }
}
