import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'setup_controller.dart';
import 'widgets/step_page.dart';

/// When is the clinic open, and how long is a visit? The free times on the booking page come from here.
class SuHoursScreen extends StatelessWidget {
  const SuHoursScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return StepPage(
      SetupStep.hours,
      title: w.setupStep('hours'),
      ready: (d) => d.days.isNotEmpty && d.places > 0,
      save: (saved, d) => saved.copyWith(
        days: d.days,
        morning: () => d.morning,
        evening: () => d.evening,
        minutes: d.minutes,
        walkIns: d.walkIns,
      ),
      children: (context, now, set) => [
        EmdBig('${now.places}', unit: w.setupPlaces, center: true),
        const Gap(),
        EmdDayBar(_day(now), label: w.setupPlacesSay(now.places)),
        const Gap.slab(),
        EmdPills<int>(
          label: w.setupDays,
          options: [for (var d = 1; d <= 7; d++) (d, w.setupWeekday('d$d'))],
          chosen: now.days,
          onChanged: (d) => set(
            now.copyWith(
              days: now.days.contains(d)
                  ? {
                      for (final x in now.days)
                        if (x != d) x,
                    }
                  : {...now.days, d},
            ),
          ),
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            _opening(context, w.setupMorning, Obj.sunrise, now.morning, const (
              from: 570,
              to: 780,
            ), (o) => set(now.copyWith(morning: () => o))),
            _opening(context, w.setupEvening, Obj.sunset, now.evening, const (
              from: 1020,
              to: 1200,
            ), (o) => set(now.copyWith(evening: () => o))),
          ],
        ),
        EmdSection(w.setupVisitLength),
        EmdSeg(
          label: w.setupVisitLength,
          options: [
            for (final m in const [10, 15, 20, 30]) (m, w.setupMinutes(m)),
          ],
          chosen: now.minutes,
          onChanged: (m) => set(now.copyWith(minutes: m)),
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.setupWalkIns,
              icon: EmdIcons.personWalking,
              sub: w.setupWalkInsWhat,
              end: EmdSwitch(
                label: w.setupWalkIns,
                on: now.walkIns,
                onChanged: (on) => set(now.copyWith(walkIns: on)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// From 7 in the morning to 10 at night, a piece for each half hour.
  static List<BarPart> _day(ClinicSetup s) => [
    for (var at = 7 * 60; at < 22 * 60; at += 30)
      [s.morning, s.evening].any((o) => o != null && at >= o.from && at < o.to) ? BarPart.waiting : BarPart.open,
  ];

  Widget _opening(BuildContext context, String name, Obj obj, Opening? now, Opening usual, ValueChanged<Opening?> set) {
    final w = context.words;
    return EmdRow(
      name,
      obj: obj,
      sub: now == null ? w.setupClosed : w.setupFromTo(context.say.clock(now.from), context.say.clock(now.to)),
      onPressed: () async {
        final keep = await context.askOne(
          name,
          [true, false],
          say: (open) => open ? w.setupSetTimes : w.setupClosed,
          chosen: now != null,
        );
        if (keep == null || !context.mounted) return;
        if (!keep) return set(null);
        final from = await context.askTime(w.setupOpensAt, start: (now ?? usual).from, step: 15);
        if (from == null || !context.mounted) return;
        final to = await context.askTime(w.setupClosesAt, start: (now ?? usual).to, step: 15);
        if (to != null && to > from) set((from: from, to: to));
      },
    );
  }
}
