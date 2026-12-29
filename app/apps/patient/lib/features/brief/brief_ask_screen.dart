import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/measure_words.dart';
import 'ask_controller.dart';

/// One question at a time, one tap for an answer. A skipped one stays empty.
class BriefAskScreen extends ConsumerWidget {
  const BriefAskScreen({super.key});

  void _on(BuildContext context, AskingKeeper asking) {
    if (asking.next()) return;
    final w = context.words, saved = asking.save();
    context.back<void>();
    saved ? context.toast(w.briefSaved) : context.toast(w.briefNoneSaved, kind: ToastKind.news);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, round = ref.watch(askingProvider), asking = ref.read(askingProvider.notifier);
    if (round.questions.isEmpty) {
      return EmdPage(
        head: EmdHead(w.briefAskTitle, leading: const BackKey()),
        children: [
          EmdEmpty(w.briefNoQuestions, obj: Obj.smile, action: w.briefPlan, onAction: () => context.swap('trackPlan')),
        ],
      );
    }
    final m = round.now, answer = round.picked[m.id] ?? ref.watch(answersProvider)[m.id]?.value.round();
    return PopScope(
      canPop: round.at == 0,
      onPopInvokedWithResult: (gone, _) {
        if (!gone) asking.back();
      },
      child: EmdPage(
        head: EmdHead(
          w.briefAskTitle,
          leading: BackKey(onPressed: () => round.at == 0 ? context.back<void>() : asking.back()),
        ),
        foot: EmdFoot(
          children: [
            EmdButton(
              round.last ? w.briefSave : w.briefNext,
              onPressed: answer == null ? null : () => _on(context, asking),
            ),
            EmdButton.quiet(
              w.briefSkip,
              onPressed: () {
                asking.skip();
                _on(context, asking);
              },
            ),
          ],
        ),
        children: [
          EmdSteps(
            at: round.at + 1,
            of: round.questions.length,
            label: w.briefQuestionOf(round.at + 1, round.questions.length),
          ),
          Words.title(w.briefAsk(m.id)),
          const Gap.slab(),
          EmdKeys.big([
            for (final (i, choice) in m.choices.indexed)
              KeyItem(
                choice.of(context.say.locale),
                obj: choiceObj(i, m.choices.length),
                on: answer == i,
                onPressed: () => asking.pick(i),
              ),
          ]),
        ],
      ),
    );
  }
}
