import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/rupees.dart';
import 'area_controller.dart';

/// How far, when and for how much. Every change counts at once. A pause stops new requests, the visits of today stay.
class HvAreaScreen extends ConsumerWidget {
  const HvAreaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, a = ref.watch(homeAreaProvider), set = ref.read(homeAreaProvider.notifier).set;
    return EmdPage(
      head: EmdHead(w.visitsArea, leading: const BackKey()),
      children: [
        EmdSlab(
          children: [
            EmdRow(
              w.visitsTaking,
              obj: Obj.home,
              end: EmdSwitch(
                label: w.visitsTaking,
                on: a.taking,
                onChanged: (on) => set(a.copyWith(taking: on)),
              ),
            ),
          ],
        ),
        const Gap.slab(),
        EmdBig('${a.km}', unit: w.visitsKmAround, center: true),
        const Gap(),
        EmdSlider(
          value: a.km.toDouble(),
          min: 1,
          max: 15,
          steps: 14,
          label: w.visitsHowFar,
          say: (km) => w.visitsKm('${km.round()}'),
          onChanged: (km) => set(a.copyWith(km: km.round())),
        ),
        const Gap.slab(),
        EmdPills<int>(
          label: w.visitsDays,
          options: [for (var d = 1; d <= 7; d++) (d, w.visitsWeekday('d$d'))],
          chosen: a.days,
          onChanged: (d) => set(
            a.copyWith(
              days: a.days.contains(d)
                  ? {
                      for (final x in a.days)
                        if (x != d) x,
                    }
                  : {...a.days, d},
            ),
          ),
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.visitsHours,
              sub: w.visitsFromTo(context.say.clock(a.from), context.say.clock(a.to)),
              onPressed: () => _hours(context, a, set),
            ),
            EmdRow(
              w.visitsFeeEach,
              end: EmdStepper(
                value: a.fee,
                min: 100,
                max: 5000,
                step: 50,
                words: context.say.rupees(a.fee),
                less: w.visitsFeeLess,
                more: w.visitsFeeMore,
                onChanged: (fee) => set(a.copyWith(fee: fee.toInt())),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _hours(BuildContext context, HomeArea a, ValueChanged<HomeArea> set) async {
    final w = context.words;
    final from = await context.askTime(w.visitsFirst, start: a.from, step: 15);
    if (from == null || !context.mounted) return;
    final to = await context.askTime(w.visitsLastAt, start: a.to, step: 15);
    if (to == null || !context.mounted) return;
    if (to <= from) return context.toast(w.visitsHoursWrong);
    set(a.copyWith(from: from, to: to));
  }
}
