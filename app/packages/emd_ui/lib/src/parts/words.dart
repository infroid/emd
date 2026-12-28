import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../layout/balanced.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/type.dart';

/// Words in one of the six sizes. A screen never writes a text style of its own.
///
/// `Words.small('Taken 8:05 AM', tone: Tone.muted)`. [strong] is for a name or a number inside other words.
class Words extends StatelessWidget {
  const Words(
    this.data, {
    super.key,
    this.tone = Tone.plain,
    this.strong = false,
    this.center = false,
    this.lines,
    this.lang,
  }) : _style = EmdType.text,
       _heading = false;
  const Words.small(
    this.data, {
    super.key,
    this.tone = Tone.muted,
    this.strong = false,
    this.center = false,
    this.lines,
    this.lang,
  }) : _style = EmdType.small,
       _heading = false;

  /// A heading inside the page.
  const Words.head(this.data, {super.key, this.tone = Tone.plain, this.center = false, this.lines, this.lang})
    : _style = EmdType.head,
      strong = false,
      _heading = true;

  /// The one sentence a page is about.
  const Words.title(this.data, {super.key, this.tone = Tone.plain, this.center = false, this.lines, this.lang})
    : _style = EmdType.title,
      strong = false,
      _heading = true;
  const Words.page(this.data, {super.key, this.tone = Tone.plain, this.center = false, this.lines, this.lang})
    : _style = EmdType.page,
      strong = false,
      _heading = true;

  /// Id numbers.
  const Words.code(this.data, {super.key, this.tone = Tone.plain, this.center = false, this.lines, this.lang})
    : _style = EmdType.mono,
      strong = false,
      _heading = false;

  final String data;
  final Tone tone;
  final bool strong, center;

  /// The most lines, for a name that may be long. Left out, all words show.
  final int? lines;

  /// The language of the words, when it is not that of the app: a screen reader then says them right.
  final String? lang;
  final TextStyle _style;
  final bool _heading;

  @override
  Widget build(BuildContext context) {
    final style = _style.copyWith(color: tone.of(context.c), fontWeight: strong ? FontWeight.w700 : null);
    final locale = lang == null ? null : Locale(lang!);
    Widget words = Text(
      data,
      style: style,
      textAlign: center ? TextAlign.center : null,
      maxLines: lines,
      overflow: lines == null ? null : TextOverflow.ellipsis,
      locale: locale,
    );
    if (center) words = Balanced(child: words);
    return _heading ? Semantics(header: true, child: words) : words;
  }
}

/// Words that do something when you tap them. Small, violet, and still 44 high to a finger.
class WordLink extends StatelessWidget {
  const WordLink(this.data, {super.key, required this.onPressed, this.label});
  final String data;
  final VoidCallback? onPressed;

  /// The spoken name, when the words alone do not say what they are about.
  final String? label;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    label: label,
    shape: const ReliefShape.round(10),
    builder: (context, down) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        alignment: Alignment.centerRight,
        child: Text(
          data,
          textAlign: TextAlign.right,
          style: EmdType.small.semi.copyWith(color: context.c.actionText.withValues(alpha: down ? .6 : 1)),
        ),
      ),
    ),
  );
}

/// The line under a dial that opens the list behind it: "2 of 7 taken". Quiet, with an arrow, as wide as the page.
class EmdUnder extends StatelessWidget {
  const EmdUnder(this.data, {super.key, required this.onPressed, this.label, this.lead, this.tone = Tone.muted});
  final String data;
  final VoidCallback? onPressed;
  final String? label;

  /// In front of the words, which are small then: a few faces.
  final Widget? lead;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Pressable(
      onPressed: onPressed,
      label: label,
      shape: const ReliefShape.round(16),
      builder: (context, down) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            ?lead,
            Flexible(
              child: Text(
                data,
                textAlign: lead == null ? TextAlign.center : TextAlign.start,
                style: (lead == null ? EmdType.text : EmdType.small).copyWith(
                  color: tone.of(context.c).withValues(alpha: down ? .6 : 1),
                ),
              ),
            ),
            Ic(EmdIcons.chevronRight, size: 12, color: context.c.faint),
          ],
        ),
      ),
    ),
  );
}
