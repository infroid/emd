import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../sos_controller.dart';
import '../sos_run.dart';
import 'sos_words.dart';

/// Where the SOS stands, in one dial and two sentences. The right half of the ring is "sent", the left half is "answered".
class SosMoment extends ConsumerWidget {
  const SosMoment(this.now, {super.key});
  final SosNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, phase = now.phase;
    final back = phase == SosPhase.offline && (ref.watch(onlineProvider(now.run.tries)).value ?? false);
    final said = context.textOf(now, backOnline: back), dial = _dial(context, ref);
    if (!context.tight) return EmdMoment(w.emergencyPhase(phase.name), words: said, hero: dial);
    return Column(
      spacing: EmdSpace.gap,
      children: [Words.page(w.emergencyPhase(phase.name), center: true), Words(said, center: true), dial],
    );
  }

  Widget _dial(BuildContext context, WidgetRef ref) {
    final low = MediaQuery.sizeOf(context).height < 700, wide = now.crew?.estimateMinutes != null;
    return EmdDial.parts(
      switch (now.phase) {
        SosPhase.sending => const [RingPart.todo, RingPart.todo],
        SosPhase.waiting => const [RingPart.done, RingPart.todo],
        SosPhase.answered => const [RingPart.done, RingPart.done],
        SosPhase.notSent || SosPhase.offline => const [RingPart.late, RingPart.todo],
        SosPhase.unsure => const [RingPart.watch, RingPart.todo],
        SosPhase.over => const [RingPart.todo, RingPart.todo],
      },
      size: low ? 132 : (wide ? 176 : 160),
      label: _label(context),
      children: _face(context, ref),
    );
  }

  String _label(BuildContext context) => switch ((now.phase, now.crew?.estimateMinutes)) {
    (SosPhase.waiting, _) => context.words.emergencySayWaiting,
    (_, final minutes?) => context.words.emergencySayMinutes(minutes),
    (final phase, _) => context.words.emergencyPhase(phase.name),
  };

  List<Widget> _face(BuildContext context, WidgetRef ref) {
    final w = context.words, minutes = now.crew?.estimateMinutes;
    if (minutes != null) return [DiscNumber('$minutes'), DiscSmall(w.emergencyTheySay)];
    if (now.phase == SosPhase.waiting) {
      final waited = ref.watch(secondProvider).difference(now.run.triedAt);
      return [DiscTitle(_clock(waited)), DiscSmall(w.emergencyWaiting)];
    }
    return [
      Ic(switch (now.phase) {
        SosPhase.offline => EmdIcons.wifiOff,
        SosPhase.notSent || SosPhase.over => EmdIcons.xLg,
        SosPhase.answered => EmdIcons.checkLg,
        SosPhase.unsure => EmdIcons.exclamationTriangle,
        SosPhase.sending || SosPhase.waiting => EmdIcons.broadcast,
      }, size: 44),
    ];
  }

  /// 0:07, 12:30
  static String _clock(Duration d) => '${d.inMinutes}:${'${d.inSeconds % 60}'.padLeft(2, '0')}';
}
