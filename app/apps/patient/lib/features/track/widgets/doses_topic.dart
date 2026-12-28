import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../track_controller.dart';

/// Medicines as a topic: how much of the plan was taken in the last 14 full days. The rest is on the page of the medicines.
class DosesTopic extends ConsumerWidget {
  const DosesTopic({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    ref.watch(medicinesProvider),
    onRetry: () => ref.invalidate(medicinesProvider),
    builder: (context, _) {
      final w = context.words, past = ref.watch(allDosesHistoryProvider), late = ref.watch(lateDosesProvider) ?? 0;
      if (past.planned == 0) {
        return EmdEmpty(
          w.trackNoDoses,
          obj: Obj.pillbottle,
          action: w.trackAllMedicines,
          onAction: () => context.open('rx'),
        );
      }
      final taken = w.trackDosesTaken(past.taken, past.planned);
      return Column(
        children: [
          EmdDial.share(
            past.taken / past.planned,
            size: 236,
            label: '$taken, ${w.trackDays14}',
            children: [
              const EmdObject(Obj.pillbottle, size: 64),
              DiscTitle(w.trackShare(100 * past.taken ~/ past.planned)),
              DiscSmall(w.trackDays14),
            ],
          ),
          const Gap(),
          Words(taken, tone: Tone.muted, center: true),
          if (late > 0) Words(w.trackDosesLate(late), tone: Tone.warn, strong: true, center: true),
          const Gap(),
          EmdButton.secondary(w.trackAllMedicines, onPressed: () => context.open('rx')),
        ],
      );
    },
  );
}
