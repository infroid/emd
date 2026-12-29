import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/bills.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/money_sheets.dart';
import '../../shared/people.dart';
import '../../shared/prices.dart';
import '../../shared/rupees.dart';
import '../../shared/who_is_it.dart';

/// A bill for something that no visit has started, or an estimate before an operation. An estimate is only printed: nobody owes it.
class BlNewScreen extends ConsumerStatefulWidget {
  const BlNewScreen({super.key});

  @override
  ConsumerState<BlNewScreen> createState() => _BlNewScreenState();
}

class _BlNewScreenState extends ConsumerState<BlNewScreen> with Busy {
  final _who = AtDesk();
  final _lines = <Price>[];
  bool _tried = false;
  int get _sum => _lines.fold(0, (n, p) => n + p.price);

  Future<void> _add() async {
    final p = await context.sheet<Price>((_) => const PricePick(Firm.hospital));
    if (p != null) setState(() => _lines.add(p));
  }

  Future<void> _make() async {
    if (_who.gaps.isNotEmpty) return setState(() => _tried = true);
    var no = '';
    final ok = await attempt(() async {
      final p = await _who.save(ref.read(peopleProvider.notifier));
      no = await ref.read(billsProvider.notifier).start(p.name, p.age, _lines);
    });
    if (ok && mounted) context.swap('blBill', {'id': no});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, some = _lines.isNotEmpty;
    ref
      ..watch(billsProvider)
      ..watch(moneyProvider(Firm.hospital));
    return CarePage(
      w.billingNew,
      value: ref.watch(peopleProvider),
      retry: () => ref.invalidate(peopleProvider),
      panes: (context, _) => [
        Pane([WhoIsIt(_who, gaps: _tried ? _who.gaps : const {}, onChanged: () => setState(() {}))]),
        Pane(
          [
            EmdSection(w.billingWhatFor, first: context.wide),
            EmdSlab(
              children: [
                for (final (i, p) in _lines.indexed)
                  EmdRow(
                    p.name,
                    obj: p.picture,
                    value: context.say.rupees(p.price),
                    end: EmdKey(
                      EmdIcons.xLg,
                      label: '${w.lineRemove}, ${p.name}',
                      kind: KeyKind.flat,
                      onPressed: () => setState(() => _lines.removeAt(i)),
                    ),
                  ),
                EmdRow(w.billingAddLine, icon: EmdIcons.plusLg, onPressed: _add),
              ],
            ),
            if (some) ...[
              const Gap(),
              EmdSlab.pad(
                children: [
                  EmdFactLines([FactLine(w.billingTotal, context.say.rupees(_sum))], total: true),
                ],
              ),
            ],
          ],
          foot: [
            EmdButtons([
              EmdButton.secondary(
                w.billingEstimate,
                onPressed: some ? () => context.toast(w.billingEstimateOut) : null,
              ),
              EmdButton(
                w.billingMake,
                onPressed: busy || !some || (_who.known == null && _who.fresh == null) ? null : _make,
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
