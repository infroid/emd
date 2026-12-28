import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'frame_words.dart';
import 'page_faults.dart';

/// On top of every page: there is no internet and how old the page may be, or that newer data can be fetched. Nothing while all is well.
class ConnectionLine extends ConsumerWidget {
  const ConnectionLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(connectionProvider);
    if (!now.mayBeOld) return const SizedBox();
    final page = PageFaults.of(context),
        words = FrameWords.of(context),
        today = ref.watch(clockProvider).now().indiaDay;
    final at = switch (now.offline ? now.lastAnswer : now.oldestCopy) {
      null => null,
      final at when at.indiaDay == today => context.say.time(at),
      final at => context.say.dayTime(at),
    };
    return EmdStateLine(
      now.offline ? words.noInternet(at) : words.mayBeOld(at),
      icon: now.offline ? EmdIcons.cloudSlash : EmdIcons.arrowRepeat,
      tone: Tone.warn,
      action: page?.hasButton ?? false ? null : words.refresh,
      onAction: () {
        ref.read(connectionProvider.notifier).tryAgain();
        page?.tryAgain();
      },
    );
  }
}
