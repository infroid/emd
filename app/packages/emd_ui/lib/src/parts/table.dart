import 'package:flutter/widgets.dart';

import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'row.dart';
import 'slab.dart';

/// One column of an [EmdTable].
@immutable
class EmdCol<T> {
  const EmdCol(this.name, this.cell, {this.flex = 2, this.end = false, this.from = 0});

  /// Above the column. Empty for a face or a mark that needs none.
  final String name;
  final Widget Function(T row) cell;
  final int flex;

  /// Numbers stand at the right edge, so that they can be compared.
  final bool end;

  /// Left out while the table is narrower than this.
  final double from;
}

/// Many of the same: patients, samples, bills. On a computer a table, where the room is short the rows of a list.
class EmdTable<T> extends StatelessWidget {
  const EmdTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.row,
    this.onOpen,
    this.isOpen,
    this.say,
    this.label,
  });
  final List<EmdCol<T>> columns;
  final List<T> rows;

  /// The same thing as one line of a list, for a phone.
  final EmdRow Function(T row) row;
  final ValueChanged<T>? onOpen;

  /// The line that is shown beside the table now.
  final bool Function(T row)? isOpen;

  /// The spoken name of a line. Left out, its words are read.
  final String Function(T row)? say;
  final String? label;

  /// Below this there is no room for a table.
  static const least = 560.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < least) return EmdSlab(label: label, children: [for (final r in rows) row(r)]);
      final shown = [
        for (final c in columns)
          if (c.from <= box.maxWidth) c,
      ];
      return EmdSlab(
        label: label,
        children: [
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: _line(shown, (c) => EmdCell.head(c.name, end: c.end)),
            ),
          ),
          for (final r in rows) _row(context, shown, r),
        ],
      );
    },
  );

  Widget _row(BuildContext context, List<EmdCol<T>> shown, T r) {
    final open = isOpen?.call(r) ?? false;
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: _line(shown, (c) => c.cell(r))),
    );
    if (onOpen == null) return MergeSemantics(child: line);
    return Pressable(
      onPressed: () => onOpen!(r),
      label: say?.call(r),
      on: isOpen == null ? null : open,
      shape: const ReliefShape.round(18),
      ringGap: -3,
      builder: (context, down) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -12,
            right: -12,
            top: 1,
            bottom: 1,
            child: Relief(
              dent: down || open,
              deep: 3,
              quick: true,
              shape: const ReliefShape.round(18),
              fill: EmdFill.flat(down || open ? context.c.well : context.c.well.withValues(alpha: 0)),
            ),
          ),
          line,
        ],
      ),
    );
  }

  Widget _line(List<EmdCol<T>> shown, Widget Function(EmdCol<T> c) cell) => Row(
    spacing: 14,
    children: [
      for (final c in shown)
        Expanded(
          flex: c.flex,
          child: Align(alignment: c.end ? Alignment.centerRight : Alignment.centerLeft, child: cell(c)),
        ),
    ],
  );
}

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
  const EmdCell.head(this.words, {super.key, this.end = false})
    : _head = true,
      sub = null,
      tone = Tone.muted,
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
