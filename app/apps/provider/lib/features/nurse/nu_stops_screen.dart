import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/theatre.dart';

/// The three stops in the theatre, read aloud. The next one opens only when every line of this one has an answer. "No" is an answer too: it
/// stops the team, not the app.
class NuStopsScreen extends ConsumerStatefulWidget {
  const NuStopsScreen({super.key, required this.id});

  /// The bed the patient came from.
  final String id;

  @override
  ConsumerState<NuStopsScreen> createState() => _NuStopsScreenState();
}

class _NuStopsScreenState extends ConsumerState<NuStopsScreen> {
  int _stop = 1;
  final _said = <String, bool>{'names': true, 'side': true, 'antibiotic': true};

  Future<void> _close(String now) async {
    final w = context.words, last = _stop == theatreStops.length - 1;
    context.toast(w.nurseStopClosed(w.nurseStop(now)));
    if (!last) return setState(() => _stop++);
    await ref.read(theatreProvider.notifier).move(widget.id, TheatreStage.recovery);
    if (mounted) context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, now = theatreStops.keys.elementAt(_stop), lines = theatreStops[now]!;
    final o = ref.watch(theatreProvider).value?.where((o) => o.bed == widget.id).firstOrNull;
    final open = lines.where((l) => _said[l] == null).length, no = lines.where((l) => _said[l] == false).length;
    return EmdPage(
      head: EmdHead(o?.name ?? w.nurseTheatre, sub: o?.what, leading: const BackKey()),
      foot: EmdFoot(
        children: [
          EmdButton(
            open > 0 ? w.nurseAnswersLeft(open) : (no > 0 ? w.nurseStopTeam : w.nurseCloseStop),
            onPressed: open > 0 || no > 0 ? null : () => _close(now),
          ),
        ],
      ),
      children: [
        EmdSteps(at: _stop, of: theatreStops.length, label: w.nurseStopSay(_stop + 1, theatreStops.length)),
        const Gap(),
        Words.title(w.nurseStop(now), center: true),
        Words.small(w.nurseReadAloud, center: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            for (final l in lines)
              EmdRow(
                w.nurseStopLine(l),
                sub: _said[l] == false ? w.nurseSolveFirst : null,
                subTone: Tone.bad,
                end: _said[l] == null
                    ? EmdButton.secondary(w.nurseYes, small: true, onPressed: () => setState(() => _said[l] = true))
                    : EmdTick(on: _said[l]!),
                onPressed: () => _answer(l),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _answer(String line) async {
    final w = context.words;
    final said = await context.askOne(
      w.nurseStopLine(line),
      const [true, false],
      say: (yes) => yes ? w.nurseYes : w.nurseNo,
      chosen: _said[line],
    );
    if (said != null) setState(() => _said[line] = said);
  }
}
