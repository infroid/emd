import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/house.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import '../../shared/ward.dart';
import 'widgets/adds_wards.dart';
import 'widgets/order_sheet.dart';
import 'widgets/ward_bar.dart';

/// Is the house full, and what waits for a person?
class MgHomeScreen extends ConsumerStatefulWidget {
  const MgHomeScreen({super.key});

  @override
  ConsumerState<MgHomeScreen> createState() => _MgHomeScreenState();
}

class _MgHomeScreenState extends ConsumerState<MgHomeScreen> with Busy, AddsWards {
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
    }
  }

  /// An order of the store above its limit. The owner can answer it too.
  Future<void> _order(OwnerAsk ask) async {
    final yes = await context.sheet<bool>((_) => OrderSheet(ask));
    if (yes == null || !mounted) return;
    final w = context.words, role = RoleScope.of(context);
    final by = role == StaffRole.hospitalOwner ? '' : seatOf(role).person;
    final what = w.hospitalNeed('order', context.say.rupees(ask.sum ?? 0));
    final ok = await attempt(
      () => ref.read(asksProvider(role.firm).notifier).answer(ask.id, yes: yes, by: by),
      log: (ask.kind.log, w.logSaid(yes ? 'yes' : 'no', what)),
    );
    if (ok && mounted) context.toast(yes ? w.hospitalOrderYes : w.hospitalOrderNo);
  }

  static Obj _obj(NeedKind k) => switch (k) {
    NeedKind.bed => Obj.bed,
    NeedKind.clean => Obj.mop,
    NeedKind.insurer => Obj.insurance,
    NeedKind.nurse => Obj.nurse,
    NeedKind.machine => Obj.wrench,
  };

  @override
  Widget build(BuildContext context) {
    ref.watch(wardProvider);
    final w = context.words, role = RoleScope.of(context), noNames = role.seesNumbersOnly;
    final orders = [
      for (final a in ref.watch(asksProvider(role.firm)).value?.open ?? const <OwnerAsk>[])
        if (a.kind == AskKind.order) a,
    ];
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
            Pane([
              EmdEmpty(
                w.hospitalNoWards,
                obj: Obj.hospital,
                action: w.wardAdd,
                onAction: busy ? null : () => newWard(ref.read(wardProvider).value ?? const []),
              ),
            ]),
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
            if (h.needs.isEmpty && orders.isEmpty)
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
                  for (final a in orders)
                    EmdRow(
                      w.hospitalNeed('order', context.say.rupees(a.sum ?? 0)),
                      obj: a.kind.obj,
                      when: w.hospitalMin(context.say.now.difference(a.at).inMinutes),
                      onPressed: busy ? null : () => _order(a),
                    ),
                ],
              ),
          ], flex: 2),
        ];
      },
    );
  }
}
