import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'type_line.dart';

/// Keeps the text and the focus of something you type in, if the screen does not bring its own.
mixin _Typed<T extends StatefulWidget> on State<T> {
  TextEditingController? get given;
  FocusNode? get givenFocus;
  String get start;
  late final _own = TextEditingController(text: start);
  late final _ownFocus = FocusNode();
  TextEditingController get text => given ?? _own;
  FocusNode get focus => givenFocus ?? _ownFocus;

  @override
  void dispose() {
    _own.dispose();
    _ownFocus.dispose();
    super.dispose();
  }
}

/// The well that you type in. Its edge turns violet with the focus and red when something is wrong.
class _Well extends StatelessWidget {
  const _Well({
    required this.focus,
    required this.child,
    required this.shape,
    this.wrong = false,
    this.pad = EdgeInsets.zero,
  });
  final FocusNode focus;
  final Widget child;
  final ReliefShape shape;
  final bool wrong;
  final EdgeInsets pad;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return ListenableBuilder(
      listenable: focus,
      builder: (context, child) => Relief(
        dent: true,
        shape: shape,
        fill: EmdFill.flat(c.well),
        edge: focus.hasFocus
            ? BorderSide(color: c.actionText, width: wrong ? 3 : 2.5)
            : wrong
            ? BorderSide(color: c.red, width: 2)
            : BorderSide(color: c.edge),
        child: child,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: focus.requestFocus,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: pad,
            child: Center(heightFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}

/// A field with its name above it. The name stays while you type; [hint] is only an example.
class EmdField extends StatefulWidget {
  const EmdField(
    this.name, {
    super.key,
    this.controller,
    this.focusNode,
    this.start = '',
    this.hint,
    this.help,
    this.error,
    this.onChanged,
    this.onDone,
    this.keyboard,
    this.action,
    this.formatters,
    this.autofill,
    this.readOnly = false,
    this.secret = false,
    this.lines = 1,
    this.capitals = TextCapitalization.none,
    this.nameHidden = false,
  });

  final String name;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// What stands in it at first, if there is no [controller].
  final String start;
  final String? hint, help;

  /// What is wrong and how to put it right. Replaces [help].
  final String? error;
  final ValueChanged<String>? onChanged, onDone;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final List<TextInputFormatter>? formatters;
  final Iterable<String>? autofill;
  final bool readOnly, secret;
  final int lines;
  final TextCapitalization capitals;

  /// Only read out, for a field that needs no name on the page, such as the one of a chat.
  final bool nameHidden;

  @override
  State<EmdField> createState() => _EmdFieldState();
}

class _EmdFieldState extends State<EmdField> with _Typed {
  @override
  TextEditingController? get given => widget.controller;
  @override
  FocusNode? get givenFocus => widget.focusNode;
  @override
  String get start => widget.start;

  @override
  Widget build(BuildContext context) {
    final c = context.c, wrong = widget.error != null, under = widget.error ?? widget.help;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (!widget.nameHidden)
          ExcludeSemantics(
            child: Text(widget.name, style: EmdType.small.semi.copyWith(color: c.muted)),
          ),
        _Well(
          focus: focus,
          wrong: wrong,
          shape: widget.nameHidden ? const ReliefShape.pill() : const ReliefShape.round(22),
          pad: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: TypeLine(
            controller: text,
            focusNode: focus,
            label: under == null ? widget.name : '${widget.name}, $under',
            hint: widget.hint,
            onChanged: widget.onChanged,
            onDone: widget.onDone,
            keyboard: widget.keyboard,
            action: widget.action,
            formatters: widget.formatters,
            autofill: widget.autofill,
            readOnly: widget.readOnly,
            secret: widget.secret,
            lines: widget.lines,
            capitals: widget.capitals,
          ),
        ),
        if (under != null)
          Semantics(
            liveRegion: wrong,
            child: Text(
              under,
              style: (wrong ? EmdType.small.semi : EmdType.small).copyWith(color: wrong ? c.redText : c.muted),
            ),
          ),
      ],
    );
  }
}

/// A field that opens a list instead of a keyboard. The screen shows the list in a sheet.
class EmdPicker extends StatelessWidget {
  const EmdPicker(
    this.name, {
    super.key,
    required this.value,
    this.hint,
    required this.onPressed,
    this.icon = EmdIcons.chevronDown,
  });
  final String name;
  final String? value, hint;
  final VoidCallback? onPressed;
  final EmdIcon icon;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(name, style: EmdType.small.semi.copyWith(color: c.muted)),
        ),
        Pressable(
          onPressed: onPressed,
          label: '$name, ${value ?? hint ?? ''}',
          shape: const ReliefShape.round(22),
          builder: (context, down) => Relief(
            dent: true,
            shape: const ReliefShape.round(22),
            fill: EmdFill.flat(c.well),
            edge: BorderSide(color: c.edge),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      value ?? hint ?? '',
                      style: EmdType.text.copyWith(color: value == null ? c.muted : c.fg),
                    ),
                  ),
                  Ic(icon, size: 14, color: c.faint),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Search. With [onOpen] it is a button that looks like the field: a page of its own does the searching.
class EmdSearch extends StatefulWidget {
  const EmdSearch(
    this.hint, {
    super.key,
    this.onOpen,
    this.controller,
    this.onChanged,
    this.onDone,
    this.autofocus = false,
  });
  final String hint;
  final VoidCallback? onOpen;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged, onDone;
  final bool autofocus;

  @override
  State<EmdSearch> createState() => _EmdSearchState();
}

class _EmdSearchState extends State<EmdSearch> with _Typed {
  @override
  TextEditingController? get given => widget.controller;
  @override
  FocusNode? get givenFocus => null;
  @override
  String get start => '';

  @override
  Widget build(BuildContext context) {
    final c = context.c, small = context.side < 24;
    final pad = EdgeInsets.symmetric(horizontal: small ? 14 : 20, vertical: 14);
    final glass = Ic(EmdIcons.search, size: 19, color: c.muted);
    if (widget.onOpen != null) {
      return Pressable(
        onPressed: widget.onOpen,
        shape: const ReliefShape.pill(),
        builder: (context, down) => Relief(
          dent: true,
          shape: const ReliefShape.pill(),
          fill: EmdFill.flat(c.well),
          edge: BorderSide(color: c.edge),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: pad,
              child: Row(
                spacing: small ? 8 : 12,
                children: [
                  glass,
                  Expanded(
                    child: Text(widget.hint, style: (small ? EmdType.small : EmdType.text).copyWith(color: c.muted)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return _Well(
      focus: focus,
      shape: const ReliefShape.pill(),
      pad: pad,
      child: Row(
        spacing: small ? 8 : 12,
        children: [
          glass,
          Expanded(
            child: TypeLine(
              controller: text,
              focusNode: focus,
              label: widget.hint,
              hint: widget.hint,
              onChanged: widget.onChanged,
              onDone: widget.onDone,
              action: TextInputAction.search,
              autofocus: widget.autofocus,
            ),
          ),
        ],
      ),
    );
  }
}

/// A code of [length] digits from a message, one well for each. Pasting the whole code and the phone's own offer both work.
class EmdOtp extends StatefulWidget {
  const EmdOtp({
    super.key,
    required this.label,
    required this.onChanged,
    this.length = 6,
    this.wrong = false,
    this.controller,
    this.autofocus = true,
  });

  /// "6 digit code".
  final String label;
  final ValueChanged<String> onChanged;
  final int length;
  final bool wrong, autofocus;
  final TextEditingController? controller;

  @override
  State<EmdOtp> createState() => _EmdOtpState();
}

class _EmdOtpState extends State<EmdOtp> with _Typed {
  @override
  TextEditingController? get given => widget.controller;
  @override
  FocusNode? get givenFocus => null;
  @override
  String get start => '';

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final wells = Stack(
      children: [
        ListenableBuilder(
          listenable: Listenable.merge([text, focus]),
          builder: (context, _) => ExcludeSemantics(
            child: Row(
              spacing: context.side < 24 ? 6 : 10,
              children: [for (var i = 0; i < widget.length; i++) Expanded(child: _digit(context, i))],
            ),
          ),
        ),
        // one real field lies over the wells, unseen: so paste, autofill and screen readers need nothing special
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            alwaysIncludeSemantics: true,
            child: EditableText(
              controller: text,
              focusNode: focus,
              autofocus: widget.autofocus,
              style: EmdType.title,
              cursorColor: c.action,
              backgroundCursorColor: c.action,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
              onChanged: widget.onChanged,
            ),
          ),
        ),
        Positioned.fill(
          child: Semantics(
            label: widget.label,
            enabled: true,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: focus.requestFocus),
          ),
        ),
      ],
    );
    // One thing for a screen reader: the field, with its name. A click on the wells is a click in the field: else it loses the
    // focus for a moment, marks all when it is back, and the next digit replaces the others.
    return TextFieldTapRegion(child: MergeSemantics(child: wells));
  }

  Widget _digit(BuildContext context, int i) {
    final c = context.c, has = i < text.text.length;
    final now =
        focus.hasFocus && (i == text.text.length || (i == widget.length - 1 && text.text.length == widget.length));
    return Relief(
      dent: true,
      deep: 3,
      shape: const ReliefShape.round(20),
      fill: EmdFill.flat(c.well),
      edge: now
          ? BorderSide(color: c.actionText, width: 2.5)
          : widget.wrong
          ? BorderSide(color: c.red, width: 2)
          : BorderSide(color: c.edge),
      child: SizedBox(
        height: 60,
        child: Center(
          child: Text(has ? text.text[i] : '', style: EmdType.title.digits.copyWith(color: c.fg)),
        ),
      ),
    );
  }
}
