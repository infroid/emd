import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import 'growing_list.dart';
import 'pager.dart';
import 'row.dart';
import 'slab.dart';
import 'table_cell.dart';

/// One column of an [EmdTable].
@immutable
class EmdCol<T> {
  const EmdCol(this.name, this.cell, {this.flex = 2, this.end = false, this.from = 0, this.by});

  /// Above the column. Empty for a face or a mark that needs none.
  final String name;
  final Widget Function(T row) cell;
  final int flex;

  /// Numbers stand at the right edge, so that they can be compared.
  final bool end;

  /// Left out while the table is narrower than this.
  final double from;

  /// What the lines can be put in order by. Then a press on [name] does it: up, down, and the third time as the page had them.
  final Comparable<Object?> Function(T row)? by;
  bool get sorts => by != null;
}

/// Many of the same: patients, samples, bills. On a computer a table, where the room is short the rows of a list.
///
/// From [long] lines on it comes in pages of [page] with an [EmdPager]. The list on a phone grows by itself while somebody scrolls.
class EmdTable<T> extends StatefulWidget {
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
  State<EmdTable<T>> createState() => _EmdTableState<T>();
}

class _EmdTableState<T> extends State<EmdTable<T>> {
  /// The first line of the page that is shown.
  int _from = 0;

  /// The column that puts the lines in order, by its name. Null: as the page has them.
  String? _by;
  bool _down = false;

  @override
  void didUpdateWidget(EmdTable<T> old) {
    super.didUpdateWidget(old);
    // somebody searched or chose: what they look for is on the first page
    if (widget.rows.length != old.rows.length) _from = 0;
  }

  void _sort(EmdCol<T> column) {
    setState(() {
      _from = 0;
      if (_by != column.name) {
        _by = column.name;
        _down = false;
      } else if (!_down) {
        _down = true;
      } else {
        _by = null;
      }
    });
  }

  /// Turns the page over, and begins at its top.
  void _turn(int from) {
    setState(() => _from = from);
    final slow = context.still ? Duration.zero : const Duration(milliseconds: 200);
    Scrollable.ensureVisible(context, duration: slow, curve: Curves.easeOut);
  }

  List<T> get _inOrder {
    final by = widget.columns.where((c) => c.name == _by).firstOrNull?.by;
    if (by == null) return widget.rows;
    // lines that are equal stay as the page had them
    final all = widget.rows.indexed.toList();
    all.sort((a, b) {
      final order = by(a.$2).compareTo(by(b.$2));
      return order == 0 ? a.$1.compareTo(b.$1) : (_down ? -order : order);
    });
    return [for (final (_, r) in all) r];
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < EmdTable.least) {
        return GrowingList(label: widget.label, count: widget.rows.length, row: (i) => widget.row(widget.rows[i]));
      }
      final shown = [
        for (final c in widget.columns)
          if (c.from <= box.maxWidth) c,
      ];
      final all = _inOrder, long = all.length >= EmdPager.long;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EmdSlab(
            label: widget.label,
            children: [
              _heads(shown),
              Shortcuts(
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.arrowDown): DirectionalFocusIntent(TraversalDirection.down),
                  SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(TraversalDirection.up),
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final r in long ? all.skip(_from).take(EmdPager.page) : all) _row(context, shown, r)],
                ),
              ),
            ],
          ),
          if (long) EmdPager(from: _from, of: all.length, onChanged: _turn),
        ],
      );
    },
  );

  Widget _heads(List<EmdCol<T>> shown) {
    final sorts = shown.any((c) => c.sorts);
    return Padding(
      padding: sorts ? EdgeInsets.zero : const EdgeInsets.only(top: 6, bottom: 2),
      child: _line(
        shown,
        (c) => !c.sorts
            ? ExcludeSemantics(child: EmdCell.head(c.name, end: c.end))
            : SortHead(c.name, end: c.end, down: c.name == _by ? _down : null, onPressed: () => _sort(c)),
      ),
    );
  }

  Widget _row(BuildContext context, List<EmdCol<T>> shown, T r) {
    final open = widget.isOpen?.call(r) ?? false, onOpen = widget.onOpen;
    final line = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 50),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: _line(shown, (c) => c.cell(r))),
    );
    if (onOpen == null) return MergeSemantics(child: line);
    return Pressable(
      onPressed: () => onOpen(r),
      label: widget.say?.call(r),
      on: widget.isOpen == null ? null : open,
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
