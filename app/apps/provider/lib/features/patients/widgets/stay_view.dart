import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../stay_controller.dart';
import 'order_sheet.dart';

/// One patient in a bed, for the doctor: is something wrong, how did it go since yesterday, what is ordered.
class StayView extends ConsumerWidget {
  const StayView(this.bed, {super.key});
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, s = ref.watch(staysProvider).requireValue.firstWhere((s) => s.bed == bed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Words.title('${s.why}, ${w.patientsDay(s.day)}'),
        if (s.allergy != null)
          EmdStateLine(w.allergyTo(s.allergy!), icon: EmdIcons.exclamationTriangle, tone: Tone.bad),
        const Gap(),
        EmdSlab.pad(
          children: [
            for (final (i, (name, value, shown, lo, hi)) in s.signs.indexed) ...[
              if (i > 0) const Gap(),
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SideBySide(
                      start: Words.small(w.patientsSign(name)),
                      end: Words(shown, strong: true, tone: value < lo || value > hi ? Tone.bad : Tone.plain),
                    ),
                    const Gap.s(),
                    EmdRange(
                      value,
                      lo: lo,
                      hi: hi,
                      tone: value < lo || value > hi ? Tone.bad : Tone.plain,
                      label: w.patientsRange(context.say.number(lo), context.say.number(hi)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        EmdSection(
          w.patientsOrders,
          action: w.patientsAddOrder,
          onAction: () => context.sheet<void>((_) => OrderSheet(bed)),
        ),
        EmdSlab(
          children: [
            for (final o in s.orders)
              EmdRow(
                o.what,
                sub: o.how,
                subTone: o.stopped ? Tone.warn : Tone.muted,
                end: o.signed ? null : EmdStatus(w.patientsNotSigned, tone: Tone.warn),
              ),
          ],
        ),
      ],
    );
  }
}

/// What ends the visit at a bed: sign what is new, or note that the doctor was here. Going home begins here too.
class StayActs extends ConsumerStatefulWidget {
  const StayActs(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<StayActs> createState() => _StayActsState();
}

class _StayActsState extends ConsumerState<StayActs> with Busy {
  Future<void> _do(Future<void> Function() act, String said) async {
    if (await attempt(act) && mounted) context.toast(said);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, stays = ref.read(staysProvider.notifier);
    final s = ref.watch(staysProvider).requireValue.firstWhere((s) => s.bed == widget.bed);
    final unsigned = s.orders.where((o) => !o.signed).length;
    if (unsigned > 0) {
      return EmdButton(
        w.patientsSignOrders(unsigned),
        onPressed: busy ? null : () => _do(() => stays.sign(s.bed), w.patientsOrdersSigned),
      );
    }
    return EmdButtons([
      if (s.leaving) EmdButton(w.patientsHome, onPressed: () => context.open('dxDischarge', {'id': s.bed})),
      if (s.seen)
        EmdButton.secondary(w.patientsSeenDone, onPressed: null)
      else
        EmdButton.secondary(
          w.patientsWasHere,
          icon: EmdIcons.check2,
          onPressed: busy ? null : () => _do(() => stays.seen(s.bed), w.patientsNoted),
        ),
    ]);
  }
}
