import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';

/// The bare line you type on, without a box. [EmdField], [EmdSearch] and [EmdOtp] put it in a well.
class TypeLine extends StatefulWidget {
  const TypeLine({
    super.key,
    required this.controller,
    required this.focusNode,
    this.label,
    this.hint,
    this.onChanged,
    this.onDone,
    this.keyboard,
    this.action,
    this.formatters,
    this.autofill,
    this.readOnly = false,
    this.secret = false,
    this.lines = 1,
    this.style,
    this.align = TextAlign.start,
    this.autofocus = false,
    this.capitals = TextCapitalization.none,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? label, hint;
  final ValueChanged<String>? onChanged, onDone;
  final TextInputType? keyboard;
  final TextInputAction? action;
  final List<TextInputFormatter>? formatters;
  final Iterable<String>? autofill;
  final bool readOnly, secret, autofocus;
  final int lines;
  final TextStyle? style;
  final TextAlign align;
  final TextCapitalization capitals;

  @override
  State<TypeLine> createState() => _TypeLineState();
}

class _TypeLineState extends State<TypeLine> implements TextSelectionGestureDetectorBuilderDelegate {
  @override
  final editableTextKey = GlobalKey<EditableTextState>();
  @override
  bool get forcePressEnabled => false;
  @override
  bool get selectionEnabled => true;
  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  bool _marks = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c, style = (widget.style ?? EmdType.text).copyWith(color: widget.readOnly ? c.muted : c.fg);
    final touch = defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;
    final input = EditableText(
      key: editableTextKey,
      controller: widget.controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      readOnly: widget.readOnly,
      obscureText: widget.secret,
      style: style,
      strutStyle: StrutStyle.fromTextStyle(style, forceStrutHeight: true),
      textAlign: widget.align,
      cursorColor: c.action,
      backgroundCursorColor: c.faint,
      cursorRadius: const Radius.circular(2),
      selectionColor: c.action.withValues(alpha: .28),
      selectionControls: touch ? _Handles(c.action) : null,
      showSelectionHandles: touch && _marks,
      contextMenuBuilder: (context, state) => _EditMenu(state: state),
      keyboardType: widget.keyboard ?? (widget.lines > 1 ? TextInputType.multiline : TextInputType.text),
      textInputAction: widget.action,
      textCapitalization: widget.capitals,
      inputFormatters: widget.formatters,
      autofillHints: widget.autofill,
      maxLines: widget.lines,
      minLines: widget.lines,
      rendererIgnoresPointer: true,
      keyboardAppearance: c.brightness,
      onChanged: widget.onChanged,
      onSubmitted: widget.onDone,
      onSelectionChanged: (selection, cause) {
        final marks =
            cause != SelectionChangedCause.keyboard && widget.controller.text.isNotEmpty && !selection.isCollapsed;
        if (marks != _marks) setState(() => _marks = marks);
      },
    );
    return Semantics(
      label: widget.label,
      // a browser switches the field off for a screen reader if nobody says that it is on
      enabled: true,
      hint: widget.label == null ? widget.hint : null,
      child: _gestures.buildGestureDetector(
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            if (widget.hint != null)
              ExcludeSemantics(
                child: ValueListenableBuilder(
                  valueListenable: widget.controller,
                  builder: (context, value, _) => SizedBox(
                    width: double.infinity,
                    child: Text(
                      value.text.isEmpty ? widget.hint! : '',
                      maxLines: widget.lines,
                      overflow: TextOverflow.ellipsis,
                      textAlign: widget.align,
                      style: style.copyWith(color: c.muted),
                    ),
                  ),
                ),
              ),
            RepaintBoundary(child: input),
          ],
        ),
      ),
    );
  }
}

/// The two drops at the ends of a selection.
class _Handles extends TextSelectionControls with TextSelectionHandleControls {
  _Handles(this.color);
  final Color color;

  @override
  Size getHandleSize(double textLineHeight) => const Size(22, 22);

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(type == TextSelectionHandleType.right ? 0 : 11),
          topRight: Radius.circular(type == TextSelectionHandleType.left ? 0 : 11),
          bottomLeft: const Radius.circular(11),
          bottomRight: const Radius.circular(11),
        ),
      ),
    ),
  );

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) => switch (type) {
    TextSelectionHandleType.left => const Offset(22, 0),
    TextSelectionHandleType.right => Offset.zero,
    TextSelectionHandleType.collapsed => const Offset(11, -4),
  };
}

/// Cut, copy and paste, as one raised pill. iOS shows its own.
class _EditMenu extends StatelessWidget {
  const _EditMenu({required this.state});
  final EditableTextState state;

  @override
  Widget build(BuildContext context) {
    if (SystemContextMenu.isSupportedByField(state)) return SystemContextMenu.editableText(editableTextState: state);
    final at = state.contextMenuAnchors, c = context.c, words = WidgetsLocalizations.of(context);
    String name(ContextMenuButtonItem item) => switch (item.type) {
      ContextMenuButtonType.cut => words.cutButtonLabel,
      ContextMenuButtonType.copy => words.copyButtonLabel,
      ContextMenuButtonType.paste => words.pasteButtonLabel,
      ContextMenuButtonType.selectAll => words.selectAllButtonLabel,
      _ => item.label ?? '',
    };
    return CustomSingleChildLayout(
      delegate: TextSelectionToolbarLayoutDelegate(
        anchorAbove: at.primaryAnchor - const Offset(0, 12),
        anchorBelow: (at.secondaryAnchor ?? at.primaryAnchor) + const Offset(0, 24),
      ),
      child: Relief(
        up: true,
        e: 6,
        shape: const ReliefShape.pill(),
        fill: EmdFill.flat(c.bg),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final item in state.contextMenuButtonItems)
                if (name(item).isNotEmpty)
                  Pressable(
                    onPressed: item.onPressed,
                    builder: (context, down) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
                      child: Text(name(item), style: EmdType.small.semi.copyWith(color: c.fg)),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
