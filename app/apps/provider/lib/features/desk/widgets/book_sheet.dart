import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../people.dart';
import '../week_controller.dart';

/// Books a free time for somebody on the phone or at the counter.
class BookSheet extends ConsumerStatefulWidget {
  const BookSheet({super.key, required this.day, required this.line, required this.at});
  final int day, at;
  final String line;

  @override
  ConsumerState<BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends ConsumerState<BookSheet> with Busy {
  String _name = '', _phone = '';

  Future<void> _book() async {
    final w = context.words, slot = Slot(widget.day, widget.line, widget.at);
    if (!await attempt(() => ref.read(weekProvider.notifier).book(slot, _name.trim())) || !mounted) return;
    context
      ..toast(w.deskIsBooked(_name.trim(), context.say.clock(widget.at)))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, at = context.say.now.add(Duration(days: widget.day)), known = onPhoneNumber(_phone);
    return EmdSheet(
      title: context.say.clock(widget.at),
      sub: context.say.day(at),
      foot: [EmdButton(w.deskBook, onPressed: busy || _name.trim().isEmpty ? null : _book)],
      children: [
        EmdField(w.deskPhone, keyboard: TextInputType.phone, onChanged: (t) => setState(() => _phone = t)),
        const Gap(),
        if (known.isNotEmpty) ...[
          EmdPills<String>(
            label: w.deskWho,
            options: [for (final p in known) (p.name, p.name)],
            chosen: {_name},
            onChanged: (n) => setState(() => _name = n),
          ),
        ] else
          EmdField(w.deskName, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
      ],
    );
  }
}

/// A booking that is there already: another time, or none.
class MoveSheet extends ConsumerStatefulWidget {
  const MoveSheet({super.key, required this.day, required this.slot});
  final int day;
  final Slot slot;

  @override
  ConsumerState<MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<MoveSheet> with Busy {
  Slot? _to;

  Future<void> _move(Slot? to) async {
    final w = context.words, week = ref.read(weekProvider.notifier), s = widget.slot;
    final done = await attempt(() async {
      if (to != null) await week.book(to, s.name, from: s.from);
      await week.book(s, null);
    });
    if (!done || !mounted) return;
    context
      ..toast(to == null ? w.deskCancelled : w.deskMovedTo(s.name!, context.say.clock(to.at)))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = widget.slot;
    final free = [
      for (final o in ref.watch(weekProvider).value?.of(widget.day, s.line) ?? const <Slot>[])
        if (o.name == null) o,
    ];
    return EmdSheet(
      title: s.name!,
      sub: '${context.say.day(context.say.now.add(Duration(days: s.day)))}, ${context.say.clock(s.at)}',
      foot: [
        EmdButton(w.deskMoveHere, onPressed: _to == null || busy ? null : () => _move(_to)),
        EmdButton.quiet(w.deskCancelVisit, red: true, onPressed: busy ? null : () => _move(null)),
      ],
      children: [
        EmdSection(w.deskMoveTo, first: true),
        EmdTimes<int>(
          label: w.deskMoveTo,
          times: [for (final o in free) (value: o.at, words: context.say.clock(o.at), off: false)],
          chosen: _to?.at,
          onChanged: (at) => setState(() => _to = free.firstWhere((o) => o.at == at)),
        ),
      ],
    );
  }
}
