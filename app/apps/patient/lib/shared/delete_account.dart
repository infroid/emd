import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'data_copy.dart';

/// Asks before an account is deleted, and deletes it. The app then starts again, signed out, and says when everything is erased.
///
/// For a lawyer to confirm: the 14 days, what the law keeps and for how long, and that no share or consent comes back.
Future<void> askDeleteAccount(BuildContext context) => context.sheet<void>((_) => const _DeleteAccountSheet());

class _DeleteAccountSheet extends ConsumerStatefulWidget {
  const _DeleteAccountSheet();

  @override
  ConsumerState<_DeleteAccountSheet> createState() => _DeleteAccountSheetState();
}

class _DeleteAccountSheetState extends ConsumerState<_DeleteAccountSheet> {
  var _understood = false, _busy = false;

  Future<void> _delete() async {
    final w = context.words, say = context.say, farewell = ref.read(farewellProvider.notifier);
    setState(() => _busy = true);
    try {
      final gone = await ref.read(personRepository).deleteAccount();
      farewell.set(Farewell(w.deleteDone(say.onDay(gone.eraseOn), gone.reference)));
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      // the server may have closed it all the same
      e is TooSlow ? context.toast(w.deleteUnsure, kind: ToastKind.failed) : context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return PopScope(
      canPop: !_busy,
      child: EmdSheet(
        title: w.deleteTitle,
        sub: w.deleteSub,
        foot: _busy
            ? [EmdWait(w.deleteBusy)]
            : [
                EmdButton.danger(_understood ? w.deleteDo : w.deleteTickFirst, onPressed: _understood ? _delete : null),
                EmdButton.quiet(w.deleteKeep, onPressed: context.closeSheet<void>),
              ],
        children: [
          EmdSigns([
            SignItem(w.deleteAfter, obj: Obj.clock, tone: Tone.warn),
            SignItem(w.deleteLaw, obj: Obj.scales),
            SignItem(w.deleteAbha, obj: Obj.abha),
          ]),
          const Gap(),
          EmdCheck(w.deleteTick, on: _understood, onChanged: _busy ? null : (on) => setState(() => _understood = on)),
          const Gap(),
          const _CopyFirst(),
          EmdMore(
            w.deleteMeans,
            quiet: true,
            children: [
              EmdPoints([
                (EmdIcons.trash, w.deleteMeansClose),
                (EmdIcons.archive, w.deleteMeansLaw),
                (EmdIcons.personVcard, w.deleteMeansAbha),
                (EmdIcons.slashCircle, w.deleteMeansShares),
                (EmdIcons.phone, w.deleteMeansPhone),
              ]),
            ],
          ),
        ],
      ),
    );
  }
}

/// A copy before everything goes. It takes days, so one that was asked for says when it comes.
class _CopyFirst extends ConsumerStatefulWidget {
  const _CopyFirst();

  @override
  ConsumerState<_CopyFirst> createState() => _CopyFirstState();
}

class _CopyFirstState extends ConsumerState<_CopyFirst> {
  var _busy = false;

  Future<void> _ask() async {
    setState(() => _busy = true);
    await askForDataCopy(context, ref, DataCopyKind.download);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final copies = ref.watch(dataRightsProvider).value?.requests.where((r) => r.kind == DataRequestKind.download);
    return switch (copies?.firstOrNull) {
      DataRequest(state: DataRequestState.inProgress, :final dueOn) => EmdNote(
        w.deleteCopyWait(context.say.onDay(dueOn)),
        icon: EmdIcons.download,
      ),
      DataRequest(files: [_, ...]) => EmdNote(w.deleteCopyReady, icon: EmdIcons.download),
      _ => EmdButton.secondary(w.deleteCopyFirst, icon: EmdIcons.download, onPressed: _busy ? null : _ask),
    };
  }
}
