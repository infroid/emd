import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'steps.dart';

/// Leads: one movement to make, then how it felt. Above it lies the switch between outside and inside, or the values of the part.
class TrialCard extends StatelessWidget {
  const TrialCard({required this.trial, required this.failed, required this.onResult, super.key});
  final Trial trial;
  final bool failed;
  final VoidCallback onResult;

  @override
  Widget build(BuildContext context) {
    final m = trial.motion, shown = m.shown;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown == null && !failed) ...[
          Center(
            child: SizedBox(
              width: 260,
              child: EmdSeg(
                label: 'What to see',
                options: const [(false, 'Outside'), (true, 'Inside')],
                chosen: m.isOpen,
                onChanged: m.openUp,
              ),
            ),
          ),
          const Gap(),
        ],
        EmdSlab.pad(
          children: [
            AnimatedSize(
              duration: context.still ? Duration.zero : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_values[shown] case final values?) ...[
                    EmdFacts(values),
                    const Gap.s(),
                    const Words.small('Made-up values', center: true),
                    const Gap(),
                  ],
                  ..._lead(context),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _lead(BuildContext context) {
    final step = trial.step;
    if (failed) return [EmdButton('Show the result', onPressed: onResult)];
    if (step == null) {
      final left = trial.left, seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
      return left == Duration.zero
          ? [EmdButton('Show the result', onPressed: onResult)]
          : [
              Words('Play as you like, ${left.inMinutes}:$seconds left.', center: true),
              EmdButton.quiet('Show the result now', small: true, onPressed: onResult),
            ];
    }
    return [
      Words.small('${step.index + 1} of ${TrialStep.values.length}', center: true),
      const Gap.s(),
      Semantics(
        liveRegion: true,
        child: Words(trial.done ? 'How did that move?' : step.ask, strong: true, center: true),
      ),
      const Gap(),
      if (trial.done)
        Row(
          spacing: 8,
          children: [
            for (final f in [Feel.right, Feel.tooFast, Feel.confusing])
              Expanded(child: EmdButton.secondary(f.words, small: true, wide: true, onPressed: () => trial.feel(f))),
          ],
        )
      else
        EmdButton.quiet('I cannot do it', small: true, onPressed: () => trial.feel(Feel.stuck)),
    ];
  }
}

const _values = {
  BodyPart.heart: [('72', 'Pulse, today 7:10 AM'), ('118/76', 'Blood pressure'), ('172', 'Triglycerides')],
  BodyPart.lungs: [('98%', 'Oxygen'), ('16', 'Breaths a minute')],
};
