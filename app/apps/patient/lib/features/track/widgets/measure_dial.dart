import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';

/// The day something is expected again. Null without a value or a rhythm.
Day? dueDay(MeasureNow m) =>
    m.last == null || m.measure.every == null ? null : m.last!.at.indiaDay.add(m.measure.every!.inDays);

/// One measure as the hero of a page: the last value on the disc, the ring says where it lies.
class MeasureDial extends StatelessWidget {
  const MeasureDial(this.now, {super.key, this.named = false, this.onPressed});
  final MeasureNow now;

  /// Writes the name on the disc, where the page is not about this measure alone.
  final bool named;
  final VoidCallback? onPressed;

  static const _size = 236.0;

  @override
  Widget build(BuildContext context) {
    final tone = now.look == Look.fine ? RingPart.done : RingPart.watch, target = now.target;
    final label = [
      context.sayMeasure(now),
      if (target != null) context.words.trackTarget(context.targetOf(now.measure, target)),
    ].join(', ');
    return switch (context.ringOf(now)) {
      RingGauge(:final value, :final min, :final max, :final lo, :final hi) => EmdDial.gauge(
        value,
        min: min,
        max: max,
        lo: lo,
        hi: hi,
        tone: tone,
        size: _size,
        label: label,
        onPressed: onPressed,
        children: _disc(context),
      ),
      final ring => EmdDial.share(
        ring is RingShare ? ring.share : 0,
        tone: tone,
        size: _size,
        label: label,
        onPressed: onPressed,
        children: _disc(context),
      ),
    };
  }

  List<Widget> _disc(BuildContext context) {
    final m = now.measure, last = now.last, dial = last == null ? null : context.dialOf(m, last);
    return [
      if (named) DiscSmall(context.nameOf(m)),
      if (dial != null) ...[
        DiscNumber(dial.$1),
        if (dial.$2.isNotEmpty) DiscSmall(dial.$2),
      ] else if (last == null && m.shape == Shape.choice)
        // a face would look like an answer
        DiscTitle(context.neverOf(m))
      else ...[
        EmdObject(answerObj(now) ?? measureObj(m), size: 72),
        if (last == null) DiscSmall(context.neverOf(m)) else DiscTitle(context.valueOf(m, last)),
      ],
    ];
  }
}

/// Two short lines under the dial: what is wrong or how old it is, then the target and the day.
class UnderDial extends StatelessWidget {
  const UnderDial(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context) {
    final w = context.words, target = now.target, remark = now.last == null ? null : context.remarkOn(now);
    final aim = target == null ? null : context.targetOf(now.measure, target), day = _day(context);
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.gap),
      child: Column(
        spacing: 2,
        children: [
          if (remark != null)
            Words(
              now.off && now.old ? '$remark, ${context.agoOf(now.last!.at)}' : remark,
              tone: Tone.warn,
              strong: true,
              center: true,
            ),
          if (aim != null)
            Words(target!.isBand ? w.trackTarget(aim) : w.trackGoal(aim), tone: Tone.muted, center: true),
          if (day != null) Words(day, tone: Tone.muted, center: true),
        ],
      ),
    );
  }

  /// When it was measured, unless that was today. For what comes back in months, when it is due.
  String? _day(BuildContext context) {
    final w = context.words, m = now.measure, last = now.last, due = dueDay(now);
    if (last == null) return null;
    if (due != null && (m.shape == Shape.event || m.fromLab && now.old)) {
      return now.old ? w.trackWasDue(context.say.date(due)) : w.trackDue(context.say.date(due));
    }
    if (m.fromLab) return w.trackTested(context.say.date(last.at.indiaDay));
    return now.old || last.at.indiaDay == now.now.indiaDay || m.shape == Shape.event ? null : context.say.day(last.at);
  }
}
