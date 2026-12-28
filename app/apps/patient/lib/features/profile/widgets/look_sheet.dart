import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// How the app looks on this phone: light, dark or as the phone is set, and a line around everything that can be pressed. Each change shows
/// at once behind the sheet.
class LookSheet extends ConsumerWidget {
  const LookSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, phone = ref.watch(phoneSettingsProvider), keep = ref.read(phoneSettingsProvider.notifier);
    return EmdSheet(
      title: w.profileLook,
      children: [
        EmdSeg(
          label: w.profileLook,
          options: [
            (LookChoice.system, w.profileLookPhone),
            (LookChoice.light, w.profileLookLight),
            (LookChoice.dark, w.profileLookDark),
          ],
          chosen: phone.look,
          onChanged: keep.setLook,
        ),
        const Gap(),
        EmdRow(
          w.profileClearEdges,
          sub: w.profileClearEdgesWhy,
          lead: const EmdAvatar('', icon: EmdIcons.sun),
          end: EmdSwitch(label: w.profileClearEdges, on: phone.clearEdges, onChanged: keep.setClearEdges),
        ),
      ],
    );
  }
}
