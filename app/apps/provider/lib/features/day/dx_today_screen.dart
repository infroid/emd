import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/open_replies.dart';
import '../../shared/patient_words.dart';
import 'widgets/next_patient.dart';
import 'widgets/queue_sheets.dart';
import 'widgets/reply_words.dart';

/// Who is next?
class DxTodayScreen extends ConsumerWidget {
  const DxTodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, today = ref.watch(clinicDayProvider), day = today.value;
    ref.listen(followUpsProvider, (_, now) {
      if (now.hasValue) ref.read(openRepliesProvider.notifier).count(now.requireValue);
    });
    return EmdPage(
      head: EmdBigHead(
        day == null ? w.today : shortName(day.doctor.name),
        over: day == null ? null : _over(context, day),
        trailing: day == null
            ? const SizedBox()
            : EmdKey(EmdIcons.personPlus, label: w.dayAddWalkIn, onPressed: () => addWalkIn(context)),
      ),
      children: [
        AsyncView(
          today,
          onRetry: () => ref.invalidate(clinicDayProvider),
          builder: (context, day) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (day.queue.isEmpty)
                EmdEmpty(w.dayNobody, obj: Obj.calendar, action: w.dayAddWalkIn, onAction: () => addWalkIn(context))
              else
                NextPatient(day),
              const Gap.group(),
              const _Replies(),
              if (day.queue.length > 1) ...[
                EmdSection(w.dayAfterThat),
                EmdSlab(children: [for (final p in day.queue.skip(1)) QueuedRow(p)]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _over(BuildContext context, ClinicDay day) => context.words.dayOver(
    context.say.date(day.date, weekday: true),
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
