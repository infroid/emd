import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'booking.dart';
import 'patient_language.dart';
import 'widgets/booked_page.dart';
import 'widgets/who_sheet.dart';

/// The booking page of the clinic on the website. Its link, or the code at the desk, opens it: no account and nothing to install.
class PxBookScreen extends ConsumerWidget {
  const PxBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:time, :booked) = ref.watch(bookingProvider);
    final loaded = ref.watch(bookingPageProvider);
    return PatientPage((context, languageKey) {
      final w = context.words;
      if (booked != null) return BookedPage(booked);
      return EmdPage(
        head: EmdHead(
          w.linkPagesBook,
          leading: Navigator.canPop(context) ? const BackKey() : null,
          trailing: [languageKey],
        ),
        foot: EmdFoot(
          note: w.linkPagesEmergency,
          children: [
            EmdButton(
              time == null ? w.linkPagesPickTime : w.linkPagesNextStep,
              onPressed: time == null ? null : () => context.sheet<void>((_) => WhoSheet(time)),
            ),
          ],
        ),
        children: [
          AsyncView(
            loaded,
            onRetry: () => ref.invalidate(bookingPageProvider),
            builder: (context, page) => _Times(page),
          ),
        ],
      );
    });
  }
}

class _Times extends ConsumerWidget {
  const _Times(this.page);
  final BookingPage page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, doctor = page.doctor, chosen = ref.watch(bookingProvider).time;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdWho(
          initials: initialsOf(doctor.name),
          name: doctor.name,
          pic: pictureOf(doctor.name),
          sub: '${doctor.hospital}, ${context.say.money(page.feePaise)}',
        ),
        if (page.freeTimes.isEmpty)
          EmdEmpty(w.linkPagesNoTimes, obj: Obj.calendar, words: w.linkPagesNoTimesNote)
        else ...[
          EmdSection(w.linkPagesFreeTimes),
          EmdSlab(
            choice: true,
            label: w.linkPagesFreeTimes,
            children: [
              for (final t in page.freeTimes)
                EmdRow(
                  '${context.say.longDay(t).split(',').first}, ${context.say.time(t)}',
                  lead: EmdLeaf(day: '${t.indiaDay.day}', month: context.say.month(t.indiaDay.month)),
                  picked: t == chosen,
                  onPressed: () => ref.read(bookingProvider.notifier).choose(t),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
