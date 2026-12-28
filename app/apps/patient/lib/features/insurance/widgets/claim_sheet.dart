import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../insurance_controller.dart';
import 'document_sheet.dart';
import 'insurance_words.dart';

/// Opens a claim. The document it waits for can be sent from there.
Future<void> showClaim(BuildContext context, Claim claim) async {
  final send = await context.sheet<bool>((_) => _ClaimSheet(claim)) ?? false;
  if (send && context.mounted) await sendDocument(context, claim);
}

/// Asks for the document the insurer waits for.
Future<void> sendDocument(BuildContext context, Claim claim) async {
  final asked = claim.asked;
  if (asked != null) await context.sheet<void>((_) => DocumentSheet(claim, asked));
}

/// Where one claim stands, step by step.
class _ClaimSheet extends StatelessWidget {
  const _ClaimSheet(this.claim);
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = claim;
    return EmdSheet(
      title: c.title,
      sub: '${c.provider}, ${context.claimSum(c)}',
      foot: [
        if (c.asked != null)
          EmdButton(w.insuranceUpload, onPressed: () => context.closeSheet(true))
        else
          EmdButton.secondary(w.close, onPressed: context.closeSheet<bool>),
      ],
      children: [
        EmdPath([for (final s in c.steps) _station(context, s)], label: w.insuranceStands),
        const Gap(),
        Words(context.claimStand(c), tone: c.needsYou ? Tone.warn : Tone.plain, strong: true, center: true),
        if (c.asked?.note case final note?) Words.small(note, center: true),
        const Gap.s(),
        EmdMore(
          w.insuranceSteps,
          children: [
            EmdTimeline([for (final s in c.steps) _stop(context, s)]),
            const Gap(),
            EmdFactLines([
              FactLine(w.insuranceReference, c.reference),
              FactLine(w.insuranceKindOf, w.insuranceKind(c.kind.name)),
              FactLine(w.insuranceStarted, context.say.date(c.startedOn)),
              FactLine(w.insuranceVia, w.insuranceRoute(c.route.name)),
            ]),
          ],
        ),
      ],
    );
  }

  String _words(BuildContext context, ClaimStep s) =>
      s.doneOn == null ? context.words.insuranceStepOpen(s.kind.name) : context.words.insuranceStepDone(s.kind.name);

  String _when(BuildContext context, ClaimStep s) =>
      s.doneOn == null ? context.words.insuranceNow : context.say.date(s.doneOn!);

  Station _station(BuildContext context, ClaimStep s) => Station(
    _words(context, s),
    icon: _icon(s.kind),
    state: s.doneOn == null ? StationState.now : StationState.done,
    time: _when(context, s),
  );

  Stop _stop(BuildContext context, ClaimStep s) =>
      Stop(_words(context, s), sub: _when(context, s), state: s.doneOn == null ? StopState.now : StopState.done);
}

EmdIcon _icon(ClaimStepKind kind) => switch (kind) {
  ClaimStepKind.documentsAsked => EmdIcons.questionCircle,
  ClaimStepKind.documentsSent => EmdIcons.upload,
  ClaimStepKind.payoutReviewed || ClaimStepKind.settled => EmdIcons.cash,
  ClaimStepKind.documentsVerified || ClaimStepKind.approved => EmdIcons.checkLg,
  ClaimStepKind.rejected => EmdIcons.xLg,
  ClaimStepKind.preApprovalRequested || ClaimStepKind.submitted => EmdIcons.send,
};
