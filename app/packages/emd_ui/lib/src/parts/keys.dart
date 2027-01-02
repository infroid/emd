import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';
import 'rings.dart';
import 'tip.dart';

/// What a round key is there for. [solid] is violet and counts as the one filled button, [end] is red and hangs up.
enum KeyKind { raised, flat, solid, end }

/// A round key with one icon. [label] is what a screen reader says, and what a mouse sees under it: name the thing, not the picture.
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
  }) : letters = null;

  /// One or two letters instead of an icon: "EN" for the language.
  const EmdKey.letters(String this.letters, {super.key, required this.label, required this.onPressed, this.focusNode})
    : icon = null,
      kind = KeyKind.raised,
      on = null,
      news = false,
      size = 52;

  final EmdIcon? icon;
  final String? letters;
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
    return EmdTip(
      label,
      child: SoftPress(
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
              if (icon case final icon?) Ic(icon, size: 20, color: ink),
              if (letters case final letters?)
                Text(
                  letters,
                  style: EmdType.small.copyWith(color: ink, fontWeight: FontWeight.w700),
                ),
              if (news) Positioned(top: size * .25 - 3, right: size * .25 - 3, child: const NewsDot()),
            ],
          ),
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
  const KeyItem(
    this.label, {
    this.icon,
    this.obj,
    this.sub,
    this.tone = Tone.muted,
    required this.onPressed,
    this.on,
    this.news = false,
    this.say,
  });
  final String label;
  final EmdIcon? icon;
  final Obj? obj;

  /// Only when it changes what you do next, in the colour of [tone]. With [Tone.bad] the name is red too.
  final String? sub;
  final Tone tone;
  final VoidCallback? onPressed;
  final bool? on;
  final bool news;

  /// The spoken name, if the word under the key is not enough.
  final String? say;
}

/// Round keys with a word under each. The whole group counts as one raised part.
///
/// [EmdKeys.big] is for things you choose by sight: three to a row, each an object.
class EmdKeys extends StatelessWidget {
  const EmdKeys(this.items, {super.key, this.columns = 4, this.least = 0}) : big = false;
  const EmdKeys.big(this.items, {super.key, this.columns = 3}) : big = true, least = 0;
  final List<KeyItem> items;
  final int columns;

  /// The least width of a place at usual letters, for a long list of keys: with large letters fewer stand in a row.
  final double least;
  final bool big;

  @override
  Widget build(BuildContext context) => EmdGrid(
    columns: columns,
    least: least,
    children: [for (final item in items) _KeyWithWord(item, big: big)],
  );
}

/// The tick on a chosen key, so that it is clear without the colour.
class _Chosen extends StatelessWidget {
  const _Chosen();

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.c.action,
      border: Border.all(color: context.c.bg, width: 3),
    ),
    child: const Ic(EmdIcons.check2, size: 13, color: EmdColors.on),
  );
}

class _KeyWithWord extends StatelessWidget {
  const _KeyWithWord(this.item, {required this.big});
  final KeyItem item;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final c = context.c, on = item.on ?? false;
    return Pressable(
      onPressed: item.onPressed,
      label: item.say ?? (item.sub == null ? item.label : '${item.label}, ${item.sub}'),
      on: item.on,
      shape: const ReliefShape.round(24),
      builder: (context, down) => Column(
        children: [
          Relief(
            up: !down && !on,
            dent: down || on,
            e: big ? 8 : 6,
            quick: down,
            edge: context.keyEdge,
            shape: const ReliefShape.pill(),
            fill: EmdFill.flat(on || down ? c.well : c.bg),
            child: SizedBox.square(
              dimension: big ? 88 : 62,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (item.obj != null) _object(item.obj!),
                  if (item.icon != null) Ic(item.icon!, size: big ? 30 : 22, color: on ? c.actionText : c.muted),
                  if (item.news) Positioned(top: big ? 6 : 12, right: big ? 6 : 12, child: const NewsDot()),
                  if (on) const Positioned(top: -2, right: -2, child: _Chosen()),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          WholeWords(
            child: Text(item.label, textAlign: TextAlign.center, style: _style(c, on).inTongue(context)),
          ),
          if (item.sub != null)
            Text(
              item.sub!,
              textAlign: TextAlign.center,
              style: EmdType.small.copyWith(height: 1.25, color: item.tone.of(c)),
            ),
        ],
      ),
    );
  }

  Widget _object(Obj obj) {
    final size = big ? 60.0 : 42.0;
    return obj.isFace ? ClipOval(child: EmdObject(obj, size: big ? 76 : 52)) : EmdObject(obj, size: size);
  }

  TextStyle _style(EmdColors c, bool on) {
    final base = big ? EmdType.text.semi.copyWith(letterSpacing: -.16) : EmdType.small;
    return base.copyWith(
      height: 1.25,
      color: item.tone == Tone.bad ? c.redText : (on ? c.actionText : c.fg),
      fontWeight: on ? FontWeight.w700 : null,
    );
  }
}
