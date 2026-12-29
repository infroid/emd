import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/people.dart';
import '../../../shared/who_is_it.dart';
import '../week_controller.dart';

/// Books a free time for somebody on the phone or at the counter. The number is needed: without it nobody can be called back.
class BookSheet extends ConsumerStatefulWidget {
  const BookSheet(this.slot, {super.key});
  final Slot slot;

  @override
  ConsumerState<BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends ConsumerState<BookSheet> with Busy {
  final _who = AtDesk();
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(bookingForProvider) case final p?) {
      _who
        ..phone = p.phone
        ..known = p;
    }
  }

  Future<void> _book() async {
    if (_who.gaps.isNotEmpty) return setState(() => _tried = true);
    final done = await attempt(() async {
      final p = await _who.save(ref.read(peopleProvider.notifier));
      await ref.read(weekProvider.notifier).book(widget.slot, p.name, p.phone);
    });
    if (!done || !mounted) return;
    ref.read(bookingForProvider.notifier).take(null);
    _showSlip();
  }

  void _showSlip() {
    final id = widget.slot.id, go = context;
    go.closeSheet<void>();
    go.open('fdBooked', {'id': id});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, today = say.now.indiaDay;
    ref.watch(peopleProvider);
    final week = ref.watch(weekProvider).value, known = _who.known;
    final old = known == null ? null : week?.openFor(known.name, known.phone);
    return EmdSheet(
      title: say.clock(widget.slot.at),
      sub: say.onDay(today.add(widget.slot.day)),
      foot: [
        EmdButton(
          old == null ? w.deskBook : w.deskMoveHere,
          onPressed: busy || (known == null && _who.fresh == null) ? null : _book,
        ),
      ],
      children: [
        WhoIsIt(_who, gaps: _tried ? _who.gaps : const {}, onChanged: () => setState(() {})),
        if (old != null) ...[
          const Gap(),
          EmdNote(
            w.deskBookedAlready(say.onDay(today.add(old.day)), say.clock(old.at)),
            title: w.deskOneBooking,
            tone: Tone.warn,
          ),
        ],
      ],
    );
  }
}

/// A booking that is there already: another day or time, or none.
class MoveSheet extends ConsumerStatefulWidget {
  const MoveSheet({super.key, required this.slot});
  final Slot slot;

  @override
  ConsumerState<MoveSheet> createState() => _MoveSheetState();
}

class _MoveSheetState extends ConsumerState<MoveSheet> with Busy {
  Slot? _to;
  late int _day = widget.slot.day;

  Future<void> _move(Slot to) async {
    final w = context.words, s = widget.slot;
    final ok = await attempt(() => ref.read(weekProvider.notifier).book(to, s.name!, s.phone, from: s.from));
    if (!ok || !mounted) return;
    context
      ..toast(w.deskMovedTo(s.name!, context.say.clock(to.at)))
      ..closeSheet<void>();
  }

  Future<void> _cancel() async {
    final w = context.words, s = widget.slot;
    if (!await context.sure(w.deskCancelOf(s.name!), sub: w.deskCancelWhat, action: w.deskCancelVisit)) return;
    if (!await attempt(() => ref.read(weekProvider.notifier).cancel(s)) || !mounted) return;
    context
      ..toast(w.deskCancelled)
      ..closeSheet<void>();
  }

  Future<void> _pickDay() async {
    final today = context.say.now.indiaDay;
    final to = await context.askBookingDay(today.add(_day));
    if (to != null) {
      setState(() {
        _day = to.since(today);
        _to = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, s = widget.slot, say = context.say, today = say.now.indiaDay;
    final free = [
      for (final o in ref.watch(weekProvider).value?.of(_day, s.line) ?? const <Slot>[])
        if (o.name == null) o,
    ];
    return EmdSheet(
      title: s.name!,
      sub: '${say.onDay(today.add(s.day))}, ${say.clock(s.at)}',
      foot: [
        EmdButton(w.deskMoveVisit, onPressed: _to == null || busy ? null : () => _move(_to!)),
        EmdButton.quiet(w.deskCancelVisit, red: true, onPressed: busy ? null : _cancel),
      ],
      children: [
        EmdSlab(
          children: [
            if (s.phone.isNotEmpty) EmdRow('+91 ${s.phone}', icon: EmdIcons.telephone),
            EmdRow(w.deskMoveTo, icon: EmdIcons.calendar4, value: say.onDay(today.add(_day)), onPressed: _pickDay),
          ],
        ),
        const Gap(),
        if (free.isEmpty)
          Words.small(w.deskNoneFree, center: true)
        else
          EmdTimes<int>(
            label: w.deskMoveTo,
            times: [for (final o in free) (value: o.at, words: say.clock(o.at), off: false)],
            chosen: _to?.at,
            onChanged: (at) => setState(() => _to = free.firstWhere((o) => o.at == at)),
          ),
      ],
    );
  }
}

extension AskBookingDay on BuildContext {
  /// Any day of the next three months.
  Future<Day?> askBookingDay(Day start) {
    final today = say.now.indiaDay;
    return askDay(words.deskWhichDay, start: start, first: today, last: today.add(WeekKeeper.days - 1));
  }
}
