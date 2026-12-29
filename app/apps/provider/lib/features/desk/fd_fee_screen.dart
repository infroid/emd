import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'desk_controller.dart';

/// Takes the fee of one visit. UPI turns to paid when the bank says so, cash when somebody at the desk has it in the hand.
class FdFeeScreen extends ConsumerStatefulWidget {
  const FdFeeScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<FdFeeScreen> createState() => _FdFeeScreenState();
}

class _FdFeeScreenState extends ConsumerState<FdFeeScreen> with Busy {
  Paid _way = Paid.upi;

  Future<void> _paid(Token t) async {
    final w = context.words, fee = context.say.money(t.fee * 100);
    if (!await attempt(() => ref.read(deskProvider.notifier).set(t.id, paid: _way)) || !mounted) return;
    context
      ..toast(w.deskGot(fee))
      ..back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.deskFee,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final t = day.tokens.where((t) => t.id == widget.id).firstOrNull;
        if (t == null) {
          return [
            Pane([EmdEmpty(w.deskTokenGone, obj: Obj.ticket)]),
          ];
        }
        final d = day.doctors.firstWhere((d) => d.id == t.line), fee = context.say.money(t.fee * 100);
        return [
          Pane(
            [
              EmdBig(fee, over: '${t.id}, ${t.name}', center: true),
              const Gap(),
              Words.small(w.deskFeeFor(d.name), center: true),
              const Gap.slab(),
              EmdSeg(
                label: w.deskHowPaid,
                options: [(Paid.upi, 'UPI'), (Paid.cash, w.deskCash)],
                chosen: _way,
                onChanged: (way) => setState(() => _way = way),
              ),
              const Gap.slab(),
              if (_way == Paid.upi) ...[
                Center(child: EmdQr('upi://pay?pa=asha@example&am=${t.fee}', label: w.deskUpiQr(fee), size: 180)),
                const Gap(),
                Words.small(w.deskUpiWait, center: true),
              ] else ...[
                const Center(child: EmdObject(Obj.cash, size: 92)),
                const Gap(),
                Words.small(w.deskCashWhat, center: true),
              ],
            ],
            foot: [
              if (t.paid == Paid.due)
                EmdButton(
                  _way == Paid.upi ? w.deskUpiSample : w.deskCashGot(fee),
                  onPressed: busy ? null : () => _paid(t),
                )
              else
                EmdButton.secondary(w.deskAlreadyPaid, onPressed: () => context.back<void>()),
            ],
          ),
        ];
      },
    );
  }
}
