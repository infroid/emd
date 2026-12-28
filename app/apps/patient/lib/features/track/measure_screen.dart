import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/log_measure.dart';
import '../../shared/measure_words.dart';
import 'track_controller.dart';
import 'widgets/advice.dart';
import 'widgets/fortnight_view.dart';
import 'widgets/last_readings.dart';
import 'widgets/measure_dial.dart';
import 'widgets/measure_rows.dart';
import 'widgets/not_there.dart';

/// Is this value fine? The number and its target, then what to do about it, and only then the numbers behind it.
class MeasureScreen extends ConsumerWidget {
  const MeasureScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = findMeasure(id);
    if (m == null) return const NotThere();
    final w = context.words, now = ref.watch(measureProvider(id)), plain = m.plain, setBy = now.target?.setBy;
    return EmdPage(
      head: EmdHead(context.nameOf(m), leading: const BackKey()),
      foot: EmdFoot(
        children: [
          m.fromLab
              ? EmdButton(w.trackAddReport, onPressed: () => context.open('upload'))
              : EmdButton(w.trackLogIt(m.shape.name), onPressed: () => logMeasure(context, measure: m)),
        ],
      ),
      children: [
        MeasureDial(now),
        UnderDial(now),
        Advice(now),
        FortnightView(now),
        const Gap.slab(),
        MeasureRows(now),
        LastReadings(now),
        if (plain != null || setBy != null) ...[
          const Gap.slab(),
          EmdMore(
            w.trackAbout,
            children: [
              if (plain != null) Words(plain.of(context.say.locale), tone: Tone.muted),
              if (setBy != null) Words(w.trackSetBy(setBy), tone: Tone.muted),
            ],
          ),
        ],
      ],
    );
  }
}
