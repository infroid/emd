import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/research_fit.dart';

/// What to read about: the Medical ID decides, or the person does. Touching a topic makes it their own choice. It stays on this phone.
class TopicsSheet extends ConsumerWidget {
  const TopicsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, chosen = ref.watch(myConditionsProvider).value ?? const <Condition>{};
    final keeper = ref.read(readTopicsProvider.notifier);
    return EmdSheet(
      title: w.researchTopics,
      sub: w.researchTopicsStay,
      foot: [EmdButton(w.researchDone, onPressed: context.closeSheet<void>)],
      children: [
        EmdKeys([
          for (final c in Condition.values)
            KeyItem(
              w.researchCondition(c.name),
              obj: c.obj,
              on: chosen.contains(c),
              onPressed: () => keeper.pick(chosen.contains(c) ? chosen.difference({c}) : {...chosen, c}),
            ),
        ]),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.researchFromId,
              obj: Obj.idcard,
              end: EmdSwitch(
                on: ref.watch(readTopicsProvider)?.fromMedicalId ?? false,
                label: w.researchFromId,
                onChanged: (on) => on ? keeper.useMedicalId() : keeper.pick(const {}),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
