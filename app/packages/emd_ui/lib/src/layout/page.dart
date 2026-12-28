import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/emd_theme.dart';
import '../tokens/space.dart';

/// Tells the pages below how much room the floating tab bar takes. 0 on a page without it.
class TabBarRoom extends InheritedWidget {
  const TabBarRoom({super.key, required this.room, required super.child});
  final double room;

  static double of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TabBarRoom>()?.room ?? 0;

  @override
  bool updateShouldNotify(TabBarRoom old) => old.room != room;
}

/// One line above what a page says, on every page below this: no internet. [line] takes no room while there is nothing to say.
class PageNotice extends InheritedWidget {
  const PageNotice({super.key, required this.line, required super.child});
  final Widget line;

  static Widget? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<PageNotice>()?.line;

  @override
  bool updateShouldNotify(PageNotice old) => old.line != line;
}

/// Every screen is one of these: a head, a column of parts that scrolls, and the actions in reach at the foot.
///
/// The parts bring no space of their own, apart from `EmdSection`. Put a `Gap` between them.
class EmdPage extends StatelessWidget {
  const EmdPage({
    super.key,
    required this.head,
    required this.children,
    this.foot,
    this.controller,
    this.onRefresh,
    this.fromEnd = false,
    this.notice = true,
  }) : body = null;

  /// A page that is not a column: a call, a scanner, a chat.
  const EmdPage.whole({super.key, required this.head, required Widget this.body, this.foot, this.notice = true})
    : children = const [],
      controller = null,
      onRefresh = null,
      fromEnd = false;

  final Widget head;
  final List<Widget> children;
  final Widget? body;

  /// An `EmdFoot` or an `EmdTalkBar`.
  final Widget? foot;
  final ScrollController? controller;
  final Future<void> Function()? onRefresh;

  /// A talk: it opens at its last line, and stays there when a line is added or the keyboard comes. A short one starts at the top.
  final bool fromEnd;

  /// Shows the line of [PageNotice]. Off on a page that says it in its own words, such as an SOS.
  final bool notice;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context), keys = media.viewInsets.bottom, bar = TabBarRoom.of(context);
    final line = notice ? PageNotice.of(context) : null;
    return Semantics(
      explicitChildNodes: true,
      child: ColoredBox(
        color: context.c.bg,
        child: Padding(
          padding: EdgeInsets.only(top: media.viewPadding.top < 12 ? 12 : media.viewPadding.top, bottom: keys),
          child: MediaQuery(
            // under an open keyboard there is no home line to stay clear of
            data: media.copyWith(
              viewInsets: EdgeInsets.zero,
              viewPadding: media.viewPadding.copyWith(top: 0, bottom: keys > 0 ? 0 : null),
            ),
            child: _PageColumn(
              children: [
                head,
                if (line != null)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.side),
                    child: line,
                  )
                else
                  const SizedBox(),
                Expanded(child: body ?? _column(context, bar)),
                if (foot != null) _FootFade(child: foot!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _column(BuildContext context, double bar) {
    final below = foot != null ? 24.0 : (bar > 0 ? bar + 22 : 28 + context.safeBottom);
    return Stack(
      children: [
        if (fromEnd)
          LayoutBuilder(builder: (context, box) => _scroll(context, below, box.maxHeight))
        else
          _scroll(context, below),
        const Positioned(left: 0, right: 0, top: 0, height: 14, child: EmdFade()),
      ],
    );
  }

  Widget _scroll(BuildContext context, double below, [double height = 0]) => SingleChildScrollView(
    controller: controller,
    reverse: fromEnd,
    padding: EdgeInsets.fromLTRB(context.side, EmdSpace.gap, context.side, below),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: math.max(0, height - EmdSpace.gap - below)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    ),
  );
}

/// Head, notice, middle, foot from top to bottom. The middle is painted first, so the shadows of the head and the foot lie on it.
class _PageColumn extends Flex {
  const _PageColumn({required super.children})
    : super(direction: Axis.vertical, crossAxisAlignment: CrossAxisAlignment.stretch);

  @override
  RenderFlex createRenderObject(BuildContext context) =>
      _RenderPageColumn(textDirection: getEffectiveTextDirection(context));
}

class _RenderPageColumn extends RenderFlex {
  _RenderPageColumn({super.textDirection})
    : super(direction: Axis.vertical, crossAxisAlignment: CrossAxisAlignment.stretch);

  @override
  void defaultPaint(PaintingContext context, Offset offset) {
    final parts = getChildrenAsList();
    for (final child in [parts[2], parts[0], parts[1], ...parts.skip(3)]) {
      context.paintChild(child, (child.parentData! as FlexParentData).offset + offset);
    }
  }
}

/// What scrolls fades into the sheet instead of being cut.
class EmdFade extends StatelessWidget {
  const EmdFade({super.key, this.up = false});

  /// Fades out upwards: it lies above the foot of a page.
  final bool up;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: up ? Alignment.bottomCenter : Alignment.topCenter,
          end: up ? Alignment.topCenter : Alignment.bottomCenter,
          colors: [context.c.bg, context.c.bg.withValues(alpha: 0)],
        ),
      ),
    ),
  );
}

class _FootFade extends StatelessWidget {
  const _FootFade({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(child: ColoredBox(color: context.c.bg)),
      const Positioned(left: 0, right: 0, top: -20, height: 20, child: EmdFade(up: true)),
      child,
    ],
  );
}
