import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'money_book.dart';
import 'owner_asks.dart';
import 'prices.dart';
import 'reason_sheet.dart';
import 'role.dart';
import 'rupees.dart';

/// Up to ten percent at the desk. Above that the owner says yes first.
const deskDiscount = 10;

extension AskDiscount on BuildContext {
  /// In percent. Null: nothing was chosen.
  Future<int?> askDiscount({int? chosen}) {
    final w = words;
    return askOne(
      w.discount,
      const [0, 5, 10, 20],
      say: (p) => p == 0 ? w.discountNone : '$p%',
      sub: (p) => p > deskDiscount ? w.discountOwner : null,
      chosen: chosen,
    );
  }

  /// Why somebody pays less. The owner reads it.
  Future<String?> askDiscountReason() => askReason(
    words.reasonWhy,
    sub: words.discountOwner,
    offered: [
      for (final r in const ['poor', 'staff', 'often']) words.discountWhy(r),
    ],
    action: words.backAsk,
  );
}

/// One line from the price list. It closes with the [Price] as it is today.
class PricePick extends ConsumerStatefulWidget {
  const PricePick(this.firm, {super.key});
  final Firm firm;

  @override
  ConsumerState<PricePick> createState() => _PricePickState();
}

class _PricePickState extends ConsumerState<PricePick> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _typed.trim().toLowerCase(), today = context.say.now.indiaDay;
    final found = [
      for (final p in ref.watch(pricesProvider(widget.firm)).value ?? const <Price>[])
        if (p.price > 0 && p.name.toLowerCase().contains(typed)) p.asOf(today),
    ];
    return EmdSheet(
      title: w.pricePick,
      children: [
        EmdSearch(w.pricePickHint, onChanged: (t) => setState(() => _typed = t)),
        const Gap(),
        if (found.isEmpty)
          EmdEmpty(w.pricePickNone, obj: Obj.pricetag)
        else
          EmdSlab(
            children: [
              for (final p in found.take(8))
                EmdRow(
                  p.name,
                  obj: p.picture,
                  value: context.say.rupees(p.price),
                  onPressed: () => context.closeSheet(p),
                ),
            ],
          ),
      ],
    );
  }
}

/// Money goes back only after the owner said yes. Whoever asks says how much and why.
class GiveBackSheet extends ConsumerStatefulWidget {
  const GiveBackSheet({
    super.key,
    required this.who,
    required this.no,
    required this.what,
    required this.paid,
    required this.way,
  });
  final String who, no, what;

  /// In rupees.
  final int paid;

  /// It goes back the way it came.
  final PayWay way;

  @override
  ConsumerState<GiveBackSheet> createState() => _GiveBackSheetState();
}

class _GiveBackSheetState extends ConsumerState<GiveBackSheet> with Busy {
  static const _reasons = ['notSeen', 'twice', 'wrong', 'other'];
  String _part = 'all', _own = '';
  String? _why;
  int? _other;

  int get _sum => switch (_part) {
    'all' => widget.paid,
    'half' => widget.paid ~/ 2,
    _ => _other ?? 0,
  };

  Future<void> _ask() async {
    final w = context.words, role = RoleScope.of(context), way = w.payWay(widget.way.name);
    final why = _why == 'other' ? _own.trim() : w.backReason(_why!);
    final ok = await attempt(
      () => ref
          .read(asksProvider(role.firm).notifier)
          .add(
            AskKind.refund,
            seatOf(role).person,
            role,
            '${widget.what}, $way',
            why,
            about: widget.who,
            no: widget.no,
            sum: _sum,
            way: widget.way,
          ),
    );
    if (ok && mounted) context.closeSheet(_sum);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, right = _sum > 0 && _sum <= widget.paid;
    return EmdSheet(
      title: w.backTitle,
      sub: '${widget.who}, ${w.payWay(widget.way.name)}',
      foot: [
        EmdButton(
          w.backAsk,
          onPressed: busy || !right || _why == null || (_why == 'other' && _own.trim().isEmpty) ? null : _ask,
        ),
      ],
      children: [
        EmdBig(context.say.rupees(_sum), center: true),
        const Gap(),
        EmdSeg(
          label: w.backHow,
          options: [
            for (final p in const ['all', 'half', 'other']) (p, w.backPart(p)),
          ],
          chosen: _part,
          onChanged: (p) => setState(() => _part = p),
        ),
        if (_part == 'other') ...[
          const Gap(),
          EmdField(
            w.rupeesWord,
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly],
            error: _sum > widget.paid ? w.backTooMuch(context.say.rupees(widget.paid)) : null,
            onChanged: (t) => setState(() => _other = int.tryParse(t)),
          ),
        ],
        const Gap.slab(),
        EmdPills<String>(
          label: w.reasonWhy,
          options: [for (final r in _reasons) (r, w.backReason(r))],
          chosen: {?_why},
          onChanged: (r) => setState(() => _why = r),
        ),
        if (_why == 'other') ...[
          const Gap(),
          EmdField(w.reasonOwn, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => _own = t)),
        ],
        const Gap(),
        Words.small(w.backOwner, center: true),
      ],
    );
  }
}
