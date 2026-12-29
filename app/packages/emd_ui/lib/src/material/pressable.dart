import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../motion/buzz.dart';
import '../theme/emd_theme.dart';
import 'relief.dart';

/// What a screen reader calls the part.
enum PressRole { button, link, toggle, checkbox, radio, tab }

/// Everything you can press is made with this: it goes down within a tenth of a second, takes the keyboard, shows the focus
/// and has a spoken name. [builder] draws the part and is told whether a finger is on it.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.role = PressRole.button,
    this.label,
    this.on,
    this.expanded,
    this.shape = const ReliefShape.round(10),
    this.ringGap = 3,
    this.buzz = false,
    this.focusNode,
    this.autofocus = false,
  });

  /// Null means it cannot be used now.
  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, bool down) builder;
  final PressRole role;

  /// The spoken name, if the words on the part do not say it all. It replaces them.
  final String? label;

  /// Chosen, ticked, switched on or open, for the roles that have such a state.
  final bool? on;
  final bool? expanded;

  /// The outline that the focus ring follows, and its distance. A negative distance draws it inside.
  final ReliefShape shape;
  final double ringGap;

  /// Buzzes once on a press: switches, ticks, and taking a dose.
  final bool buzz;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false, _focus = false;
  DateTime? _since;
  Timer? _up;

  void _press() {
    _up?.cancel();
    _since = DateTime.now();
    if (!_down) setState(() => _down = true);
  }

  /// A quick tap still shows: the part stays down for a tenth of a second.
  void _release() {
    final held = _since == null ? Duration.zero : DateTime.now().difference(_since!);
    const least = Duration(milliseconds: 110);
    _up?.cancel();
    if (held >= least || context.still) {
      if (_down) setState(() => _down = false);
    } else {
      _up = Timer(least - held, () => mounted ? setState(() => _down = false) : null);
    }
  }

  void _act() {
    final press = widget.onPressed;
    if (press == null) return;
    if (widget.buzz) Buzz.once();
    press();
  }

  @override
  void dispose() {
    _up?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final able = widget.onPressed != null, on = widget.on, role = widget.role;
    Widget part = widget.builder(context, _down && able);
    if (widget.label != null) part = ExcludeSemantics(child: part);
    return MergeSemantics(
      child: Semantics(
        container: true,
        enabled: able,
        label: widget.label,
        button: role == PressRole.button || role == PressRole.tab ? true : null,
        link: role == PressRole.link ? true : null,
        toggled: role == PressRole.toggle ? on ?? false : null,
        checked: role == PressRole.checkbox || role == PressRole.radio ? on ?? false : null,
        inMutuallyExclusiveGroup: role == PressRole.radio ? true : null,
        selected: (role == PressRole.button || role == PressRole.tab) ? on : null,
        expanded: widget.expanded,
        child: FocusableActionDetector(
          enabled: able,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          mouseCursor: able ? SystemMouseCursors.click : SystemMouseCursors.basic,
          onShowFocusHighlight: (v) => setState(() => _focus = v),
          shortcuts: const {
            SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
          },
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _act())},
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: able ? (_) => _press() : null,
            onTapUp: able ? (_) => _release() : null,
            onTapCancel: able ? _release : null,
            onTap: able ? _act : null,
            child: CustomPaint(
              foregroundPainter: _focus ? FocusRing(context.c.actionText, widget.shape, widget.ringGap) : null,
              child: part,
            ),
          ),
        ),
      ),
    );
  }
}

/// The 3 px ring around the part that has the focus.
class FocusRing extends CustomPainter {
  const FocusRing(this.color, this.shape, this.gap);
  final Color color;
  final ReliefShape shape;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    shape.of(Offset.zero & size).inflate(gap + (gap < 0 ? -1.5 : 1.5)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = color,
  );

  @override
  bool shouldRepaint(FocusRing old) => old.color != color || old.shape != shape || old.gap != gap;
}

/// Reads a sentence out for people who use a screen reader, for example what a press has done.
void announce(BuildContext context, String words) =>
    unawaited(SemanticsService.sendAnnouncement(View.of(context), words, Directionality.of(context)));
