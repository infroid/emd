import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/bills.dart';
import '../../../shared/busy.dart';
import '../../../shared/leavers.dart';
import '../../../shared/money_book.dart';
import '../../../shared/money_sheets.dart';
import '../../../shared/move_bed.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/pay_sheet.dart';
import '../../../shared/rupees.dart';
import '../../../shared/ward.dart';

/// How much of the approval is gone, in twenty parts.
class UsedBar extends StatelessWidget {
  const UsedBar(this.stay, {super.key});
  final StayBill stay;

  @override
  Widget build(BuildContext context) {
    final part = (stay.used * 20).round().clamp(0, 20);
    return EmdDayBar([
      for (var i = 0; i < 20; i++) i >= part ? BarPart.open : (stay.tight ? BarPart.bad : BarPart.now),
    ], label: context.words.billingUsedSay((stay.used * 100).round()));
  }
}

/// The bill of a stay so far, by kind. The family can ask for it on any day, and gets it printed.
class StayView extends ConsumerStatefulWidget {
  const StayView(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<StayView> createState() => _StayViewState();
}

class _StayViewState extends ConsumerState<StayView> with Busy {
  /// To another bed. The old one is cleaned, the bill goes along.
  Future<void> _move(StayBill s) async {
    final w = context.words, beds = ref.read(wardProvider).value ?? const <WardBed>[];
    final to = await context.askOne(
      w.billingMoveTo,
      [...beds.where((b) => b.state == PlaceState.free).take(8)],
      say: (b) => w.billingStay(b.no),
      sub: (b) => b.ward,
    );
    if (to == null || !mounted) return;
    final ok = await attempt(() async {
      if (beds.any((b) => b.no == s.bed)) return ref.read(bedThingsProvider).move(s.bed, to.no);
      await ref.read(staysProvider.notifier).move(s.bed, to.no);
    });
    if (!ok || !mounted) return;
    context.toast(w.billingMoved(s.name, to.no));
    if (!context.wide) context.swap('blStay', {'id': to.no});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(staysProvider).requireValue.where((s) => s.bed == widget.bed).firstOrNull;
    ref.watch(wardProvider);
    if (s == null) return EmdEmpty(w.billingNoStays, obj: Obj.bed);
    String money(int r) => context.say.rupees(r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow('${s.name}, ${s.age}', obj: Obj.bed, sub: '${w.dayNumber(s.day)}, ${s.why}'),
        if (s.relative.isNotEmpty)
          EmdRow(
            s.relative,
            obj: Obj.people,
            sub: '+91 ${s.phone}',
            onPressed: () => context.toast(w.deskCallPretend, kind: ToastKind.news),
          ),
        if (s.police) EmdStateLine(w.deskPolice, icon: EmdIcons.shieldLock, tone: Tone.warn),
        const Gap(),
        EmdBig(money(s.sum), over: s.closed ? w.billingFinal : w.billingSoFar, center: true),
        const Gap(),
        UsedBar(s),
        const Gap(),
        Words.small(
          s.payer == null
              ? (s.limit == 0 ? w.billingNoAhead : w.billingPaidAhead(money(s.limit)))
              : (s.limit == 0 ? w.billingNotApproved(s.payer!) : w.billingApproved(s.payer!, money(s.limit))),
          center: true,
          tone: s.tight ? Tone.bad : Tone.muted,
        ),
        const Gap.slab(),
        if (s.lines.isNotEmpty)
          EmdSlab.pad(
            children: [
              EmdFactLines([for (final (part, rupees) in s.lines) FactLine(w.billingPart(part.name), money(rupees))]),
            ],
          )
        else
          EmdEmpty(w.billingNothingYet, obj: Obj.receipt),
        if (!s.closed) ...[
          const Gap(),
          EmdSlab(
            children: [
              if (s.payer == null)
                EmdRow(
                  w.billingAhead,
                  icon: EmdIcons.cash,
                  onPressed: () => context.sheet<void>(
                    (_) => PaySheet(
                      s.name,
                      take: (rupees, way, by) => ref.read(staysProvider.notifier).ahead(s.bed, rupees, way, by: by),
                    ),
                  ),
                ),
              EmdRow(w.billingPrintSoFar, icon: EmdIcons.printer, onPressed: () => context.toast(w.printing)),
              EmdRow(w.billingMoveBed, icon: EmdIcons.arrowRepeat, onPressed: busy ? null : () => _move(s)),
            ],
          ),
        ],
      ],
    );
  }
}

/// The one step that comes next: money that runs out, the final bill, or the receipt.
class StayAsk extends ConsumerStatefulWidget {
  const StayAsk(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<StayAsk> createState() => _StayAskState();
}

class _StayAskState extends ConsumerState<StayAsk> with Busy {
  /// The family pays what is left, or gets something back. An insurer gets the bill, and the bed is free of it when they say yes.
  Future<void> _final(StayBill s) async {
    final w = context.words, stays = ref.read(staysProvider.notifier), leavers = ref.read(leaversProvider.notifier);
    String money(int r) => context.say.rupees(r);
    if (s.payer == null && s.left > 0) {
      var paid = false;
      await context.sheet<void>(
        (_) => PaySheet(
          s.name,
          due: s.left,
          take: (rupees, way, by) async {
            await stays.ahead(s.bed, rupees, way, by: by);
            paid = rupees == s.left;
          },
        ),
      );
      if (!paid || !mounted) return;
    } else if (s.payer == null && s.left < 0) {
      final sum = await context.sheet<int>(
        (_) => GiveBackSheet(who: s.name, no: s.bed, what: w.billingStay(s.bed), paid: -s.left, way: PayWay.upi),
      );
      if (sum == null || !mounted) return;
    } else {
      final sure = await context.sure(
        w.billingFinalSure(money(s.sum)),
        sub: s.payer == null ? null : w.billingFinalTo(s.payer!),
        action: w.billingMakeFinal,
      );
      if (!sure) return;
    }
    final ok = await attempt(() async {
      await stays.close(s.bed);
      await leavers.clear(s.bed, HoldKind.bill);
    });
    if (ok && mounted) context.toast(w.billingFinalDone);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = ref.watch(staysProvider).requireValue.where((s) => s.bed == widget.bed).firstOrNull;
    ref
      ..watch(moneyProvider(Firm.hospital))
      ..watch(asksProvider(Firm.hospital));
    final leaves = (ref.watch(leaversProvider).value ?? const <Leaver>[]).any((l) => l.bed == widget.bed);
    if (s == null) return const SizedBox();
    if (s.closed) {
      return EmdButton.secondary(
        w.billingPrintFinal,
        icon: EmdIcons.printer,
        wide: true,
        onPressed: () => context.toast(w.printing),
      );
    }
    final words = s.payer == null ? w.billingAskAhead : w.billingAskMore;
    void ask() => attempt(() => ref.read(staysProvider.notifier).ask(s.bed));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.asked)
          EmdStateLine(w.billingAsked, icon: EmdIcons.check2, tone: Tone.act)
        else if (!leaves)
          s.tight
              ? EmdButton(words, wide: true, onPressed: busy ? null : ask)
              : EmdButton.secondary(words, wide: true, onPressed: busy ? null : ask),
        if (leaves && s.lines.isNotEmpty)
          EmdButton(w.billingMakeFinal, wide: true, onPressed: busy ? null : () => _final(s)),
      ],
    );
  }
}
