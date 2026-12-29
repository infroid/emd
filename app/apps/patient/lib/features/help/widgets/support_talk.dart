import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/older.dart';
import '../../../shared/pick_file.dart';
import '../help_controller.dart';

/// Everything that was written, oldest first, and topics to begin with on a new day.
class SupportTalk extends ConsumerWidget {
  const SupportTalk(this.messages, {super.key, required this.chat});
  final Paged<SupportMessage> messages;
  final ChatAbout chat;

  /// What people write about most. The other topics come along from the screens they belong to.
  static const _toStart = [
    SupportTopic.sos,
    SupportTopic.records,
    SupportTopic.visit,
    SupportTopic.payment,
    SupportTopic.other,
  ];

  Future<void> _start(BuildContext context, WidgetRef ref, SupportTopic topic) async {
    try {
      await ref.read(supportDraft(chat).notifier).send(topic: topic);
    } on Failure catch (e) {
      if (context.mounted) context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, draft = ref.watch(supportDraft(chat)), today = ref.watch(nowProvider).indiaDay;
    final first = ref.watch(personProvider).value?.name.split(' ').first, old = messages.items.reversed.toList();
    final silent = !old.any((m) => m.sender == SupportSender.me && m.sentAt.indiaDay == today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.s,
      children: [
        if (messages.next == null)
          EmdBubble(first == null ? w.helpHelloAny : w.helpHello(first), say: w.helpCare)
        else
          Older(() => ref.read(supportMessagesProvider.notifier).more()),
        for (final (i, m) in old.indexed) ...[
          if (i == 0 || old[i - 1].sentAt.indiaDay != m.sentAt.indiaDay) EmdWhen(context.say.day(m.sentAt)),
          _Message(m),
        ],
        if (chat.topic case final topic? when !draft.told)
          EmdWhen(w.helpAbout(topic.name))
        else if (silent) ...[
          const Gap(),
          EmdPills<SupportTopic>(
            label: w.helpTopics,
            options: [for (final t in _toStart) (t, w.helpTopic(t.name))],
            chosen: null,
            onChanged: (topic) => draft.busy ? null : _start(context, ref, topic),
          ),
        ],
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);
  final SupportMessage message;

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = message, mine = m.sender == SupportSender.me, time = context.say.time(m.sentAt);
    return EmdBubble(
      m.text ?? (m.topic == null ? '' : w.helpTopic(m.topic!.name)),
      mine: mine,
      say: mine ? w.helpYou : w.helpCare,
      note: m.sender == SupportSender.automatic ? w.helpAutomatic(time) : time,
      children: [if (m.file case final file?) SentFile(file)],
    );
  }
}
