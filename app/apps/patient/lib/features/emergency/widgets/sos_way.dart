import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Where an SOS would go, before it is sent: to a control room. Never an ambulance at the end, because an answer does not send one.
class SosWay extends ConsumerWidget {
  const SosWay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, name = ref.watch(personProvider).value?.name ?? '';
    return EmdWay(
      at: 0,
      ride: Obj.sos,
      from: WayEnd(
        w.emergencyYou,
        initials: initialsOf(name),
        pic: pictureOf(name),
        icon: name.isEmpty ? EmdIcons.person : null,
      ),
      to: WayEnd(w.emergencyService, pic: Obj.headset),
      label: w.emergencySayNothingSent,
    );
  }
}
