import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/log.dart';
import '../../../shared/money_book.dart';
import '../staff_controller.dart';

/// The usual week of one person: which days, from when to when.
class HoursSheet extends ConsumerStatefulWidget {
  const HoursSheet(this.member, this.firm, {super.key});
  final StaffMember member;
  final Firm firm;

  @override
  ConsumerState<HoursSheet> createState() => _HoursSheetState();
}

class _HoursSheetState extends ConsumerState<HoursSheet> with Busy {
  late var _hours = widget.member.hours;
  late var _days = widget.member.days;

  Future<void> _from() async {
    final at = await context.askTime(context.words.ownerFrom, start: _hours.from, step: 15);
    if (at != null) setState(() => _hours = (from: at, to: _hours.to));
  }

  Future<void> _to() async {
    final at = await context.askTime(context.words.ownerTo, start: _hours.to, step: 15);
    if (at != null) setState(() => _hours = (from: _hours.from, to: at));
  }

  Future<void> _save() async {
    final said = context.words.saved;
    final ok = await attempt(
      () => ref
          .read(staffProvider(widget.firm).notifier)
          .set(widget.member.id, (m) => m.copyWith(hours: _hours, days: _days)),
      log: (LogKind.access, context.words.logHours(widget.member.name)),
    );
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, ready = _hours.from != _hours.to && _days.isNotEmpty;
    return EmdSheet(
      title: w.ownerHours,
      sub: widget.member.name,
      foot: [EmdButton(w.save, onPressed: busy || !ready ? null : _save)],
      children: [
        EmdPills<int>(
          label: w.ownerWhichDays,
          options: [
            for (var i = 1; i <= 7; i++) (i, say.date(Day(2026, 6, i), weekday: true).split(RegExp('[ ,]')).first),
          ],
          chosen: _days,
          onChanged: (d) => setState(() => _days = _days.contains(d) ? ({..._days}..remove(d)) : {..._days, d}),
        ),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(w.ownerFrom, obj: Obj.sunrise, value: say.clock(_hours.from), onPressed: _from),
            EmdRow(w.ownerTo, obj: Obj.sunset, value: say.clock(_hours.to), onPressed: _to),
          ],
        ),
      ],
    );
  }
}
