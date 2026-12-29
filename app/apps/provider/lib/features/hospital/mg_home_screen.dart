import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/house.dart';
import '../../shared/role.dart';
import 'widgets/ward_bar.dart';

/// Is the house full, and what waits for a person?
class MgHomeScreen extends ConsumerStatefulWidget {
  const MgHomeScreen({super.key});

  @override
  ConsumerState<MgHomeScreen> createState() => _MgHomeScreenState();
}

class _MgHomeScreenState extends ConsumerState<MgHomeScreen> with Busy {
  Future<void> _open(Need n) async {
    final w = context.words, keep = ref.read(houseProvider.notifier);
    switch (n.kind) {
      case NeedKind.bed:
        return context.goTo('mgBeds');
      case NeedKind.insurer:
        return context.open('mgLeaving');
      case NeedKind.nurse:
        return context.goTo('mgDuty');
      case NeedKind.machine:
        return context.goTo('mgMachines');
      case NeedKind.clean:
        if (await attempt(() => keep.done(n.kind)) && mounted) context.toast(w.hospitalCleanerCalled);
      case NeedKind.order:
        final yes = await context.sheet<bool>(
          (context) => EmdSheet(
            title: w.hospitalOrderOf(n.about),
            sub: w.hospitalOrderWhat,
            foot: [
              EmdButton(w.hospitalYes, onPressed: () => context.closeSheet(true)),
              EmdButton.quiet(w.hospitalNo, onPressed: () => context.closeSheet(false)),
            ],
            children: [
              const EmdSlab(
                children: [
                  EmdRow('Kaveri Surgical', obj: Obj.box, value: '₹46,100'),
                  EmdRow('Sahya Traders', obj: Obj.box, value: '₹10,800'),
                ],
              ),
            ],
          ),
        );
        if (yes == null || !await attempt(() => keep.done(n.kind)) || !mounted) return;
        context.toast(yes ? w.hospitalOrderYes : w.hospitalOrderNo);
    }
  }

  static Obj _obj(NeedKind k) => switch (k) {
    NeedKind.bed => Obj.bed,
    NeedKind.clean => Obj.mop,
    NeedKind.insurer => Obj.insurance,
    NeedKind.nurse => Obj.nurse,
    NeedKind.machine => Obj.wrench,
    NeedKind.order => Obj.box,
  };

  @override
  Widget build(BuildContext context) {
    final w = context.words, noNames = RoleScope.of(context).seesNumbersOnly;
    return CarePage(
      'Asha Hospital',
      root: true,
      value: ref.watch(houseProvider),
      retry: () => ref.invalidate(houseProvider),
      acts: [
        if (!noNames) Act(w.hospitalLeaving, EmdIcons.house, () => context.open('mgLeaving')),
        Act(w.hospitalTheatre, EmdIcons.clock, () => context.open('mgTheatre')),
        Act(w.hospitalWaste, EmdIcons.trash, () => context.open('mgWaste')),
        Act(w.hospitalQuality, EmdIcons.clipboardCheck, () => context.open('mgQuality')),
        Act(w.hospitalLicences, EmdIcons.fileMedical, () => context.open('mgLicences')),
      ],
      panes: (context, h) {
        if (h.wards.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoWards, obj: Obj.hospital)]),
          ];
        }
        return [
          Pane([
            EmdBig('${(h.taken / h.beds * 100).round()}%', over: w.hospitalFull, center: true),
            const Gap(),
            EmdFacts([
              ('${h.free}', w.hospitalFree),
              ('${h.leaving}', w.hospitalLeave),
              ('${h.beds}', w.hospitalBedsWord),
            ]),
            if (context.wide) ...[
              const Gap.slab(),
              EmdTable<WardCount>(
                rows: h.wards,
                onOpen: (_) => context.goTo('mgBeds'),
                columns: [
                  EmdCol(w.hospitalWard, (c) => EmdCell(c.name, strong: true)),
                  EmdCol(w.hospitalBeds, WardBar.new, flex: 5),
                  EmdCol(w.hospitalFreeHead, (c) => EmdCell('${c.free}', end: true), flex: 1, end: true),
                ],
                row: (c) => EmdRow(c.name, value: '${c.free}'),
              ),
            ],
          ], flex: 3),
          Pane([
            EmdSection(w.hospitalNeeds, first: context.wide),
            if (h.needs.isEmpty)
              EmdEmpty(w.hospitalNoNeeds, obj: Obj.smile)
            else
              EmdSlab(
                children: [
                  for (final n in h.needs)
                    EmdRow(
                      w.hospitalNeed(n.kind.name, noNames && n.isPatient ? w.hospitalAPatient : n.about),
                      obj: _obj(n.kind),
                      when: n.minutes == null ? null : w.hospitalMin(n.minutes!),
                      onPressed: busy ? null : () => _open(n),
                    ),
                ],
              ),
          ], flex: 2),
        ];
      },
    );
  }
}
