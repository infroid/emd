import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/rupees.dart';
import 'area_controller.dart';
import 'visits_controller.dart';

/// What came in this month, and who still owes.
class HvMoneyScreen extends ConsumerStatefulWidget {
  const HvMoneyScreen({super.key});

  @override
  ConsumerState<HvMoneyScreen> createState() => _HvMoneyScreenState();
}

class _HvMoneyScreenState extends ConsumerState<HvMoneyScreen> with Busy {
  /// Remind them, or note that they paid.
  Future<void> _open(HomeDue d) async {
    final w = context.words, desk = ref.read(homeMoneyProvider(context.carer).notifier);
    final paid = await context.askOne('${d.name}, ${context.say.rupees(d.sum)}', [
      true,
      if (!d.asked) false,
    ], say: (paid) => paid ? w.visitsTheyPaid : w.remind);
    if (paid == null || !mounted || !await attempt(() => paid ? desk.paid(d) : desk.remind(d)) || !mounted) return;
    context.toast(paid ? w.visitsPaidNoted(d.name) : w.visitsReminded(d.name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, say = context.say, money = homeMoneyProvider(context.carer);
    return CarePage(
      w.visitsMoney,
      // a doctor has no room for it in the menu and opens it from Me
      root: context.carer == HomeCarer.nurse,
      value: ref.watch(money),
      retry: () => ref.invalidate(money),
      panes: (context, m) => [
        Pane([
          if (m.month == 0)
            EmdEmpty(w.visitsNoMoney, obj: Obj.cash)
          else ...[
            const Center(child: EmdObject(Obj.cash, size: 92)),
            const Gap(),
            EmdBig(say.rupees(m.month), over: w.visitsThisMonth, center: true),
            const Gap.slab(),
            EmdBars([
              for (final sum in m.weeks) sum.toDouble(),
            ], label: w.visitsWeeksSay(m.weeks.map(say.rupees).join(', '))),
            const Gap(),
            Words.small(w.visitsFourWeeks, center: true),
          ],
        ]),
        Pane([
          if (m.due.isNotEmpty) ...[
            EmdSection(w.visitsStillDue),
            EmdSlab(
              children: [
                for (final d in m.due)
                  EmdRow(
                    d.name,
                    lead: PatientFace(d.name),
                    fact: say.rupees(d.sum),
                    sub: d.asked ? w.visitsAsked : w.visitsDaysAgo(d.day),
                    onPressed: busy ? null : () => _open(d),
                  ),
              ],
            ),
          ],
        ]),
      ],
    );
  }
}
