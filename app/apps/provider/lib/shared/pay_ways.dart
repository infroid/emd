import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'money_book.dart';
import 'rupees.dart';

/// The picture of a way to pay.
Obj wayPicture(PayWay way) => switch (way) {
  PayWay.upi => Obj.mobile,
  PayWay.cash => Obj.cash,
  PayWay.card => Obj.card,
  PayWay.bank => Obj.bank,
};

/// UPI, cash or card at a counter. For cash it says what to give back.
class HowToPay extends StatefulWidget {
  const HowToPay(this.rupees, {super.key, required this.way, required this.onWay, this.onEnough});
  final int rupees;
  final PayWay way;
  final ValueChanged<PayWay> onWay;

  /// False while less was given than is due.
  final ValueChanged<bool>? onEnough;

  @override
  State<HowToPay> createState() => _HowToPayState();
}

class _HowToPayState extends State<HowToPay> {
  int? _given;

  @override
  Widget build(BuildContext context) {
    final w = context.words, sum = context.say.rupees(widget.rupees), over = (_given ?? widget.rupees) - widget.rupees;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSeg(
          label: w.payHow,
          options: [for (final way in PayWay.counter) (way, w.payWay(way.name))],
          chosen: widget.way,
          onChanged: (way) {
            _given = null;
            widget.onEnough?.call(true);
            widget.onWay(way);
          },
        ),
        const Gap.slab(),
        if (widget.way == PayWay.cash) ...[
          EmdField(
            w.payGiven,
            hint: '${widget.rupees}',
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (t) {
              setState(() => _given = int.tryParse(t));
              widget.onEnough?.call((_given ?? widget.rupees) >= widget.rupees);
            },
          ),
          const Gap(),
          EmdRow(w.payChange, obj: Obj.cash, value: context.say.rupees(over < 0 ? 0 : over)),
        ] else if (widget.way == PayWay.upi)
          Center(child: EmdQr('upi://pay?pa=asha@example&am=${widget.rupees}', label: w.payQr(sum), size: 180))
        else
          const Center(child: EmdObject(Obj.card, size: 120)),
        if (widget.way == PayWay.upi) ...[const Gap(), Words.small(w.payWayWhat, center: true)],
      ],
    );
  }
}

extension SayOfPaying on BuildContext {
  /// What the button says: cash lies in the hand, the rest is only pretended in the samples.
  String tookIt(PayWay way, int rupees) => way == PayWay.cash ? words.payHave(say.rupees(rupees)) : words.payPretend;
}
