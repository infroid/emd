import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import '../../shared/spend_sheet.dart';
import 'widgets/part_rows.dart';

/// The month so far: what came in, what went out, what is left, and the share of each visiting doctor.
class OwMonthScreen extends ConsumerStatefulWidget {
  const OwMonthScreen({super.key});

  @override
  ConsumerState<OwMonthScreen> createState() => _OwMonthScreenState();
}

class _OwMonthScreenState extends ConsumerState<OwMonthScreen> with Busy {
  Future<void> _share(Firm firm, DoctorLine d, int now) async {
    final to = await context.askOne<int>(
      context.words.ownerShareOf(d.name),
      const [50, 60, 70, 80, 100],
      say: (p) => '$p%',
      chosen: now,
    );
    if (to != null) await attempt(() => ref.read(moneyProvider(firm).notifier).share(d.id, to));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm, today = context.say.now.indiaDay;
    final from = Day(today.year, today.month);
    return CarePage(
      '${context.say.month(today.month)} ${today.year}',
      sub: w.ownerDaysSoFar(today.day),
      value: ref.watch(moneyProvider(firm)),
      retry: () => ref.invalidate(moneyProvider(firm)),
      acts: [
        Act(w.ownerAccountant, EmdIcons.download, () => context.toast(w.ownerFileMade)),
        Act(w.spendAdd, EmdIcons.plusLg, () => context.sheet<void>((_) => SpendSheet(firm))),
      ],
      panes: (context, book) {
        final taken = book.between(from, today), spent = book.spentBetween(from, today);
        final came = taken.rupees, went = spent.fold(0, (n, s) => n + s.rupees), left = came - went;
        final days = [for (var i = 0; i < today.day; i++) book.on(from.add(i)).rupees / 1000];
        return [
          Pane([
            EmdBig(context.say.rupees(left.abs()), over: left < 0 ? w.ownerShort : w.ownerLeft, center: true),
            const Gap(),
            EmdFacts([(context.say.rupees(came), w.ownerCameIn), (context.say.rupees(went), w.ownerWentOut)]),
            const Gap.slab(),
            EmdSlab.pad(
              children: [
                EmdBars(days, label: w.ownerWeekSay(days.map((v) => '${v.round()}').join(', '))),
                const Gap.s(),
                Words.small(w.ownerThousands, center: true),
              ],
            ),
            if (firm == Firm.hospital) ...[
              EmdSection(w.ownerCameInFrom),
              PartRows({
                for (final p in Part.values)
                  if (taken.any((t) => t.part == p)) p: taken.where((t) => t.part == p).rupees,
              }),
            ],
          ]),
          Pane([
            EmdSection(w.ownerWentOutFor, first: context.wide),
            if (spent.isEmpty)
              Words.small(w.nothingHere)
            else
              EmdSlab(
                children: [
                  for (final on in SpentOn.values)
                    if (spent.where((s) => s.on == on).toList() case final some when some.isNotEmpty)
                      EmdRow(
                        w.spentOn(on.name),
                        obj: spentPicture(on),
                        value: context.say.rupees(some.fold(0, (n, s) => n + s.rupees)),
                        onPressed: () => context.sheet<void>((_) => _SpentSheet(on, some)),
                      ),
                ],
              ),
            if (book.shares.isNotEmpty) ...[
              // How a visiting doctor is paid, and the tax on it, is for an accountant and a lawyer to confirm.
              EmdSection(w.ownerShares),
              EmdSlab(
                children: [
                  for (final d in ref.watch(deskProvider).value?.doctors ?? const <DoctorLine>[])
                    if (book.shares[d.id] case final percent?)
                      _shareRow(context, firm, d, percent, taken.where((t) => t.no.startsWith(d.id))),
                ],
              ),
            ],
          ]),
        ];
      },
    );
  }

  Widget _shareRow(BuildContext context, Firm firm, DoctorLine d, int percent, Iterable<Taking> theirs) => EmdRow(
    d.name,
    lead: EmdAvatar(initialsOf(d.name), pic: pictureOf(d.name)),
    sub: context.words.ownerShareLine(percent, theirs.length),
    value: context.say.rupees((theirs.rupees * percent / 100).round()),
    onPressed: busy ? null : () => _share(firm, d, percent),
  );
}

/// Each expense of one kind.
class _SpentSheet extends StatelessWidget {
  const _SpentSheet(this.on, this.spent);
  final SpentOn on;
  final List<Spent> spent;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.spentOn(on.name),
      children: [
        EmdSlab(
          children: [
            for (final s in spent)
              EmdRow(
                s.what.isEmpty ? w.spentOn(on.name) : s.what,
                sub: '${context.say.onDay(s.day)}, ${s.by}',
                value: context.say.rupees(s.rupees),
              ),
          ],
        ),
      ],
    );
  }
}
