import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/patient_words.dart';
import '../calls_controller.dart';

/// One call: who, why, what to say, and how it ended.
class CallCard extends ConsumerStatefulWidget {
  const CallCard(this.call, {super.key});
  final DeskCall call;

  @override
  ConsumerState<CallCard> createState() => _CallCardState();
}

class _CallCardState extends ConsumerState<CallCard> with Busy {
  Future<void> _end(CallEnd end) async {
    final w = context.words, name = widget.call.name;
    if (!await attempt(() => ref.read(callsProvider.notifier).end(widget.call.id, end)) || !mounted) return;
    context.toast(end == CallEnd.reached ? w.deskReached(name) : w.deskTryLater(name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = widget.call;
    return EmdSlab.pad(
      children: [
        Center(child: PatientFace.large(c.name)),
        const Gap(),
        Words.title(c.name, center: true),
        Words.small(w.deskCallWhy(c.kind.name, c.about), center: true),
        const Gap(),
        Words(w.deskCallSay(c.kind.name, c.about), center: true),
        const Gap(),
        EmdButton(
          '+91 ${c.phone}',
          icon: EmdIcons.telephone,
          label: '${w.callVerb} ${c.name}',
          wide: true,
          onPressed: () => context.toast(w.deskCallPretend, kind: ToastKind.news),
        ),
        const Gap(),
        EmdButtons([
          EmdButton.quiet(w.deskNoAnswer, onPressed: busy ? null : () => _end(CallEnd.noAnswer)),
          EmdButton.quiet(w.deskReachedShort, onPressed: busy ? null : () => _end(CallEnd.reached)),
        ]),
      ],
    );
  }
}
