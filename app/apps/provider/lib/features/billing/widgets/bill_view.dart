import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../bills_controller.dart';
import 'pay_sheet.dart';

/// One bill: what is still due on top, then its lines, which fill themselves.
class BillView extends ConsumerStatefulWidget {
  const BillView(this.no, {super.key});
  final String no;

  @override
  ConsumerState<BillView> createState() => _BillViewState();
}

class _BillViewState extends ConsumerState<BillView> with Busy {
  /// Up to ten percent at the desk. Above that the owner says yes.
  Future<void> _discount(Bill b) async {
    final w = context.words;
    final percent = await context.askOne(
      w.billingDiscount,
      const [0, 5, 10, 20],
      say: (p) => p == 0 ? w.billingNoDiscount : '$p%',
      sub: (p) => p == 20 ? w.billingOwnerYes : null,
      chosen: b.off,
    );
    if (percent == null || !mounted) return;
    if (percent > 10) return context.toast(w.billingOwnerAsked);
    await attempt(() => ref.read(billsProvider.notifier).discount(b.no, percent));
  }

  Future<void> _back(Bill b) async {
    final w = context.words;
    final sure = await context.sure(
      w.billingBackSure(context.say.rupees(b.paid)),
      sub: w.billingBackWhat,
      action: w.billingBack,
    );
    if (sure) await attempt(() => ref.read(billsProvider.notifier).giveBack(b.no));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(billsProvider).requireValue.where((b) => b.no == widget.no).firstOrNull;
    if (b == null) return EmdEmpty(w.billingNone, obj: Obj.receipt);
    String money(int r) => context.say.rupees(r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: EmdObject(b.due > 0 ? Obj.receipt : Obj.tick, size: 72)),
        const Gap(),
        EmdBig(money(b.due > 0 ? b.due : b.total), over: '${b.name}, ${b.age}', center: true),
        Words.small(
          b.due > 0 ? w.billingStillDue : w.billingPaid,
          center: true,
          tone: b.due > 0 ? Tone.warn : Tone.muted,
        ),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              for (final l in b.lines) FactLine(l.name, money(l.rupees)),
              if (b.off > 0) FactLine(w.billingOff(b.off), '−${money(b.less)}', Tone.act),
              FactLine(w.billingTotal, money(b.total)),
            ], total: true),
          ],
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            for (final p in b.payments)
              EmdRow(w.billingWay(p.way.name), obj: _obj(p.way), sub: p.at, value: money(p.rupees)),
            EmdRow(w.billingDiscount, value: '${b.off}%', onPressed: busy ? null : () => _discount(b)),
            if (b.paid > 0)
              EmdRow(
                w.billingBack,
                sub: b.back > 0 ? w.billingBackWaits : null,
                subTone: Tone.warn,
                onPressed: busy || b.back > 0 ? null : () => _back(b),
              ),
          ],
        ),
      ],
    );
  }

  static Obj _obj(PayWay way) => switch (way) {
    PayWay.upi => Obj.mobile,
    PayWay.cash => Obj.cash,
    PayWay.card => Obj.card,
  };
}

/// The one button of a bill: takes what is due, or prints.
class BillPay extends ConsumerWidget {
  const BillPay(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(billsProvider).requireValue.where((b) => b.no == no).firstOrNull;
    if (b == null) return const SizedBox();
    if (b.due <= 0) {
      return EmdButton.secondary(
        w.billingReceipt,
        icon: EmdIcons.printer,
        wide: true,
        onPressed: () => context.toast(w.printing),
      );
    }
    return EmdButton(
      w.billingTake(context.say.rupees(b.due)),
      wide: true,
      onPressed: () => context.sheet<void>((_) => PaySheet(b)),
    );
  }
}
