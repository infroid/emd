import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'log_entry.dart';
import 'measure_words.dart';

/// What was done with a reading, and how to undo it.
enum Did { saved, removed }

/// [danger]: the value lies beyond a published limit.
typedef Logged = ({Did did, Danger? danger, VoidCallback undo});

/// Types a reading, or with [change] corrects one or takes it back. A value far off is asked about once before it is saved, because
/// a slip of the finger would spoil the trend and the page for the doctor. Closes with a [Logged].
class LogSheet extends ConsumerStatefulWidget {
  const LogSheet(this.measure, {super.key, this.change});
  final Measure measure;
  final Reading? change;

  @override
  ConsumerState<LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<LogSheet> {
  late final _first = TextEditingController(text: _typed.$1), _second = TextEditingController(text: _typed.$2);
  final _start = FocusNode();
  late int? _answer = _m.shape == Shape.choice ? _change?.value.round() : null;

  /// Minutes since midnight. Null: now, however long the sheet stays open.
  late int? _minute = _change?.at.minuteOfDay;
  var _tried = false, _asking = false;

  Measure get _m => widget.measure;
  Reading? get _change => widget.change;
  bool get _two => _m.shape == Shape.pair || _m.shape == Shape.span;

  /// What the fields hold at first: nothing, or the reading to correct.
  (String, String) get _typed {
    final r = _change;
    if (r == null) return ('', '');
    if (_m.shape == Shape.span) return ('${r.value ~/ 60}', '${r.value.round() % 60}');
    String write(num n) => _m.decimals > 0 ? n.toStringAsFixed(_m.decimals) : '${n.round()}';
    return (write(r.value), r.low == null ? '' : write(r.low!));
  }

  @override
  void initState() {
    super.initState();
    if (_m.shape != Shape.choice && _change == null) _start.requestFocus();
  }

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _start.dispose();
    super.dispose();
  }

  void _save(LogEntry entry, DateTime at) {
    if (!entry.fits || at.isAfter(ref.read(nowProvider))) return setState(() => _tried = true);
    if (isFarOff(_m, entry.value!, _before) && !_asking) {
      FocusManager.instance.primaryFocus?.unfocus();
      return setState(() => _asking = true);
    }
    final readings = ref.read(readingsProvider.notifier), source = _change?.source ?? Source.person;
    final undo = readings.add(_m, entry.value!, low: entry.low, source: source, at: at, insteadOf: _change);
    // one from last week that is corrected asks for nothing now
    final now = at.isAfter(ref.read(nowProvider).subtract(const Duration(hours: 12)));
    context.closeSheet<Logged>((
      did: Did.saved,
      danger: now ? dangerOf(_m, entry.value!, entry.low) : null,
      undo: undo,
    ));
  }

  void _remove() {
    final undo = ref.read(readingsProvider.notifier).remove(_change!);
    context.closeSheet<Logged>((did: Did.removed, danger: null, undo: undo));
  }

  /// The last one before this, to compare with.
  Reading? get _before {
    final all = ref.read(measureProvider(_m.id)).readings.where((r) => !identical(r, _change));
    return all.lastOrNull;
  }

  Future<void> _pick(DateTime now) async {
    final minute = await context.askTime(context.words.logAt, start: _minute ?? now.minuteOfDay);
    if (mounted && minute != null) setState(() => _minute = minute);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = ref.watch(nowProvider), day = _change?.at.indiaDay ?? now.indiaDay;
    final at = _minute == null ? now : day.at(_minute!);
    final entry = LogEntry(_m, _first.text, _second.text, answer: _answer);
    final state = ref.watch(measureProvider(_m.id)), choice = _m.shape == Shape.choice;
    if (_asking) return _question(entry, at);
    return EmdSheet(
      title: context.nameOf(_m),
      sub: _change == null ? null : context.say.day(_change!.at),
      foot: [
        EmdButton(w.logSave, onPressed: choice && _answer == null ? null : () => _save(entry, at)),
        if (_change != null) EmdButton.quiet(w.logRemove, onPressed: _remove),
      ],
      children: [
        if (choice)
          EmdKeys.big([
            for (final (i, answer) in _m.choices.indexed)
              KeyItem(
                answer.of(context.say.locale),
                obj: choiceObj(i, _m.choices.length),
                on: _answer == i,
                onPressed: () => setState(() => _answer = i),
              ),
          ])
        else ...[
          if (_change == null) ...[_last(state), const Gap()],
          _fields(entry, _replaced(state, now), () => _save(entry, at)),
          if (_m.shape == Shape.number || _m.shape == Shape.pair) ...[
            const Gap(),
            EmdPicker(w.logAt, value: context.say.time(at), icon: EmdIcons.clock, onPressed: () => _pick(now)),
            if (at.isAfter(now)) ...[const Gap.s(), EmdNote(w.doseAhead, tone: Tone.bad, alert: true)],
          ],
        ],
      ],
    );
  }

  /// The number large and alone, so that a slip shows.
  Widget _question(LogEntry entry, DateTime at) {
    final w = context.words, before = _before;
    final typed = Reading(measure: _m.id, at: at, value: entry.value!, low: entry.low, source: Source.person);
    final (number, unit) = context.dialOf(_m, typed)!;
    return EmdSheet(
      title: w.logIsRight,
      sub: before == null ? null : w.logLast(context.fullOf(_m, before)),
      foot: [
        EmdButton(w.logYesSave, onPressed: () => _save(entry, at)),
        EmdButton.quiet(w.logChangeIt, onPressed: () => setState(() => _asking = false)),
      ],
      children: [
        EmdDial.plain(
          size: 168,
          label: context.fullOf(_m, typed),
          children: [DiscNumber(number), if (unit.isNotEmpty) DiscSmall(unit)],
        ),
      ],
    );
  }

  /// What was measured last, to compare with. Never a suggestion in the field itself.
  Widget _last(MeasureNow state) {
    final last = state.last;
    return EmdRings(
      [
        RingItem(
          last == null ? context.neverOf(_m) : context.words.logLast(context.fullOf(_m, last)),
          obj: measureObj(_m),
          fill: context.ringOf(state),
          tone: context.toneOf(state),
        ),
      ],
      columns: 1,
      size: 116,
    );
  }

  /// A total of the day or a night takes the place of today's, whoever counted it. The two are never added up.
  String? _replaced(MeasureNow state, DateTime now) {
    final last = state.last;
    return _m.onceADay && last != null && last.at.indiaDay == now.indiaDay
        ? context.words.logReplaces(context.valueOf(_m, last))
        : null;
  }

  Widget _fields(LogEntry entry, String? help, VoidCallback save) {
    final w = context.words;
    final names = switch (_m.shape) {
      Shape.pair => (w.logTop, w.logBottom),
      Shape.span => (w.logHours, w.logMinutes),
      Shape.dayTotal => (w.logToday(context.unitOf(_m)), ''),
      _ => (_m.id == 'hr' ? w.logAtRest(context.unitOf(_m)) : w.logReading(context.unitOf(_m)), ''),
    };
    Widget field(String name, TextEditingController text, LogFault? fault, {FocusNode? focus, String? help}) =>
        EmdField(
          name,
          controller: text,
          focusNode: focus,
          keyboard: TextInputType.numberWithOptions(decimal: _m.decimals > 0),
          help: help,
          error: _tried && fault != null ? w.logFault(fault.name) : null,
          onChanged: (_) => setState(() {}),
          onDone: (_) => save(),
        );
    final first = field(names.$1, _first, entry.firstFault, focus: _start, help: help);
    if (!_two) return first;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: EmdSpace.gap,
      children: [
        Expanded(child: first),
        Expanded(child: field(names.$2, _second, entry.secondFault)),
      ],
    );
  }
}
