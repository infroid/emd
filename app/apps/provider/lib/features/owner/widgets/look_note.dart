import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/emd_look.dart';
import '../../../shared/log.dart';
import '../../../shared/money_book.dart';

/// EMD sees a record right now. As long as that is so, it stands above everything else, with the way to end it.
class LookNote extends ConsumerStatefulWidget {
  const LookNote(this.firm, this.until, {super.key});
  final Firm firm;
  final DateTime until;

  @override
  ConsumerState<LookNote> createState() => _LookNoteState();
}

class _LookNoteState extends ConsumerState<LookNote> with Busy {
  Future<void> _end() => attempt(
    () async => ref.read(emdLookProvider(widget.firm).notifier).end(),
    log: (LogKind.access, context.words.logLookEnded),
  );

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdNote(
          w.ownerLookUntil(context.say.time(widget.until)),
          icon: EmdIcons.eye,
          tone: Tone.warn,
          action: w.ownerLookEnd,
          onAction: _end,
        ),
        const Gap(),
      ],
    );
  }
}
