import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/measure_words.dart';
import '../brief_controller.dart';

/// How long the person slept, against their own goal. Without a goal there is no ring, without a watch there is only the sun.
class LastNight extends ConsumerWidget {
  const LastNight({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, sleep = ref.watch(lastNightProvider);
    if (sleep == null) return const Center(child: EmdDish(child: EmdObject(Obj.sunrise, size: 104)));
    final slept = sleep.last!.value, goal = sleep.target?.goal, words = context.valueOf(sleep.measure, sleep.last!);
    final said = goal == null
        ? w.briefSaySlept(words)
        : w.briefSaySleptOf(words, context.amountOf(sleep.measure, goal));
    final disc = [const EmdObject(Obj.moon, size: 58), DiscTitle(words), DiscSmall(w.briefSlept)];
    void open() => context.open('measure', {'id': sleep.measure.id});
    return goal == null
        ? EmdDial.plain(label: said, onPressed: open, children: disc)
        : EmdDial.share((slept / goal).clamp(0, 1).toDouble(), size: 220, label: said, onPressed: open, children: disc);
  }
}
