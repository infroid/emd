import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/pick_file.dart';

/// The questions that hold what was typed, in the question itself, its answer or the name of its topic.
List<HelpQuestion> findQuestions(List<HelpTopic> topics, String typed) {
  final words = typed.trim().toLowerCase();
  bool holds(String text) => text.toLowerCase().contains(words);
  return [
    for (final t in topics)
      for (final q in t.questions)
        if (holds(q.question) || holds(q.answer) || holds(t.title)) q,
  ];
}

/// A topic as another screen hands it over, by its name here or on the server.
SupportTopic? supportTopicOf(String? name) =>
    SupportTopic.values.where((t) => t.name == name || t.value == name).firstOrNull;

/// What the chat was opened about: a topic, and the id of the visit, order or entry.
typedef ChatAbout = ({SupportTopic? topic, String? about});

@immutable
class SupportDraft {
  const SupportDraft({this.file, this.busy = false, this.told = false});

  /// Chosen, and sent with the next message.
  final PickedFile? file;
  final bool busy;

  /// The team knows by now what the chat is about.
  final bool told;
}

final supportDraft = NotifierProvider.autoDispose.family<SupportDraftNotifier, SupportDraft, ChatAbout>(
  SupportDraftNotifier.new,
);

/// The message that is being written. What could not be sent stays, so it can be sent again.
class SupportDraftNotifier extends Notifier<SupportDraft> {
  SupportDraftNotifier(this.chat);
  final ChatAbout chat;

  /// The file is on the server already, if only the message itself failed.
  String? _fileId;

  @override
  SupportDraft build() => const SupportDraft();

  void attach(PickedFile? file) {
    _fileId = null;
    state = SupportDraft(file: file, told: state.told);
  }

  /// Sends [text] with the file, or only a [topic]. The first message also says what the chat is about.
  Future<void> send({String? text, SupportTopic? topic}) async {
    final care = ref.read(careRepository), file = state.file, told = state.told, first = !told;
    state = SupportDraft(file: file, busy: true, told: told);
    try {
      if (file != null) _fileId ??= (await care.uploadFile(file.name, file.bytes)).id;
      await care.sendSupportMessage(
        SendSupportMessageRequest(
          text: text == null || text.isEmpty ? null : text,
          topic: topic ?? (first ? chat.topic : null),
          aboutId: first ? chat.about : null,
          fileId: _fileId,
        ),
      );
      _fileId = null;
      if (ref.mounted) state = const SupportDraft(told: true);
    } on Failure catch (e) {
      if (e is Refused && fileRefusals.contains(e.code)) _fileId = null;
      if (ref.mounted) state = SupportDraft(file: file, told: told);
      rethrow;
    }
  }
}
