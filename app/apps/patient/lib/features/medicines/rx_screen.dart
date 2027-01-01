import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/allergy.dart';
import '../../shared/medicine_words.dart';
import '../../shared/order_state.dart';
import '../../shared/today_ring.dart';
import 'medicine_texts.dart';
import 'medicines_controller.dart';
import 'widgets/past_sheet.dart';

/// What do I take, and is anything running out? The ring of each medicine has a piece for each dose today, as on Home. First stand the ones
/// that run low, and the words say how much is left.
class RxScreen extends ConsumerWidget {
  const RxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, shelf = ref.watch(shelfProvider), coming = ref.watch(comingProvider);
    return EmdPage(
      head: EmdHead(
        w.medicinesTitle,
        leading: const BackKey(),
        trailing: [
          EmdKey(EmdIcons.alarm, label: w.medicinesReminders, onPressed: () => context.open('reminders')),
          EmdKey(EmdIcons.plusLg, label: w.medicinesAdd, onPressed: () => context.open('rxNew')),
        ],
      ),
      foot: shelf.hasValue ? _foot(context, shelf.requireValue.low.where((m) => !coming.contains(m.id)).length) : null,
      children: [AsyncView(shelf, onRetry: () => ref.invalidate(medicinesProvider), builder: (_, s) => _ShelfView(s))],
    );
  }

  Widget _foot(BuildContext context, int low) {
    final w = context.words;
    void pharmacy() => context.open('pharmacy');
    if (low == 0) {
      return EmdFoot(
        children: [EmdButton.secondary(w.medicinesPharmacy, icon: EmdIcons.shop, onPressed: pharmacy)],
      );
    }
    return EmdFoot(
      children: [
        EmdButtons([
          EmdButton(w.medicinesRefill, label: w.medicinesOrder(low), onPressed: () => context.open('refillCart')),
          EmdKey(EmdIcons.shop, label: w.medicinesPharmacy, onPressed: pharmacy),
        ]),
      ],
    );
  }
}

class _ShelfView extends ConsumerWidget {
  const _ShelfView(this.shelf);
  final Shelf shelf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, stocks = ref.watch(stockProvider), coming = ref.watch(comingProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.medicinesNow,
          first: true,
          action: w.medicinesPast,
          say: w.medicinesPastTitle,
          onAction: () => context.sheet<void>((_) => const PastSheet()),
        ),
        if (shelf.now.isEmpty)
          EmdEmpty(w.medicinesNone, obj: Obj.pillbottle, action: w.medicinesAdd, onAction: () => context.open('rxNew'))
        else ...[
          EmdRings([
            for (final m in shelf.now)
              _ring(
                context,
                m,
                stocks[m.id] ?? unknownStock,
                today: ref.watch(todayRingProvider(m.id)),
                allergy: ref.watch(clashesWithProvider(m)).isNotEmpty,
                onWay: coming.contains(m.id),
              ),
          ]),
          const _Week(),
        ],
      ],
    );
  }

  /// An allergy goes before running low.
  RingItem _ring(
    BuildContext context,
    Medicine m,
    Stock stock, {
    required RingPieces? today,
    required bool onWay,
    required bool allergy,
  }) {
    final w = context.words, name = [m.name, ?m.strength].join(' '), often = context.howOften(m.schedule);
    final parts = today?.parts ?? const [], taken = parts.where((p) => p == RingPart.done).length;
    final short = runsLow(m, stock),
        low = !short ? null : (onWay ? w.medicinesOnWay : context.leftShort(m, stock.left));
    return RingItem(
      m.name,
      obj: m.obj,
      under: m.strength,
      sub: allergy ? w.medicinesAllergy : low,
      fill: today,
      subTone: allergy ? Tone.bad : Tone.warn,
      say: [
        name,
        if (allergy) w.medicinesAllergy,
        often,
        if (parts.isNotEmpty) w.dosesTakenOf(taken, parts.length),
        if (short) onWay ? w.medicinesOnWay : w.medicinesLow,
        context.leftLong(m, stock.left),
      ].join(', '),
      onPressed: () => context.open('rxDetail', {'id': m.id}),
    );
  }
}

/// How much of the plan was taken on each of the last seven full days. Not there before a first dose was due.
class _Week extends ConsumerWidget {
  const _Week();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, week = ref.watch(weekProvider), planned = week.fold(0, (sum, d) => sum + d.planned);
    if (planned == 0) return const SizedBox();
    String percent(num share) => '${(share * 100).round()}%';
    final taken = week.fold(0, (sum, d) => sum + d.taken);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.medicinesWeek((100 * taken / planned).round())),
        EmdBeads(
          [for (final d in week) d.share],
          words: [for (final d in week) context.dayLetter(d.day.weekday)],
          label: w.medicinesSayWeek(
            [
              for (final d in week)
                if (d.share case final share?) '${context.dayName(d.day.weekday)} ${percent(share)}',
            ].join(', '),
          ),
        ),
      ],
    );
  }
}
