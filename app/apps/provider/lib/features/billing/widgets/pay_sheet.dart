import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/rupees.dart';
import '../bills_controller.dart';

/// UPI, cash or card. For cash it says what to give back.
class PaySheet extends ConsumerStatefulWidget {
  const PaySheet(this.bill, {super.key});
  final Bill bill;

  @override
  ConsumerState<PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<PaySheet> with Busy {
  PayWay _way = PayWay.upi;
  int? _given;

  Future<void> _take() async {
    final w = context.words;
    if (!await attempt(() => ref.read(billsProvider.notifier).pay(widget.bill.no, _way)) || !mounted) return;
    context.toast(w.billingTaken(widget.bill.name));
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, due = widget.bill.due, sum = context.say.rupees(due), over = (_given ?? due) - due;
    return EmdSheet(
      title: w.billingTake(sum),
      foot: [
        EmdButton(
          _way == PayWay.cash ? w.billingHave(sum) : w.billingPretend,
          onPressed: busy || over < 0 ? null : _take,
        ),
      ],
      children: [
        EmdSeg(
          label: w.billingHow,
          options: [for (final way in PayWay.values) (way, w.billingWay(way.name))],
          chosen: _way,
          onChanged: (way) => setState(() => _way = way),
        ),
        const Gap.slab(),
        switch (_way) {
          PayWay.upi => Center(
            child: EmdQr('upi://pay?pa=asha@example&am=$due', label: w.billingUpiQr(sum), size: 180),
          ),
          PayWay.cash => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdField(
                w.billingGiven,
                hint: '$due',
                keyboard: TextInputType.number,
                onChanged: (t) => setState(() => _given = int.tryParse(t)),
              ),
              const Gap(),
              EmdBig(context.say.rupees(over < 0 ? 0 : over), over: w.billingChange, center: true),
            ],
          ),
          PayWay.card => const Center(child: EmdObject(Obj.card, size: 120)),
        },
        const Gap(),
        Words.small(w.billingWayWhat(_way.name), center: true),
      ],
    );
  }
}
