import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/ward.dart';
import 'widgets/bed_more.dart';
import 'widgets/bed_view.dart';

/// Who needs me now? My own beds first, the whole ward one tap away. On a computer both stand side by side.
class NuWardScreen extends ConsumerStatefulWidget {
  const NuWardScreen({super.key});

  @override
  ConsumerState<NuWardScreen> createState() => _NuWardScreenState();
}

class _NuWardScreenState extends ConsumerState<NuWardScreen> with Picks {
  bool _all = false;

  void _open(WardBed b) {
    if (b.name != null) return pick(b.no, 'nuBed');
    if (b.state == PlaceState.cleaning) {
      context.sheet<void>((_) => _CleanSheet(b.no));
      return;
    }
    // the map of a phone has no room for what a free bed has, such as oxygen
    final w = context.words;
    context.toast([w.nurseBed(b.no), w.bedState(b.state.name), ?b.news].join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.nurseWard,
      root: true,
      sub: 'Asha Hospital',
      value: ref.watch(myWardProvider),
      retry: () => ref.invalidate(wardProvider),
      numbers: (all) => context.wide
          ? [
              ('${all.where((b) => b.isUsed).length}', w.nurseInUse),
              ('${all.where((b) => b.state == PlaceState.free).length}', w.nurseFree),
              ('${all.where((b) => b.state == PlaceState.leaving).length}', w.nurseLeaving),
            ]
          : const [],
      acts: [
        if (context.wide && picked != null)
          Act(
            w.nurseBedMore,
            EmdIcons.threeDots,
            () => openBedMore(context, picked!, onMoved: (to) => setState(() => picked = to)),
          ),
        Act(w.nurseSupplies, EmdIcons.boxSeam, () => context.open('nuAsk')),
      ],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoBeds, obj: Obj.bed)]),
          ];
        }
        final mine = [
          for (final b in all)
            if (b.mine) b,
        ];
        final open =
            all.where((b) => b.no == picked && b.name != null).firstOrNull ??
            mine.where((b) => b.state == PlaceState.bad).firstOrNull ??
            mine.firstOrNull ??
            all.firstWhere((b) => b.isUsed, orElse: () => all.first);
        if (context.wide) {
          return [
            Pane([WardBoard(all, open: open.no, onOpen: _open)], flex: 3),
            Pane([BedView(open.no)], flex: 2, foot: [BedActs(open.no)]),
          ];
        }
        return [
          Pane([
            EmdSeg(
              label: w.nurseShow,
              options: [(false, w.nurseMine(mine.length)), (true, w.nurseAll(all.length))],
              chosen: _all,
              onChanged: (on) => setState(() => _all = on),
            ),
            const Gap.slab(),
            if (_all) WardBoard(all, onOpen: _open) else EmdSlab(children: [for (final b in mine) _row(context, b)]),
          ]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, WardBed b) => EmdRow(
    b.name!,
    lead: EmdAvatar(b.no),
    sub: b.news,
    subTone: switch (b.state) {
      PlaceState.bad => Tone.bad,
      PlaceState.leaving => Tone.act,
      _ => Tone.muted,
    },
    end: b.state == PlaceState.bad ? const EmdObject(Obj.lungs, size: 34) : null,
    opens: true,
    onPressed: () => _open(b),
  );
}

/// Whoever has cleaned a bed says so here, with the code on the bed or with one tap.
class _CleanSheet extends ConsumerWidget {
  const _CleanSheet(this.no);
  final String no;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.nurseBed(no),
      sub: w.nurseCleaning,
      foot: [
        EmdButton(
          w.nurseIsClean,
          onPressed: () async {
            await ref.read(wardProvider.notifier).set(no, PlaceState.free, '');
            if (!context.mounted) return;
            context
              ..toast(w.nurseBedFree(no))
              ..closeSheet<void>();
          },
        ),
      ],
      children: const [Center(child: EmdObject(Obj.bed, size: 92))],
    );
  }
}
