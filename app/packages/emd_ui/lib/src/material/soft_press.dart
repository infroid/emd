import 'package:flutter/widgets.dart';

import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import 'pressable.dart';
import 'relief.dart';

/// A raised part that a finger presses in: the common ground of buttons, keys, pills, discs and slabs you can tap.
class SoftPress extends StatelessWidget {
  const SoftPress({
    super.key,
    required this.onPressed,
    required this.child,
    this.e = 5,
    this.deep = 4,
    this.shape = const ReliefShape.pill(),
    this.fill,
    this.filled = false,
    this.flat = false,
    this.held = false,
    this.role = PressRole.button,
    this.on,
    this.label,
    this.light,
    this.buzz = false,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final double e, deep;
  final ReliefShape shape;

  /// What a raised part is filled with, if it is not the sheet itself.
  final EmdFill? fill;

  /// Violet or red: it keeps its colour when a finger is on it.
  final bool filled;

  /// Not raised: words only, until a finger is on it.
  final bool flat;

  /// Stays pressed in, because it is chosen.
  final bool held;
  final PressRole role;
  final bool? on;
  final String? label;
  final Color? light;
  final bool buzz;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.c, able = onPressed != null;
    return Pressable(
      onPressed: onPressed,
      role: role,
      on: on,
      label: label,
      shape: shape,
      buzz: buzz,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, down) {
        final inward = down || held;
        return Relief(
          up: !inward && !flat,
          dent: inward,
          e: e,
          deep: deep,
          shape: shape,
          quick: down,
          light: light,
          edge: inward || flat || filled ? null : context.keyEdge,
          fill: filled
              ? fill
              : inward
              ? EmdFill.flat(c.well)
              : flat
              ? const EmdFill.flat(Color(0x00000000))
              : fill,
          shadeIn: filled ? EmdColors.violetShadeIn : null,
          lightIn: filled ? EmdColors.fillLightIn : null,
          child: able ? child : ExcludeFocus(child: child),
        );
      },
    );
  }
}
