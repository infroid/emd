import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../doctor_controller.dart';

/// What the doctor may see: everything of the last days, each with a tick.
class ChoosePageSheet extends ConsumerWidget {
  const ChoosePageSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.trackChoose,
      foot: [EmdButton(w.trackChosen, onPressed: () => context.closeSheet<void>())],
      children: [
        EmdSlab(
          children: [
            for (final id in ref.watch(wholePageProvider).ids)
              if (ref.watch(onPageProvider(id)) case final on)
                EmdRow(
                  id == OnePage.dosesId ? w.trackDoses : context.nameOf(measureOf(id)),
                  obj: id == OnePage.dosesId ? Obj.pillbottle : measureObj(measureOf(id)),
                  picked: on,
                  many: true,
                  onPressed: () => ref.read(pageChoiceProvider.notifier).show(id, on: !on),
                ),
          ],
        ),
      ],
    );
  }
}
