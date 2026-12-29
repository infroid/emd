import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/pay_ways.dart';
import '../../shared/role.dart';
import '../../shared/rupees.dart';
import 'widgets/part_rows.dart';
import 'widgets/span_bar.dart';

/// What stands behind "taken": by day, week or month, how it was paid, who took it, and each payment. The owner of a hospital sees
/// departments, never the name of a patient.
class OwTakenScreen extends ConsumerStatefulWidget {
  const OwTakenScreen({super.key});

  @override
  ConsumerState<OwTakenScreen> createState() => _OwTakenScreenState();
}

class _OwTakenScreenState extends ConsumerState<OwTakenScreen> {
  Span? _span;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context), firm = role.firm, today = context.say.now.indiaDay;
    final span = _span ?? Span.day(today);
    return CarePage(
      w.ownerTakenPage,
      value: ref.watch(moneyProvider(firm)),
      retry: () => ref.invalidate(moneyProvider(firm)),
      acts: [Act(w.ownerFile, EmdIcons.download, () => context.toast(w.ownerFileMade))],
      panes: (context, book) {
        final taken = book.between(span.from, span.to);
        final last = book.between(span.earlier.from, span.earlier.to), more = taken.rupees - last.rupees;
        final by = <String, int>{};
        for (final t in taken) {
          by[t.by] = (by[t.by] ?? 0) + t.rupees;
        }
        return [
          Pane([
            SpanBar(span, first: book.first, today: today, onChanged: (s) => setState(() => _span = s)),
            const Gap(),
            EmdBig(
              context.say.rupees(taken.rupees),
              over: last.isEmpty || taken.isEmpty
                  ? null
                  : w.ownerThanBefore(more < 0 ? 'less' : 'more', context.say.rupees(more.abs()), span.long.name),
              center: true,
            ),
            const Gap.slab(),
            if (taken.isEmpty)
              EmdEmpty(w.ownerNoPayments, obj: Obj.cash)
            else
              EmdSlab(
                children: [
                  for (final way in PayWay.values)
                    if (taken.where((t) => t.way == way) case final some when some.isNotEmpty)
                      EmdRow(
                        w.payWay(way.name),
                        obj: wayPicture(way),
                        sub: w.ownerTimes(some.length),
                        value: context.say.rupees(some.rupees),
                      ),
                ],
              ),
          ]),
          if (taken.isNotEmpty)
            Pane([
              if (firm == Firm.hospital) ...[
                EmdSection(w.ownerParts, first: context.wide),
                PartRows({
                  for (final p in Part.values)
                    if (taken.any((t) => t.part == p)) p: taken.where((t) => t.part == p).rupees,
                }),
              ],
              EmdSection(w.ownerWhoTook, first: context.wide && firm != Firm.hospital),
              EmdSlab(
                children: [
                  for (final MapEntry(:key, :value) in by.entries)
                    EmdRow(
                      key,
                      lead: EmdAvatar(initialsOf(key), pic: pictureOf(key)),
                      value: context.say.rupees(value),
                    ),
                ],
              ),
              if (!role.seesNumbersOnly) ...[
                EmdSection(w.ownerEachPayment),
                EmdSlab(
                  children: [
                    for (final t in _all ? taken.take(60) : taken.take(4)) _payment(context, t, span),
                    if (!_all && taken.length > 4)
                      EmdRow(
                        w.ownerMoreOf(taken.length - 4),
                        icon: EmdIcons.threeDots,
                        onPressed: () => setState(() => _all = true),
                      ),
                  ],
                ),
              ],
            ]),
        ];
      },
    );
  }

  Widget _payment(BuildContext context, Taking t, Span span) => EmdRow(
    t.who,
    lead: t.no.isEmpty ? EmdAvatar(initialsOf(t.who)) : EmdAvatar(t.no),
    sub: span.long == SpanLength.day ? context.say.time(t.at) : context.say.dayTime(t.at),
    value: context.say.rupees(t.rupees),
    valueTone: t.rupees < 0 ? Tone.warn : Tone.plain,
    onPressed: () => context.sheet<void>((_) => _PaymentSheet(t)),
  );
}

class _PaymentSheet extends StatelessWidget {
  const _PaymentSheet(this.taking);
  final Taking taking;

  @override
  Widget build(BuildContext context) {
    final w = context.words, t = taking;
    return EmdSheet(
      title: t.who,
      sub: context.say.dayTime(t.at),
      children: [
        EmdBig(context.say.rupees(t.rupees), over: t.rupees < 0 ? w.ownerWentBack : null, center: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.payWay(t.way.name), obj: wayPicture(t.way), sub: t.what.isEmpty ? null : t.what),
            EmdRow(
              t.by,
              lead: EmdAvatar(initialsOf(t.by), pic: pictureOf(t.by)),
              sub: w.ownerTookIt,
            ),
          ],
        ),
        if (t.why case final why?) ...[const Gap(), Words.small(why, center: true)],
      ],
    );
  }
}
