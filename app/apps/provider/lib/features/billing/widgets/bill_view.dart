import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/bills.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/money_sheets.dart';
import '../../../shared/owner_asks.dart';
import '../../../shared/pay_sheet.dart';
import '../../../shared/pay_ways.dart';
import '../../../shared/prices.dart';
import '../../../shared/role.dart';
import '../../../shared/rupees.dart';

/// One bill: what is still due on top, then its lines, which fill themselves.
class BillView extends ConsumerStatefulWidget {
  const BillView(this.no, {super.key});
  final String no;

  @override
  ConsumerState<BillView> createState() => _BillViewState();
}

class _BillViewState extends ConsumerState<BillView> with Busy {
  BillsKeeper get _bills => ref.read(billsProvider.notifier);

  /// Up to ten percent at the desk. Above that the owner says yes.
  Future<void> _discount(Bill b) async {
    final w = context.words, role = RoleScope.of(context), percent = await context.askDiscount(chosen: b.off);
    if (percent == null || !mounted) return;
    if (percent <= deskDiscount) {
      await attempt(() => _bills.discount(b.no, percent));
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
            '${w.billingBill(b.no)}, $percent%',
            why,
            about: b.name,
            no: b.no,
            sum: (b.services * percent / 100).round(),
          ),
    );
    if (ok && mounted) context.toast(w.backAsked);
  }

  Future<void> _back(Bill b) async {
    final w = context.words;
    final sum = await context.sheet<int>(
      (_) => GiveBackSheet(who: b.name, no: b.no, what: w.billingBill(b.no), paid: b.paid, way: b.payments.last.way),
    );
    if (sum == null || !mounted) return;
    await attempt(() => _bills.giveBack(b.no, sum));
    if (mounted) context.toast(w.backAsked);
  }

  Future<void> _addLine(Bill b) async {
    final p = await context.sheet<Price>((_) => const PricePick(Firm.hospital));
    if (p != null) await attempt(() => _bills.addLine(b.no, p));
  }

  /// A line goes out only while nobody has paid anything. Afterwards money goes back, and the owner knows.
  Future<void> _takeOut(Bill b, BillLine l) async {
    final w = context.words;
    if (await context.sure(w.billingTakeOut(l.name), action: w.lineRemove)) {
      await attempt(() => _bills.takeOut(b.no, l));
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = ref.watch(billsProvider).requireValue.where((b) => b.no == widget.no).firstOrNull;
    if (b == null) return EmdEmpty(w.billingNone, obj: Obj.receipt);
    final asks = ref.watch(asksProvider(Firm.hospital)).value ?? const <OwnerAsk>[];
    final waits = asks.any((a) => a.open && a.kind == AskKind.refund && a.no == b.no);
    ref.watch(moneyProvider(Firm.hospital));
    String money(int r) => context.say.rupees(r);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: EmdObject(b.due > 0 ? Obj.receipt : Obj.tick, size: 72)),
        const Gap(),
        EmdBig(money(b.due > 0 ? b.due : b.total), over: '${b.name}, ${b.age}', center: true),
        Words.small(
          b.due > 0 ? w.billingStillDue : w.billingPaid,
          center: true,
          tone: b.due > 0 ? Tone.warn : Tone.muted,
        ),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([
              for (final l in b.lines) FactLine(l.name, money(l.rupees)),
              if (b.off > 0) FactLine(w.discountOf(b.off), '−${money(b.less)}', Tone.act),
              FactLine(w.billingTotal, money(b.total)),
            ], total: true),
          ],
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            if (b.due > 0) EmdRow(w.billingAddLine, icon: EmdIcons.plusLg, onPressed: busy ? null : () => _addLine(b)),
            if (b.payments.isEmpty && b.lines.length > 1)
              EmdRow(w.billingTakeOutLine, icon: EmdIcons.dash, onPressed: busy ? null : () => _pickOut(b)),
            for (final p in b.payments)
              EmdRow(w.payWay(p.way.name), obj: wayPicture(p.way), sub: _when(p.at), value: money(p.rupees)),
            EmdRow(w.discount, value: '${b.off}%', onPressed: busy ? null : () => _discount(b)),
            if (b.paid > 0)
              EmdRow(
                w.backTitle,
                sub: waits ? w.backWaits : null,
                subTone: Tone.warn,
                onPressed: busy || waits ? null : () => _back(b),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickOut(Bill b) async {
    final w = context.words;
    final l = await context.askOne(
      w.billingTakeOutLine,
      b.lines,
      say: (l) => l.name,
      sub: (l) => context.say.rupees(l.rupees),
    );
    if (l != null && mounted) await _takeOut(b, l);
  }

  /// Today only the time counts.
  String _when(DateTime at) => at.indiaDay == context.say.now.indiaDay ? context.say.time(at) : context.say.dayTime(at);
}

/// The one button of a bill: takes what is due, or prints.
class BillPay extends ConsumerWidget {
  const BillPay(this.no, {super.key});
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(billsProvider).requireValue.where((b) => b.no == no).firstOrNull;
    if (b == null) return const SizedBox();
    if (b.due <= 0) {
      return EmdButton.secondary(
        w.billingReceipt,
        icon: EmdIcons.printer,
        wide: true,
        onPressed: () => context.toast(w.printing),
      );
    }
    return EmdButton(
      w.billingTake(context.say.rupees(b.due)),
      wide: true,
      onPressed: () => context.sheet<void>(
        (_) => PaySheet(
          b.name,
          due: b.due,
          take: (rupees, way, by) => ref.read(billsProvider.notifier).pay(b.no, rupees, way, by: by),
        ),
      ),
    );
  }
}
