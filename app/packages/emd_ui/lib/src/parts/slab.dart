import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

import '../layout/side_by_side.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';

enum SlabTone { plain, violet, red }

/// One raised group. What lies in it is flat: rows, facts, a chart. This is how every list is drawn.
///
/// Rows bring their own space, so a slab of rows has little of its own. Anything else wants [EmdSlab.pad].
class EmdSlab extends StatelessWidget {
  const EmdSlab({
    super.key,
    required this.children,
    this.onPressed,
    this.label,
    this.choice = false,
    this.tone = SlabTone.plain,
  }) : _pad = false;
  const EmdSlab.pad({
    super.key,
    required this.children,
    this.onPressed,
    this.label,
    this.choice = false,
    this.tone = SlabTone.plain,
  }) : _pad = true;

  final List<Widget> children;

  /// The whole slab is one button. Then nothing in it can be pressed on its own.
  final VoidCallback? onPressed;

  /// The spoken name of the group.
  final String? label;

  /// The rows in it are a choice of one.
  final bool choice;

  /// Filled. At most one a screen, and never beside a filled button.
  final SlabTone tone;
  final bool _pad;

  static const _shape = ReliefShape.round(32);

  @override
  Widget build(BuildContext context) {
    final c = context.c, filled = tone != SlabTone.plain;
    final fill = switch (tone) {
      SlabTone.plain => null,
      SlabTone.violet => c.violet,
      SlabTone.red => c.alarm,
    };
    final pad = filled
        ? const EdgeInsets.all(24)
        : _pad
        ? const EdgeInsets.all(20)
        : const EdgeInsets.symmetric(horizontal: 20, vertical: 8);
    Widget body = Padding(
      padding: pad,
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
    if (filled) body = _OnFill(child: body);
    if (onPressed != null) {
      return SoftPress(
        onPressed: onPressed,
        label: label,
        e: 10,
        deep: 5,
        shape: _shape,
        filled: filled,
        fill: fill,
        child: body,
      );
    }
    final slab = Relief(up: true, e: 10, deep: 5, shape: _shape, fill: fill, child: body);
    if (label == null && !choice) return slab;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      role: choice ? SemanticsRole.radioGroup : null,
      child: slab,
    );
  }
}

/// White words on a filled slab.
class _OnFill extends StatelessWidget {
  const _OnFill({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => EmdScope(
    colors: context.c.onFill,
    still: context.still,
    outlined: context.outlined,
    side: context.side,
    child: DefaultTextStyle.merge(
      style: const TextStyle(color: EmdColors.on),
      child: child,
    ),
  );
}

/// Label and value lines: the plain facts of an order, a visit, a payment.
class EmdFactLines extends StatelessWidget {
  const EmdFactLines(this.lines, {super.key, this.total = false});
  final List<FactLine> lines;

  /// The last line is the sum: larger.
  final bool total;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final (i, l) in lines.indexed) _line(context, l, total && i == lines.length - 1)],
  );

  Widget _line(BuildContext context, FactLine l, bool sum) {
    final c = context.c, base = DefaultTextStyle.of(context).style;
    final size = sum ? base.copyWith(fontSize: 17, fontWeight: FontWeight.w700) : base;
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.only(top: sum ? 14 : 9, bottom: 9),
        child: SideBySide(
          top: true,
          gap: 20,
          start: Text(l.name, style: size.copyWith(color: sum ? c.fg : c.muted)),
          end: Text(
            l.value,
            textAlign: TextAlign.right,
            style: size.copyWith(color: l.tone.of(c), fontWeight: sum ? FontWeight.w700 : FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

@immutable
class FactLine {
  const FactLine(this.name, this.value, [this.tone = Tone.plain]);
  final String name, value;
  final Tone tone;
}

/// A round well with the initials of a person or a place.
class EmdAvatar extends StatelessWidget {
  const EmdAvatar(this.initials, {super.key, this.size = 46});

  /// For the one person a screen is about.
  const EmdAvatar.large(this.initials, {super.key}) : size = 92;
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Relief(
      dent: true,
      deep: size > 60 ? 5 : 3,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(context.c.well),
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: Text(
            initials,
            textScaler: TextScaler.noScaling,
            maxLines: 1,
            style: TextStyle(
              fontSize: size > 60 ? 28 : 14,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: size > 60 ? -.56 : 0,
              color: context.c.actionText,
            ),
          ),
        ),
      ),
    ),
  );
}
