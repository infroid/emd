import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/prescription_words.dart';
import '../visit_reminders.dart';
import 'reminders_sheet.dart';

/// How many tablets at each time of the day, then every medicine by itself.
class VisitMedicines extends ConsumerWidget {
  const VisitMedicines(this.visit, {super.key});
  final MyVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, tablets = _tablets(visit), doses = dosesOf(visit);
    final on = ref.watch(visitRemindersProvider(visit.id)).values.where((r) => r.on).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(tablets == null ? w.linkPagesMedicines : w.linkPagesDailyTablets, first: true),
        if (tablets != null) ...[
          EmdDoseDay(
            {for (final MapEntry(:key, :value) in tablets.entries) key: context.say.number(value, decimals: 2)},
            names: context.dayPartNames,
            label: [
              for (final MapEntry(:key, :value) in tablets.entries)
                '${w.dayPart(key.name)}: ${context.say.number(value, decimals: 2)}',
            ].join(', '),
          ),
          const Gap(),
        ],
        EmdSlab(
          children: [
            for (final m in visit.medicines) _medicine(context, m.medicine),
            if (doses.isNotEmpty)
              EmdRow(
                w.linkPagesReminders,
                obj: Obj.bell,
                value: on == 0
                    ? w.linkPagesOff
                    : (on == doses.length ? w.linkPagesOn : w.linkPagesSomeOn(on, doses.length)),
                onPressed: () => context.sheet<void>((_) => RemindersSheet(visit)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _medicine(BuildContext context, PrescribedMedicine m) => EmdRow(
    m.fullName,
    obj: m.obj,
    under: [DoseLine(m, after: context.restOf(m))],
    onPressed: () => context.sheet<void>((_) => _MedicineSheet(m)),
  );

  /// The sum for each time of the day. Null unless every medicine with a fixed time is a tablet with a known amount: tablets and drops
  /// make no sum.
  static Map<DayPart, num>? _tablets(MyVisit visit) {
    final daily = [for (final m in visit.medicines) m.medicine].where((m) => m.parts.isNotEmpty);
    if (daily.isEmpty || daily.any((m) => m.unit != PrescribedUnit.tablet || m.amount == null)) return null;
    final sums = <DayPart, num>{};
    for (final m in daily) {
      for (final p in m.parts) {
        sums[p] = (sums[p] ?? 0) + m.amount!;
      }
    }
    return sums;
  }
}

/// One medicine: how much at which time, with or without food, and for how long.
class _MedicineSheet extends StatelessWidget {
  const _MedicineSheet(this.medicine);
  final PrescribedMedicine medicine;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = medicine;
    final how = [context.foodOf(m), context.lengthOf(m)?.toLowerCase()].nonNulls.join(', ');
    return EmdSheet(
      title: m.fullName,
      sub: how.isEmpty ? null : how,
      foot: [EmdButton.secondary(w.linkPagesClose, onPressed: context.closeSheet<void>)],
      children: [
        if (m.parts.isNotEmpty) ...[
          EmdDoseDay(context.dayOf(m), names: context.dayPartNames, label: context.doseOf(m)),
          const Gap(),
        ],
        Words(m.amount == null ? w.linkPagesAskAmount : context.doseOf(m), center: true),
      ],
    );
  }
}
