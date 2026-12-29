import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'plan_controller.dart';

/// What EMD costs, and the way out with all data. The prices are the assumed ones of the plan, not decided yet, and the page says so.
class OwPlanScreen extends ConsumerWidget {
  const OwPlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, firm = RoleScope.of(context).firm;
    return CarePage(
      w.ownerPlan,
      value: ref.watch(planProvider(firm)),
      retry: () => ref.invalidate(planProvider(firm)),
      panes: (context, plan) => [
        Pane([
          const Center(child: EmdObject(Obj.card, size: 92)),
          const Gap(),
          Words.title(w.ownerTrial(plan.daysLeft), center: true),
          Words.small(w.ownerTrialWhat, center: true),
          const Gap.slab(),
          if (plan.sum == 0)
            EmdNote(w.ownerNoPriceYet, icon: EmdIcons.infoCircle)
          else ...[
            EmdSlab.pad(
              children: [
                EmdFactLines([
                  FactLine(w.ownerDoctors(plan.doctors), context.say.rupees(plan.doctors * plan.each)),
                  if (plan.branch > 0) FactLine(w.ownerBranches(1), context.say.rupees(plan.branch)),
                  FactLine(w.ownerTax, context.say.rupees(plan.tax)),
                  FactLine(w.ownerAMonth, context.say.rupees(plan.sum + plan.tax)),
                ], total: true),
              ],
            ),
            const Gap.s(),
            Words.small(w.ownerPriceOpen, center: true),
          ],
          const Gap.slab(),
          EmdSlab(
            children: [
              EmdRow(
                w.ownerPayBy,
                icon: EmdIcons.creditCard,
                sub: plan.way == null ? w.ownerPayByWhat : w.payWay(plan.way!.name),
                onPressed: () => context.open('owPay'),
              ),
              EmdRow(
                w.ownerExport,
                icon: EmdIcons.download,
                sub: plan.files == null ? w.ownerExportWhat : w.ownerFilesComing,
                onPressed: () => context.open('owExport'),
              ),
            ],
          ),
        ]),
      ],
    );
  }
}
