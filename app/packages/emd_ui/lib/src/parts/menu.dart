import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';

@immutable
class MenuItem {
  const MenuItem(this.words, {required this.icon, required this.onPressed, this.danger = false});
  final String words;
  final EmdIcon icon;
  final VoidCallback onPressed;
  final bool danger;
}

/// A short list under the key that was pressed: the things you do rarely. [context] is that of the key.
Future<void> showEmdMenu(BuildContext context, {required String close, required List<MenuItem> items}) {
  final key = context.findRenderObject()! as RenderBox,
      over = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final at = key.localToGlobal(Offset(key.size.width, key.size.height), ancestor: over);
  return Navigator.of(context).push<void>(
    _MenuRoute(items: items, close: close, top: at.dy + 8, right: over.size.width - at.dx, still: context.still),
  );
}

class _MenuRoute extends PopupRoute<void> {
  _MenuRoute({required this.items, required this.close, required this.top, required this.right, required this.still});
  final List<MenuItem> items;
  final String close;
  final double top, right;
  final bool still;

  @override
  bool get barrierDismissible => true;
  @override
  String get barrierLabel => close;
  @override
  Color? get barrierColor => null;
  @override
  Duration get transitionDuration => still ? EmdMotion.fade : EmdMotion.move;
  @override
  Duration get reverseTransitionDuration => still ? EmdMotion.fade : const Duration(milliseconds: 200);

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    final menu = _MenuBox(
      items: items,
      onPick: (item) {
        Navigator.of(context).pop();
        item.onPressed();
      },
    );
    return Stack(
      children: [
        Positioned(
          top: top,
          right: right < 20 ? 20 : right,
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: const Interval(0, .4)),
            child: still
                ? menu
                : ScaleTransition(
                    alignment: Alignment.topRight,
                    scale: Tween(
                      begin: .82,
                      end: 1.0,
                    ).animate(CurvedAnimation(parent: animation, curve: EmdMotion.spring)),
                    child: menu,
                  ),
          ),
        ),
      ],
    );
  }
}

class _MenuBox extends StatelessWidget {
  const _MenuBox({required this.items, required this.onPick});
  final List<MenuItem> items;
  final ValueChanged<MenuItem> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Container(
        constraints: BoxConstraints(minWidth: 220, maxWidth: MediaQuery.sizeOf(context).width - 40),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Color.alphaBlend(c.faceHi.withValues(alpha: .6), c.bg),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: c.edge.withValues(alpha: context.outlined ? 1 : .3)),
          boxShadow: [BoxShadow(color: c.shade, offset: const Offset(8, 14), blurRadius: 40)],
        ),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final (i, item) in items.indexed) _line(context, item, i == 0)],
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, MenuItem item, bool first) {
    final c = context.c;
    return Pressable(
      onPressed: () => onPick(item),
      autofocus: first,
      shape: const ReliefShape.round(20),
      ringGap: -3,
      builder: (context, down) => Relief(
        dent: down,
        deep: 3,
        quick: true,
        shape: const ReliefShape.round(20),
        fill: EmdFill.flat(c.well.withValues(alpha: down ? 1 : 0)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              spacing: 14,
              children: [
                Ic(item.icon, size: 18, color: item.danger ? c.redText : c.muted),
                Expanded(
                  child: Text(item.words, style: EmdType.text.copyWith(color: item.danger ? c.redText : c.fg)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
