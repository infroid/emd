import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/claims.dart';
import '../../../shared/file_box.dart';
import '../../../shared/rupees.dart';

/// What happens next with a claim, in one short line.
String claimNews(BuildContext context, Claim c) {
  final w = context.words;
  if (c.asked && c.stage != ClaimStage.sent) return w.billingAsked;
  if (c.left != null) return w.billingAnswerIn(c.left!);
  if (c.missing != null) return w.billingPaperMissing;
  if (c.cut > 0) return w.billingCut(context.say.rupees(c.cut));
  if (c.note != null) return w.billingUntil(c.note!);
  return w.billingStage(c.stage.name);
}

Tone claimTone(Claim c) => c.mine ? (c.left != null ? Tone.bad : Tone.warn) : Tone.muted;

class ClaimWay extends StatelessWidget {
  const ClaimWay(this.claim, {super.key});
  final Claim claim;

  @override
  Widget build(BuildContext context) => EmdStages(
    at: claim.stage == ClaimStage.paid ? ClaimStage.values.length : claim.stage.index,
    of: ClaimStage.values.length,
    bad: claim.left != null && !claim.asked,
    label: context.words.billingStage(claim.stage.name),
  );
}

/// One claim: what the insurer asks, or which of its papers is missing and who holds it.
class ClaimView extends ConsumerWidget {
  const ClaimView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, c = ref.watch(claimsProvider).requireValue.where((c) => c.id == id).firstOrNull;
    if (c == null) return EmdEmpty(w.billingNoClaims, obj: Obj.insurance);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(c.name, obj: Obj.insurance, sub: '${c.why}, ${c.payer}', value: context.say.rupees(c.rupees)),
        const Gap(),
        Row(
          children: [
            SizedBox(width: 88, child: ClaimWay(c)),
            Expanded(child: Words.small(w.billingStage(c.stage.name))),
          ],
        ),
        const Gap.slab(),
        if (c.question != null)
          EmdNote(c.question!, title: w.billingTheyAsk, tone: c.asked ? Tone.muted : Tone.bad)
        else if (c.cut > 0)
          EmdNote(w.billingCutWhat, title: w.billingCut(context.say.rupees(c.cut)), tone: Tone.warn)
        else if (c.stage == ClaimStage.papers) ...[
          if (c.missing != null) ...[
            FileBox(
              w.billingDropPaper,
              button: w.billingAddPaper,
              // the file of one claim is not that of the next
              key: ValueKey(c.id),
              onSent: (_) => ref.read(claimsProvider.notifier).found(c.id),
            ),
            const Gap(),
          ],
          EmdSlab(
            children: [
              for (final p in [?c.missing, ...ClaimPaper.values.where((p) => p != c.missing)])
                EmdRow(
                  w.billingPaper(p.name),
                  sub: p == c.missing ? w.billingWith(c.holder ?? '') : null,
                  subTone: Tone.warn,
                  end: p == c.missing ? null : const EmdTick(on: true),
                ),
            ],
          ),
        ] else
          EmdStateLine(claimNews(context, c), icon: EmdIcons.clock),
      ],
    );
  }
}

class ClaimAct extends ConsumerStatefulWidget {
  const ClaimAct(this.id, {super.key});
  final String id;

  @override
  ConsumerState<ClaimAct> createState() => _ClaimActState();
}

class _ClaimActState extends ConsumerState<ClaimAct> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, c = ref.watch(claimsProvider).requireValue.where((c) => c.id == widget.id).firstOrNull;
    if (c == null || !c.mine) return const SizedBox();
    final keep = ref.read(claimsProvider.notifier), whole = c.stage == ClaimStage.papers && c.missing == null;
    return EmdButton(
      c.question != null
          ? w.billingAskDoctor
          : c.missing != null
          ? w.billingAskPerson(c.holder ?? '')
          : whole
          ? w.billingSendClaim
          : w.billingArgue,
      wide: true,
      onPressed: busy ? null : () => attempt(() => whole ? keep.send(c.id) : keep.ask(c.id)),
    );
  }
}
