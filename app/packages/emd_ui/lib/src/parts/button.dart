import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../layout/page.dart';
import '../layout/whole_words.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'words.dart';

enum ButtonKind {
  /// Filled violet. One a screen: the thing to do.
  primary,

  /// Filled red. Emergencies, and what destroys something.
  danger,

  /// Raised, in the colour of the sheet.
  secondary,

  /// Words only.
  quiet,
}

/// A button with words. The words are a verb and what it acts on: "Pay ₹549".
class EmdButton extends StatelessWidget {
  const EmdButton(
    this.words, {
    super.key,
    required this.onPressed,
    this.kind = ButtonKind.primary,
    this.icon,
    this.iconAfter,
    this.small = false,
    this.red = false,
    this.wide = false,
    this.label,
    this.focusNode,
  });
  const EmdButton.secondary(
    this.words, {
    super.key,
    required this.onPressed,
    this.icon,
    this.iconAfter,
    this.small = false,
    this.red = false,
    this.wide = false,
    this.label,
    this.focusNode,
  }) : kind = ButtonKind.secondary;
  const EmdButton.quiet(
    this.words, {
    super.key,
    required this.onPressed,
    this.icon,
    this.iconAfter,
    this.small = false,
    this.red = false,
    this.wide = false,
    this.label,
    this.focusNode,
  }) : kind = ButtonKind.quiet;
  const EmdButton.danger(
    this.words, {
    super.key,
    required this.onPressed,
    this.icon,
    this.iconAfter,
    this.small = false,
    this.wide = false,
    this.label,
    this.focusNode,
  }) : kind = ButtonKind.danger,
       red = false;

  final String words;

  /// Null: it cannot be used yet. Say near it what is missing.
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final EmdIcon? icon, iconAfter;
  final bool small;

  /// Red words on a button that is not filled: it takes something away.
  final bool red;

  /// As wide as the page. In an [EmdFoot] or [EmdButtons] it is so by itself.
  final bool wide;
  final String? label;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.c, able = onPressed != null;
    final filled = able && (kind == ButtonKind.primary || kind == ButtonKind.danger);
    final ink = switch (kind) {
      _ when !able => c.muted,
      ButtonKind.primary || ButtonKind.danger => EmdColors.on,
      _ when red => c.redText,
      ButtonKind.quiet => c.actionText,
      ButtonKind.secondary => c.fg,
    };
    final style = (small ? EmdType.small : EmdType.text).semi
        .copyWith(color: ink, height: 1.25, letterSpacing: -.16)
        .inTongue(context);
    return SoftPress(
      onPressed: onPressed,
      label: label,
      e: small ? 4 : 5,
      deep: able ? 4 : 3,
      held: !able,
      flat: kind == ButtonKind.quiet && able,
      filled: filled,
      fill: filled ? (kind == ButtonKind.primary ? c.violet : c.danger) : null,
      focusNode: focusNode,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: small ? EmdSpace.target : 56, minWidth: wide ? double.infinity : 0),
        child: Padding(
          padding: small
              ? const EdgeInsets.symmetric(horizontal: 18, vertical: 6)
              : EdgeInsets.symmetric(horizontal: context.side < 24 ? 14 : 24, vertical: 8),
          child: DefaultTextStyle(
            style: style,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 10,
              children: [
                if (icon != null) Ic(icon!, size: small ? 14 : 16),
                Flexible(
                  child: WholeWords(child: Text(words, textAlign: TextAlign.center)),
                ),
                if (iconAfter != null) Ic(iconAfter!, size: small ? 14 : 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Buttons side by side, all equally wide. A round key keeps its size.
class EmdButtons extends StatelessWidget {
  const EmdButtons(this.children, {super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.gap,
      children: [for (final child in children) child is EmdButton ? Expanded(child: child) : Center(child: child)],
    ),
  );
}

/// The actions of a screen, in reach under the page. Give it to `EmdPage.foot`.
class EmdFoot extends StatelessWidget {
  const EmdFoot({super.key, required this.children, this.note});
  final List<Widget> children;

  /// One short line under the buttons.
  final String? note;

  /// Clear of the floating menu where there is one.
  double _below(BuildContext context) {
    final bar = TabBarRoom.of(context);
    return bar > 0 ? bar + 24 : 16 + context.safeBottom;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(context.side, 12, context.side, _below(context)),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ...children,
        if (note != null) Center(child: Words.small(note!, center: true)),
      ],
    ),
  );
}
