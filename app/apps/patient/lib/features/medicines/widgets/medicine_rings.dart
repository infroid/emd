import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';
import 'count_sheet.dart';
import 'reminders_sheet.dart';
import 'taken_sheet.dart';

/// Reminders, when to order again, and how many doses were taken. Each opens a sheet.
class MedicineRings extends ConsumerWidget {
  const MedicineRings(this.medicine, {super.key});
  final Medicine medicine;

  Future<void> _setAlert(BuildContext context, WidgetRef ref, Stock stock) async {
    final w = context.words, whole = wholeOf(medicine, stock.left);
    final at = await askCount(
      context,
      medicine,
      title: w.medicinesTellMe,
      start: stock.alertAt,
      max: whole,
      obj: Obj.bell,
    );
    if (at == null || !context.mounted) return;
    ref.read(stockProvider.notifier).setAlert(medicine.id, at);
    context.toast(w.medicinesAlertSet(context.counted(medicine, at)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = medicine, stock = ref.watch(stockProvider)[m.id] ?? unknownStock;
    final history = ref.watch(doseHistoryProvider(m.id));
    return EmdRings([
      _reminders(context, ref.watch(medicineRemindersProvider(m.id)).where((r) => r.on).toList()),
      RingItem(
        w.medicinesAlert,
        obj: Obj.bag,
        sub: w.medicinesLeft(context.countShort(m, stock.alertAt)),
        fill: RingShare((stock.alertAt / wholeOf(m, stock.left)).clamp(0, 1).toDouble()),
        say: w.medicinesSayAlert(context.counted(m, stock.alertAt)),
        onPressed: () => _setAlert(context, ref, stock),
      ),
      if (history != null && history.planned > 0)
        RingItem(
          w.medicinesTaken,
          obj: Obj.calendar,
          sub: w.medicinesTakenOf(history.taken, history.planned),
          fill: RingShare(history.taken / history.planned),
          say: w.medicinesSayTaken(history.taken, history.planned),
          onPressed: () => context.sheet<void>((_) => TakenSheet(m.id)),
        ),
    ]);
  }

  RingItem _reminders(BuildContext context, List<Reminder> on) {
    final w = context.words, times = on.map((r) => context.clockShort(r.at)).join(', ');
    return RingItem(
      w.medicinesReminders,
      obj: Obj.bell,
      sub: on.isEmpty ? w.medicinesOff : (on.length > 2 ? w.medicinesOn(on.length) : times),
      fill: RingShare(on.isEmpty ? 0 : 1),
      say: '${w.medicinesReminders}, ${on.isEmpty ? w.medicinesOff : times}',
      onPressed: () => context.sheet<void>((_) => RemindersSheet(medicine.id)),
    );
  }
}
