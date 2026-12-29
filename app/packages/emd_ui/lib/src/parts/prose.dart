import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

enum ProseKind { head, part, words, points, quote }

/// One piece of [EmdProse].
@immutable
class ProsePart {
  const ProsePart(String words) : this._(ProseKind.words, words);
  const ProsePart.head(String words) : this._(ProseKind.head, words);

  /// A heading under a heading.
  const ProsePart.part(String words) : this._(ProseKind.part, words);
  const ProsePart.points(this.points) : kind = ProseKind.points, words = '';

  /// What somebody wrote or said, word for word.
  const ProsePart.quote(String words) : this._(ProseKind.quote, words);
  const ProsePart._(this.kind, this.words) : points = const [];
  final ProseKind kind;
  final String words;
  final List<String> points;
}

/// Whole paragraphs: a letter, what the law wants, an article. Anything shorter than three sentences is an `EmdNote` or `EmdPoints`.
/// The headings are real ones, so that a screen reader can jump. No line gets longer than an eye can follow.
class EmdProse extends StatelessWidget {
  const EmdProse(this.parts, {super.key, this.lang});
  final List<ProsePart> parts;

  /// The language of the words, when it is not that of the app.
  final String? lang;

  static const _widest = 560.0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _widest),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p) in parts.indexed)
            Padding(
              padding: EdgeInsets.only(
                top: switch (p.kind) {
                  _ when i == 0 => 0,
                  ProseKind.head => EmdSpace.group,
                  ProseKind.part => EmdSpace.slab,
                  _ => 12,
                },
              ),
              child: _draw(context, p),
            ),
        ],
      ),
    ),
  );

  Widget _draw(BuildContext context, ProsePart p) {
    final c = context.c, text = EmdType.text.copyWith(color: c.fg, height: 1.6).inTongue(context, lang: lang);
    Widget words(String words, [TextStyle? style]) =>
        Text(words, style: style ?? text, locale: lang == null ? null : Locale(lang!));
    Widget heading(TextStyle style) => Semantics(
      header: true,
      child: words(p.words, style.copyWith(color: c.fg).inTongue(context, lang: lang)),
    );
    return switch (p.kind) {
      ProseKind.head => heading(EmdType.title),
      ProseKind.part => heading(EmdType.head),
      ProseKind.words => words(p.words),
      ProseKind.points => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: EmdSpace.s,
        children: [
          for (final one in p.points)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                ExcludeSemantics(child: words('•', text.copyWith(color: c.muted))),
                Expanded(child: words(one)),
              ],
            ),
        ],
      ),
      ProseKind.quote => Relief(
        dent: true,
        shape: const ReliefShape.round(26),
        fill: EmdFill.flat(c.well),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: EmdSpace.gap),
          child: words(p.words),
        ),
      ),
    };
  }
}
