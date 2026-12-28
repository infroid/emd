import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// The token, where to go with it, and how many are before it.
class CounterTokenPage extends ConsumerWidget {
  const CounterTokenPage(this.first, {super.key});

  /// As it came. The queue moves on while the page is open.
  final AbhaCounterToken first;

  /// More pieces do not fit on the dial.
  static const _most = 12;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, t = ref.watch(abhaCounterTokenProvider(first.id)).value ?? first;
    final ahead = t.aheadCount, wait = t.waitMinutes;
    return EmdPage(
      head: EmdHead(t.facilityName, sub: w.speciality(t.department), leading: const BackKey(close: true)),
      foot: EmdFoot(
        children: [
          EmdButton(w.abhaScanDone, onPressed: () => context.back<void>()),
          EmdButton.quiet(w.abhaScanSeeRecords, onPressed: () => context.swap('abhaRecords')),
        ],
      ),
      children: [
        EmdDial.parts(
          [for (var i = 0; i < ahead && i < _most; i++) RingPart.todo, RingPart.done],
          label: w.abhaScanSayToken(t.token, ahead),
          children: [DiscSmall(w.abhaScanToken), DiscNumber(t.token)],
        ),
        const Gap(),
        Words.title(ahead == 0 ? w.abhaScanGoNow(t.counter) : w.abhaScanGo(t.counter), center: true),
        const Gap.slab(),
        if (wait != null) ...[
          EmdFacts([('$ahead', w.abhaScanAhead), (w.abhaScanMinutes(wait), w.abhaScanWait)]),
          const Gap.slab(),
        ],
        Words.small(w.abhaScanLinks, center: true),
      ],
    );
  }
}
