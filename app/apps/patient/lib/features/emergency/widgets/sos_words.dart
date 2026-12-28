import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../sos_run.dart';
import 'sos_way.dart';

/// How an open SOS is said and drawn. Every sentence claims only what the service itself answered.
extension SosWords on BuildContext {
  /// A small phone with large letters. There, what is not confirmed and the way to 112 go first, before any picture.
  bool get tight => MediaQuery.sizeOf(this).height < 700 && MediaQuery.textScalerOf(this).scale(10) > 11;

  /// What to know and what to do now. Without a position it also says to tell 112 where one is, because nothing else does.
  String textOf(SosNow now, {required bool backOnline}) {
    final w = words, phase = now.phase, where = now.located ? 'known' : 'unknown';
    if (phase == SosPhase.over) return w.emergencyPhaseSub('over');
    if (phase == SosPhase.answered) {
      final said = now.crew == null ? w.emergencyPhaseSub('answered') : w.emergencyTheirEstimate;
      return now.located ? said : '$said ${w.emergencyTheyLackIt}';
    }
    if (backOnline) return '${w.emergencyBackOnline} ${w.emergencyTryOrCall(where)}';
    final said = w.emergencyPhaseSub(phase.name);
    return phase.failed ? '$said ${w.emergencyJustCall(where)}' : '$said ${w.emergencyDoNotWait(where)}';
  }

  SosWay wayOf(SosNow now) {
    final w = words, phase = now.phase, told = _toldOf(now);
    return SosWay(
      at: switch (phase) {
        SosPhase.waiting => .5,
        SosPhase.answered => 1,
        _ => .2,
      },
      tone: switch (phase) {
        SosPhase.answered => RingPart.done,
        SosPhase.notSent || SosPhase.offline => RingPart.late,
        _ => RingPart.watch,
      },
      service: now.answer?.service,
      told: told,
      label: [
        now.answer == null ? w.emergencySayWay(phase.name) : w.emergencySayHasIt(now.answer!.service),
        ?told,
      ].join('. '),
    );
  }

  String? _toldOf(SosNow now) => switch (now.phase) {
    SosPhase.answered => now.crew == null ? words.emergencyNoCrew : null,
    SosPhase.notSent || SosPhase.offline => words.emergencyNotReached,
    _ => words.emergencyNotConfirmed,
  };
}

/// Whether the contacts got a message. It counts only what is known to have arrived.
class ContactsTold extends ConsumerWidget {
  const ContactsTold(this.now, {super.key});
  final SosNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, told = now.request?.contacts, saved = ref.watch(contactsProvider).value;
    final names = told?.map((c) => c.name).toList() ?? saved?.map((c) => c.name).toList();
    if (names == null) return const Gap();
    void open() => context.open('contacts');
    if (names.isEmpty) return EmdUnder(w.emergencyNoContacts, tone: Tone.warn, onPressed: open);
    final reached = told?.where((c) => c.state == ContactNoticeState.delivered).length ?? 0;
    final words = reached == 0 ? w.emergencyNoMessage : w.emergencyReached(reached, names.length);
    return EmdUnder(
      words,
      tone: reached == names.length ? Tone.muted : Tone.warn,
      lead: EmdFaces([
        for (final n in names.take(3)) (initials: initialsOf(n), pic: pictureOf(n)),
      ], label: w.emergencySaved(names.length)),
      label: '${w.emergencyContacts}, ${w.emergencySaved(names.length)}. $words',
      onPressed: open,
    );
  }
}
