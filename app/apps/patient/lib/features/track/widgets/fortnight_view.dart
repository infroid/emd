import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../measure_controller.dart';
import '../week_controller.dart';

/// The last 14 values as a drawing and as numbers. Nothing with fewer than two, or without a number to draw.
class FortnightView extends ConsumerWidget {
  const FortnightView(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = now.measure, last = Fortnight(now), shape = m.shape, change = _change(context);
    if (last.readings.length < 2 || shape == Shape.choice || shape == Shape.event) return const SizedBox();
    final w = context.words, target = now.target;
    final kind = m.topic == Topic.sleep ? 'nights' : (shape == Shape.dayTotal ? 'days' : 'readings');
    final title = w.trackLast(kind, last.readings.length);
    final label = '$title, ${w.trackSpan(context.amountOf(m, last.least), context.amountOf(m, last.most))}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(title),
        if (shape == Shape.dayTotal || shape == Shape.span)
          EmdBars(last.series, goal: target?.goal?.toDouble(), label: label)
        else
          EmdTrend(last.series, lo: target?.low?.toDouble(), hi: target?.high?.toDouble(), label: label),
        const Gap(),
        EmdFacts(_facts(context, last, m.id == 'weight' ? ref.watch(bmiProvider) : null)),
        if (change != null) ...[const Gap(), Words.small(change, center: true)],
      ],
    );
  }

  List<(String, String)> _facts(BuildContext context, Fortnight last, double? bmi) {
    final w = context.words,
        m = now.measure,
        least = context.amountOf(m, last.least),
        most = context.amountOf(m, last.most);
    if (m.shape == Shape.pair) {
      return [
        ('${context.say.number(last.mean)}/${context.say.number(last.secondMean)}', w.trackAverage),
        (w.targetBetween(least, most), w.logTop),
      ];
    }
    final goal = now.target?.goal;
    return [
      (context.amountOf(m, last.mean), w.trackAverage),
      if (m.shape != Shape.span) ...[(least, w.trackLowest), (most, w.trackHighest)],
      if (goal != null && (m.shape == Shape.dayTotal || m.shape == Shape.span))
        (w.trackOf(last.goalMet, last.readings.length), w.trackGoalMet),
      if (bmi != null) (context.say.number(bmi, decimals: 1, exact: true), w.trackBmi),
    ];
  }

  /// The last seven days against the seven before, in the unit of the measure.
  String? _change(BuildContext context) {
    final m = now.measure, week = m.shape == Shape.pair ? null : WeekChange.of(now), w = context.words;
    if (week == null) return null;
    final by = context.amountOf(m, week.by.abs());
    if (by == context.amountOf(m, 0)) return w.trackSameWeek;
    final amounts = m.shape == Shape.dayTotal || m.shape == Shape.span;
    final way = week.by > 0 ? (amounts ? 'more' : 'higher') : (amounts ? 'less' : 'lower');
    return w.trackThanWeek('$by ${context.unitOf(m)}'.trim(), way);
  }
}
