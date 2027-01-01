import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../../../shared/today_ring.dart';
import '../medicine_texts.dart';
import 'count_sheet.dart';

/// The doses of today, a piece of the ring for each, as on Home. Under it how many are left at home, to correct with a tap. A medicine
/// without fixed times only shows itself, and so does a finished one.
class MedicineHero extends ConsumerWidget {
  const MedicineHero(this.medicine, {super.key});
  final Medicine medicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, m = medicine;
    if (m.status != MedicineStatus.active) return EmdMoment(w.medicinesFinished, obj: m.obj, small: true);
    final stock = ref.watch(stockProvider)[m.id] ?? unknownStock, left = stock.left, pack = m.pack?.amount;
    final today = ref.watch(todayRingProvider(m.id))?.parts, note = _note(context, stock);
    // after a new pack there can be more than one pack holds
    final count = left != null && left > 0 && pack != null && left <= pack
        ? w.medicinesSayOf(context.countShort(m, left), context.counted(m, pack))
        : context.leftLong(m, left);
    return Column(
      children: [
        if (today == null) EmdDish(size: 168, child: EmdObject(m.obj, size: 104)) else _today(context, ref, today),
        EmdUnder(count, onPressed: () => correctCount(context, ref, m)),
        if (note case (final words, final tone)) Words(words, tone: tone, strong: true, center: true),
      ],
    );
  }

  Widget _today(BuildContext context, WidgetRef ref, List<RingPart> parts) {
    final w = context.words, all = ref.watch(doseDayProvider).requireValue.takenOn(medicine.id);
    final taken = parts.where((p) => p == RingPart.done).length, more = all > taken;
    return EmdDial.parts(
      parts,
      size: 204,
      label: more ? w.medicinesTakenMore(all, parts.length) : w.dosesTakenOf(taken, parts.length),
      children: [
        EmdObject(medicine.obj, size: 56),
        if (more) ...[
          DiscTitle(w.medicinesTakenMany(all)),
          DiscSmall(w.medicinesPlanned(parts.length), tone: all > parts.length ? Tone.warn : Tone.muted),
        ] else ...[
          DiscTitle(w.medicinesTakenOf(taken, parts.length)),
          DiscSmall(w.medicinesTakenToday),
        ],
      ],
    );
  }

  /// One line, and only when there is something to do or to know.
  (String, Tone)? _note(BuildContext context, Stock stock) {
    final w = context.words, first = medicine.startsOn, days = medicine.courseDays, today = context.say.now.indiaDay;
    if (stock.left == 0) return (w.medicinesLow, Tone.bad);
    if (first != null && today < first) return (w.medicinesCourseLater(context.say.onDay(first)), Tone.plain);
    if (!onCourse(medicine, today)) return (w.medicinesCourseOver(context.say.onDay(first!.add(days! - 1))), Tone.warn);
    return runsLow(medicine, stock) ? (w.medicinesLow, Tone.warn) : null;
  }
}

/// How much is due and when: under the four parts of the day, or in one sentence. An amount that was not recorded is never guessed.
class DoseTimes extends StatelessWidget {
  const DoseTimes(this.medicine, {super.key});
  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = medicine, dose = context.doseOf(m), often = context.howOften(m.schedule);
    final times = m.schedule?.times ?? const <MedicineTime>[], route = m.side == null ? null : context.routeOf(m);
    if (times.isEmpty) {
      return Column(
        children: [
          const Gap.group(),
          Words.title('${dose ?? w.medicinesNoAmount}, ${often.toLowerCase()}', center: true),
          if (route != null) Words(route, tone: Tone.muted, center: true),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dose == null) const Gap.group() else EmdSection(w.medicinesADay(m.amountPerDose!.unit.name)),
        EmdDoseDay(
          _amounts(context, times),
          label: [often, if (dose == null) w.medicinesNoAmount else w.medicinesEachTime(dose), ?route].join(', '),
          names: {for (final part in DayPart.values) part: w.dayPart(part.name)},
        ),
        if (dose == null) ...[const Gap.s(), Words.small(w.medicinesNoAmount, tone: Tone.warn, center: true)],
        if (route != null) ...[const Gap.s(), Words.small(route, center: true)],
      ],
    );
  }

  /// What is due in each part of the day. Two doses in the same one count together.
  Map<DayPart, String> _amounts(BuildContext context, List<MedicineTime> times) {
    final each = medicine.amountPerDose?.amount, sums = <DayPart, num>{};
    for (final t in times) {
      sums.update(DayPart.of(minutesOf(t.at)), (sum) => sum + (each ?? 0), ifAbsent: () => each ?? 0);
    }
    return sums.map((part, sum) => MapEntry(part, each == null ? '?' : context.say.number(sum, decimals: 2)));
  }
}
