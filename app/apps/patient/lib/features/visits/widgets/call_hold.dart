import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../call_controller.dart';
import '../visit_texts.dart';

/// The connection went, or never came. Nothing is captured meanwhile, and the page says so.
class CallHold extends ConsumerWidget {
  const CallHold(this.visit, {super.key, required this.onLeave, required this.onAgain});
  final Visit visit;

  /// With what to say afterwards.
  final ValueChanged<String?> onLeave;

  /// Goes through the check again.
  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, call = ref.watch(videoCallProvider(visit.id)), held = call.stage == CallStage.held;
    final minutes = call.info?.heldMinutes ?? 0, fault = call.fault, yes = call.soundOnly == SoundOnly.yes;
    if (!held) {
      return EmdMoment(
        w.visitsNotConnected,
        obj: Obj.video,
        words: fault is Refused ? context.whyNot(fault.code) : w.visitsNothingCaptured,
        children: [
          EmdButtons([
            EmdButton.secondary(w.visitsLeave, onPressed: () => onLeave(null)),
            EmdButton(w.visitsCallAgain, onPressed: onAgain),
          ]),
        ],
      );
    }
    return EmdMoment(
      w.visitsReconnecting,
      obj: Obj.video,
      words: w.visitsHeld(minutes),
      children: [
        EmdNote(w.visitsPaused, icon: EmdIcons.shieldLock),
        const Gap(),
        EmdRow(
          w.visitsSoundOnly,
          icon: EmdIcons.volumeUp,
          sub: w.visitsOnceBack,
          end: EmdSwitch(
            on: yes,
            label: '${w.visitsSoundOnly}, ${w.visitsOnceBack}',
            onChanged: (on) => unawaited(ref.read(videoCallProvider(visit.id).notifier).soundOnly(yes: on)),
          ),
        ),
        const Gap(),
        EmdButton.secondary(w.visitsLeaveCall, onPressed: () => onLeave(w.visitsRejoin(minutes))),
      ],
    );
  }
}
