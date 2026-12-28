import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicines_controller.dart';

/// What is no longer taken, and the prescriptions on paper.
class PastSheet extends ConsumerWidget {
  const PastSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, papers = ref.watch(prescriptionPapersProvider).value;
    final saved = papers == null
        ? null
        : (papers.isEmpty ? w.medicinesPapersNone : w.medicinesPapersSaved(papers.length));
    void open(String name, String id) {
      context.closeSheet<void>();
      context.open(name, {'id': id});
    }

    return EmdSheet(
      title: w.medicinesPastTitle,
      foot: [EmdButton.quiet(w.close, onPressed: context.closeSheet<void>)],
      children: [
        EmdKeys.big([
          for (final m in ref.watch(shelfProvider).value?.past ?? const <Medicine>[])
            KeyItem(
              m.name,
              obj: m.obj,
              sub: m.strength,
              say: [m.name, ?m.strength, ?m.prescriber?.name].join(', '),
              onPressed: () => open('rxDetail', m.id),
            ),
          KeyItem(
            w.medicinesPapers,
            obj: Obj.report,
            sub: saved,
            say: saved == null ? null : w.medicinesSayPapers(saved),
            onPressed: () => open('catDetail', RecordCategoryId.prescriptions.value),
          ),
        ]),
      ],
    );
  }
}
