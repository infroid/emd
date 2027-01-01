import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'danger_sheet.dart';
import 'log_sheet.dart';
import 'measure_words.dart';

/// Logs something the person measured, on this phone. Without a [measure] it first asks which one, of [topic] if that is given. Says
/// "saved" by itself, with a way to undo it, and after a dangerous value what to do now. True when it was.
Future<bool> logMeasure(BuildContext context, {Measure? measure, Topic? topic}) async {
  final m = measure ?? await _askWhich(context, topic);
  if (m == null || !context.mounted) return false;
  final done = m.shape == Shape.event ? await _askDayOf(context, m) : await context.sheet<Logged>((_) => LogSheet(m));
  if (done != null && context.mounted) await _say(context, m, done);
  return done != null;
}

/// Corrects one reading, or takes it back.
Future<void> changeReading(BuildContext context, Measure m, Reading reading) async {
  final done = await context.sheet<Logged>((_) => LogSheet(m, change: reading));
  if (done != null && context.mounted) await _say(context, m, done);
}

Future<void> _say(BuildContext context, Measure m, Logged done) async {
  final w = context.words, name = context.nameOf(m), danger = done.danger;
  final alerts = ProviderScope.containerOf(context, listen: false).read(alertsProvider);
  if (danger == null || !alerts) {
    final said = done.did == Did.saved ? w.logSaved(name) : w.logRemoved(name);
    return context.toast(said, action: w.logUndo, onAction: done.undo);
  }
  final again = await context.sheet<bool>((_) => DangerSheet(m, danger)) ?? false;
  if (again && context.mounted) await logMeasure(context, measure: m);
}

/// What the person can log themselves. A lab value comes out of a report.
bool canLog(Measure m) => !m.fromLab;

Future<Measure?> _askWhich(BuildContext context, Topic? topic) async {
  final all = catalogue.where((m) => canLog(m) && (topic == null || m.topic == topic)).toList();
  if (all.length == 1) return all.single;
  return context.sheet<Measure>((_) => _WhichSheet(all));
}

/// Something that was done on a day has no number, only the day.
Future<Logged?> _askDayOf(BuildContext context, Measure m) async {
  final now = context.say.now, today = now.indiaDay;
  final readings = ProviderScope.containerOf(context, listen: false).read(readingsProvider.notifier);
  final day = await context.askDay(
    context.words.logWhen(context.nameOf(m)),
    start: today,
    first: Day(today.year - 10),
    last: today,
  );
  if (day == null) return null;
  final undo = readings.add(m, 1, at: day == today ? now : day.at(720));
  return (did: Did.saved, danger: null, undo: undo);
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
