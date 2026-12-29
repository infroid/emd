import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import 'complaints.dart';
import 'correct_sheet.dart';

/// Writes a complaint. It gets a reference, so it is not lost in a chat.
class ComplaintSheet extends ConsumerStatefulWidget {
  const ComplaintSheet({super.key});

  @override
  ConsumerState<ComplaintSheet> createState() => _ComplaintSheetState();
}

class _ComplaintSheetState extends ConsumerState<ComplaintSheet> {
  final _key = newKey();
  ComplaintTopic? _topic;
  PickedFile? _file;
  String? _fileId;
  var _text = '', _asked = false, _busy = false;

  String? get _textError {
    if (_text.trim().isEmpty) return context.words.privacyComplainTextMissing;
    return _text.trim().length > longestText ? context.words.privacyTooLong : null;
  }

  Future<void> _send() async {
    final w = context.words, topic = _topic, file = _file;
    setState(() => _asked = true);
    if (topic == null || _textError != null) return;
    setState(() => _busy = true);
    try {
      if (file != null) _fileId ??= (await ref.read(careRepository).uploadFile(file.name, file.bytes)).id;
      final sent = await ref
          .read(rightsRepository)
          .makeComplaint(
            MakeComplaintRequest(topic: topic, text: _text.trim(), fileId: _fileId),
            key: _key,
          );
      if (!mounted) return;
      context
        ..closeSheet<void>()
        ..toast(w.privacyComplainSent(sent.reference));
    } on Failure catch (e) {
      if (e is Refused && fileRefusals.contains(e.code)) _fileId = null;
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e, refused: (code) => fileRefusals.contains(code) ? w.fileRefused(code) : null);
    }
  }

  void _attach(PickedFile? file) => setState(() {
    _file = file;
    _fileId = null;
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, topic = _topic, file = _file;
    return EmdSheet(
      title: w.privacyComplainWrite,
      foot: [if (_busy) EmdWait(w.privacySending) else EmdButton(w.privacyComplainSend, onPressed: _send)],
      children: [
        EmdPicker(
          w.privacyComplainAbout,
          value: topic == null ? null : w.privacyComplainTopic(topic.name),
          hint: _asked && topic == null ? w.privacyComplainTopicMissing : null,
          onPressed: () async {
            final picked = await context.askOne(
              w.privacyComplainAbout,
              ComplaintTopic.values,
              say: (t) => w.privacyComplainTopic(t.name),
              obj: complaintObj,
              chosen: topic,
            );
            if (picked != null && mounted) setState(() => _topic = picked);
          },
        ),
        const Gap(),
        EmdField(
          w.privacyComplainText,
          lines: 4,
          error: _asked ? _textError : null,
          capitals: TextCapitalization.sentences,
          onChanged: (text) => setState(() => _text = text),
        ),
        const Gap(),
        if (file != null)
          PickedRow(file, onRemove: _busy ? null : () => _attach(null))
        else
          EmdButton.quiet(
            w.privacyComplainAddFile,
            icon: EmdIcons.paperclip,
            onPressed: () async {
              final picked = await pickFile(context, ref);
              if (picked != null && mounted) _attach(picked);
            },
          ),
      ],
    );
  }
}
