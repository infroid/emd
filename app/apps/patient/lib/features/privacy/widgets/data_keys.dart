import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/data_copy.dart';
import '../privacy_controller.dart';

/// Who saw it, what you may do with it, a copy of it, and an end to all sharing.
class DataKeys extends ConsumerWidget {
  const DataKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdKeys([
      KeyItem(w.privacyWhoSaw, obj: Obj.seen, onPressed: () => context.open('accessLog')),
      KeyItem(
        w.privacyYourRights,
        obj: Obj.scales,
        say: w.privacySayYourRights,
        onPressed: () => context.open('dataRights'),
      ),
      KeyItem(
        w.privacyExport,
        obj: Obj.pdf,
        say: w.privacySayExport,
        onPressed: () => askForDataCopy(context, ref, DataCopyKind.download),
      ),
      KeyItem(w.privacyStopAll, obj: Obj.key, onPressed: () => _stopAll(context, ref)),
    ]);
  }

  Future<void> _stopAll(BuildContext context, WidgetRef ref) async {
    final w = context.words, people = ref.read(personRepository);
    final sure = await context.sure(
      w.privacyStopAllAsk,
      sub: w.privacyStopAllStays,
      signs: [
        SignItem(w.privacyStopAllEnds, obj: Obj.key),
        SignItem(w.privacyStopAllSeen, obj: Obj.seen, tone: Tone.warn),
        SignItem(w.privacyStopAllNext, obj: Obj.calendar),
      ],
      action: w.privacyStopAllDo,
    );
    if (!sure) return;
    try {
      final stopped = await people.stopAllSharing();
      if (context.mounted) _done(context, any: stopped.endedIds.isNotEmpty);
    } on Failure catch (e) {
      if (!context.mounted) return;
      if (e is! TooSlow) return context.toastFailure(e);
      // it may have happened all the same: the rings show what is true
      loadViewersAgain(ref);
      context.toast(w.privacyUnsure, kind: ToastKind.failed);
    }
  }

  void _done(BuildContext context, {required bool any}) => any
      ? context.toast(
          context.words.privacyStopAllDone,
          icon: EmdIcons.slashCircle,
          action: context.words.privacyReceipt,
          onAction: () => context.open('abhaConsent', {'tab': 'history'}),
        )
      : context.toast(context.words.privacyStopAllNone, kind: ToastKind.news);
}
