import 'dart:async';

import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../sos_trial.dart';

/// Only in the mock: chooses what the pretend service does.
class SosTrialBox extends ConsumerWidget {
  const SosTrialBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, trial = ref.watch(sosTrialProvider), keeper = ref.read(sosTrialProvider.notifier);
    final answers = trial.answer == TrialAnswer.answered;
    return EmdMore(
      w.emergencyTrial,
      quiet: true,
      children: [
        Words.small(w.emergencyTrialWhy),
        const Gap(),
        EmdSlab(
          choice: true,
          label: w.emergencyTrial,
          children: [
            for (final a in TrialAnswer.values)
              EmdRow(
                w.emergencyTrialAnswer(a.name),
                sub: w.emergencyTrialSub(a.name),
                picked: trial.answer == a,
                onPressed: () => unawaited(keeper.pick(a)),
              ),
          ],
        ),
        EmdRow(
          w.emergencyTrialCrew,
          end: EmdSwitch(
            on: trial.crew && answers,
            label: w.emergencyTrialCrew,
            onChanged: answers ? (on) => unawaited(keeper.pick(TrialAnswer.answered, crew: on)) : null,
          ),
        ),
      ],
    );
  }
}
