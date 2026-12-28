import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import '../../shared/sample_desk.dart';

typedef _Thing = ({String name, Obj obj, int here, int usual, bool asked});

final _suppliesProvider = AsyncNotifierProvider<_Supplies, List<_Thing>>(_Supplies.new);

class _Supplies extends SampleDesk<List<_Thing>> {
  @override
  List<_Thing> filled() => const [
    (name: 'IV line', obj: Obj.iv, here: 4, usual: 20, asked: false),
    (name: 'Gloves, box', obj: Obj.box, here: 2, usual: 6, asked: false),
    (name: 'Nebuliser mask', obj: Obj.nebulizer, here: 1, usual: 8, asked: true),
    (name: 'Syringe 5 ml', obj: Obj.injection, here: 40, usual: 50, asked: false),
    (name: 'Dressing', obj: Obj.patch, here: 22, usual: 25, asked: false),
  ];
  @override
  List<_Thing> empty() => const [];

  Future<void> ask(Set<String> names) => change(
    (all) => all.withOne(
      (t) => names.contains(t.name),
      (t) => (name: t.name, obj: t.obj, here: t.here, usual: t.usual, asked: true),
    ),
  );
}

/// What runs low on the ward. The app fills in how much is missing, one press asks the store for it.
class NuAskScreen extends ConsumerStatefulWidget {
  const NuAskScreen({super.key});

  @override
  ConsumerState<NuAskScreen> createState() => _NuAskScreenState();
}

class _NuAskScreenState extends ConsumerState<NuAskScreen> with Busy {
  final _off = <String>{};

  Future<void> _ask(Set<String> names) async {
    if (!await attempt(() => ref.read(_suppliesProvider.notifier).ask(names)) || !mounted) return;
    context.toast(context.words.nurseAsked, icon: EmdIcons.boxSeam);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.nurseSupplies,
      root: RoleScope.of(context) == StaffRole.clinicNurse,
      value: ref.watch(_suppliesProvider),
      retry: () => ref.invalidate(_suppliesProvider),
      panes: (context, all) {
        final low = [
              for (final t in all)
                if (t.here * 2 < t.usual) t,
            ],
            rest = [
              for (final t in all)
                if (!low.contains(t)) t,
            ];
        final names = {
          for (final t in low)
            if (!t.asked && !_off.contains(t.name)) t.name,
        };
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.nurseNoSupplies, obj: Obj.box)]),
          ];
        }
        return [
          Pane(
            [
              EmdSection(w.nurseLow, first: true),
              EmdSlab(
                children: [
                  for (final t in low)
                    EmdRow(
                      t.name,
                      obj: t.obj,
                      sub: t.asked ? w.nurseOnItsWay : w.nurseHereOf(t.here, t.usual),
                      subTone: t.asked ? Tone.act : Tone.warn,
                      picked: t.asked ? null : names.contains(t.name),
                      many: true,
                      value: t.asked ? null : '+${t.usual - t.here}',
                      onPressed: t.asked
                          ? null
                          : () => setState(() => _off.contains(t.name) ? _off.remove(t.name) : _off.add(t.name)),
                    ),
                ],
              ),
            ],
            foot: [EmdButton(w.nurseAskStore, wide: true, onPressed: names.isEmpty || busy ? null : () => _ask(names))],
          ),
          Pane([
            EmdSection(w.nurseEnough, first: context.wide),
            EmdSlab(
              children: [for (final t in rest) EmdRow(t.name, obj: t.obj, sub: w.nurseHereOf(t.here, t.usual))],
            ),
          ]),
        ];
      },
    );
  }
}
