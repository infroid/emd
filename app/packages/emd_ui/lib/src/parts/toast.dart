import 'dart:async';

import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../motion/buzz.dart';
import '../theme/emd_theme.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'done.dart';
import 'words.dart';

enum ToastKind {
  /// It worked: a tick that draws itself.
  done,

  /// Something you called off, or a remark.
  news,

  /// It did not work: two buzzes.
  failed,
}

/// Shows one message at a time at the top of the app. Put one around the pages, and call `EmdToasts.of(context).show(…)`.
class EmdToasts extends StatefulWidget {
  const EmdToasts({super.key, required this.child});
  final Widget child;

  static EmdToastsState of(BuildContext context) => context.findAncestorStateOfType<EmdToastsState>()!;

  @override
  State<EmdToasts> createState() => EmdToastsState();
}

@immutable
class _Toast {
  const _Toast(this.id, this.words, this.kind, this.icon, this.action, this.onAction);
  final int id;
  final String words;
  final ToastKind kind;
  final EmdIcon? icon;
  final String? action;
  final VoidCallback? onAction;
}

class EmdToastsState extends State<EmdToasts> {
  _Toast? _now;
  int _count = 0;
  Timer? _end;

  /// Says what was done, in a few words. [action] is one word to tap: "Undo", "See receipt".
  void show(String words, {ToastKind kind = ToastKind.done, EmdIcon? icon, String? action, VoidCallback? onAction}) {
    kind == ToastKind.failed ? Buzz.failed() : Buzz.once();
    _end?.cancel();
    final slow = MediaQuery.accessibleNavigationOf(context) ? 3 : 1;
    _end = Timer(Duration(milliseconds: (action == null ? 2600 : 5200) * slow), hide);
    setState(() => _now = _Toast(++_count, words, kind, icon, action, onAction));
  }

  void hide() {
    _end?.cancel();
    if (mounted && _now != null) setState(() => _now = null);
  }

  @override
  void dispose() {
    _end?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _now, top = MediaQuery.viewPaddingOf(context).top;
    return Stack(
      children: [
        widget.child,
        Positioned(
          top: top < 12 ? 12 : top,
          left: 14,
          right: 14,
          child: AnimatedSwitcher(
            duration: context.still ? EmdMotion.fade : EmdMotion.roll,
            reverseDuration: context.still ? EmdMotion.fade : const Duration(milliseconds: 240),
            transitionBuilder: (child, by) => FadeTransition(
              opacity: CurvedAnimation(parent: by, curve: const Interval(0, .3)),
              child: context.still
                  ? child
                  : ScaleTransition(
                      alignment: Alignment.topCenter,
                      scale: Tween(begin: .82, end: 1.0).animate(CurvedAnimation(parent: by, curve: EmdMotion.spring)),
                      child: child,
                    ),
            ),
            child: t == null
                ? const SizedBox(width: double.infinity)
                : Center(
                    key: ValueKey(t.id),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: _ToastView(t, hide: hide),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ToastView extends StatelessWidget {
  const _ToastView(this.toast, {required this.hide});
  final _Toast toast;
  final VoidCallback hide;

  @override
  Widget build(BuildContext context) {
    final c = context.c, t = toast;
    final icon = t.icon ?? (t.kind == ToastKind.failed ? EmdIcons.exclamationCircle : EmdIcons.infoCircle);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(30),
          border: context.outlined ? Border.all(color: c.edge, width: 1.5) : null,
          boxShadow: [BoxShadow(color: c.shade, offset: const Offset(6, 12), blurRadius: 36)],
        ),
        child: Row(
          spacing: 12,
          children: [
            t.kind == ToastKind.done
                ? const EmdDone()
                : Ic(icon, size: 20, color: t.kind == ToastKind.failed ? c.redText : c.actionText),
            Expanded(
              child: Text(t.words, style: EmdType.small.semi.copyWith(height: 1.35, color: c.fg)),
            ),
            if (t.action != null)
              WordLink(
                t.action!,
                onPressed: () {
                  hide();
                  t.onAction?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}
