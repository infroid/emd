import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// How far an SOS got, from the person to a control room. Never an ambulance at the end: an answer does not send one.
class SosWay extends ConsumerWidget {
  const SosWay({
    super.key,
    required this.at,
    required this.label,
    this.ride,
    this.service,
    this.told,
    this.tone = RingPart.done,
  });
  final double at;
  final String label;
  final Obj? ride;

  /// The one that answered.
  final String? service;

  /// How it stands there: "Not confirmed".
  final String? told;
  final RingPart tone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, name = ref.watch(personProvider).value?.name ?? '';
    return EmdWay(
      at: at,
      ride: ride,
      tone: tone,
      from: WayEnd(
        w.emergencyYou,
        initials: initialsOf(name),
        pic: pictureOf(name),
        icon: name.isEmpty ? EmdIcons.person : null,
      ),
      to: WayEnd(
        service ?? w.emergencyService,
        pic: Obj.headset,
        sub: told,
        tone: tone == RingPart.late ? Tone.bad : Tone.warn,
      ),
      label: label,
    );
  }
}
