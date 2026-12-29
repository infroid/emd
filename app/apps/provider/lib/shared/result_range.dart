import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';
import 'reports.dart';

/// A value on the range that the lab has printed beside it.
class ResultRange extends StatelessWidget {
  const ResultRange(this.r, {super.key});
  final LabResult r;

  @override
  Widget build(BuildContext context) {
    final w = context.words, tone = r.urgent ? Tone.bad : (r.off ? Tone.warn : Tone.plain);
    String n(double v) => context.say.number(v, decimals: 1);
    final range = w.reportRange(n(r.lo), n(r.hi));
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words(r.name, strong: true),
            end: Words('${n(r.value)} ${r.unit}', strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(r.value, lo: r.lo, hi: r.hi, tone: tone, label: range),
          const Gap.s(),
          Words.small(range),
        ],
      ),
    );
  }
}
