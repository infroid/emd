import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../records_controller.dart';

/// When the hospitals were last asked over ABHA, and a word to ask them again.
class SyncLine extends ConsumerWidget {
  const SyncLine(this.at, {super.key});
  final DateTime? at;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, at = this.at;
    if (ref.watch(syncProvider)) return EmdStateLine(w.recordsSyncing, icon: EmdIcons.arrowRepeat);
    return EmdStateLine(
      at == null ? 'ABDM' : w.recordsSynced(context.say.dayTime(at)),
      icon: EmdIcons.clock,
      action: w.recordsRefresh,
      onAction: () => _refresh(context, ref),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    final w = context.words;
    try {
      await ref.read(syncProvider.notifier).run();
      if (context.mounted) context.toast(w.recordsUpToDate);
    } on Object catch (e) {
      if (!context.mounted) return;
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'abdm_unreachable' => w.recordsAbdmSilent,
          'facility_not_answering' => w.recordsFacilitySilent,
          'abha_not_linked' || 'abha_deactivated' => w.recordsAbhaOff,
          _ => null,
        },
      );
    }
  }
}
