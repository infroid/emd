import 'package:emd_data/emd_data.dart' show connectionProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/money_sheets.dart';
import '../../shared/owner_asks.dart';
import '../../shared/pay_ways.dart';
import '../../shared/prices.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'widgets/fee_lines.dart';

/// Takes the fee of one visit, all of it or a part. UPI turns to paid when the bank says so, cash when it lies in the hand.
class FdFeeScreen extends ConsumerStatefulWidget {
  const FdFeeScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<FdFeeScreen> createState() => _FdFeeScreenState();
}

class _FdFeeScreenState extends ConsumerState<FdFeeScreen> with Busy {
  late PayWay _way = ref.read(connectionProvider).offline ? PayWay.cash : PayWay.upi;
  bool _enough = true;

  /// Only a part of it. Null: all.
  int? _part;
  DeskKeeper get _desk => ref.read(deskProvider.notifier);

  Future<void> _paid(Token t, int rupees) async {
    final w = context.words, role = RoleScope.of(context), sum = context.say.rupees(rupees);
    final ok = await attempt(() => _desk.pay(t.id, rupees, _way, firm: role.firm, by: seatOf(role).person));
    if (!ok || !mounted) return;
    context
      ..toast(w.deskGot(sum))
      ..swap('fdReceipt', {'id': t.id});
  }

  Future<void> _addLine(Token t) async {
    final p = await context.sheet<Price>((context) => PricePick(RoleScope.of(context).firm));
    if (p != null) await attempt(() => _desk.addLine(t.id, p.name, p.price));
  }

  Future<void> _discount(Token t) async {
    final w = context.words, role = RoleScope.of(context), percent = await context.askDiscount();
    if (percent == null || !mounted) return;
    final less = ((t.total + t.less) * percent / 100).round();
    if (percent <= deskDiscount) {
      await attempt(() => _desk.discount(t.id, less));
      return;
    }
    final why = await context.askDiscountReason();
    if (why == null || !mounted) return;
    final ok = await attempt(
      () => ref
          .read(asksProvider(role.firm).notifier)
          .add(
            AskKind.discount,
            seatOf(role).person,
            role,
            '${t.id}, $percent%',
            why,
            about: t.shown,
            no: t.id,
            sum: less,
          ),
    );
    if (ok && mounted) context.toast(w.backAsked);
  }

  Future<void> _askPart(Token t) async {
    final w = context.words;
    int? typed;
    final sum = await context.sheet<int>(
      (context) => StatefulBuilder(
        builder: (context, set) => EmdSheet(
          title: w.deskPartOnly,
          foot: [
            EmdButton(
              w.save,
              onPressed: typed == null || typed! <= 0 || typed! > t.open ? null : () => context.closeSheet(typed),
            ),
          ],
          children: [
            EmdField(
              w.rupeesWord,
              hint: '${t.open}',
              keyboard: TextInputType.number,
              formatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => set(() => typed = int.tryParse(v)),
            ),
          ],
        ),
      ),
    );
    if (sum != null) setState(() => _part = sum == t.open ? null : sum);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm;
    ref
      ..watch(moneyProvider(firm))
      ..watch(asksProvider(firm));
    final day = ref.watch(deskProvider), t = day.value?.tokens.where((t) => t.id == widget.id).firstOrNull;
    return CarePage(
      w.deskFee,
      value: day,
      retry: () => ref.invalidate(deskProvider),
      acts: [
        if (t != null && t.open > 0) ...[
          Act(w.pricePick, EmdIcons.plusLg, () => _addLine(t)),
          Act(w.discount, EmdIcons.tag, () => _discount(t)),
          Act(w.deskPartOnly, EmdIcons.cash, () => _askPart(t)),
        ],
      ],
      panes: (context, day) {
        if (t == null) {
          return [
            Pane([EmdEmpty(w.deskTokenGone, obj: Obj.ticket)]),
          ];
        }
        final now = _part == null || _part! > t.open ? t.open : _part!;
        return [
          Pane(
            [
              EmdBig(context.say.rupees(now), over: t.private ? t.id : '${t.id}, ${t.name}', center: true),
              const Gap(),
              FeeLines(t, day.doctors.firstWhere((d) => d.id == t.line)),
              if (t.open > 0) ...[
                const Gap.slab(),
                HowToPay(
                  now,
                  way: _way,
                  onWay: (way) => setState(() => _way = way),
                  onEnough: (on) => setState(() => _enough = on),
                ),
              ],
            ],
            foot: [
              if (t.open > 0)
                EmdButton(context.tookIt(_way, now), onPressed: busy || !_enough ? null : () => _paid(t, now))
              else
                EmdButton.secondary(w.deskReceipt, onPressed: () => context.swap('fdReceipt', {'id': t.id})),
            ],
          ),
        ];
      },
    );
  }
}
