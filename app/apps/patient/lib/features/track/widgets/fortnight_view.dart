import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../measure_controller.dart';
import '../week_controller.dart';

/// The last 14 values as a drawing, as numbers, and folded away in words. Nothing with fewer than two, or without a number to draw.
class FortnightView extends ConsumerWidget {
  const FortnightView(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = now.measure, last = Fortnight(now), plain = m.plain;
    if (last.readings.length < 2 || m.shape == Shape.choice || m.shape == Shape.event) {
      return plain == null ? const SizedBox() : _inWords(context, [plain.of(context.say.locale)]);
    }
    final w = context.words, target = now.target;
    final kind = m.topic == Topic.sleep ? 'nights' : (m.shape == Shape.dayTotal ? 'days' : 'readings');
    final title = w.trackLast(kind, last.readings.length);
    final label = '$title, ${w.trackSpan(context.amountOf(m, last.least), context.amountOf(m, last.most))}';
    final words = [?plain?.of(context.say.locale), ?_inside(context, last), ?_change(context)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(title),
        if (m.onceADay)
          EmdBars(last.series, goal: target?.goal?.toDouble(), label: label)
        else
          EmdTrend(last.series, lo: target?.low?.toDouble(), hi: target?.high?.toDouble(), label: label),
        const Gap(),
        EmdFacts(switch (m.id) {
          'sleep' => [..._sleep(context, ref.watch(measureProvider('sleepDeep')).last), ..._goal(context, last)],
          'weight' => _facts(context, last, ref.watch(bmiProvider)),
          _ when m.onceADay => [_average(context, last), ..._goal(context, last)],
          _ => _facts(context, last, null),
        }),
        if (words.isNotEmpty) _inWords(context, words),
      ],
    );
  }

  Widget _inWords(BuildContext context, List<String> words) => Padding(
    padding: const EdgeInsets.only(top: EmdSpace.slab),
    child: EmdMore(context.words.trackInWords, children: [for (final line in words) Words(line, tone: Tone.muted)]),
  );

  (String, String) _average(BuildContext context, Fortnight last) => (
    now.measure.shape == Shape.pair
        ? '${context.say.number(last.mean)}/${context.say.number(last.secondMean)}'
        : context.amountOf(now.measure, last.mean),
    context.words.trackAverage,
  );

  List<(String, String)> _goal(BuildContext context, Fortnight last) => [
    if (now.target?.goal != null)
      (context.words.trackOf(last.goalMet, last.readings.length), context.words.trackGoalMet),
  ];

  List<(String, String)> _sleep(BuildContext context, Reading? deep) => [
    _average(context, Fortnight(now)),
    // only of the same night as the number on the dial
    if (deep != null && deep.at.indiaDay == now.last!.at.indiaDay)
      (context.valueOf(measureOf('sleepDeep'), deep), context.nameOf(measureOf('sleepDeep'))),
  ];

  List<(String, String)> _facts(BuildContext context, Fortnight last, double? bmi) {
    final w = context.words, m = now.measure;
    final least = context.amountOf(m, last.least), most = context.amountOf(m, last.most);
    return [
      _average(context, last),
      if (m.shape == Shape.pair)
        (w.targetBetween(least, most), w.logTop)
      else ...[
        (least, w.trackLowest),
        (most, w.trackHighest),
      ],
      if (bmi != null) (context.say.number(bmi, decimals: 1, exact: true), w.trackBmi),
    ];
  }

  /// "3 of 14 inside the target". Without alerts the app does not say it.
  String? _inside(BuildContext context, Fortnight last) =>
      now.alerts && (now.target?.isBand ?? false) ? context.words.trackInside(last.inside, last.readings.length) : null;

  /// The last seven days against the seven before, in the unit of the measure. It says how much, never whether that is good.
  String? _change(BuildContext context) {
    final m = now.measure, week = m.shape == Shape.pair ? null : WeekChange.of(now), w = context.words;
    if (week == null) return null;
    final by = context.amountOf(m, week.by.abs());
    if (by == context.amountOf(m, 0)) return w.trackSameWeek;
    final way = week.by > 0 ? (m.onceADay ? 'more' : 'higher') : (m.onceADay ? 'less' : 'lower');
    return w.trackThanWeek('$by ${context.unitOf(m)}'.trim(), way);
  }
}
