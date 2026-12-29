import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'desk_controller.dart';

/// The end of the day: is the cash in the drawer what the list says? The owner gets the numbers, without names.
class FdCloseScreen extends ConsumerStatefulWidget {
  const FdCloseScreen({super.key});

  @override
  ConsumerState<FdCloseScreen> createState() => _FdCloseScreenState();
}

class _FdCloseScreenState extends ConsumerState<FdCloseScreen> {
  static const _cash = 5200, _upi = 9500;
  int? _counted;
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String money(int rupees) => context.say.money(rupees * 100);
    return CarePage(
      w.deskDayEnd,
      root: true,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        if (_closed) {
          return [
            Pane([
              EmdMoment(
                w.deskClosed,
                obj: Obj.tick,
                words: w.deskClosedWhat,
                children: [EmdButton.quiet(w.deskOpenAgain, onPressed: () => setState(() => _closed = false))],
              ),
            ]),
          ];
        }
        final counted = _counted, off = counted == null ? 0 : counted - _cash;
        return [
          Pane([
            EmdBig(money(_cash + _upi), over: w.deskTakenToday, center: true),
            const Gap.slab(),
            EmdSlab(
              children: [
                EmdRow('UPI', obj: Obj.mobile, sub: w.deskByBank, value: money(_upi)),
                EmdRow(w.deskCash, obj: Obj.cash, sub: w.deskByList, value: money(_cash)),
                if (day.due > 0)
                  EmdRow(
                    w.deskStillDue,
                    obj: Obj.receipt,
                    value: money(day.due),
                    valueTone: Tone.warn,
                    onPressed: _toDue,
                  ),
              ],
            ),
            const Gap.slab(),
            EmdField(
              w.deskCounted,
              hint: '5200',
              keyboard: TextInputType.number,
              help: off == 0 ? null : w.deskOffBy(money(off.abs()), off > 0 ? 'more' : 'less'),
              onChanged: (t) => setState(() => _counted = int.tryParse(t.trim())),
            ),
            const Gap.slab(),
            EmdButton(w.deskCloseDay, wide: true, onPressed: counted == null ? null : () => _close(off)),
          ]),
        ];
      },
    );
  }

  void _toDue() => context.start('fdToday');

  Future<void> _close(int off) async {
    final w = context.words;
    if (off != 0) {
      final why = await context.askOne(w.deskWhyOff, const ['change', 'expense', 'unknown'], say: w.deskOffReason);
      if (why == null || !mounted) return;
    }
    setState(() => _closed = true);
  }
}
