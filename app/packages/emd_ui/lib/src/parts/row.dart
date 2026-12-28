import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../layout/side_by_side.dart';
import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';
import 'pickers.dart';
import 'tick.dart';

/// One line of a list. Lies flat in an [EmdSlab].
///
/// A row that opens something ends in an arrow. One that acts at once has none, and its name turns violet ([acts]).
/// [picked] makes it a choice with a tick. One short [sub] line is enough: move the rest to the page behind it.
class EmdRow extends StatelessWidget {
  const EmdRow(
    this.title, {
    super.key,
    this.fact,
    this.sub,
    this.subTone = Tone.muted,
    this.under = const [],
    this.icon,
    this.obj,
    this.lead,
    this.value,
    this.unit,
    this.valueSub,
    this.valueTone = Tone.plain,
    this.when,
    this.end,
    this.onPressed,
    this.acts = false,
    this.opens,
    this.danger = false,
    this.picked,
    this.many = false,
    this.news,
    this.say,
    this.lang,
  });

  final String title;

  /// What to choose by, strong and above [sub]: "Today, 4:30 PM". With it [subTone] is about this line, and [sub] stays quiet.
  final String? fact;
  final String? sub;

  /// [Tone.warn] or [Tone.bad] when the line is about something to watch or something wrong.
  final Tone subTone;

  /// More lines under [sub], for a row that a decision hangs on: when a dose is due, how much, what changed.
  final List<Widget> under;
  final EmdIcon? icon;

  /// One kind of front for all rows of a slab, so that the names line up.
  final Obj? obj;

  /// Any part in front: an [EmdAvatar], an `EmdLeaf`.
  final Widget? lead;

  /// The number on the right.
  final String? value, unit;

  /// One word under the number: "lowest".
  final String? valueSub;
  final Tone valueTone;

  /// A time or a day on the right, quiet, with the arrow after it. On a small phone with large letters it stands under the name, which would
  /// shrink otherwise.
  final String? when;

  /// A switch, a stepper, a status, a small dial, a line or a leaf on the right.
  final Widget? end;

  final VoidCallback? onPressed;

  /// It does something at once instead of opening a page.
  final bool acts;

  /// Whether it ends in an arrow, where that is not plain from [onPressed]: in a slab that is one button as a whole, or beside an [end] that only shows something.
  final bool? opens;

  /// Takes something away.
  final bool danger;
  final bool? picked;

  /// More than one row can be picked: square ticks.
  final bool many;

  /// Of a message: true stands out, false steps back because it was read.
  final bool? news;

  /// The spoken name. Left out, all the words of the row are read.
  final String? say;

  /// The language of [title], if it is not that of the app.
  final String? lang;

  @override
  Widget build(BuildContext context) {
    if (onPressed == null) {
      final line = Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _body(context));
      return _tall(end == null ? MergeSemantics(child: line) : line);
    }
    final pick = picked;
    return Pressable(
      onPressed: onPressed,
      label: say,
      role: pick == null ? PressRole.button : (many ? PressRole.checkbox : PressRole.radio),
      on: pick,
      shape: const ReliefShape.round(24),
      ringGap: -3,
      buzz: many,
      builder: (context, down) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -12,
            right: -12,
            top: 0,
            bottom: 0,
            child: Relief(
              dent: down,
              deep: 3,
              quick: true,
              shape: const ReliefShape.round(24),
              fill: EmdFill.flat(down ? context.c.well : context.c.well.withValues(alpha: 0)),
            ),
          ),
          _tall(Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _body(context))),
        ],
      ),
    );
  }

  Widget _tall(Widget line) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 68),
    child: Center(heightFactor: 1, child: line),
  );

  Widget _body(BuildContext context) {
    final c = context.c, small = context.side < 24;
    final front =
        lead ??
        (obj != null
            ? EmdObject(obj!, size: 46)
            : icon != null
            ? SizedBox(
                width: 26,
                child: Center(child: Ic(icon!, color: danger ? c.redText : c.muted)),
              )
            : null);
    return Row(
      spacing: small ? 12 : 14,
      children: [
        ?front,
        Expanded(
          child: SideBySide(
            start: _words(context),
            end: _right(context),
            gap: small ? 12 : 14,
            // its two keys keep their size on the smallest phone
            most: end is EmdStepper ? .75 : .6,
          ),
        ),
      ],
    );
  }

  bool _whenBelow(BuildContext context) =>
      when != null && context.side < 24 && MediaQuery.textScalerOf(context).scale(10) > 12;

  Widget _words(BuildContext context) {
    final c = context.c, violet = !danger && ((picked ?? false) || (acts && picked == null));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        WholeWords(
          child: Text(
            title,
            locale: lang == null ? null : Locale(lang!),
            style: (news ?? false ? EmdType.text.strong : EmdType.text.semi)
                .copyWith(
                  height: 1.35,
                  letterSpacing: -.16,
                  color: danger ? c.redText : (violet ? c.actionText : (news ?? true ? c.fg : c.muted)),
                )
                .inTongue(context, lang: lang),
          ),
        ),
        if (fact != null)
          Text(
            fact!,
            style: (subTone == Tone.muted ? EmdType.small.strong : EmdType.small).copyWith(color: subTone.of(c)),
          ),
        if (sub != null)
          WholeWords(
            child: Text(sub!, style: EmdType.small.copyWith(color: (fact == null ? subTone : Tone.muted).of(c))),
          ),
        ...under,
        if (_whenBelow(context)) Text(when!, style: EmdType.small.digits.copyWith(color: c.muted)),
      ],
    );
  }

  Widget _right(BuildContext context) {
    final c = context.c, small = context.side < 24;
    final arrow = opens ?? (onPressed != null && end == null && picked == null && !acts);
    final unitText = EmdType.small.copyWith(color: c.muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        if (value != null)
          Flexible(
            child: Text.rich(
              TextSpan(
                text: value,
                children: [
                  if (unit != null) TextSpan(text: small ? '\n$unit' : ' $unit', style: unitText),
                  if (valueSub != null) TextSpan(text: '\n$valueSub', style: unitText),
                ],
              ),
              textAlign: TextAlign.right,
              style: EmdType.text.strong.digits.copyWith(letterSpacing: -.24, color: valueTone.of(c)),
            ),
          ),
        if (when != null && !_whenBelow(context))
          Flexible(
            child: Text(
              when!,
              textAlign: TextAlign.right,
              style: EmdType.small.digits.copyWith(color: c.muted),
            ),
          ),
        if (end != null) Flexible(child: end!),
        if (picked != null) EmdTick(on: picked!, square: many),
        if (arrow) Ic(EmdIcons.chevronRight, size: 14, color: c.faint),
      ],
    );
  }
}
