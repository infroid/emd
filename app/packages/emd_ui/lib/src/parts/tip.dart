import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/emd_theme.dart';
import '../tokens/type.dart';

/// The name of a part that is only a picture, under it: when a mouse rests on it, and when the keyboard has reached it. Escape hides it.
/// A finger never sees it, so nothing may stand here alone. A screen reader does not hear it: the part has a spoken name already.
class EmdTip extends StatefulWidget {
  const EmdTip(this.words, {super.key, required this.child});
  final String words;
  final Widget child;

  @override
  State<EmdTip> createState() => _EmdTipState();
}

class _EmdTipState extends State<EmdTip> {
  final _tip = GlobalKey<RawTooltipState>();
  bool _byKeyboard = false;

  void _reached(bool here) {
    final show = here && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (show == _byKeyboard) return;
    _byKeyboard = show;
    // The focus can move while the page is being built. The name of the part that was left goes first, because it can only go with all others.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!show) RawTooltip.dismissAllToolTips();
      if (show) scheduleMicrotask(() => _byKeyboard ? _tip.currentState?.ensureTooltipVisible() : null);
    });
  }

  @override
  Widget build(BuildContext context) {
    // a part that is drawn alone, without a page around it, has nowhere to show it
    if (Overlay.maybeOf(context) == null) return widget.child;
    return RawTooltip(
      key: _tip,
      semanticsTooltip: null,
      hoverDelay: const Duration(milliseconds: 350),
      triggerMode: TooltipTriggerMode.manual,
      ignorePointer: true,
      animationStyle: context.still ? AnimationStyle.noAnimation : const AnimationStyle(),
      positionDelegate: (at) => positionDependentBox(
        size: at.overlaySize,
        childSize: at.tooltipSize,
        target: at.target,
        verticalOffset: at.targetSize.height / 2 + 8,
        preferBelow: true,
      ),
      tooltipBuilder: (_, shown) => FadeTransition(opacity: shown, child: _Bubble(widget.words)),
      child: Focus(canRequestFocus: false, skipTraversal: true, onFocusChange: _reached, child: widget.child),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.words);
  final String words;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: DecoratedBox(
        decoration: BoxDecoration(color: context.c.fg, borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          child: Text(words, style: EmdType.small.semi.copyWith(color: context.c.bg, height: 1.35).inTongue(context)),
        ),
      ),
    ),
  );
}
