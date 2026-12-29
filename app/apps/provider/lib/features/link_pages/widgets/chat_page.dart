import 'dart:async';

import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// The chat between the clinic and a patient. It follows the newest line.
class ChatPage extends StatefulWidget {
  const ChatPage({
    super.key,
    required this.title,
    this.sub,
    this.face,
    this.onCall,
    required this.lines,
    required this.onSend,
    this.text,
    required this.children,
  });
  final String title;
  final String? sub;
  final EmdAvatar? face;
  final VoidCallback? onCall;

  /// How many lines there are, to notice a new one.
  final int lines;

  /// True when it was taken: only then the field is emptied. Null while there is nothing to answer.
  final Future<bool> Function(String text)? onSend;
  final List<Widget> children;

  /// The field to write in, where the page puts words into it.
  final TextEditingController? text;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _scroll = ScrollController();

  @override
  void didUpdateWidget(ChatPage old) {
    super.didUpdateWidget(old);
    if (widget.lines > old.lines) WidgetsBinding.instance.addPostFrameCallback((_) => _toEnd());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toEnd() {
    if (!mounted || !_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) return _scroll.jumpTo(0);
    unawaited(_scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut));
  }

  @override
  Widget build(BuildContext context) => EmdPage(
    fromEnd: true,
    controller: _scroll,
    head: EmdHead(
      widget.title,
      face: widget.face,
      sub: widget.sub,
      leading: const BackKey(),
      trailing: [
        if (widget.onCall != null)
          EmdKey(EmdIcons.telephone, label: context.words.linkPagesCall(widget.title), onPressed: widget.onCall),
      ],
    ),
    foot: widget.onSend == null ? null : _WriteBar(onSend: widget.onSend!, text: widget.text),
    children: widget.children,
  );
}

class _WriteBar extends StatefulWidget {
  const _WriteBar({required this.onSend, this.text});
  final TextEditingController? text;
  final Future<bool> Function(String text) onSend;

  @override
  State<_WriteBar> createState() => _WriteBarState();
}

class _WriteBarState extends State<_WriteBar> {
  late final _text = widget.text ?? TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _text.addListener(_typed);
  }

  @override
  void dispose() {
    _text.removeListener(_typed);
    if (widget.text == null) _text.dispose();
    super.dispose();
  }

  void _typed() => setState(() {});

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final taken = await widget.onSend(text);
    if (!mounted) return;
    if (taken) _text.clear();
    setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdTalkBar(
      field: EmdField(
        w.linkPagesMessage,
        nameHidden: true,
        hint: w.linkPagesMessage,
        controller: _text,
        readOnly: _sending,
        capitals: TextCapitalization.sentences,
        action: TextInputAction.send,
        onDone: (_) => _send(),
      ),
      after: [
        EmdKey(
          EmdIcons.send,
          label: w.linkPagesSend,
          kind: KeyKind.solid,
          onPressed: _sending || _text.text.trim().isEmpty ? null : _send,
        ),
      ],
    );
  }
}
