import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'words.dart';

/// One message. Theirs is raised on the left, [mine] is pressed in on the right.
class EmdBubble extends StatelessWidget {
  const EmdBubble(this.words, {super.key, this.mine = false, this.icon, this.note, this.children = const [], this.say});
  final String words;

  /// Before the words when they name a file: a paper clip.
  final EmdIcon? icon;
  final bool mine;

  /// "9:12 AM, seen".
  final String? note;

  /// Under the words: a file, a card, a choice.
  final List<Widget> children;

  /// Who said it, for a screen reader: "Dr Rao: …" is read as one sentence.
  final String? say;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    const round = Radius.circular(26), tail = Radius.circular(8);
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: .82,
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          widthFactor: 1,
          child: Semantics(
            container: true,
            label: say,
            child: Relief(
              up: !mine,
              dent: mine,
              deep: 3,
              fill: mine ? EmdFill.flat(Color.alphaBlend(c.action.withValues(alpha: .14), c.well)) : null,
              shape: ReliefShape.corners(
                BorderRadius.only(
                  topLeft: round,
                  topRight: round,
                  bottomLeft: mine ? round : tail,
                  bottomRight: mine ? tail : round,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (words.isNotEmpty)
                      Text.rich(
                        TextSpan(
                          children: [
                            if (icon != null) ...[
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Ic(icon!, size: 16, color: c.muted),
                              ),
                              const TextSpan(text: ' '),
                            ],
                            TextSpan(text: words),
                          ],
                        ),
                        style: EmdType.text.copyWith(color: c.fg),
                      ),
                    ...children,
                    if (note != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(note!, style: EmdType.small.copyWith(color: c.muted)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A day or a remark between messages.
class EmdWhen extends StatelessWidget {
  const EmdWhen(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) => Center(child: Words.small(words, center: true));
}

/// The line at the foot of a chat: keys before and after the field.
class EmdTalkBar extends StatelessWidget {
  const EmdTalkBar({super.key, this.before = const [], required this.field, this.after = const []});
  final List<Widget> before, after;
  final Widget field;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(context.side, 12, context.side, 14 + context.safeBottom),
    child: Row(
      spacing: context.side < 24 ? 8 : 12,
      children: [
        ...before,
        Expanded(child: field),
        ...after,
      ],
    ),
  );
}
