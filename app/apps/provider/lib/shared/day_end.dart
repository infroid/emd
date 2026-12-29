import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'bills.dart';
import 'busy.dart';
import 'care_page.dart';
import 'count_sheet.dart';
import 'money_book.dart';
import 'pass_sheet.dart';
import 'pay_ways.dart';
import 'role.dart';
import 'rupees.dart';
import 'spend_sheet.dart';

/// Closes a counter. Whoever closes counts first and sees the number of the list only after, and each gap needs a reason. All sums come
/// from the book that the owner reads.
class DayEndPage extends ConsumerStatefulWidget {
  const DayEndPage({super.key, required this.toDue});

  /// Where the people are who still owe something today.
  final VoidCallback toDue;

  @override
  ConsumerState<DayEndPage> createState() => _DayEndPageState();
}

class _DayEndPageState extends ConsumerState<DayEndPage> with Busy {
  int? _counted;
  String? _why;
  Firm get _firm => RoleScope.of(context).firm;
  MoneyKeeper get _keeper => ref.read(moneyProvider(_firm).notifier);

  Future<void> _count() async {
    final sum = await context.sheet<int>((_) => const CountSheet());
    if (sum == null) return;
    setState(() {
      _counted = sum;
      _why = null;
    });
  }

  Future<void> _reason() async {
    final w = context.words;
    final why = await context.askOne(w.tillWhyGap, const ['change', 'expense', 'unknown'], say: w.tillGapReason);
    if (why != null) setState(() => _why = why);
  }

  Future<void> _spend() async {
    await context.sheet<void>((_) => SpendSheet(_firm, drawer: true));
    if (mounted) setState(() => _why = null);
  }

  /// Money that the bank saw and nobody wrote down. It fits a bill with the same sum that is still open.
  Future<void> _link(Taking loose) async {
    final w = context.words, bills = ref.read(billsProvider).value ?? const <Bill>[];
    final fits = [
      for (final b in bills)
        if (b.due == loose.rupees) b,
    ];
    final to = await context.sheet<Bill>(
      (context) => EmdSheet(
        title: w.tillLoose(context.say.rupees(loose.rupees)),
        sub: w.tillLooseWhat(context.say.time(loose.at), loose.what),
        children: [
          if (fits.isEmpty)
            EmdEmpty(w.tillNoFit, obj: Obj.receipt)
          else
            EmdSlab(
              children: [
                for (final b in fits)
                  EmdRow(
                    b.name,
                    obj: Obj.receipt,
                    sub: b.no,
                    value: context.say.rupees(b.due),
                    onPressed: () => context.closeSheet(b),
                  ),
              ],
            ),
        ],
      ),
    );
    if (to == null || !mounted) return;
    final ok = await attempt(() async {
      await _keeper.link(loose, to.no, to.name);
      await ref.read(billsProvider.notifier).arrived(to.no, loose.rupees, loose.way);
    });
    if (ok && mounted) context.toast(w.tillLinked(to.name));
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, today = context.say.now.indiaDay, firm = _firm;
    String money(int r) => context.say.rupees(r);
    if (firm == Firm.hospital) ref.watch(billsProvider);
    final due = ref.watch(stillDueProvider(firm)).value ?? const <OpenDue>[];
    return CarePage(
      w.tillEnd,
      root: true,
      value: ref.watch(moneyProvider(firm)),
      retry: () => ref.invalidate(moneyProvider(firm)),
      acts: [Act(w.tillPassOn, EmdIcons.people, () => context.sheet<void>((_) => PassSheet(firm)))],
      panes: (context, book) {
        if (book.endOf(today) != null) {
          return [
            Pane([
              EmdMoment(
                w.tillClosed,
                obj: Obj.tick,
                words: w.tillClosedWhat,
                children: [EmdButton.quiet(w.tillOpenAgain, onPressed: () => attempt(_keeper.openAgain))],
              ),
            ]),
          ];
        }
        final taken = book.on(today), list = book.drawer(today), loose = book.loose(today);
        final spent = taken.where((t) => t.way == PayWay.cash).rupees - list;
        final owed = due.where((d) => d.since == today).fold(0, (n, d) => n + d.rupees);
        final gap = _counted == null ? 0 : _counted! - list;
        final ready = _counted != null && (gap == 0 || _why != null) && loose.isEmpty && !busy;
        return [
          Pane([
            EmdBig(money(taken.rupees), over: w.tillTaken, center: true),
            const Gap.slab(),
            EmdSlab(
              children: [
                for (final way in PayWay.counter)
                  if (taken.where((t) => t.way == way).rupees case final sum when sum != 0)
                    EmdRow(w.payWay(way.name), obj: wayPicture(way), value: money(sum)),
                if (owed > 0)
                  EmdRow(
                    w.tillDue,
                    obj: Obj.receipt,
                    value: money(owed),
                    valueTone: Tone.warn,
                    onPressed: widget.toDue,
                  ),
              ],
            ),
          ]),
          Pane(
            [
              EmdSection(w.tillToClear, first: context.wide),
              EmdSlab(
                children: [
                  EmdRow(w.spendFromDrawer, sub: w.spendAdd, value: money(spent), onPressed: _spend),
                  EmdRow(
                    w.tillDrawer,
                    sub: _counted == null ? w.tillCountFirst : (gap == 0 ? w.tillRight : w.tillList(money(list))),
                    subTone: _counted == null ? Tone.act : Tone.muted,
                    value: _counted == null ? null : money(_counted!),
                    onPressed: _count,
                  ),
                  if (gap != 0)
                    EmdRow(
                      w.tillGap(money(gap.abs()), gap > 0 ? 'more' : 'less'),
                      sub: _why == null ? w.tillWhyGap : w.tillGapReason(_why!),
                      subTone: _why == null ? Tone.warn : Tone.muted,
                      onPressed: _reason,
                    ),
                  for (final t in loose)
                    EmdRow(
                      w.tillLoose(money(t.rupees)),
                      sub: w.tillNoBill,
                      subTone: Tone.warn,
                      onPressed: () => _link(t),
                    ),
                ],
              ),
            ],
            foot: [EmdButton(w.tillClose, wide: true, onPressed: ready ? _close : null)],
          ),
        ];
      },
    );
  }

  Future<void> _close() =>
      attempt(() => _keeper.close(by: seatOf(RoleScope.of(context)).person, counted: _counted!, why: _why));
}
