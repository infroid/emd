import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../listening.dart';
import 'listen_dial.dart';

/// Something was said that is not written down yet. Nothing shows when all of it is.
class UnsentNote extends ConsumerStatefulWidget {
  const UnsentNote(this.visitId, {super.key});
  final String visitId;

  @override
  ConsumerState<UnsentNote> createState() => _UnsentNoteState();
}

class _UnsentNoteState extends ConsumerState<UnsentNote> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, ear = ref.watch(listeningProvider(widget.visitId));
    if (ear.unsent.isEmpty || ear.sending) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(),
        EmdNote(
          w.consultUnsent(clockOf(ear.unsentSeconds)),
          tone: Tone.warn,
          action: w.tryAgain,
          onAction: () => attempt(
            ref.read(listeningProvider(widget.visitId).notifier).send,
            refused: (_) => context.words.consultNotUsable,
          ),
        ),
      ],
    );
  }
}
