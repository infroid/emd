import 'package:flutter/widgets.dart';

import '../parts/words.dart';
import '../theme/emd_theme.dart';
import '../tokens/space.dart';
import 'page.dart';

/// Tells the pages below that they have the room of a computer: a rail at the side, panes next to each other, tables. Only an app that has
/// such a layout puts one in.
class WideScope extends InheritedWidget {
  const WideScope({super.key, required this.wide, required super.child});

  /// From here on a window counts as a computer. A tablet held upright gets the layout of the phone.
  static const from = 900.0;

  /// No column of words gets wider than this.
  static const column = 640.0;
  final bool wide;

  static WideScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<WideScope>();

  @override
  bool updateShouldNotify(WideScope old) => old.wide != wide;
}

extension WideContext on BuildContext {
  /// There is room for panes next to each other.
  bool get wide => WideScope.maybeOf(this)?.wide ?? false;
}

/// Keeps a page that is made for a phone in a column in the middle of a wide window.
class FitColumn extends StatelessWidget {
  const FitColumn({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => WideScope.maybeOf(context) == null
      ? child
      : ColoredBox(
          color: context.c.bg,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: WideScope.column),
              child: WideScope(wide: false, child: child),
            ),
          ),
        );
}

/// One column of [EmdPanes]. It scrolls by itself, and [foot] stays in reach below it.
class EmdPane extends StatelessWidget {
  const EmdPane({super.key, required this.children, this.flex = 1, this.width, this.foot = const []});
  final List<Widget> children, foot;
  final int flex;

  /// Always this wide, instead of a share of the room.
  final double? width;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        child: Stack(
          children: [
            // the padding leaves room for the shadows, which the list would cut
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(EmdPanes.room, EmdSpace.gap, EmdPanes.room, 32),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
            const Positioned(left: 0, right: 0, top: 0, height: 12, child: EmdFade()),
          ],
        ),
      ),
      if (foot.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(EmdPanes.room, 4, EmdPanes.room, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: foot),
        ),
    ],
  );
}

/// Panes next to each other, on a computer.
class EmdPanes extends StatelessWidget {
  const EmdPanes(this.panes, {super.key});
  final List<EmdPane> panes;
  static const room = 18.0;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in panes) p.width == null ? Expanded(flex: p.flex, child: p) : SizedBox(width: p.width, child: p),
      ],
    ),
  );
}

/// The top of a page on a computer: its name on the left, the numbers of the day, and what to do on the right.
class EmdWideHead extends StatelessWidget {
  const EmdWideHead(this.title, {super.key, this.sub, this.leading, this.numbers = const [], this.trailing = const []});
  final String title;
  final String? sub;
  final Widget? leading;

  /// The number, then its word.
  final List<(String, String)> numbers;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 76),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(28, 6, 28, 8),
      child: Row(
        spacing: 16,
        children: [
          ?leading,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Words.title(title, lines: 1), if (sub != null) Words.small(sub!, lines: 1)],
            ),
          ),
          for (final (value, word) in numbers)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(mainAxisSize: MainAxisSize.min, children: [Words.head(value), Words.small(word)]),
              ),
            ),
          ...trailing,
        ],
      ),
    ),
  );
}
