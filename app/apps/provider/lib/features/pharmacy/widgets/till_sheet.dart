import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/money_book.dart';
import '../../../shared/pay_ways.dart';
import '../../../shared/rupees.dart';

/// What came of the last sheet at the counter: how it was paid, and the address for the register.
typedef TillEnd = ({PayWay way, String address});

/// Takes the money for medicines. A medicine of the register needs the address of the patient.
class TillSheet extends StatefulWidget {
  const TillSheet(this.rupees, {super.key, this.askAddress = false, this.reminds = const []});
  final int rupees;
  final bool askAddress;

  /// What is done before the bag goes over the counter.
  final List<(String, Obj)> reminds;

  @override
  State<TillSheet> createState() => _TillSheetState();
}

class _TillSheetState extends State<TillSheet> {
  PayWay _way = PayWay.upi;
  bool _enough = true;
  String _address = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, open = widget.askAddress && _address.trim().length < 5, free = widget.rupees == 0;
    return EmdSheet(
      title: free ? w.pharmacyGiveNow : w.pharmacyTake(context.say.rupees(widget.rupees)),
      foot: [
        EmdButton(
          free ? w.pharmacyGiveNow : context.tookIt(_way, widget.rupees),
          onPressed: open || !_enough ? null : () => context.closeSheet((way: _way, address: _address.trim())),
        ),
      ],
      children: [
        if (widget.reminds.isNotEmpty) ...[
          EmdSlab(children: [for (final (words, obj) in widget.reminds) EmdRow(words, obj: obj)]),
          const Gap(),
        ],
        if (widget.askAddress) ...[
          EmdField(
            w.pharmacyAddress,
            hint: w.pharmacyAddressHint,
            help: w.pharmacyAddressWhat,
            capitals: TextCapitalization.words,
            onChanged: (t) => setState(() => _address = t),
          ),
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
