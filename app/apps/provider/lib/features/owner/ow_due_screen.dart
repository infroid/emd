import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';

/// Who still owes, and for how long. The desk asks for it, the owner only sees that somebody does.
class OwDueScreen extends ConsumerStatefulWidget {
  const OwDueScreen({super.key});

  @override
  ConsumerState<OwDueScreen> createState() => _OwDueScreenState();
}

class _OwDueScreenState extends ConsumerState<OwDueScreen> with Busy {
  Future<void> _remind(Firm firm) async {
    if (await attempt(() => ref.read(moneyProvider(firm).notifier).remind()) && mounted) {
      context.toast(context.words.ownerDeskCalls);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context), firm = role.firm, today = context.say.now.indiaDay;
    ref.watch(moneyProvider(firm));
    return CarePage(
      w.ownerDue,
      value: ref.watch(stillDueProvider(firm)),
      retry: () => ref.invalidate(moneyProvider(firm)),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.ownerNoDue, obj: Obj.tick)]),
          ];
        }
        final old = all.where((d) => d.since < today), reminded = old.every((d) => d.reminded);
        return [
          Pane(
            [
              const Center(child: EmdObject(Obj.receipt, size: 92)),
              const Gap(),
              EmdBig(
                context.say.rupees(all.fold(0, (n, d) => n + d.rupees)),
                over: w.ownerOwing(all.length),
                center: true,
              ),
              const Gap.slab(),
              EmdSlab(
                children: [
                  for (final d in all)
                    EmdRow(
                      role.seesNumbersOnly ? w.ownerBillNo(d.no) : context.patientName(d.who.isEmpty ? null : d.who),
                      lead: role.seesNumbersOnly
                          ? null
                          : d.no.isEmpty
                          ? PatientFace(d.who.isEmpty ? null : d.who)
                          : EmdAvatar(d.no),
                      sub: d.since == today ? w.today : w.ownerSinceDays(today.since(d.since)),
                      subTone: d.since == today ? Tone.muted : Tone.warn,
                      value: context.say.rupees(d.rupees),
                    ),
                ],
              ),
              const Gap(),
              Words.small(w.ownerDueWhat, center: true),
            ],
            foot: [
              if (old.isNotEmpty)
                reminded
                    ? EmdStateLine(w.ownerDeskCalls, icon: EmdIcons.check2, tone: Tone.act)
                    : EmdButton.secondary(
                        w.ownerRemindOld,
                        icon: EmdIcons.telephone,
                        onPressed: busy ? null : () => _remind(firm),
                      ),
            ],
          ),
        ];
      },
    );
  }
}
