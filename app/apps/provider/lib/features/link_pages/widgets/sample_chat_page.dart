import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../sample_talk.dart';
import 'chat_page.dart';

/// What a patient sees in the app, to try out. It says that it is a sample, and that nothing is sent.
class SampleChatPage extends ConsumerWidget {
  const SampleChatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, talk = ref.watch(sampleTalkProvider);
    final chat = ref.watch(sampleChatProvider).value;
    return ChatPage(
      title: chat?.clinicName ?? w.linkPagesChat,
      sub: w.linkPagesSample,
      onCall: chat == null ? null : () => context.toast(w.linkPagesNobodyCalled, kind: ToastKind.news),
      lines: talk.value?.length ?? 0,
      onSend: talk.hasValue
          ? (text) async {
              ref.read(sampleTalkProvider.notifier).write(text);
              return true;
            }
          : null,
      children: [
        AsyncView(
          talk,
          onRetry: () => ref.invalidate(sampleChatProvider),
          builder: (context, messages) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: EmdSpace.gap,
            children: [
              EmdWhen(w.linkPagesNothingSent),
              EmdWhen(w.linkPagesDayAfter(3)),
              for (final m in messages) ..._message(context, ref, m),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _message(BuildContext context, WidgetRef ref, SampleChatMessage m) {
    final w = context.words, at = context.say.time(m.sentAt);
    return [
      EmdBubble(
        m.text,
        mine: m.sender == ClinicMessageSender.patient,
        note: m.sender == ClinicMessageSender.doctor ? w.linkPagesFromDoctor(at) : at,
      ),
      if (m.choices case final choices?)
        EmdSlab(
          label: w.linkPagesAnswers,
          children: [
            for (final c in choices)
              EmdRow(c.label, acts: true, onPressed: () => ref.read(sampleTalkProvider.notifier).answer(m, c)),
          ],
        ),
    ];
  }
}
