import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import 'chat_page.dart';

/// The chat with one patient as the clinic sees it. What the doctor writes goes out as it is typed.
class DoctorChatPage extends ConsumerStatefulWidget {
  const DoctorChatPage({super.key, required this.replyId});
  final String replyId;

  @override
  ConsumerState<DoctorChatPage> createState() => _DoctorChatPageState();
}

class _DoctorChatPageState extends ConsumerState<DoctorChatPage> with Busy {
  /// The same words sent again after a lost answer are one message.
  ({String text, String key})? _last;

  Future<bool> _write(String text) async {
    if (_last?.text != text) _last = (text: text, key: newKey());
    final sent = await attempt(
      () => ref.read(clinicRepository).writeTo(widget.replyId, text, key: _last!.key),
      refused: (code) => code == 'follow_up_off' ? context.words.linkPagesMessagesOff : null,
    );
    if (sent) _last = null;
    return sent;
  }

  Future<void> _call(String number) async {
    final phone = ref.read(phoneToolsProvider), clinic = ref.read(clinicRepository);
    await attempt(() async {
      await phone.call(number);
      await clinic.noteCall(widget.replyId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(followUpsProvider);
    final reply = all.value?.replies.where((r) => r.id == widget.replyId).firstOrNull;
    return ChatPage(
      title: reply?.name ?? w.linkPagesChat,
      sub: w.linkPagesOnWhatsApp,
      face: reply == null ? null : EmdAvatar(initialsOf(reply.name), pic: pictureOf(reply.name), size: 34),
      onCall: reply?.phone == null ? null : () => _call(reply!.phone!),
      lines: reply?.messages.length ?? 0,
      onSend: reply == null ? null : _write,
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(followUpsProvider),
          builder: (context, _) => reply == null
              ? EmdEmpty(w.linkPagesNoChat, obj: Obj.chat, words: w.linkPagesNoChatNote)
              : _Messages(reply),
        ),
      ],
    );
  }
}

class _Messages extends StatelessWidget {
  const _Messages(this.reply);
  final PatientReply reply;

  @override
  Widget build(BuildContext context) {
    final w = context.words, messages = reply.messages;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.gap,
      children: [
        for (final (i, m) in messages.indexed) ...[
          if (i == 0 || messages[i - 1].sentAt.indiaDay != m.sentAt.indiaDay)
            EmdWhen(w.linkPagesDayAfter(m.sentAt.indiaDay.since(reply.visitedOn))),
          EmdBubble(
            m.text,
            mine: m.sender != ClinicMessageSender.patient,
            note: m.sender == ClinicMessageSender.clinic
                ? w.linkPagesAutomatic(context.say.time(m.sentAt))
                : context.say.time(m.sentAt),
          ),
        ],
      ],
    );
  }
}
