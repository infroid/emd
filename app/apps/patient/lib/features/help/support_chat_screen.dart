import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/emergency_line.dart';
import 'help_controller.dart';
import 'widgets/support_bar.dart';
import 'widgets/support_talk.dart';

/// Writing with the support team. It takes no emergencies, and says so above the messages.
class SupportChatScreen extends ConsumerStatefulWidget {
  const SupportChatScreen({super.key, this.topic, this.about});

  /// A `SupportTopic`, for a screen that sends the person here with a question.
  final String? topic;

  /// The id of the visit, order or entry the question is about.
  final String? about;

  @override
  ConsumerState<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends ConsumerState<SupportChatScreen> {
  final _scroll = ScrollController();
  late final ChatAbout _chat = (topic: supportTopicOf(widget.topic), about: widget.about);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// A new message comes at the end. Older ones come at the start and move nothing.
  void _follow(AsyncValue<Paged<SupportMessage>>? before, AsyncValue<Paged<SupportMessage>> next) {
    if (before?.value?.items.firstOrNull?.id == next.value?.items.firstOrNull?.id) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.listen(supportMessagesProvider, _follow);
    return EmdPage(
      controller: _scroll,
      head: EmdHead(
        w.helpCare,
        leading: const BackKey(),
        trailing: [EmdKey(EmdIcons.questionCircle, label: w.helpTitle, onPressed: () => context.open('helpCenter'))],
      ),
      foot: SupportBar(_chat),
      children: [
        const Center(child: EmdAvatar.large('', pic: Obj.headset)),
        const EmergencyLine(),
        AsyncView(
          ref.watch(supportMessagesProvider),
          onRetry: () => ref.invalidate(supportMessagesProvider),
          part: true,
          builder: (_, messages) => SupportTalk(messages, chat: _chat),
        ),
      ],
    );
  }
}
