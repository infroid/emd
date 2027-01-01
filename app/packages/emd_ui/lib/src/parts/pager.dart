import 'package:flutter/widgets.dart';

import '../icons/emd_icons.dart';
import '../tokens/colors.dart';
import '../tokens/space.dart';
import 'keys.dart';
import 'words.dart';

/// What a long table says. An app with tables hands its words in once, above its pages ([TableScope]).
@immutable
class TableWords {
  const TableWords({
    this.range = _range,
    this.all = _all,
    this.before = 'Page before',
    this.next = 'Next page',
    this.sort = _sort,
    this.sortedUp = _up,
    this.sortedDown = _down,
  });

  /// "26 to 50 of 312"
  final String Function(int from, int to, int of) range;

  /// Under the last line on a phone: nothing more comes.
  final String Function(int count) all;
  final String before, next;

  /// What a screen reader says at the name of a column: what a press does, and how the lines stand now.
  final String Function(String column) sort, sortedUp, sortedDown;

  static String _range(int from, int to, int of) => '$from to $to of $of';
  static String _all(int count) => 'All $count shown';
  static String _sort(String column) => 'Sort by $column';
  static String _up(String column) => '$column, sorted up';
  static String _down(String column) => '$column, sorted down';
}

class TableScope extends InheritedWidget {
  const TableScope({super.key, required this.words, required super.child});
  final TableWords words;

  static TableWords of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TableScope>()?.words ?? const TableWords();

  @override
  bool updateShouldNotify(TableScope old) => old.words != words;
}

/// Under a long table: which lines are shown, of how many, and a page back or on. [EmdTable] brings its own.
class EmdPager extends StatelessWidget {
  const EmdPager({super.key, required this.from, required this.of, required this.onChanged, this.size = page});

  /// A table of fewer lines is quicker to scroll than to turn over.
  static const long = 50;
  static const page = 25;

  /// The first line that is shown, counted from 0, and all there are.
  final int from, of;

  /// How many on one page.
  final int size;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final w = TableScope.of(context), to = from + size < of ? from + size : of;
    return Padding(
      padding: const EdgeInsets.only(top: EmdSpace.s),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 4,
        children: [
          Flexible(
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(right: EmdSpace.s),
                child: Words.small(w.range(from + 1, to, of), digits: true, tone: Tone.muted),
              ),
            ),
          ),
          EmdKey(
            EmdIcons.chevronLeft,
            kind: KeyKind.flat,
            size: EmdSpace.target,
            label: w.before,
            onPressed: from == 0 ? null : () => onChanged(from > size ? from - size : 0),
          ),
          EmdKey(
            EmdIcons.chevronRight,
            kind: KeyKind.flat,
            size: EmdSpace.target,
            label: w.next,
            onPressed: to == of ? null : () => onChanged(from + size),
          ),
        ],
      ),
    );
  }
}
