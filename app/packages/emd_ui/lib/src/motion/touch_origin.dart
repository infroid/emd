import 'package:flutter/widgets.dart';

/// Remembers where the last touch or key press was: a page opens from there. Put one around the app.
class TouchOrigin extends StatelessWidget {
  const TouchOrigin({super.key, required this.child});
  final Widget child;

  static Offset? _last;

  /// In the coordinates of the screen. The part with the focus wins if a keyboard is in use.
  static Offset? get last {
    if (FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      final box = FocusManager.instance.primaryFocus?.context?.findRenderObject();
      if (box is RenderBox && box.hasSize && box.size.height < 200) {
        return box.localToGlobal(box.size.center(Offset.zero));
      }
    }
    return _last;
  }

  @override
  Widget build(BuildContext context) =>
      Listener(behavior: HitTestBehavior.translucent, onPointerDown: (e) => _last = e.position, child: child);
}
