import 'dart:async';

import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/words.dart';
import '../../shared/may_notify.dart';
import '../../shared/measure_words.dart';
import 'reminders_controller.dart';
import 'widgets/quiet_sheet.dart';
import 'widgets/ring_sheet.dart';

/// Everything that rings on this phone, each with its switch. It all works without a connection.
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  Future<void> _test(BuildContext context, WidgetRef ref) async {
    final w = context.words, tools = ref.read(phoneToolsProvider);
    if (!await mayNotify(context, ref)) return;
    await tools.ring(w.remindersTestRings, after: const Duration(seconds: 10));
    if (context.mounted) context.toast(w.remindersTestSoon, icon: EmdIcons.bell);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, days = ref.watch(ringDaysProvider), quiet = ref.watch(quietHoursProvider);
    return EmdPage(
      head: EmdHead(
        w.remindersTitle,
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.plusLg, label: w.remindersAdd, onPressed: () => context.open('trackPlan'))],
      ),
      foot: EmdFoot(
        note: w.remindersOffline,
        children: [
          EmdButton.secondary(w.remindersTest, icon: EmdIcons.bell, onPressed: () => unawaited(_test(context, ref))),
        ],
      ),
      children: [
        for (final (i, group) in days.indexed) ...[
          EmdSection(_daysOf(context, group.days), first: i == 0),
          EmdSlab(children: [for (final ring in group.rings) _RingRow(ring, key: ValueKey(ring.first.id))]),
        ],
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.remindersQuiet,
              obj: Obj.moon,
              sub: quiet.on
                  ? w.remindersFromTo(context.say.clock(quiet.from), context.say.clock(quiet.to))
                  : w.remindersOff,
              onPressed: () => context.sheet<void>((_) => const QuietSheet()),
            ),
          ],
        ),
      ],
    );
  }

  /// "Every day", "Sundays", "Mon, Wed, Fri".
  String _daysOf(BuildContext context, Set<int> days) {
    String write(int day, String form) => DateFormat(form, context.say.locale).format(DateTime.utc(2024, 1, day));
    return switch (days.length) {
      7 => context.words.remindersEveryDay,
      1 => context.words.remindersEach(write(days.single, 'EEEE')),
      _ => [for (final day in days.toList()..sort()) write(day, 'EEE')].join(', '),
    };
  }
}

/// The name shows the page it leads to, the switch is beside it.
class _RingRow extends ConsumerWidget {
  const _RingRow(this.ring, {super.key});
  final Ring ring;

  Future<void> _turn(BuildContext context, WidgetRef ref, {required bool on}) async {
    if (on && !await mayNotify(context, ref)) return;
    ref.read(reminderKeeper).turn(ring, on: on);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = [
      for (final m in ref.watch(medicinesProvider).value ?? const <Medicine>[])
        if (ring.about.contains(m.id)) m.name,
    ];
    final alone = ring.kind == ReminderKind.medicine && ring.about.length == 1 ? names.firstOrNull : null;
    final name = alone ?? context.nameOfRing(ring), time = ring.times.map(context.say.clock).join(', ');
    return Row(
      spacing: EmdSpace.s,
      children: [
        Expanded(
          child: EmdRow(name, obj: ring.obj, sub: time, onPressed: () => context.sheet<void>((_) => RingSheet(ring))),
        ),
        EmdSwitch(
          on: ring.on,
          label: context.words.remindersSay(name, time),
          onChanged: (on) => unawaited(_turn(context, ref, on: on)),
        ),
      ],
    );
  }
}

extension RingWords on BuildContext {
  /// "Morning brief", "Fasting sugar", "2 medicines".
  String nameOfRing(Ring ring) {
    final w = words, about = ring.first.about, label = ring.first.label;
    return switch (ring.kind) {
      ReminderKind.brief => w.remindersBrief,
      ReminderKind.weekly => w.remindersWeek,
      ReminderKind.medicine => w.remindersMedicines(ring.about.length),
      ReminderKind.measure when about != null => nameOf(measureOf(about)),
      _ => label ?? w.remindersOwn,
    };
  }
}

extension RingPicture on Ring {
  Obj get obj => switch (kind) {
    ReminderKind.brief => Obj.sunrise,
    ReminderKind.weekly => Obj.calendar,
    ReminderKind.medicine => Obj.pillbottle,
    ReminderKind.measure when first.about != null => measureObj(measureOf(first.about!)),
    _ => Obj.bell,
  };
}
