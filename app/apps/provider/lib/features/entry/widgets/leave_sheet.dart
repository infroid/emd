import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/duty.dart';

/// Asks for free days. [swap]: one day, and who takes the shift instead. The manager answers.
class LeaveSheet extends ConsumerStatefulWidget {
  const LeaveSheet(this.person, {super.key, required this.first, this.swap = false});
  final String person;
  final Day first;
  final bool swap;

  @override
  ConsumerState<LeaveSheet> createState() => _LeaveSheetState();
}

class _LeaveSheetState extends ConsumerState<LeaveSheet> with Busy {
  late Day _first = widget.first, _last = widget.first;
  String? _takes;
  String _why = '';

  Future<void> _pick({required bool last}) async {
    final w = context.words;
    final d = await context.askDay(
      last ? w.entryLastDay : w.entryFirstDay,
      start: last ? _last : _first,
      first: last ? _first : widget.first,
      last: widget.first.add(90),
    );
    if (d == null || !mounted) return;
    setState(() {
      if (last) {
        _last = d;
      } else {
        _first = d;
        if (_last.since(d) < 0) _last = d;
      }
    });
  }

  Future<void> _ask() async {
    final ask = LeaveAsk(widget.person, _first, _last, _why.trim(), takes: _takes),
        said = context.words.entryLeaveAsked;
    if (!await attempt(() => ref.read(dutyProvider.notifier).askLeave(ask)) || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = context.say.date;
    final others = {
      for (final r in ref.watch(dutyProvider).value?.roster ?? const <RosterLine>[])
        if (r.person != widget.person) r.person,
    };
    return EmdSheet(
      title: widget.swap ? w.entrySwap : w.entryLeave,
      sub: widget.swap ? day(widget.first, weekday: true) : null,
      foot: [
        EmdButton(
          w.entryAskManager,
          onPressed: busy || (widget.swap ? _takes == null : _why.trim().isEmpty) ? null : _ask,
        ),
      ],
      children: [
        if (widget.swap)
          EmdPills<String>(
            label: w.entryWhoTakes,
            options: [for (final o in others) (o, o)],
            chosen: {?_takes},
            onChanged: (o) => setState(() => _takes = o),
          )
        else ...[
          EmdPicker(w.entryFirstDay, value: day(_first, weekday: true), onPressed: () => _pick(last: false)),
          const Gap(),
          EmdPicker(w.entryLastDay, value: day(_last, weekday: true), onPressed: () => _pick(last: true)),
        ],
        const Gap(),
        EmdField(
          w.reasonWhy,
          hint: w.entryWhyHint,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _why = t),
        ),
      ],
    );
  }
}
