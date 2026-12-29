import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/queue.dart';
import 'patient_language.dart';

/// The live wait behind the code on a token, without the app. Numbers only: whoever finds the paper learns nothing about anybody.
class PxQueueScreen extends ConsumerWidget {
  const PxQueueScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final desk = ref.watch(deskProvider);
    return PatientPage((context, languageKey) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(sampleClinic.name, trailing: [languageKey]),
        children: [
          AsyncView(
            desk,
            onRetry: () => ref.invalidate(deskProvider),
            builder: (context, day) {
              final token = day.tokens.where((t) => t.id == id).firstOrNull;
              return token == null
                  ? EmdEmpty(w.linkPagesOldToken, obj: Obj.ticket, words: w.linkPagesOldTokenNote)
                  : _Wait(day, token);
            },
          ),
        ],
      );
    });
  }
}

class _Wait extends ConsumerWidget {
  const _Wait(this.day, this.token);
  final DeskDay day;
  final Token token;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, t = token, d = day.doctors.firstWhere((d) => d.id == t.line);
    final before = day.of(d).takeWhile((o) => o.id != t.id).where((o) => o.here).length;
    final waits = t.state == TokenState.waiting || t.state == TokenState.booked;
    final now = switch (t.state) {
      TokenState.inside || TokenState.called => w.linkPagesYourTurn(d.room),
      TokenState.late => w.linkPagesWasCalled,
      TokenState.done => w.linkPagesOver,
      _ => w.linkPagesAboutMinutes((before + 1) * d.minutes + d.lateBy),
    };
    final phone = ref.read(phoneToolsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: EmdDial.plain(
            size: 248,
            label: '${w.linkPagesYouAre} ${t.id}. $now',
            children: [
              DiscSmall(w.linkPagesYouAre),
              DiscNumber(t.id),
              DiscSmall(now, tone: Tone.act),
            ],
          ),
        ),
        if (waits) ...[
          const Gap(),
          EmdFacts([
            if (day.inside(d) case final inside?) (inside.id, w.linkPagesInside),
            ('$before', w.linkPagesBefore),
            ('${d.room}', w.linkPagesRoom),
          ]),
          if (d.lateBy > 0) ...[
            const Gap.slab(),
            EmdNote(w.linkPagesLate(d.lateBy), icon: EmdIcons.clock, tone: Tone.warn),
          ],
        ],
        const Gap.slab(),
        EmdKeys.big(columns: 2, [
          KeyItem(w.linkPagesCallClinic, obj: Obj.phone, onPressed: () => phone.call(sampleClinic.phone)),
          KeyItem(w.linkPagesWayThere, obj: Obj.pin, onPressed: () => phone.showOnMap(sampleClinic.address)),
        ]),
        const Gap(),
        Words.small(w.linkPagesNoName, center: true),
      ],
    );
  }
}
