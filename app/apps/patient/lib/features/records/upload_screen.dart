import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'review_controller.dart';
import 'upload_controller.dart';
import 'widgets/draft_page.dart';
import 'widgets/fetch_pages.dart';
import 'widgets/filed_page.dart';
import 'widgets/pick_page.dart';
import 'widgets/send_page.dart';

/// Adds a record: pick where it comes from, wait while it is read, check the values, save. Nothing is saved or counted before the person
/// presses save.
class UploadScreen extends ConsumerWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final step = ref.watch(uploadProvider);
    void back() => _back(context, ref, step);
    return PopScope(
      canPop: step is PickStep || step is FiledStep,
      onPopInvokedWithResult: (popped, _) => popped ? null : back(),
      child: switch (step) {
        PickStep() => const PickPage(),
        BlockedStep(:final what) => BlockedPage(what, onBack: back),
        PlacesStep() => PlacesPage(onBack: back),
        SendStep() => SendPage(step, onBack: back),
        DraftStep() => DraftPage(step, onBack: back),
        FetchStep() => FetchPage(step, onBack: back),
        FiledStep() => FiledPage(step),
      },
    );
  }

  /// One step back. Who has checked values is asked first, all others lose nothing.
  Future<void> _back(BuildContext context, WidgetRef ref, UploadStep step) async {
    final w = context.words, upload = ref.read(uploadProvider.notifier);
    switch (step) {
      case PickStep() || FiledStep():
        context.back<void>();
      case BlockedStep() || PlacesStep() || FetchStep(stopped: _?):
        upload.toPick();
      case FetchStep():
        break;
      case DraftStep(:final draftId) when ref.read(reviewProvider(draftId)).checked.isNotEmpty:
        final go = await context.sure(
          w.recordsDiscardAsk,
          sub: w.recordsDiscardSub,
          action: w.recordsDiscard,
          stay: w.recordsStay,
        );
        if (!go || !context.mounted) return;
        upload.callOff();
        context.toast(w.recordsLeft, kind: ToastKind.news);
      case SendStep() || DraftStep():
        upload.callOff();
        context.toast(w.recordsCancelled, kind: ToastKind.news);
    }
  }
}
