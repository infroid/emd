import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../upload_controller.dart';
import 'review_page.dart';
import 'send_page.dart';

/// A file that has arrived: it is read, it could not be read, or its values are there to check.
class DraftPage extends ConsumerWidget {
  const DraftPage(this.step, {super.key, required this.onBack});
  final DraftStep step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = recordDraftProvider(step.draftId), draft = ref.watch(provider);
    final now = draft.value, failed = now?.state == RecordDraftState.failed;
    if (now?.state == RecordDraftState.read) return ReviewPage(now!, onBack: onBack);
    return FilePage(
      step.file,
      what: w.recordsReading,
      share: failed ? 0 : (now?.progress ?? 0).toDouble(),
      onBack: onBack,
      stopped: failed
          ? _Unread(step, onBack: onBack)
          : draft.hasError
          ? FailureView(draft.error!, onRetry: () => ref.invalidate(provider))
          : null,
    );
  }
}

class _Unread extends ConsumerWidget {
  const _Unread(this.step, {required this.onBack});
  final DraftStep step;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.gap,
      children: [
        EmdError(
          w.recordsUnread,
          words: w.recordsUnreadWords,
          retry: FrameWords.of(context).tryAgain,
          onRetry: () => _again(context, ref),
          back: FrameWords.of(context).back,
          onBack: onBack,
        ),
        EmdButton.quiet(w.recordsAsPaper, onPressed: () => savePaper(context, ref, step.draftId, originalOnly: true)),
      ],
    );
  }

  Future<void> _again(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(uploadProvider.notifier).readAgain(step.draftId);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }
}
