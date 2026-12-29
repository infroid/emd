import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/money_book.dart';
import '../../../shared/prices.dart';
import '../../../shared/rupees.dart';

/// A line of the price list: type what it costs, and from which day. Without [price] it is a new line.
class PriceSheet extends ConsumerStatefulWidget {
  const PriceSheet(this.firm, {super.key, this.price});
  final Firm firm;
  final Price? price;

  @override
  ConsumerState<PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends ConsumerState<PriceSheet> with Busy {
  late int? _rupees = widget.price?.price;
  late bool _onPage = widget.price?.onPage ?? true;
  late final Map<String, int> _agreed = {...?widget.price?.agreed};
  String _name = '';
  PriceGroup _group = PriceGroup.care;
  Day? _from;

  PricesKeeper get _list => ref.read(pricesProvider(widget.firm).notifier);
  bool get _taken => (ref.read(pricesProvider(widget.firm)).value ?? const []).any((p) => p.name == _name.trim());

  Future<void> _save() async {
    final p = widget.price, w = context.words, rupees = _rupees!, today = context.say.now.indiaDay;
    final ok = await attempt(
      () => p == null
          ? _list.add(Price(_group, _name.trim(), rupees, onPage: _onPage))
          : _list.set(p.name, rupees, from: _from ?? today, onPage: _onPage, agreed: _agreed),
    );
    if (!ok || !mounted) return;
    context
      ..toast(w.ownerPriceFrom(context.say.rupees(rupees)))
      ..closeSheet<void>();
  }

  Future<void> _remove(Price p) async {
    final w = context.words;
    if (!await context.sure(w.ownerPriceOff(p.name), sub: w.ownerPriceOffWhat, action: w.ownerRemove)) return;
    if (await attempt(() => _list.remove(p.name)) && mounted) context.closeSheet<void>();
  }

  Future<void> _pickDay() async {
    final today = context.say.now.indiaDay;
    final to = await context.askDay(context.words.ownerFrom, start: _from ?? today, first: today, last: today.add(120));
    if (to != null) setState(() => _from = to);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, p = widget.price, today = context.say.now.indiaDay, rupees = _rupees;
    final ready = rupees != null && (p != null || _name.trim().isNotEmpty && !_taken);
    return EmdSheet(
      title: p?.name ?? w.ownerPriceAdd,
      sub: p == null ? null : w.ownerPriceWhen,
      foot: [
        EmdButton(w.save, onPressed: busy || !ready ? null : _save),
        if (p != null && p.name != FirstVisit.name)
          EmdButton.quiet(w.ownerPriceTakeOff, red: true, onPressed: busy ? null : () => _remove(p)),
      ],
      children: [
        if (p == null) ...[
          EmdField(
            w.ownerName,
            hint: w.ownerPriceHint,
            capitals: TextCapitalization.sentences,
            error: _name.trim().isNotEmpty && _taken ? w.ownerPriceThere : null,
            onChanged: (t) => setState(() => _name = t),
          ),
          const Gap(),
          EmdPills<PriceGroup>(
            label: w.ownerKind,
            options: [
              for (final g in widget.firm == Firm.hospital ? PriceGroup.values : PriceGroup.clinic)
                (g, w.ownerPriceGroup(g.name)),
            ],
            chosen: {_group},
            onChanged: (g) => setState(() => _group = g),
          ),
          const Gap(),
        ],
        EmdField(
          w.rupeesWord,
          start: rupees == null ? '' : '$rupees',
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
          help: p == null ? null : w.ownerPriceNow(context.say.rupees(p.price)),
          onChanged: (t) => setState(() => _rupees = int.tryParse(t)),
        ),
        for (final payer in _agreed.keys) ...[
          const Gap(),
          EmdField(
            w.ownerAgreedWith(payer),
            start: '${widget.price!.agreed[payer]}',
            keyboard: TextInputType.number,
            formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
            onChanged: (t) => _agreed[payer] = int.tryParse(t) ?? _agreed[payer]!,
          ),
        ],
        const Gap(),
        EmdSlab(
          children: [
            if (p != null)
              EmdRow(
                w.ownerFrom,
                icon: EmdIcons.calendar4,
                value: context.say.onDay(_from ?? today),
                onPressed: _pickDay,
              ),
            EmdRow(
              w.ownerPriceOnPage,
              icon: EmdIcons.eye,
              end: EmdSwitch(label: w.ownerPriceOnPage, on: _onPage, onChanged: (on) => setState(() => _onPage = on)),
            ),
          ],
        ),
      ],
    );
  }
}
