import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/doses.dart';
import '../../shared/ward.dart';
import 'widgets/dose_card.dart';

/// The medicine round: which beds still wait, bed by bed.
class NuRoundScreen extends ConsumerStatefulWidget {
  const NuRoundScreen({super.key});

  @override
  ConsumerState<NuRoundScreen> createState() => _NuRoundScreenState();
}

class _NuRoundScreenState extends ConsumerState<NuRoundScreen> with Picks {
  @override
  Widget build(BuildContext context) {
    final w = context.words, beds = ref.watch(myWardProvider).value ?? const <WardBed>[];
    return CarePage(
      w.nurseRound(context.say.clock(roundAt(context.say.now.minuteOfDay))),
      root: true,
      value: ref.watch(roundProvider),
      retry: () => ref.invalidate(dosesProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoDoses, obj: Obj.pillbottle)]),
          ];
        }
        final by = <String, List<DueDose>>{};
        for (final d in all) {
          (by[d.bed] ??= []).add(d);
        }
        bool open(String bed) => by[bed]!.any((d) => d.end == DoseEnd.open);
        final sorted = [...by.keys.where(open), ...by.keys.where((b) => !open(b))];
        final now = by.containsKey(picked) ? picked! : sorted.first, left = all.where((d) => d.end == DoseEnd.open);
        return [
          Pane([
            EmdBig('${all.length - left.length}', unit: w.nurseOf(all.length), center: true),
            const Gap(),
            EmdDayBar([
              for (final bed in sorted.reversed)
                for (final d in by[bed]!)
                  switch (d.end) {
                    DoseEnd.open => BarPart.waiting,
                    DoseEnd.given => BarPart.done,
                    _ => BarPart.bad,
                  },
            ], label: w.nurseBarSay(all.length - left.length, all.length)),
            const Gap.slab(),
            EmdSlab(
              children: [
                for (final bed in sorted)
                  EmdRow(
                    beds.where((b) => b.no == bed).firstOrNull?.name ?? w.nurseBed(bed),
                    lead: EmdAvatar(bed),
                    sub: open(bed)
                        ? w.nurseDue(by[bed]!.where((d) => d.end == DoseEnd.open).length)
                        : by[bed]!.any((d) => d.end != DoseEnd.given)
                        ? w.nurseHeldOne
                        : null,
                    subTone: open(bed) ? Tone.act : Tone.warn,
                    end: open(bed) ? null : const EmdTick(on: true),
                    opens: open(bed),
                    onPressed: () => pick(bed, 'nuGive'),
                  ),
              ],
            ),
          ], flex: 2),
          Pane([DoseCard(now)], flex: 3, phone: false),
        ];
      },
    );
  }
}
