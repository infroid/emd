import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/pay_ways.dart';
import '../../../shared/rupees.dart';

/// Takes the money for medicines. It closes with how it was paid.
class TillSheet extends StatefulWidget {
  const TillSheet(this.rupees, {super.key, this.reminds = const []});
  final int rupees;

  /// What is done before the bag goes over the counter.
  final List<(String, Obj)> reminds;

  @override
  State<TillSheet> createState() => _TillSheetState();
}

class _TillSheetState extends State<TillSheet> {
  PayWay _way = PayWay.upi;
  bool _enough = true;

  @override
  Widget build(BuildContext context) {
    final w = context.words, free = widget.rupees == 0;
    return EmdSheet(
      title: free ? w.pharmacyGiveNow : w.pharmacyTake(context.say.rupees(widget.rupees)),
      foot: [
        EmdButton(
          free ? w.pharmacyGiveNow : context.tookIt(_way, widget.rupees),
          onPressed: _enough ? () => context.closeSheet(_way) : null,
        ),
      ],
      children: [
        if (widget.reminds.isNotEmpty) ...[
          EmdSlab(children: [for (final (words, obj) in widget.reminds) EmdRow(words, obj: obj)]),
          const Gap(),
        ],
        if (!free)
          HowToPay(
            widget.rupees,
            way: _way,
            onWay: (way) => setState(() => _way = way),
            onEnough: (on) => setState(() => _enough = on),
          ),
      ],
    );
  }
}
