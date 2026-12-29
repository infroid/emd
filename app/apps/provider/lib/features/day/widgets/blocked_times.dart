import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/blocks.dart';
import '../../../shared/busy.dart';

/// Late, or away: the way to say so, and the time that is blocked already, with a way to open it again.
class BlockedTimes extends ConsumerStatefulWidget {
  const BlockedTimes({super.key});

  @override
  ConsumerState<BlockedTimes> createState() => _BlockedTimesState();
}

class _BlockedTimesState extends ConsumerState<BlockedTimes> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, blocks = ref.watch(blocksProvider).value ?? const <Block>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.dayAway, icon: EmdIcons.calendar4, sub: w.dayAwayWhat, onPressed: () => context.open('dxBlock')),
            for (final b in blocks)
              EmdRow(
                b.last == null || b.last == b.day
                    ? context.say.onDay(b.day)
                    : '${context.say.onDay(b.day)}, ${w.dayUntilDay(context.say.onDay(b.last!))}',
                icon: EmdIcons.calendarCheck,
                sub: b.from == null ? null : w.dayFromTo(context.say.clock(b.from!), context.say.clock(b.to!)),
                end: EmdButton.quiet(
                  w.dayOpenAgain,
                  small: true,
                  onPressed: busy ? null : () => attempt(() => ref.read(blocksProvider.notifier).remove(b)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
