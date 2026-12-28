import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'measure_words.dart';

/// Logs something the person measured, on this phone. Without a [measure] it first asks which one, of [topic] if that is given. Says
/// "saved" by itself. True when it was.
Future<bool> logMeasure(BuildContext context, {Measure? measure, Topic? topic}) async {
  final m = measure ?? await _askWhich(context, topic);
  if (m == null || !context.mounted) return false;
  final saved = m.shape == Shape.event
      ? await _askDayOf(context, m)
      : await context.sheet<bool>((_) => _LogSheet(m)) ?? false;
  if (saved && context.mounted) context.toast(context.words.logSaved(context.nameOf(m)));
  return saved;
}

/// What the person can log themselves. A lab value comes out of a report.
bool canLog(Measure m) => !m.fromLab;

Future<Measure?> _askWhich(BuildContext context, Topic? topic) async {
  final all = catalogue.where((m) => canLog(m) && (topic == null || m.topic == topic)).toList();
  if (all.length == 1) return all.single;
  return context.sheet<Measure>((_) => _WhichSheet(all));
}

/// Something that was done on a day has no number, only the day.
Future<bool> _askDayOf(BuildContext context, Measure m) async {
  final now = context.say.now, today = now.indiaDay;
  final readings = ProviderScope.containerOf(context, listen: false).read(readingsProvider.notifier);
  final day = await context.askDay(
    context.words.logWhen(context.nameOf(m)),
    start: today,
    first: Day(today.year - 10),
    last: today,
  );
  if (day == null) return false;
  readings.add(m, 1, at: day == today ? now : day.at(720));
  return true;
}

/// Which one? The six most used by sight, the rest one tap away.
class _WhichSheet extends ConsumerStatefulWidget {
  const _WhichSheet(this.all);
  final List<Measure> all;

  @override
  ConsumerState<_WhichSheet> createState() => _WhichSheetState();
}

class _WhichSheetState extends ConsumerState<_WhichSheet> {
  static const _usual = ['glucose', 'bp', 'weight', 'hr', 'steps', 'temp'];
  late var _shown = widget.all.length <= 9
      ? widget.all
      : [
          for (final id in _usual)
            if (measureOf(id) case final m when widget.all.contains(m)) m,
        ];

  @override
  Widget build(BuildContext context) => EmdSheet(
    title: context.words.logWhich,
    foot: [
      if (_shown.length < widget.all.length)
        EmdButton.quiet(context.words.logOther, onPressed: () => setState(() => _shown = widget.all)),
    ],
    children: [EmdKeys.big(_shown.map(_key).toList())],
  );

  KeyItem _key(Measure m) {
    final last = ref.watch(measureProvider(m.id)).last;
    return KeyItem(
      context.nameOf(m),
      obj: measureObj(m),
      sub: last == null ? null : context.valueOf(m, last),
      say: context.sayMeasure(ref.watch(measureProvider(m.id))),
      onPressed: () => context.closeSheet(m),
    );
  }
}

class _LogSheet extends ConsumerStatefulWidget {
  const _LogSheet(this.measure);
  final Measure measure;

  @override
  ConsumerState<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<_LogSheet> {
  final _first = TextEditingController(), _second = TextEditingController(), _start = FocusNode();
  int? _answer;

  /// Minutes since midnight. Null: now, however long the sheet stays open.
  int? _minute;
  var _tried = false;

  Measure get _m => widget.measure;
  bool get _two => _m.shape == Shape.pair || _m.shape == Shape.span;

  @override
  void initState() {
    super.initState();
    if (_m.shape != Shape.choice) _start.requestFocus();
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
    ref.read(readingsProvider.notifier).add(_m, entry.value!, low: entry.low, at: at);
    context.closeSheet(true);
  }

  Future<void> _pick(DateTime now) async {
    final minute = await context.askTime(context.words.logAt, start: _minute ?? now.minuteOfDay);
    if (mounted && minute != null) setState(() => _minute = minute);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = ref.watch(nowProvider), at = _minute == null ? now : now.indiaDay.at(_minute!);
    final entry = LogEntry(_m, _first.text, _second.text, answer: _answer);
    final state = ref.watch(measureProvider(_m.id)), choice = _m.shape == Shape.choice;
    return EmdSheet(
      title: context.nameOf(_m),
      foot: [EmdButton(w.logSave, onPressed: choice && _answer == null ? null : () => _save(entry, at))],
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
          _last(state),
          const Gap(),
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

enum LogFault { missing, unlikely, notLower }

/// What was typed, and what is wrong with it. It only refuses what can not be, it never says what a value means.
class LogEntry {
  LogEntry(this.measure, String first, String second, {int? answer})
    : _first = measure.shape == Shape.choice ? answer : _number(measure, first),
      _second = measure.shape == Shape.span && second.trim().isEmpty ? 0 : _number(measure, second);
  final Measure measure;
  final num? _first, _second;

  /// A comma is the point of 36,8 and the thousand of 6,420.
  static num? _number(Measure m, String text) => num.tryParse(text.trim().replaceAll(',', m.decimals > 0 ? '.' : ''));
  static LogFault? _check(num? n, (num, num)? canBe) => n == null
      ? LogFault.missing
      : canBe != null && (n < canBe.$1 || n > canBe.$2)
      ? LogFault.unlikely
      : null;

  num? get value => measure.shape == Shape.span && _first != null ? _first * 60 + (_second ?? 0) : _first;
  num? get low => measure.shape == Shape.pair ? _second : null;

  LogFault? get firstFault => measure.shape == Shape.choice ? null : _check(value, measure.canBe);
  LogFault? get secondFault => switch (measure.shape) {
    Shape.pair =>
      _check(_second, measure.canBeLow) ?? (_first != null && _second! >= _first ? LogFault.notLower : null),
    Shape.span => _check(_second, const (0, 59)),
    _ => null,
  };
  bool get fits => value != null && firstFault == null && secondFault == null;
}
