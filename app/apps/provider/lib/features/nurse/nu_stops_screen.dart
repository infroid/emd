import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/theatre.dart';

/// The three stops in the theatre, read aloud. The next one opens only when every line of this one has an answer. "No" is an answer too: it
/// stops the team, not the app. What was answered stays when somebody leaves the page.
class NuStopsScreen extends ConsumerStatefulWidget {
  const NuStopsScreen({super.key, required this.id});

  /// The bed the patient came from.
  final String id;

  @override
  ConsumerState<NuStopsScreen> createState() => _NuStopsScreenState();
}

class _NuStopsScreenState extends ConsumerState<NuStopsScreen> with Busy {
  TheatreKeeper get _keep => ref.read(theatreProvider.notifier);

  Future<void> _close(String now, {required bool last}) async {
    final w = context.words;
    if (!await attempt(() => _keep.closeStop(widget.id)) || !mounted) return;
    context.toast(w.nurseStopClosed(w.nurseStop(now)));
    if (last) context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.nurseTheatre,
      value: ref.watch(theatreProvider),
      retry: () => ref.invalidate(theatreProvider),
      panes: (context, all) {
        final o = all.where((o) => o.bed == widget.id).firstOrNull;
        return [
          if (o == null || o.closed >= theatreStops.length)
            Pane([EmdEmpty(w.nurseStopsClosed, obj: Obj.tick)])
          else
            _stop(context, o),
        ];
      },
    );
  }

  Pane _stop(BuildContext context, Operation o) {
    final w = context.words, now = theatreStops.keys.elementAt(o.closed), lines = theatreStops[now]!;
    final open = lines.where((l) => o.said[l] == null).length, no = lines.any((l) => o.said[l] == StopAnswer.no);
    final last = o.closed + 1 == theatreStops.length;
    return Pane(
      [
        EmdRow(o.name, lead: EmdAvatar(o.bed), sub: o.what),
        const Gap(),
        EmdSteps(at: o.closed, of: theatreStops.length, label: w.nurseStopSay(o.closed + 1, theatreStops.length)),
        const Gap(),
        Words.title(w.nurseStop(now), center: true),
        Words.small(w.nurseReadAloud, center: true),
        const Gap.slab(),
        EmdSlab(children: [for (final l in lines) _line(context, l, o.said[l])]),
      ],
      foot: [
        EmdButton(
          open > 0 ? w.nurseAnswersLeft(open) : (no ? w.nurseStopTeam : w.nurseCloseStop),
          onPressed: open > 0 || no || busy ? null : () => _close(now, last: last),
        ),
      ],
    );
  }

  Widget _line(BuildContext context, String line, StopAnswer? said) {
    final w = context.words;
    return EmdRow(
      w.nurseStopLine(line),
      sub: said == StopAnswer.no ? w.nurseSolveFirst : null,
      subTone: Tone.bad,
      end: switch (said) {
        null => EmdButton.secondary(w.nurseYes, small: true, onPressed: busy ? null : () => _say(line, StopAnswer.yes)),
        StopAnswer.notNeeded => EmdStatus(w.nurseNotNeeded),
        _ => EmdTick(on: said == StopAnswer.yes),
      },
      onPressed: busy ? null : () => _ask(line, said),
    );
  }

  Future<void> _say(String line, StopAnswer said) => attempt(() => _keep.answer(widget.id, line, said));

  Future<void> _ask(String line, StopAnswer? before) async {
    final w = context.words;
    final said = await context.askOne(
      w.nurseStopLine(line),
      [
        for (final a in StopAnswer.values)
          if (a != StopAnswer.notNeeded || mayBeNotNeeded.contains(line)) a,
      ],
      say: (a) => switch (a) {
        StopAnswer.yes => w.nurseYes,
        StopAnswer.no => w.nurseNo,
        StopAnswer.notNeeded => w.nurseNotNeeded,
      },
      chosen: before,
    );
    if (said != null && mounted) await _say(line, said);
  }
}
