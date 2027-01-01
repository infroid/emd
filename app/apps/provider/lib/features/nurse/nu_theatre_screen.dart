import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/theatre.dart';
import '../../shared/ward.dart';

/// The operations of the day. For the next one: is the patient ready to leave the ward?
class NuTheatreScreen extends ConsumerStatefulWidget {
  const NuTheatreScreen({super.key});

  @override
  ConsumerState<NuTheatreScreen> createState() => _NuTheatreScreenState();
}

class _NuTheatreScreenState extends ConsumerState<NuTheatreScreen> with Busy {
  String? _picked;

  /// Awake enough for the ward. The board of the ward shows it at once.
  Future<void> _back(Operation o) async {
    final w = context.words, time = context.say.time(context.say.now);
    final done = await attempt(() async {
      await ref.read(theatreProvider.notifier).move(o.bed, TheatreStage.back);
      await ref.read(wardProvider.future);
      await ref.read(wardProvider.notifier).set(o.bed, PlaceState.taken, w.nurseBackAt(time));
    });
    if (done && mounted) context.toast(w.nurseStage('back'));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, keep = ref.read(theatreProvider.notifier);
    return CarePage(
      w.nurseTheatre,
      root: true,
      value: ref.watch(theatreProvider),
      retry: () => ref.invalidate(theatreProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoTheatre, obj: Obj.surgeon)]),
          ];
        }
        final now =
            all.where((o) => o.bed == _picked).firstOrNull ??
            all.firstWhere((o) => o.stage == TheatreStage.ward, orElse: () => all.first);
        final ready = now.ready.length == wardChecks.length;
        return [
          Pane(
            [
              EmdRow(now.name, lead: EmdAvatar(now.bed), sub: now.what, value: context.say.clock(now.at)),
              const Gap(),
              Center(
                child: EmdStages(
                  at: now.stage.index,
                  of: TheatreStage.values.length,
                  label: w.nurseStage(now.stage.name),
                ),
              ),
              const Gap.s(),
              Words(w.nurseStage(now.stage.name), center: true, strong: true),
              const Gap(),
              if (now.stage == TheatreStage.ward)
                EmdSlab(
                  children: [
                    for (final c in wardChecks)
                      EmdRow(
                        w.nurseWardCheck(c),
                        picked: now.ready.contains(c),
                        many: true,
                        onPressed: busy ? null : () => attempt(() => keep.tick(now.bed, c)),
                      ),
                  ],
                )
              else
                const Center(child: EmdObject(Obj.surgeon, size: 120)),
            ],
            flex: 3,
            foot: [
              if (now.stage == TheatreStage.ward)
                EmdButton(
                  ready ? w.nurseToTheatre : w.nurseChecksLeft(wardChecks.length - now.ready.length),
                  wide: true,
                  onPressed: ready && !busy ? () => attempt(() => keep.move(now.bed, TheatreStage.theatre)) : null,
                )
              else if (now.stage == TheatreStage.theatre)
                EmdButton(w.nurseOpenStops, wide: true, onPressed: () => context.open('nuStops', {'id': now.bed}))
              else if (now.stage == TheatreStage.recovery)
                EmdButton(w.nurseBackOnWard, wide: true, onPressed: busy ? null : () => _back(now)),
            ],
          ),
          Pane([
            EmdSection(w.nurseToday, first: context.wide),
            EmdSlab(
              children: [
                for (final o in all)
                  if (o != now)
                    EmdRow(
                      o.name,
                      lead: EmdAvatar(o.bed),
                      sub: w.nurseStage(o.stage.name),
                      subTone: o.stage == TheatreStage.theatre ? Tone.act : Tone.muted,
                      when: context.say.clock(o.at),
                      onPressed: () => setState(() => _picked = o.bed),
                    ),
              ],
            ),
          ], flex: 2),
        ];
      },
    );
  }
}
