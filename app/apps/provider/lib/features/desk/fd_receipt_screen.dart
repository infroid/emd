import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/money_sheets.dart';
import '../../shared/owner_asks.dart';
import '../../shared/pay_ways.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'widgets/fee_lines.dart';

/// What was paid for a visit, and when. Money goes back from here, after the owner said yes.
class FdReceiptScreen extends ConsumerWidget {
  const FdReceiptScreen({super.key, required this.id});

  /// The token.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, firm = RoleScope.of(context).firm, today = context.say.now.indiaDay;
    final book = ref.watch(moneyProvider(firm)).value, asks = ref.watch(asksProvider(firm)).value ?? const [];
    return CarePage(
      w.deskReceipt,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final t = day.tokens.where((t) => t.id == id).firstOrNull;
        if (t == null) {
          return [
            Pane([EmdEmpty(w.deskTokenGone, obj: Obj.ticket)]),
          ];
        }
        final paid = [
          for (final p in book?.on(today) ?? const <Taking>[])
            if (p.no == id && p.who == t.name) p,
        ];
        final waits = asks.any((a) => a.open && a.kind == AskKind.refund && a.no == id);
        final left = paid.isEmpty ? t.paid : paid.rupees;
        return [
          Pane(
            [
              EmdBig(context.say.rupees(left), over: t.private ? t.id : '${t.id}, ${t.name}', center: true),
              const Gap(),
              FeeLines(t, day.doctors.firstWhere((d) => d.id == t.line)),
              if (paid.isNotEmpty || waits) ...[
                const Gap(),
                EmdSlab(
                  children: [
                    for (final p in paid)
                      EmdRow(
                        p.rupees < 0 ? w.backWent : w.payWay(p.way.name),
                        obj: wayPicture(p.way),
                        sub: '${context.say.time(p.at)}, ${p.by}',
                        value: context.say.rupees(p.rupees),
                      ),
                    if (waits) EmdRow(w.backTitle, obj: Obj.clock, sub: w.backWaits, subTone: Tone.warn),
                  ],
                ),
              ],
            ],
            foot: [
              EmdButtons([
                if (left > 0 && !waits)
                  EmdButton.secondary(
                    w.backTitle,
                    onPressed: () => _back(context, t, left, paid.firstOrNull?.way ?? PayWay.upi),
                  ),
                EmdButton(w.print, icon: EmdIcons.printer, onPressed: () => context.toast(w.printing)),
              ]),
            ],
          ),
        ];
      },
    );
  }

  Future<void> _back(BuildContext context, Token t, int paid, PayWay way) async {
    final w = context.words;
    final sum = await context.sheet<int>(
      (_) => GiveBackSheet(who: t.name, no: t.id, what: w.deskVisitToday, paid: paid, way: way),
    );
    if (sum != null && context.mounted) context.toast(w.backAsked);
  }
}
