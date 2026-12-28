import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization, TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/doctor_row.dart';
import 'chat_controller.dart';
import 'widgets/attach_sheet.dart';
import 'widgets/talk.dart';

/// Writing with one doctor. Nobody watches it for emergencies, so the way to SOS is always there.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late final _field = TextEditingController(text: ref.read(_outbox).draft);
  final _focus = FocusNode(), _scroll = ScrollController();

  NotifierProvider<OutboxKeeper, Outbox> get _outbox => outboxProvider(widget.id);
  OutboxKeeper get _keeper => ref.read(_outbox.notifier);

  @override
  void dispose() {
    _field.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    if (ref.read(_outbox).draft.trim().isEmpty) return;
    _keeper.sendDraft();
    _field.clear();
    _focus.requestFocus();
    _toEnd();
  }

  void _toEnd() => _scroll.hasClients ? _scroll.jumpTo(0) : null;

  Future<void> _attach(String name) async {
    final what = await askAttachment(context, name);
    if (what == null || !mounted) return;
    if (what == Attachment.record) return _attachRecord(name);
    final phone = ref.read(phoneToolsProvider);
    final file = await (what == Attachment.photo ? phone.choosePhoto() : phone.chooseFile());
    if (file == null || !mounted) return;
    final refused = refusalOf(file);
    if (refused != null) return context.toast(context.refusalWords(refused, file.mime), kind: ToastKind.failed);
    _toEnd();
    await _keeper.sendFile(file);
  }

  Future<void> _attachRecord(String name) async {
    final record = await askRecord(context);
    if (record == null || !mounted) return;
    final until = await askOpenUntil(context, record, to: name);
    if (until == null || !mounted) return;
    _toEnd();
    await _keeper.sendRecord((id: record.id, title: record.title, until: until));
  }

  Future<void> _again(OutMessage message) async {
    final problem = await _keeper.again(message);
    if (problem is Offline && mounted) {
      context.toast(context.words.doctorsStillOffline, kind: ToastKind.failed, icon: EmdIcons.cloudSlash);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, doctor = ref.watch(doctorProvider(widget.id)).value;
    final messages = ref.watch(doctorMessagesProvider(widget.id)), page = messages.value, name = doctor?.name ?? '';
    final canWrite = doctor?.verified ?? true;
    ref.listen(doctorMessagesProvider(widget.id), (_, now) => _keeper.arrived(now.value?.items ?? const []));
    return EmdPage(
      fromEnd: true,
      controller: _scroll,
      head: _head(doctor, page?.replyBy),
      foot: canWrite ? _bar(name) : null,
      children: [
        if (!canWrite) EmdNote(w.doctorsNoChatWhy, title: w.doctorNotVerified, tone: Tone.warn),
        if (page != null && canWrite) ...[
          AnswerHours(page.hours),
          if (_canVideo(doctor)) Center(child: WordLink(w.doctorsUrgent, onPressed: _book)),
          const Gap(),
        ],
        AsyncView(
          messages,
          onRetry: () => ref
            ..invalidate(doctorMessagesProvider(widget.id))
            ..invalidate(doctorProvider(widget.id)),
          builder: (_, page) => History(
            page.items,
            doctor: name,
            onOlder: page.next == null ? null : () => ref.read(doctorMessagesProvider(widget.id).notifier).more(),
          ),
        ),
        if (page == null || page.items.isEmpty) const Gap(),
        Waiting(
          ref.watch(_outbox).messages,
          last: page?.items.firstOrNull?.sentAt.indiaDay,
          onAgain: _again,
          onRemove: _keeper.remove,
        ),
        // for a clinician to confirm: the signs that must not wait for an answer here
        EmdStateLine(
          w.doctorsDoNotWait,
          icon: EmdIcons.exclamationTriangle,
          tone: Tone.warn,
          action: w.doctorsOpenSos,
          onAction: () => context.start('sos'),
        ),
      ],
    );
  }

  bool _canVideo(Doctor? d) => d != null && d.verified && d.feeFor(VisitKind.video) != null;
  void _book() => context.open('booking', {'id': widget.id, 'kind': VisitKind.video.name});

  Widget _head(Doctor? d, DateTime? replyBy) {
    final w = context.words, inCall = context.isOpen('video'), name = d?.name ?? '';
    return EmdHead(
      name,
      face: d == null ? null : EmdAvatar(initialsOf(name), pic: pictureOf(name), size: 34),
      sub: replyBy == null || replyBy.isBefore(context.say.now)
          ? null
          : w.doctorsReplyBy(context.byWhen(replyBy).replaceAll(' ', '\u00a0')),
      leading: const BackKey(),
      trailing: [
        if (inCall || _canVideo(d))
          EmdKey(
            EmdIcons.cameraVideo,
            label: inCall ? w.doctorsBackToCall : w.doctorsBookVideo,
            onPressed: inCall ? () => context.backTo('video') : _book,
          ),
      ],
    );
  }

  Widget _bar(String name) {
    final w = context.words, empty = ref.watch(_outbox.select((box) => box.draft.trim().isEmpty));
    return EmdTalkBar(
      before: [EmdKey(EmdIcons.plusLg, label: w.doctorsAddFile, onPressed: name.isEmpty ? null : () => _attach(name))],
      field: EmdField(
        w.doctorsYourMessage,
        nameHidden: true,
        hint: w.doctorsYourMessage,
        controller: _field,
        focusNode: _focus,
        capitals: TextCapitalization.sentences,
        action: TextInputAction.send,
        onChanged: _keeper.write,
        onDone: (_) => _send(),
      ),
      after: [EmdKey(EmdIcons.send, label: w.doctorsSend, kind: KeyKind.solid, onPressed: empty ? null : _send)],
    );
  }
}
