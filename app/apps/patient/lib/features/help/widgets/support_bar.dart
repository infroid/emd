import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/pick_file.dart';
import '../help_controller.dart';

/// Where the person writes. What did not go out stays in the field.
class SupportBar extends ConsumerStatefulWidget {
  const SupportBar(this.chat, {super.key});
  final ChatAbout chat;

  @override
  ConsumerState<SupportBar> createState() => _SupportBarState();
}

class _SupportBarState extends ConsumerState<SupportBar> {
  final _typed = TextEditingController(), _focus = FocusNode();

  SupportDraftNotifier get _draft => ref.read(supportDraft(widget.chat).notifier);

  @override
  void dispose() {
    _typed.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _attach() async {
    final file = await pickFile(context, ref);
    if (mounted && file != null) _draft.attach(file);
  }

  Future<void> _send() async {
    final w = context.words;
    try {
      await _draft.send(text: _typed.text.trim());
      if (mounted) setState(_typed.clear);
    } on Failure catch (e) {
      if (!mounted) return;
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'message_too_long' => w.helpTooLong,
          _ when fileRefusals.contains(code) => w.fileRefused(code),
          _ => null,
        },
      );
    }
    if (mounted) _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, draft = ref.watch(supportDraft(widget.chat));
    final ready = !draft.busy && (_typed.text.trim().isNotEmpty || draft.file != null);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (draft.file case final file?)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: context.side),
            child: PickedRow(file, onRemove: draft.busy ? null : () => _draft.attach(null)),
          ),
        EmdTalkBar(
          before: [EmdKey(EmdIcons.paperclip, label: w.helpAttach, onPressed: draft.busy ? null : _attach)],
          field: EmdField(
            w.helpMessage,
            nameHidden: true,
            hint: w.helpMessage,
            controller: _typed,
            focusNode: _focus,
            readOnly: draft.busy,
            action: TextInputAction.send,
            onChanged: (_) => setState(() {}),
            onDone: (_) => ready ? _send() : null,
          ),
          after: [
            EmdKey(
              EmdIcons.send,
              kind: KeyKind.solid,
              label: draft.busy ? w.helpSending : w.helpSend,
              onPressed: ready ? _send : null,
            ),
          ],
        ),
      ],
    );
  }
}
