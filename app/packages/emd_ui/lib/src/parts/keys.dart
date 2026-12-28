import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';

/// What a round key is there for. [solid] is violet and counts as the one filled button, [end] is red and hangs up.
enum KeyKind { raised, flat, solid, end }

/// A round key with one icon. [label] is what a screen reader says: name the thing, not the picture.
class EmdKey extends StatelessWidget {
  const EmdKey(
    this.icon, {
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = KeyKind.raised,
    this.on,
    this.news = false,
    this.size = 52,
    this.focusNode,
  });

  final EmdIcon icon;
  final String label;
  final VoidCallback? onPressed;
  final KeyKind kind;

  /// Makes it a switch.
  final bool? on;

  /// A violet dot: something new behind it. Say what in [label].
  final bool news;
  final double size;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = context.c, able = onPressed != null;
    final filled = able && (kind == KeyKind.solid || kind == KeyKind.end);
    final ink = switch (kind) {
      _ when !able => c.faint,
      KeyKind.solid || KeyKind.end => EmdColors.on,
      _ when on ?? false => c.actionText,
      _ => c.muted,
    };
    return SoftPress(
      onPressed: onPressed,
      label: label,
      role: on == null ? PressRole.button : PressRole.toggle,
      on: on,
      e: 6,
      flat: kind == KeyKind.flat,
      held: (on ?? false) || (!able && kind != KeyKind.flat),
      filled: filled,
      fill: filled ? (kind == KeyKind.solid ? c.violet : c.danger) : null,
      focusNode: focusNode,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Ic(icon, size: 20, color: ink),
            if (news) Positioned(top: size * .25 - 3, right: size * .25 - 3, child: const NewsDot()),
          ],
        ),
      ),
    );
  }
}

/// The violet dot with a rim in the colour of the sheet.
class NewsDot extends StatelessWidget {
  const NewsDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.c.action,
      border: Border.all(color: context.c.bg, width: 3),
    ),
  );
}

/// Goes back one page. Put it in the [EmdHead] of every page that is not the root of a tab.
class EmdBack extends StatelessWidget {
  const EmdBack({super.key, required this.label, this.onPressed, this.close = false});
  final String label;

  /// Left out, it pops the page.
  final VoidCallback? onPressed;

  /// A cross instead of an arrow, for a page that is a task of its own.
  final bool close;

  @override
  Widget build(BuildContext context) => EmdKey(
    close ? EmdIcons.xLg : EmdIcons.chevronLeft,
    label: label,
    onPressed: onPressed ?? () => Navigator.maybePop(context),
  );
}

/// One of [EmdKeys].
@immutable
class KeyItem {
  const KeyItem(this.label, {this.icon, this.obj, required this.onPressed, this.on, this.news = false, this.say});
  final String label;
  final EmdIcon? icon;
  final Obj? obj;
  final VoidCallback? onPressed;
  final bool? on;
  final bool news;

  /// The spoken name, if the word under the key is not enough.
  final String? say;
}

/// Round keys with a word under each. The whole group counts as one raised part.
class EmdKeys extends StatelessWidget {
  const EmdKeys(this.items, {super.key, this.columns = 4});
  final List<KeyItem> items;
  final int columns;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < items.length; i += columns)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (var k = i; k < i + columns; k++)
                Expanded(child: k < items.length ? _KeyWithWord(items[k]) : const SizedBox()),
            ],
          ),
        ),
    ],
  );
}

class _KeyWithWord extends StatelessWidget {
  const _KeyWithWord(this.item);
  final KeyItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.c, on = item.on ?? false;
    return Pressable(
      onPressed: item.onPressed,
      label: item.say ?? item.label,
      on: item.on,
      shape: const ReliefShape.round(24),
      builder: (context, down) => Column(
        children: [
          Relief(
            up: !down && !on,
            dent: down || on,
            e: 6,
            quick: down,
            shape: const ReliefShape.pill(),
            fill: EmdFill.flat(on || down ? c.well : c.bg),
            child: SizedBox.square(
              dimension: 62,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (item.obj != null) EmdObject(item.obj!, size: 38),
                  if (item.icon != null) Ic(item.icon!, size: 22, color: on ? c.actionText : c.muted),
                  if (item.news) const Positioned(top: 12, right: 12, child: NewsDot()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.label,
            textAlign: TextAlign.center,
            style: EmdType.small.copyWith(
              height: 1.25,
              color: on ? c.actionText : c.fg,
              fontWeight: on ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    );
  }
}
