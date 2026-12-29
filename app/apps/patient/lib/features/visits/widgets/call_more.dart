import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../call_controller.dart';

/// Captions, their translation, and the chat with the doctor. The call goes on behind it.
class CallMore extends ConsumerWidget {
  const CallMore(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = videoCallProvider(visit.id), call = ref.watch(provider), at = visit.startsAt;
    final keeper = ref.read(provider.notifier), languages = call.info?.captionLanguages ?? const [];
    return EmdSheet(
      title: visit.doctor.name,
      sub: [w.speciality(visit.doctor.speciality), if (at != null) context.say.dayTime(at)].join(', '),
      foot: [EmdButton.quiet(FrameWords.of(context).close, onPressed: context.closeSheet<void>)],
      children: [
        if (languages.isNotEmpty)
          EmdRow(
            w.visitsCaptions,
            icon: EmdIcons.badgeCc,
            end: EmdSwitch(
              on: call.captions,
              label: w.visitsCaptions,
              onChanged: (on) => keeper.captions(on: on),
            ),
          ),
        if (languages.length > 1)
          EmdRow(
            w.visitsTranslate,
            icon: EmdIcons.translate,
            sub: w.visitsHindiEnglish,
            end: EmdSwitch(
              on: call.both,
              label: w.visitsTranslate,
              onChanged: (on) => keeper.translate(on: on),
            ),
          ),
        EmdRow(
          w.visitsChat,
          icon: EmdIcons.chatDots,
          onPressed: () {
            context.closeSheet<void>();
            context.open('chat', {'id': visit.doctor.id});
          },
        ),
      ],
    );
  }
}
