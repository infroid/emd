import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/allergy.dart';
import '../../shared/dose_sheet.dart';
import 'medicine_texts.dart';
import 'medicines_controller.dart';
import 'widgets/medicine_facts.dart';
import 'widgets/medicine_hero.dart';
import 'widgets/medicine_menu.dart';
import 'widgets/medicine_rings.dart';

/// How much is left, and when is it due? One medicine, taken now or finished.
class RxDetailScreen extends ConsumerStatefulWidget {
  const RxDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<RxDetailScreen> createState() => _RxDetailScreenState();
}

class _RxDetailScreenState extends ConsumerState<RxDetailScreen> {
  /// Stays on the page while it closes after the medicine was deleted.
  Medicine? _last;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = _last = ref.watch(medicineProvider(widget.id)) ?? _last;
    final active = m?.status == MedicineStatus.active;
    return EmdPage(
      head: EmdHead(
        m?.name ?? w.medicinesOne,
        sub: m?.strength,
        leading: const BackKey(),
        trailing: [if (m != null) MedicineMenu(m)],
      ),
      foot: m != null && active ? _Foot(m) : null,
      children: [
        AsyncView(
          ref.watch(medicinesProvider),
          onRetry: () => ref.invalidate(medicinesProvider),
          builder: (context, _) => m == null
              ? EmdEmpty(
                  w.medicinesGone,
                  obj: Obj.pillbottle,
                  action: w.medicinesAll,
                  onAction: () => context.swap('rx'),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (active) AllergyNote(m),
                    MedicineHero(m),
                    if (active) ...[
                      DoseTimes(m),
                      const Gap.group(),
                      MedicineRings(m),
                      const Gap(),
                    ] else
                      const Gap.group(),
                    MedicineFacts(m),
                  ],
                ),
        ),
      ],
    );
  }
}

/// The filled button is what matters now: the dose, or the refill when little is left.
class _Foot extends ConsumerWidget {
  const _Foot(this.medicine);
  final Medicine medicine;

  Future<void> _log(BuildContext context, WidgetRef ref) async {
    final log = ref.read(doseLog), often = context.howOften(medicine.schedule);
    if (!await askDose(context, medicine, often: often) || !context.mounted) return;
    final w = context.words, left = ref.read(stockProvider.notifier).of(medicine.id).left, dose = log.newest!;
    context.toast(
      left == null || left > 0
          ? w.medicinesDoseSaved(context.leftLong(medicine, left))
          : (dose.used > 0 ? w.medicinesDoseLast : w.medicinesDoseCount),
      action: w.medicinesUndo,
      onAction: () => log.takeBack(dose),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, low = runsLow(medicine, ref.watch(stockProvider)[medicine.id] ?? unknownStock);
    return EmdFoot(
      children: [
        EmdButtons([
          EmdButton(
            w.medicinesLogDose,
            kind: low ? ButtonKind.secondary : ButtonKind.primary,
            onPressed: () => _log(context, ref),
          ),
          EmdButton(
            w.medicinesOrderOne,
            kind: low ? ButtonKind.primary : ButtonKind.secondary,
            onPressed: () => context.open('refillCart', {'add': medicine.id}),
          ),
        ]),
      ],
    );
  }
}
