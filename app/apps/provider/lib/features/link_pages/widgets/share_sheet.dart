import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../sharing_words.dart';

/// What one clinic or lab can see, why, until when, and when it was used last.
class ShareSheet extends ConsumerStatefulWidget {
  const ShareSheet(this.visitId, this.share, {super.key});
  final String visitId;
  final MyVisitShare share;

  @override
  ConsumerState<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends ConsumerState<ShareSheet> with Busy {
  MyVisitShare get _share => widget.share;

  Future<void> _change() async {
    final kinds = await context.sheet<List<RecordKind>>((_) => _KindsSheet(_share));
    if (kinds == null || !mounted) return;
    final done = await attempt(() => ref.read(myVisitsRepository).changeShare(widget.visitId, _share.id, kinds));
    if (!done || !mounted) return;
    _closeWith(context.words.linkPagesNowSees(_share.recipient, kinds.length, _share.askedKinds!.length));
  }

  Future<void> _withdraw() async {
    final w = context.words;
    final sure = await context.sure(
      w.linkPagesStop(_share.recipient),
      sub: w.linkPagesStopNote,
      action: w.linkPagesWithdrawAccess,
      stay: w.linkPagesKeepSharing,
    );
    if (!sure || !mounted) return;
    final done = await attempt(() => ref.read(myVisitsRepository).withdrawShare(widget.visitId, _share.id));
    if (done && mounted) _closeWith(w.linkPagesStopped(_share.recipient));
  }

  void _closeWith(String words) => context
    ..closeSheet<void>()
    ..toast(words);

  @override
  Widget build(BuildContext context) {
    final w = context.words, tests = _share.purpose == MyVisitSharePurpose.orderedTests;
    return EmdSheet(
      title: _share.recipient,
      sub: _share.doctorName,
      foot: [
        EmdButtons([
          if (_share.askedKinds != null) EmdButton.secondary(w.linkPagesChange, onPressed: busy ? null : _change),
          EmdButton.secondary(w.linkPagesWithdraw, red: true, onPressed: busy ? null : _withdraw),
        ]),
      ],
      children: [
        EmdRings(
          [
            if (tests) RingItem(w.linkPagesOrderOnly, obj: Obj.lab),
            for (final k in _share.kinds) RingItem(context.kindOf(k), obj: k.obj),
          ],
          columns: 2,
          size: 72,
        ),
        const Gap(),
        EmdFactLines([
          FactLine(w.linkPagesWhy, tests ? w.linkPagesToRun(_share.tests?.join(', ') ?? '') : w.linkPagesTreatment),
          FactLine(w.linkPagesEnds, context.say.dayTime(_share.until)),
          FactLine(w.linkPagesLastUsed, context.lastUsedOf(_share)),
        ]),
      ],
    );
  }
}

/// Which kinds they may see from now on. Nothing at all is not a choice here: that is what withdrawing is for.
class _KindsSheet extends StatefulWidget {
  const _KindsSheet(this.share);
  final MyVisitShare share;

  @override
  State<_KindsSheet> createState() => _KindsSheetState();
}

class _KindsSheetState extends State<_KindsSheet> {
  late final Set<RecordKind> _kinds = {...widget.share.kinds};

  @override
  Widget build(BuildContext context) {
    final w = context.words, asked = widget.share.askedKinds!;
    return EmdSheet(
      title: w.linkPagesWhatCanTheySee,
      sub: widget.share.recipient,
      foot: [
        EmdButton(
          w.save,
          onPressed: _kinds.isEmpty ? null : () => context.closeSheet(asked.where(_kinds.contains).toList()),
        ),
      ],
      children: [
        for (final k in asked)
          EmdRow(
            context.kindOf(k),
            obj: k.obj,
            many: true,
            picked: _kinds.contains(k),
            onPressed: () => setState(() => _kinds.contains(k) ? _kinds.remove(k) : _kinds.add(k)),
          ),
        if (_kinds.isEmpty) EmdNote(w.linkPagesNothingChosen, tone: Tone.warn, alert: true),
      ],
    );
  }
}
