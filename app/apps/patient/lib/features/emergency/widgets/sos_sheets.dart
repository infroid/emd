import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../sos_controller.dart';
import '../sos_run.dart';
import 'call_112.dart';
import 'request_words.dart';
import 'sos_way.dart';

/// Asks before anything is sent. Answers with true to send.
class ConfirmSheet extends StatelessWidget {
  const ConfirmSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.emergencyAskTitle,
      sub: w.emergencyAskSub,
      foot: [
        EmdButton.danger(w.emergencySend, onPressed: () => context.closeSheet(true)),
        const Call112.quiet(),
        EmdButton.quiet(w.cancel, onPressed: () => context.closeSheet<bool>()),
      ],
      children: const [SosWay()],
    );
  }
}

enum StillOpenChoice { show, another }

/// So that a second press is never a second alarm by mistake.
class StillOpenSheet extends StatelessWidget {
  const StillOpenSheet(this.startedAt, {super.key});
  final DateTime startedAt;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.emergencyStillOpen,
      sub: w.emergencyStillOpenSub(context.within(startedAt)),
      foot: [
        const Call112(),
        EmdButton.secondary(w.emergencyShowIt, onPressed: () => context.closeSheet(StillOpenChoice.show)),
        EmdButton.quiet(w.emergencyAnother, onPressed: () => context.closeSheet(StillOpenChoice.another)),
      ],
    );
  }
}

/// Closing it here calls nobody off, and it says so first. Answers with the record that stays.
class CancelSheet extends ConsumerStatefulWidget {
  const CancelSheet({super.key});

  @override
  ConsumerState<CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends ConsumerState<CancelSheet> {
  var _phase = SosPhase.sending;
  var _busy = false, _failed = false;

  Future<void> _cancel() async {
    setState(() => _busy = true);
    try {
      final record = await ref.read(sosProvider.notifier).cancel();
      if (mounted) context.closeSheet<EmergencyRequest>(record);
    } on Failure {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, phase = _phase = ref.watch(sosNowProvider)?.phase ?? _phase;
    final nobody = phase == SosPhase.notSent || phase == SosPhase.offline;
    return EmdSheet(
      title: w.emergencyCancelTitle,
      foot: [
        const Call112(),
        EmdButton.secondary(
          _busy ? w.emergencyCancelling : w.emergencyCancelAndKeep,
          onPressed: _busy ? null : _cancel,
        ),
        EmdButton.quiet(w.emergencyKeepOpen, onPressed: () => context.closeSheet<EmergencyRequest>()),
      ],
      children: [
        EmdSigns([
          SignItem(w.emergencyCallGoesOn, obj: Obj.phone),
          SignItem(w.emergencyWhoHasIt(phase.name), obj: Obj.headset),
        ]),
        const Gap(),
        if (_failed)
          EmdNote(w.emergencyNotCancelledSub, title: w.emergencyNotCancelled, tone: Tone.bad, alert: true)
        else
          EmdNote(
            nobody ? w.emergencyTell112 : w.emergencyTellThem,
            title: w.emergencyCallsNobodyOff(nobody ? 'nobody' : 'other'),
            tone: Tone.warn,
          ),
      ],
    );
  }
}
