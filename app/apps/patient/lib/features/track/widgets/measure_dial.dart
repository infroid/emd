import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../../../shared/open_steps.dart';

/// One measure as the hero of a page: the last value on the disc, the ring says where it lies against its target. No target, no ring.
class MeasureDial extends StatelessWidget {
  const MeasureDial(this.now, {super.key, required this.size, this.named = false, this.onPressed});
  final MeasureNow now;
  final double size;

  /// Writes the name on the disc, where the page is not about this measure alone.
  final bool named;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tone = context.toneOf(now), label = [context.sayMeasure(now), ?context.aimOf(now)].join(', ');
    return switch (context.ringOf(now)) {
      RingGauge(:final value, :final min, :final max, :final lo, :final hi) => EmdDial.gauge(
        value,
        min: min,
        max: max,
        lo: lo,
        hi: hi,
        tone: tone,
        size: size,
        label: label,
        onPressed: onPressed,
        children: _disc(context),
      ),
      RingShare(:final share) => EmdDial.share(
        share,
        tone: tone,
        size: size,
        label: label,
        onPressed: onPressed,
        children: _disc(context),
      ),
      _ => EmdDial.plain(size: size * .84, label: label, onPressed: onPressed, children: _disc(context)),
    };
  }

  List<Widget> _disc(BuildContext context) {
    final m = now.measure, last = now.last, night = m.shape == Shape.span;
    // a face would look like an answer
    if (last == null && m.shape == Shape.choice) return [DiscTitle(context.neverOf(m))];
    final number = last == null || night ? null : context.dialOf(m, last);
    if (number != null) {
      return [
        if (named) DiscSmall(context.nameOf(m)),
        DiscNumber(number.$1),
        if (number.$2.isNotEmpty) DiscSmall(number.$2),
      ];
    }
    return [
      EmdObject(answerObj(now) ?? measureObj(m), size: size / 4),
      if (last == null) DiscSmall(context.neverOf(m)) else DiscTitle(context.valueOf(m, last)),
      if (night && last != null) DiscSmall(_nightOf(context, last.at)) else if (named) DiscSmall(context.nameOf(m)),
    ];
  }

  String _nightOf(BuildContext context, DateTime at) =>
      now.measure.topic == Topic.sleep && at.indiaDay == now.now.indiaDay
      ? context.words.trackLastNight
      : context.say.day(at);
}

/// Up to three short lines under the dial: what is wrong or how old it is, whose target it is, and the day where it is not today.
class UnderDial extends StatelessWidget {
  const UnderDial(this.now, {super.key});
  final MeasureNow now;

  @override
  Widget build(BuildContext context) {
    final remark = now.last == null ? null : context.remarkOn(now), aim = context.aimOf(now), day = _day(context);
    final look = now.off || now.old;
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.gap),
      child: Column(
        spacing: 2,
        children: [
          if (remark != null)
            Words(
              now.off && now.old ? '$remark, ${context.agoOf(now.last!.at)}' : remark,
              tone: look ? Tone.warn : Tone.muted,
              strong: look,
              center: true,
            ),
          if (aim != null) Words(aim, tone: Tone.muted, center: true),
          if (day != null) Words(day, tone: Tone.muted, center: true),
        ],
      ),
    );
  }

  /// When it was measured. Not for today, not where it is on the disc or said before. For what comes back in months, when it is due.
  String? _day(BuildContext context) {
    final w = context.words, m = now.measure, last = now.last, due = dueDay(now);
    if (last == null || m.shape == Shape.span) return null;
    if (due != null && (m.shape == Shape.event || m.fromLab && now.old)) {
      return now.old ? w.trackWasDue(context.say.date(due)) : w.trackDue(context.say.date(due));
    }
    if (m.fromLab) return w.trackTested(context.say.date(last.at.indiaDay));
    return now.old || last.at.indiaDay == now.now.indiaDay || m.shape == Shape.event ? null : context.say.day(last.at);
  }
}
