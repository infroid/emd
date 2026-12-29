import 'package:flutter/widgets.dart';

import '../tokens/space.dart';
import 'pager.dart';
import 'row.dart';
import 'slab.dart';
import 'words.dart';

/// The rows of a phone. A long list begins with one page and gets the next one before somebody reaches its end.
class GrowingList extends StatefulWidget {
  const GrowingList({super.key, required this.label, required this.count, required this.row});
  final String? label;
  final int count;
  final EmdRow Function(int i) row;

  @override
  State<GrowingList> createState() => _GrowingListState();
}

class _GrowingListState extends State<GrowingList> {
  int _shown = EmdPager.page;
  ScrollPosition? _scroll;

  bool get _long => widget.count >= EmdPager.long;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final now = Scrollable.maybeOf(context)?.position;
    if (now == _scroll) return;
    _scroll?.removeListener(_look);
    _scroll = now?..addListener(_look);
  }

  @override
  void didUpdateWidget(GrowingList old) {
    super.didUpdateWidget(old);
    if (widget.count != old.count) _shown = EmdPager.page;
  }

  @override
  void dispose() {
    _scroll?.removeListener(_look);
    super.dispose();
  }

  /// Fewer than one screen of rows is left below the edge.
  void _look() {
    if (!_long || _shown >= widget.count || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final end = box.localToGlobal(Offset(0, box.size.height)).dy;
    if (end < MediaQuery.sizeOf(context).height * 2) setState(() => _shown += EmdPager.page);
  }

  @override
  Widget build(BuildContext context) {
    // without a scroll there is nothing that could ask for more
    final all = !_long || _scroll == null || _shown >= widget.count;
    final slab = EmdSlab(
      label: widget.label,
      children: [for (var i = 0; i < (all ? widget.count : _shown); i++) widget.row(i)],
    );
    if (!_long) return slab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        slab,
        if (all)
          Padding(
            padding: const EdgeInsets.only(top: EmdSpace.gap),
            child: Words.small(TableScope.of(context).all(widget.count), center: true),
          ),
      ],
    );
  }
}
