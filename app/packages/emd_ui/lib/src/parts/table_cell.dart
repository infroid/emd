import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'pager.dart';

/// Words or a number in a table, with a quiet second line.
class EmdCell extends StatelessWidget {
  const EmdCell(
    this.words, {
    super.key,
    this.sub,
    this.tone = Tone.plain,
    this.subTone = Tone.muted,
    this.strong = false,
    this.end = false,
  }) : _head = false;
  const EmdCell.head(this.words, {super.key, this.end = false, this.tone = Tone.muted})
    : _head = true,
      sub = null,
      subTone = Tone.muted,
      strong = false;
  final String words;
  final String? sub;
  final Tone tone, subTone;

  /// The name of the line.
  final bool strong;
  final bool end;
  final bool _head;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final main = Text(
      words,
      maxLines: _head ? 1 : 2,
      overflow: TextOverflow.ellipsis,
      textAlign: end ? TextAlign.right : null,
      style: (strong ? EmdType.small.strong : (_head ? EmdType.small : EmdType.small.semi)).digits.copyWith(
        color: tone.of(c),
        height: 1.3,
      ),
    );
    if (sub == null) return main;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        main,
        Text(
          sub!,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: EmdType.small.digits.copyWith(color: subTone.of(c), height: 1.3),
        ),
      ],
    );
  }
}

/// The name of a column that puts the lines in order. The arrow says which way they go now.
class SortHead extends StatefulWidget {
  const SortHead(this.name, {super.key, required this.end, required this.down, required this.onPressed});
  final String name;
  final bool end;

  /// Null: the lines are not in the order of this column.
  final bool? down;
  final VoidCallback onPressed;

  @override
  State<SortHead> createState() => _SortHeadState();
}

class _SortHeadState extends State<SortHead> {
  /// The mouse is over it: a pale arrow says that a press does something.
  bool _near = false;

  @override
  Widget build(BuildContext context) {
    final SortHead(:name, :end, :down, :onPressed) = widget;
    final w = TableScope.of(context), c = context.c, on = down != null;
    final arrow = Ic(
      down ?? false ? EmdIcons.arrowDown : EmdIcons.arrowUp,
      size: 13,
      color: on ? c.actionText : c.muted.withValues(alpha: .6),
    );
    final head = Pressable(
      onPressed: onPressed,
      label: switch (down) {
        null => w.sort(name),
        false => w.sortedUp(name),
        true => w.sortedDown(name),
      },
      shape: const ReliefShape.round(10),
      ringGap: -3,
      builder: (context, pressed) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: EmdSpace.target),
        child: Row(
          mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
          spacing: 5,
          children: [
            if ((on || _near) && end) arrow,
            Flexible(
              child: Opacity(
                opacity: pressed ? .6 : 1,
                child: EmdCell.head(name, end: end, tone: on ? Tone.act : Tone.muted),
              ),
            ),
            if ((on || _near) && !end) arrow,
          ],
        ),
      ),
    );
    return MouseRegion(
      opaque: false,
      onEnter: (_) => setState(() => _near = true),
      onExit: (_) => setState(() => _near = false),
      child: head,
    );
  }
}
