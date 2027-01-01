import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/patient_words.dart';
import '../../shared/pay_sheet.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';

/// Who still owes the clinic, each with the way to take it: those of today first, also the ones who have left the queue, then older days.
class FdDueScreen extends ConsumerWidget {
  const FdDueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, firm = RoleScope.of(context).firm, book = ref.watch(moneyProvider(firm)).value;
    return CarePage(
      w.tillDue,
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final now = day.tokens.where((t) => t.owes).toList(), old = book?.due ?? const <OpenDue>[];
        if (now.isEmpty && old.isEmpty) {
          return [
            Pane([EmdEmpty(w.deskDueNone, obj: Obj.tick)]),
          ];
        }
        final sum = day.due + old.fold<int>(0, (n, d) => n + d.rupees);
        return [
          Pane([
            const Center(child: EmdObject(Obj.receipt, size: 92)),
            const Gap(),
            EmdBig(context.say.rupees(sum), over: w.deskDueToday(now.length + old.length), center: true),
            const Gap.slab(),
            EmdSlab(
              children: [
                for (final t in now)
                  EmdRow(
                    t.private ? w.deskPrivate : t.name,
                    lead: EmdAvatar(t.id),
                    sub: w.today,
                    value: context.say.rupees(t.open),
                    onPressed: () => context.open('fdFee', {'id': t.id}),
                  ),
                for (final d in old)
                  EmdRow(
                    d.who,
                    lead: PatientFace(d.who),
                    sub: context.say.onDay(d.since),
                    subTone: Tone.warn,
                    value: context.say.rupees(d.rupees),
                    onPressed: () => context.sheet<void>(
                      (_) => PaySheet(
                        d.who,
                        due: d.rupees,
                        take: (rupees, way, by) =>
                            ref.read(moneyProvider(firm).notifier).settle(d, rupees, way, by: by),
                      ),
                    ),
                  ),
              ],
            ),
          ]),
        ];
      },
    );
  }
}
