import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/open_replies.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import 'widgets/blocked_times.dart';
import 'widgets/cannot_wait.dart';
import 'widgets/next_patient.dart';
import 'widgets/queue_sheets.dart';
import 'widgets/reply_words.dart';
import 'widgets/seen_today.dart';

/// Who is next?
class DxTodayScreen extends ConsumerWidget {
  const DxTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, today = ref.watch(clinicDayProvider), day = today.value;
    ref.listen(followUpsProvider, (_, now) {
      if (now.hasValue) ref.read(openRepliesProvider.notifier).count(now.requireValue);
    });
    return CarePage(
      day == null ? w.today : shortName(day.doctor.name),
      root: true,
      sub: day == null ? null : _over(context, day),
      value: today,
      retry: () => ref.invalidate(clinicDayProvider),
      acts: [Act(w.dayAddWalkIn, EmdIcons.personPlus, () => addWalkIn(context))],
      panes: (context, day) => [
        Pane([
          const CannotWait(),
          if (day.queue.isEmpty)
            EmdEmpty(w.dayNobody, obj: Obj.calendar, action: w.dayAddWalkIn, onAction: () => addWalkIn(context))
          else
            NextPatient(day),
        ]),
        Pane([
          const _Replies(),
          const BlockedTimes(),
          if (day.queue.length > 1) ...[
            EmdSection(w.dayAfterThat),
            EmdSlab(children: [for (final p in day.queue.skip(1)) QueuedRow(p)]),
          ],
          const SeenToday(),
        ]),
      ],
    );
  }

  /// In a hospital it says that these are the ones who come by the day: the beds are on the round.
  String _over(BuildContext context, ClinicDay day) => context.words.dayOver(
    RoleScope.of(context) == StaffRole.consultant
        ? context.words.dayOutpatients
        : context.say.date(day.date, weekday: true),
    day.seen,
    day.queue.skip(1).where((p) => p.here).length,
  );
}

/// The replies that wait for the doctor. When they cannot be loaded the queue still stands, and the page says that they are missing.
class _Replies extends ConsumerWidget {
  const _Replies();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(followUpsProvider), open = all.value?.open ?? const [];
    if (all.hasError && !all.hasValue) {
      return EmdStateLine(
        w.dayRepliesMissing,
        icon: EmdIcons.exclamationTriangle,
        tone: Tone.warn,
        action: w.tryAgain,
        onAction: () => ref.invalidate(followUpsProvider),
      );
    }
    if (open.isEmpty) return const SizedBox();
    final red = open.where((r) => r.isRed),
        symptoms = context.symptomsOf((red.isEmpty ? open : red).expand((r) => r.symptoms));
    return EmdSlab(
      children: [
        EmdRow(
          w.dayRepliesNeedYou(open.length),
          lead: EmdFaces([
            for (final r in open.take(3)) (initials: initialsOf(r.name), pic: pictureOf(r.name)),
          ], label: open.map((r) => r.name).join(', ')),
          sub: red.isEmpty ? symptoms : (symptoms == null ? w.dayRedFlag : w.dayRedFlagWith(symptoms.toLowerCase())),
          subTone: red.isEmpty ? Tone.warn : Tone.bad,
          onPressed: () => context.start('dxInbox'),
        ),
      ],
    );
  }
}
