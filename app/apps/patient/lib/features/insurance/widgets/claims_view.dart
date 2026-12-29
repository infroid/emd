import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../insurance_controller.dart';
import 'claim_sheet.dart';
import 'insurance_words.dart';

/// The claim that waits for the person on a dial, one piece for each step, and the others under it.
class ClaimsView extends StatelessWidget {
  const ClaimsView(this.claims, {super.key, required this.waiting});
  final List<Claim> claims;
  final Claim? waiting;

  @override
  Widget build(BuildContext context) {
    final w = context.words, others = [...claims.where((c) => c != waiting)];
    if (claims.isEmpty) return EmdMoment(w.insuranceNoClaims, obj: Obj.receipt, small: true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (waiting case final claim?) ...[
          Center(child: _WaitingDial(claim)),
          const Gap(),
          Words(context.claimStand(claim), strong: true, center: true),
        ] else
          EmdMoment(w.insuranceNothing, obj: Obj.receipt, small: true),
        const Gap.group(),
        if (others.isNotEmpty) EmdSlab(children: [for (final c in others) _ClaimRow(c)]),
      ],
    );
  }
}

class _WaitingDial extends StatelessWidget {
  const _WaitingDial(this.claim);
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final c = claim, sum = context.claimSum(c), status = context.claimStatus(c);
    return EmdDial.parts(
      [
        for (final (i, s) in c.steps.indexed)
          // the step it waits at is amber, the ones after it are still to come
          s.doneOn != null ? RingPart.done : (i == c.stepsDone ? RingPart.watch : RingPart.todo),
      ],
      size: 220,
      label: '${c.title}, $sum, ${c.provider}. $status',
      onPressed: () => showClaim(context, c),
      children: [
        EmdObject(claimObj(c), size: 56),
        DiscTitle(c.title),
        DiscSmall(sum),
        DiscSmall(status, tone: claimTone(c)),
      ],
    );
  }
}

class _ClaimRow extends StatelessWidget {
  const _ClaimRow(this.claim);
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final c = claim, sum = context.claimSum(c), status = context.claimStatus(c);
    return EmdRow(
      c.title,
      // a full ring says that it is paid
      sub: c.status == ClaimStatus.settled ? sum : '$sum, ${status.toLowerCase()}',
      subTone: claimTone(c),
      say: '${c.title}, $sum. $status',
      lead: EmdMiniDial(
        size: 60,
        fill: RingShare(c.steps.isEmpty ? 0 : c.stepsDone / c.steps.length),
        tone: switch (c.status) {
          ClaimStatus.documentsNeeded => RingPart.watch,
          ClaimStatus.rejected => RingPart.late,
          _ => RingPart.done,
        },
        obj: claimObj(c),
      ),
      onPressed: () => showClaim(context, c),
    );
  }
}
