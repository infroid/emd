import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'money_book.dart';
import 'role.dart';

Obj spentPicture(SpentOn on) => switch (on) {
  SpentOn.pay => Obj.people,
  SpentOn.supplies => Obj.box,
  SpentOn.rent => Obj.home,
  SpentOn.power => Obj.receipt,
  SpentOn.repair => Obj.wrench,
  SpentOn.small => Obj.wallet,
};

/// Money went out. At a counter it is always the cash of the drawer, so that it does not look like a gap in the evening.
class SpendSheet extends ConsumerStatefulWidget {
  const SpendSheet(this.firm, {super.key, this.drawer = false});
  final Firm firm;
  final bool drawer;

  @override
  ConsumerState<SpendSheet> createState() => _SpendSheetState();
}

class _SpendSheetState extends ConsumerState<SpendSheet> with Busy {
  int? _rupees;
  String _what = '';
  late SpentOn _on = widget.drawer ? SpentOn.small : SpentOn.supplies;
  Day? _day;

  Future<void> _save() async {
    final by = seatOf(RoleScope.of(context)).person, said = context.words.saved;
    final day = _day ?? context.say.now.indiaDay;
    final ok = await attempt(
      () => ref
          .read(moneyProvider(widget.firm).notifier)
          .spend(_on, _rupees!, day, by: by, what: _what.trim(), drawer: widget.drawer),
    );
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  Future<void> _pickDay() async {
    final today = context.say.now.indiaDay;
    final to = await context.askDay(context.words.day, start: _day ?? today, first: today.add(-30), last: today);
    if (to != null) setState(() => _day = to);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay, rupees = _rupees ?? 0;
    final kinds = widget.drawer ? const [SpentOn.small, SpentOn.supplies, SpentOn.repair] : SpentOn.values;
    return EmdSheet(
      title: widget.drawer ? w.spendFromDrawer : w.spendAdd,
      foot: [EmdButton(w.save, onPressed: busy || rupees <= 0 || _what.trim().isEmpty ? null : _save)],
      children: [
        EmdField(
          w.rupeesWord,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (t) => setState(() => _rupees = int.tryParse(t)),
        ),
        const Gap(),
        EmdField(
          w.spendWhat,
          hint: w.spendHint,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _what = t),
        ),
        const Gap(),
        EmdPills<SpentOn>(
          label: w.spendWhat,
          options: [for (final k in kinds) (k, w.spentOn(k.name))],
          chosen: {_on},
          onChanged: (k) => setState(() => _on = k),
        ),
        if (!widget.drawer) ...[
          const Gap(),
          EmdPicker(w.day, value: context.say.onDay(_day ?? today), onPressed: _pickDay),
        ],
      ],
    );
  }
}
