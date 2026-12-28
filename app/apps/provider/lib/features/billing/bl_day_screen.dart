import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/rupees.dart';
import 'bills_controller.dart';
import 'widgets/count_sheet.dart';

/// Closes the counter. The clerk counts first and sees the number of the list only after, and each gap needs a reason.
class BlDayScreen extends ConsumerStatefulWidget {
  const BlDayScreen({super.key});

  @override
  ConsumerState<BlDayScreen> createState() => _BlDayScreenState();
}

class _BlDayScreenState extends ConsumerState<BlDayScreen> {
  static const _drawer = 14850, _loose = 800;
  static const _taken = {PayWay.upi: 42300, PayWay.cash: 18450, PayWay.card: 9200};
  int? _counted;
  String? _why;
  bool _linked = false, _closed = false;

  Future<void> _count() async {
    final sum = await context.sheet<int>((_) => const CountSheet());
    if (sum == null) return;
    setState(() {
      _counted = sum;
      _why = null;
    });
  }

  Future<void> _reason() async {
    final w = context.words;
    final why = await context.askOne(w.billingWhyGap, const ['change', 'expense', 'unknown'], say: w.billingGapReason);
    if (why != null) setState(() => _why = why);
  }

  Future<void> _link() async {
    final w = context.words;
    final yes = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.billingLoose(context.say.rupees(_loose)),
        sub: w.billingLooseWhat,
        foot: [EmdButton(w.billingLink, onPressed: () => context.closeSheet(true))],
        children: [
          EmdSlab(
            children: [
              EmdRow('Kavya Rao', obj: Obj.receipt, sub: w.billingBill('4098'), value: context.say.rupees(_loose)),
            ],
          ),
        ],
      ),
    );
    if (yes ?? false) setState(() => _linked = true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    String money(int r) => context.say.rupees(r);
    return CarePage(
      w.billingDay,
      root: true,
      value: ref.watch(billsProvider),
      retry: () => ref.invalidate(billsProvider),
      panes: (context, _) {
        if (_closed) {
          return [
            Pane([EmdMoment(w.billingDayClosed, obj: Obj.tick, words: w.billingDayWhat)]),
          ];
        }
        final gap = _counted == null ? 0 : _counted! - _drawer,
            ready = _counted != null && (gap == 0 || _why != null) && _linked;
        return [
          Pane([
            EmdBig(money(_taken.values.fold(0, (a, b) => a + b)), over: w.billingCollected, center: true),
            const Gap.slab(),
            EmdSlab(
              children: [
                EmdRow('UPI', obj: Obj.mobile, value: money(_taken[PayWay.upi]!)),
                EmdRow(w.billingWay('cash'), obj: Obj.cash, value: money(_taken[PayWay.cash]!)),
                EmdRow(w.billingWay('card'), obj: Obj.card, value: money(_taken[PayWay.card]!)),
              ],
            ),
          ]),
          Pane(
            [
              EmdSection(w.billingToClear, first: context.wide),
              EmdSlab(
                children: [
                  EmdRow(
                    w.billingDrawer,
                    sub: _counted == null
                        ? w.billingCountFirst
                        : (gap == 0 ? w.billingRight : w.billingList(money(_drawer))),
                    subTone: _counted == null ? Tone.act : Tone.muted,
                    value: _counted == null ? null : money(_counted!),
                    onPressed: _count,
                  ),
                  if (gap != 0)
                    EmdRow(
                      w.billingGap(money(gap.abs()), gap > 0 ? 'more' : 'less'),
                      sub: _why == null ? w.billingWhyGap : w.billingGapReason(_why!),
                      subTone: _why == null ? Tone.warn : Tone.muted,
                      onPressed: _reason,
                    ),
                  EmdRow(
                    w.billingLoose(money(_loose)),
                    sub: _linked ? 'Kavya Rao' : w.billingNoBill,
                    subTone: _linked ? Tone.muted : Tone.warn,
                    end: _linked ? const EmdTick(on: true) : null,
                    onPressed: _linked ? null : _link,
                  ),
                ],
              ),
            ],
            foot: [
              EmdButton(w.billingCloseDay, wide: true, onPressed: ready ? () => setState(() => _closed = true) : null),
            ],
          ),
        ];
      },
    );
  }
}
