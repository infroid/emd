import 'package:emd_data/emd_data.dart' show connectionProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'money_book.dart';
import 'pay_ways.dart';
import 'role.dart';
import 'rupees.dart';

/// Takes money: all of what is [due], or a part. Without a sum that is due, whoever pays says how much.
class PaySheet extends ConsumerStatefulWidget {
  const PaySheet(this.name, {super.key, this.due, required this.take});
  final String name;

  /// Null: money that is paid ahead.
  final int? due;
  final Future<void> Function(int rupees, PayWay way, String by) take;

  @override
  ConsumerState<PaySheet> createState() => _PaySheetState();
}

class _PaySheetState extends ConsumerState<PaySheet> with Busy {
  late PayWay _way = ref.read(connectionProvider).offline ? PayWay.cash : PayWay.upi;
  late int? _sum = widget.due;
  late bool _part = widget.due == null;
  bool _enough = true;

  Future<void> _take() async {
    final said = context.words.billingTaken(widget.name), by = seatOf(RoleScope.of(context)).person;
    if (!await attempt(() => widget.take(_sum!, _way, by)) || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, due = widget.due, sum = _sum ?? 0, right = sum > 0 && (due == null || sum <= due);
    return EmdSheet(
      title: due == null ? w.billingAhead : w.billingTake(context.say.rupees(due)),
      sub: widget.name,
      foot: [
        EmdButton(context.tookIt(_way, sum), onPressed: busy || !right || !_enough ? null : _take),
        if (!_part) EmdButton.quiet(w.billingPartOnly, onPressed: () => setState(() => _part = true)),
      ],
      children: [
        if (_part) ...[
          EmdField(
            w.rupeesWord,
            hint: '${due ?? 10000}',
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (t) => setState(() => _sum = int.tryParse(t)),
          ),
          const Gap(),
        ],
        HowToPay(
          sum,
          way: _way,
          onWay: (way) => setState(() => _way = way),
          onEnough: (on) => setState(() => _enough = on),
        ),
      ],
    );
  }
}
