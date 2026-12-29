import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import 'privacy_words.dart';

/// One assistant: what it can read, what it never can, when it ends. The red button ends it now.
class AssistantSheet extends ConsumerStatefulWidget {
  const AssistantSheet(this.assistant, {super.key});
  final AiAssistant assistant;

  @override
  ConsumerState<AssistantSheet> createState() => _AssistantSheetState();
}

class _AssistantSheetState extends ConsumerState<AssistantSheet> {
  var _busy = false;

  Future<void> _stop() async {
    final w = context.words;
    setState(() => _busy = true);
    try {
      await ref.read(rightsRepository).stopAiAssistant(widget.assistant.id);
      if (mounted) _close(w.privacyAiStopped);
    } on Refused {
      // it is over already, so the list was old
      ref.invalidate(aiAssistantsProvider);
      if (mounted) _close(w.privacyAiGone);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e);
    }
  }

  void _close(String said) => context
    ..closeSheet<void>()
    ..toast(said, icon: EmdIcons.slashCircle);

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = widget.assistant, read = a.lastReadAt;
    return EmdSheet(
      title: a.name,
      foot: [
        if (_busy) EmdWait(w.privacySending) else EmdButton.danger(w.privacyAiStop, onPressed: _stop),
        EmdButton.quiet(
          w.privacyAiReads,
          onPressed: () => context
            ..closeSheet<void>()
            ..open('accessLog'),
        ),
      ],
      children: [
        EmdFactLines([
          FactLine(w.privacyAiRead, context.kindsListed(a.recordKinds)),
          FactLine(w.privacyAiCannot, w.privacyAiCannotWhat),
          FactLine(w.privacyAiLast, read == null ? w.privacyAiNothing : context.say.dayTime(read)),
          FactLine(w.privacyAiEnds, context.say.dayTime(a.endsAt)),
        ]),
        const Gap(),
        Words.small(w.privacyAiNotChecked, center: true),
      ],
    );
  }
}
