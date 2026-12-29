import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../visit_controller.dart';
import '../visit_texts.dart';

/// Move or cancel, with what it means for the money. It answers true when the person wants another time.
Future<void> changeVisit(BuildContext context, Visit visit) async {
  final move = await context.sheet<bool>((_) => ChangeSheet(visit));
  if ((move ?? false) && context.mounted) {
    context.open('booking', {'id': visit.doctor.id, 'kind': visit.kind.name, 'move': visit.id});
  }
}

class ChangeSheet extends ConsumerStatefulWidget {
  const ChangeSheet(this.visit, {super.key});
  final Visit visit;

  @override
  ConsumerState<ChangeSheet> createState() => _ChangeSheetState();
}

class _ChangeSheetState extends ConsumerState<ChangeSheet> {
  var _busy = false;

  Future<void> _cancel() async {
    setState(() => _busy = true);
    final visit = widget.visit;
    try {
      await ref.read(visitsRepository).cancel(visit.id);
      if (mounted) context.closeSheet(false);
    } on Failure catch (e) {
      // whatever it was, the visit on the page may be old
      ref.invalidate(visitProvider(visit.id));
      if (!mounted) return;
      context.toastFailure(e, refused: context.whyNot);
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, visit = widget.visit, at = visit.startsAt, rule = visit.refundRule;
    if (visit.lateToChange(ref.watch(nowProvider))) return _late(context);
    final hours = at == null || rule?.freeUntil == null ? null : at.difference(rule!.freeUntil!).inHours;
    return EmdSheet(
      title: at == null ? w.visitsCancelChat : w.visitsChange,
      sub: at == null ? null : context.say.dayTime(at),
      foot: [
        if (at != null) EmdButton(w.visitsPickAnother, onPressed: _busy ? null : () => context.closeSheet(true)),
        EmdButton.secondary(
          _busy ? w.visitsCancelling : w.visitsCancelIt(visit.kind.name),
          red: true,
          onPressed: _busy ? null : _cancel,
        ),
        EmdButton.quiet(w.visitsKeep, onPressed: context.closeSheet<bool>),
      ],
      children: [
        EmdSigns([
          SignItem(hours == null ? w.visitsFreeAnswer : w.visitsFreeBoth(hours), obj: Obj.clock),
          if (rule != null && visit.payment.chargedPaise > 0)
            SignItem(w.visitsFullRefund(rule.minDays, rule.maxDays), obj: Obj.cash),
        ]),
      ],
    );
  }

  Widget _late(BuildContext context) {
    final w = context.words, visit = widget.visit;
    return EmdSheet(
      title: w.visitsTooLate,
      sub: w.visitsTooLateWhy(context.say.dayTime(visit.refundRule!.freeUntil!)),
      foot: [
        EmdButton(
          w.visitsGetHelp,
          onPressed: () => context
            ..closeSheet<bool>()
            ..open('supportChat', {'topic': 'visit', 'about': visit.id}),
        ),
        EmdButton.quiet(FrameWords.of(context).close, onPressed: context.closeSheet<bool>),
      ],
    );
  }
}
