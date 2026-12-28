import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/rupees.dart';

/// The notes in the drawer, counted one kind after the other. It closes with the sum.
class CountSheet extends StatefulWidget {
  const CountSheet({super.key});

  @override
  State<CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<CountSheet> {
  static const _notes = [500, 200, 100, 50, 20, 10];
  final _count = <int, int>{};

  @override
  Widget build(BuildContext context) {
    final w = context.words, sum = _notes.fold(0, (a, n) => a + n * (_count[n] ?? 0));
    return EmdSheet(
      title: w.billingDrawer,
      foot: [
        EmdButton(w.billingItIs(context.say.rupees(sum)), onPressed: sum == 0 ? null : () => context.closeSheet(sum)),
      ],
      children: [
        for (var i = 0; i < _notes.length; i += 2) ...[
          if (i > 0) const Gap(),
          Row(
            children: [
              for (final n in _notes.skip(i).take(2)) ...[
                if (n != _notes[i]) const SizedBox(width: 12),
                Expanded(
                  child: EmdField(
                    context.say.rupees(n),
                    hint: '0',
                    keyboard: TextInputType.number,
                    onChanged: (t) => setState(() => _count[n] = int.tryParse(t) ?? 0),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
