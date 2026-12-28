import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a file may be at most. The server refuses the same, only later.
const photoLimit = 10 * 1000 * 1000, pdfLimit = 25 * 1000 * 1000, pageLimit = 20;

/// Why this file can not be sent, in the codes of the server. Null: it can.
String? refusalOf(PickedFile file) => switch (file.mime) {
  'image/jpeg' || 'image/png' => file.bytes.length > photoLimit ? 'file_too_big' : null,
  'application/pdf' when file.bytes.length > pdfLimit => 'file_too_big',
  'application/pdf' => (file.pages ?? 1) > pageLimit ? 'too_many_pages' : null,
  _ => 'file_type_not_accepted',
};

/// A record for the doctor of this chat, and until when they can look at it. The person was told exactly this moment.
typedef OpenRecord = ({String id, String title, DateTime until});

/// A message that the person sent and the list of the server does not have yet.
@immutable
class OutMessage {
  const OutMessage({required this.key, required this.at, this.text, this.file, this.record, this.sentAs, this.problem});

  /// The same for every try, so that the message never arrives twice.
  final String key;
  final DateTime at;

  /// One of the three.
  final String? text;
  final PickedFile? file;
  final OpenRecord? record;

  /// Its id once the server has it.
  final String? sentAs;

  /// Why the last try did not work. Null: it is on its way, or sent.
  final Failure? problem;

  OutMessage _now({String? sentAs, Failure? problem}) =>
      OutMessage(key: key, at: at, text: text, file: file, record: record, sentAs: sentAs, problem: problem);
}

/// What the person has written to one doctor and what is not sent yet.
typedef Outbox = ({String draft, List<OutMessage> messages});

/// Stays on the phone, also when the person leaves the chat.
final outboxProvider = NotifierProvider.family<OutboxKeeper, Outbox, String>(OutboxKeeper.new);

class OutboxKeeper extends Notifier<Outbox> {
  OutboxKeeper(this._doctorId);
  final String _doctorId;

  /// Files that are up already, by the key of their message.
  final _files = <String, String>{};

  @override
  Outbox build() => (draft: '', messages: const []);

  void write(String draft) => state = (draft: draft, messages: state.messages);

  /// Takes the draft as a message and empties it.
  Future<void> sendDraft() {
    final text = state.draft.trim();
    write('');
    return _add(text: text);
  }

  Future<void> sendFile(PickedFile file) => _add(file: file);
  Future<void> sendRecord(OpenRecord record) => _add(record: record);

  /// Once more, after it did not work. Says what went wrong this time.
  Future<Failure?> again(OutMessage message) => _try(message);
  void remove(OutMessage message) =>
      state = (draft: state.draft, messages: [...state.messages.where((m) => m.key != message.key)]);

  Future<void> _add({String? text, PickedFile? file, OpenRecord? record}) {
    final at = ref.read(clockProvider).now();
    final message = OutMessage(key: newKey(), at: at, text: text, file: file, record: record);
    state = (draft: state.draft, messages: [...state.messages, message]);
    return _try(message);
  }

  Future<Failure?> _try(OutMessage message) async {
    _put(message._now());
    Failure? problem;
    String? sentAs;
    try {
      sentAs = await _send(message);
    } on Failure catch (e) {
      problem = e;
    }
    if (ref.mounted) _put(message._now(sentAs: sentAs, problem: problem));
    return problem;
  }

  Future<String> _send(OutMessage m) async {
    final doctors = ref.read(doctorsRepository), file = m.file, record = m.record;
    if (file != null && !_files.containsKey(m.key)) {
      final up = await doctors.uploadFile(_doctorId, name: file.name, mime: file.mime, bytes: file.bytes);
      _files[m.key] = up.id;
    }
    final message = SendDoctorMessageRequest(
      text: m.text,
      fileId: _files[m.key],
      recordId: record?.id,
      recordUntil: record?.until,
    );
    return (await doctors.send(_doctorId, message, key: m.key)).id;
  }

  void _put(OutMessage message) =>
      state = (draft: state.draft, messages: [for (final m in state.messages) m.key == message.key ? message : m]);
}

/// The messages of the outbox that the list of the server does not show yet.
final waitingProvider = Provider.autoDispose.family<List<OutMessage>, String>((ref, doctorId) {
  final there = {for (final m in ref.watch(doctorMessagesProvider(doctorId)).value?.items ?? const []) m.id};
  return [
    for (final m in ref.watch(outboxProvider(doctorId)).messages)
      if (!there.contains(m.sentAs)) m,
  ];
});
