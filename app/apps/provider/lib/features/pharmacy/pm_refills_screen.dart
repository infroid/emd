import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'counter_controller.dart';
import 'refills_controller.dart';
import 'stock_controller.dart';

/// Requests from the patient app. May I give this without a new prescription?
class PmRefillsScreen extends ConsumerStatefulWidget {
  const PmRefillsScreen({super.key});

  @override
  ConsumerState<PmRefillsScreen> createState() => _PmRefillsScreenState();
}

class _PmRefillsScreenState extends ConsumerState<PmRefillsScreen> with Busy {
  String? _picked;

  Future<void> _askDoctor(Refill r) async {
    final set = ref.read(refillsProvider.notifier).set;
    if (!await attempt(() => set(r.id, RefillState.toDoctor)) || !mounted) return;
    context.toast(context.words.pharmacyAskedDoctor);
    setState(() => _picked = null);
  }

  /// The bag waits at the counter now. It stays open here, so that it can be handed over at once.
  Future<void> _pack(Refill r) async {
    if (!await attempt(() => ref.read(counterProvider.notifier).pack(r)) || !mounted) return;
    context.toast(context.words.pharmacyPackedTold(r.name));
    setState(() => _picked = r.id);
  }

  /// Which batch it comes out of, and the one step that is next.
  List<Widget> _next(Refill r, StockItem? item) {
    final w = context.words, from = item?.take(r.asks, days: r.days) ?? const <String, int>{};
    final there = from.values.fold(0, (a, b) => a + b);
    return switch (r.state) {
      RefillState.packed => [
        EmdStateLine(w.pharmacyRefillState(r.state.name), icon: EmdIcons.check2, tone: Tone.act),
        const Gap(),
        EmdButton(w.pharmacyToCounter, wide: true, onPressed: () => context.open('pmDispense', {'id': r.token})),
      ],
      RefillState.toDoctor ||
      RefillState.given => [EmdStateLine(w.pharmacyRefillState(r.state.name), icon: EmdIcons.check2, tone: Tone.act)],
      RefillState.asked when !r.fits => [
        EmdButton(w.pharmacyAskDoctor, wide: true, onPressed: busy ? null : () => _askDoctor(r)),
      ],
      RefillState.asked when there < r.asks => [
        EmdStateLine(w.pharmacyHave(there), icon: EmdIcons.exclamationTriangle, tone: Tone.warn),
      ],
      RefillState.asked => [
        for (final MapEntry(key: batch, value: n) in from.entries)
          Words.small(w.pharmacyTakeFrom(n, batch), center: true),
        const Gap(),
        EmdButton(w.pharmacyPacked, wide: true, onPressed: busy ? null : () => _pack(r)),
      ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, stock = ref.watch(stockProvider).value ?? const <StockItem>[];
    ref.watch(counterProvider);
    return CarePage(
      w.pharmacyRefills,
      root: true,
      value: ref.watch(refillsProvider),
      retry: () => ref.invalidate(refillsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoRefills, obj: Obj.pillbottle)]),
          ];
        }
        final now =
            all.where((r) => r.id == _picked).firstOrNull ??
            all.firstWhere((r) => r.state == RefillState.asked, orElse: () => all.first);
        return [
          Pane([
            EmdSlab.pad(
              children: [
                EmdRow(now.name, lead: PatientFace(now.name), sub: now.medicine),
                const Gap(),
                EmdDayBar([
                  for (var i = 0; i < now.allowed; i += 30)
                    i < now.given
                        ? BarPart.done
                        : i < now.given + now.asks
                        ? BarPart.now
                        : BarPart.open,
                  if (!now.fits) BarPart.bad,
                ], label: w.pharmacyRefillSay(now.given, now.asks, now.allowed)),
                const Gap(),
                EmdFacts([
                  ('${now.given}', w.pharmacyGivenWord),
                  ('${now.asks}', w.pharmacyAsks),
                  ('${now.allowed}', w.pharmacyAllowed),
                ]),
                const Gap(),
                Words(
                  now.fits ? w.pharmacyFits(now.until) : w.pharmacyUsedUp,
                  center: true,
                  tone: now.fits ? Tone.muted : Tone.warn,
                ),
                const Gap(),
                ..._next(now, stock.where((s) => s.name == now.medicine).firstOrNull),
              ],
            ),
          ], flex: 3),
          Pane([
            if (all.length > 1) ...[
              EmdSection(w.pharmacyThen, first: context.wide),
              EmdSlab(
                children: [
                  for (final r in all)
                    if (r != now)
                      EmdRow(
                        r.name,
                        lead: PatientFace(r.name),
                        sub: r.state == RefillState.asked ? r.medicine : w.pharmacyRefillState(r.state.name),
                        subTone: r.state == RefillState.asked ? Tone.muted : Tone.act,
                        onPressed: () => setState(() => _picked = r.id),
                      ),
                ],
              ),
            ],
          ], flex: 2),
        ];
      },
    );
  }
}
