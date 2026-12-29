import 'package:emd_core/emd_core.dart';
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
    final w = context.words, now = ref.watch(measureProvider(id));
    // a watch goes on counting by itself, a meter waits for somebody
    final alone = const {Source.watch, Source.phone}.contains(now.last?.source);
    void log() => logMeasure(context, measure: m);
    return EmdPage(
      head: EmdHead(
        context.nameOf(m),
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.bell, label: w.trackReminders, onPressed: () => context.open('reminders'))],
      ),
      foot: EmdFoot(
        children: [
          if (m.fromLab)
            EmdButton(w.trackAddReport, onPressed: () => context.open('upload'))
          else if (alone)
            EmdButton.secondary(w.trackLogIt(m.shape.name), onPressed: log)
          else
            EmdButton(w.trackLogIt(m.shape.name), onPressed: log),
        ],
      ),
      children: [
        MeasureDial(now, size: 240),
        UnderDial(now),
        Advice(now),
        FortnightView(now),
        const Gap.slab(),
        MeasureRows(now),
      ],
    );
  }
}
