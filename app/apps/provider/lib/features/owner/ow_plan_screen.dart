import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import 'owner_controller.dart';

/// What EMD costs the clinic, and the way out with all data. The prices are the assumed ones of the plan, not decided yet.
class OwPlanScreen extends ConsumerWidget {
  const OwPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, solo = RoleScope.of(context) == StaffRole.doctor;
    final lines = solo ? [(w.ownerDoctors(1), 2499)] : [(w.ownerDoctors(3), 3 * 1799), (w.ownerBranches(1), 1999)];
    final sum = lines.fold(0, (n, l) => n + l.$2), tax = (sum * 18 / 100).round();
    return CarePage(
      w.ownerPlan,
      value: ref.watch(ownerDayProvider),
      retry: () => ref.invalidate(ownerDayProvider),
      panes: (context, _) => [
        Pane([
          const Center(child: EmdObject(Obj.card, size: 92)),
          const Gap(),
          Words.title(w.ownerTrial(13), center: true),
          Words.small(w.ownerTrialWhat, center: true),
          const Gap.slab(),
          EmdSlab.pad(
            children: [
              EmdFactLines([
                for (final (name, price) in lines) FactLine(name, context.say.money(price * 100)),
                FactLine(w.ownerTax, context.say.money(tax * 100)),
                FactLine(w.ownerAMonth, context.say.money((sum + tax) * 100)),
              ], total: true),
            ],
          ),
          const Gap.slab(),
          EmdSlab(
            children: [
              EmdRow(w.ownerPayBy, icon: EmdIcons.creditCard, sub: w.ownerPayByWhat, onPressed: () => _soon(context)),
              EmdRow(w.ownerExport, icon: EmdIcons.download, sub: w.ownerExportWhat, onPressed: () => _soon(context)),
            ],
          ),
        ]),
      ],
    );
  }

  void _soon(BuildContext context) => context.toast(context.words.ownerNotInSample, kind: ToastKind.news);
}
