import 'package:flutter/widgets.dart';

/// One icon of our own font: a line, and for most a soft [fill] that lies under it.
@immutable
class EmdIcon {
  const EmdIcon(this.line, [this.fill]);
  final IconData line;
  final IconData? fill;
}

/// Draws an [EmdIcon]. Hidden from screen readers: the words next to it carry the meaning.
class Ic extends StatelessWidget {
  const Ic(this.icon, {super.key, this.size = 21, this.color, this.chosen = false});
  final EmdIcon icon;
  final double size;

  /// Left out, it takes the colour of the words around it.
  final Color? color;

  /// The open tab: the fill is stronger.
  final bool chosen;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? DefaultTextStyle.of(context).style.color!, line = Icon(icon.line, size: size, color: ink);
    if (icon.fill == null) return line;
    return Stack(
      children: [
        Icon(
          icon.fill,
          size: size,
          color: ink.withValues(alpha: ink.a * (chosen ? .34 : .14)),
        ),
        line,
      ],
    );
  }
}
