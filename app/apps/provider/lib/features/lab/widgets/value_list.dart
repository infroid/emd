import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../lab_controller.dart';

/// The report as the doctor gets it: each value on its range beside the one of the last time, the comment, and what stood there before a
/// correction.
class ValueList extends StatelessWidget {
  const ValueList(this.tube, {super.key});
  final Tube tube;

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = tube;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (t.values.isNotEmpty)
          EmdSlab.pad(
            children: [
              for (final (i, v) in t.values.indexed) ...[if (i > 0) const Gap.slab(), _Value(v)],
            ],
          ),
        if (t.comment != null) ...[
          const Gap(),
          EmdNote(t.comment!, title: t.values.isEmpty ? t.tests : w.labComment, icon: EmdIcons.chatText),
        ],
        for (final o in t.old) ...[
          const Gap(),
          EmdNote(
            '${o.why} ${o.by}, ${context.say.clock(o.at.minuteOfDay)}',
            title: w.labCorrectedWas(o.name, context.say.number(o.was, decimals: 1)),
            tone: Tone.warn,
          ),
        ],
      ],
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.v);
  final LabValue v;

  @override
  Widget build(BuildContext context) {
    final w = context.words, tone = v.critical ? Tone.bad : (v.off ? Tone.warn : Tone.plain);
    String n(double x) => context.say.number(x, decimals: 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words(v.name, strong: true),
            end: Words('${n(v.value)} ${v.unit}', strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(v.value, lo: v.lo, hi: v.hi, tone: tone, label: w.labRange(n(v.lo), n(v.hi))),
          const Gap.s(),
          if (v.last != null) Words.small(w.labLast(n(v.last!))),
        ],
      ),
    );
  }
}
