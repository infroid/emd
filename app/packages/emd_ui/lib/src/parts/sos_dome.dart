import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../material/pressable.dart';
import '../material/relief.dart';
import '../motion/buzz.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

/// The red dome in a dish. Holding it for [hold] pushes it down while a red line runs around it, with one buzz a second.
///
/// A short tap does not call for help: it calls [onTapped], to say how it works. With a keyboard, hold Space or Enter.
/// A screen reader cannot hold, so there a double tap asks through [onAsked], and the screen then asks for a yes.
/// A finger that slides still holds, and a second finger changes nothing: hands shake in an emergency.
class SosDome extends StatefulWidget {
  const SosDome({
    super.key,
    required this.words,
    required this.sub,
    this.subHeld,
    required this.label,
    required this.onHeld,
    required this.onTapped,
    required this.onAsked,
    this.hold = const Duration(seconds: 3),
    this.small = false,
  });
  final String words, sub, label;

  /// Stands in place of [sub] while it is held: "Let go to cancel".
  final String? subHeld;
  final VoidCallback onHeld, onTapped, onAsked;
  final Duration hold;
  final bool small;

  @override
  State<SosDome> createState() => _SosDomeState();
}

class _SosDomeState extends State<SosDome> with SingleTickerProviderStateMixin {
  /// Real time, not a smoothed one, and also with reduced motion: it says how long is left.
  late final _held =
      AnimationController(vsync: this, duration: widget.hold, animationBehavior: AnimationBehavior.preserve)
        ..addListener(_tick)
        ..addStatusListener((s) => s == AnimationStatus.completed ? _reached() : null);
  bool _down = false, _focus = false, _byKey = false;
  int _second = 0;
  Timer? _last;

  /// The finger that holds it, and whether it went so far that it wanted to scroll.
  int? _finger;
  Offset _from = Offset.zero;
  bool _slid = false;

  void _touch(PointerDownEvent e) {
    if (_finger != null || _down) return;
    _finger = e.pointer;
    _from = e.position;
    _slid = false;
    _press();
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _finger && (e.position - _from).distance > EmdSpace.target) _slid = true;
  }

  void _lift(PointerEvent e) {
    if (e.pointer != _finger) return;
    _finger = null;
    _release(tap: e is PointerUpEvent && !_slid);
  }

  void _press() {
    setState(() => _down = true);
    _second = 0;
    Buzz.once();
    _held.forward(from: 0);
  }

  void _tick() {
    final now = (_held.value * widget.hold.inSeconds).floor();
    if (now > _second && now < widget.hold.inSeconds) Buzz.once();
    _second = now;
  }

  void _reached() {
    if (!_down) return;
    setState(() => _down = false);
    widget.onHeld();
    _last = Timer(const Duration(milliseconds: 300), () => mounted ? _held.value = 0 : null);
  }

  void _release({required bool tap}) {
    if (!_down) return;
    final tapped = tap && _held.value < .2;
    setState(() => _down = false);
    _held.value = 0;
    if (tapped) widget.onTapped();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.space && event.logicalKey != LogicalKeyboardKey.enter) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && !_down) {
      _byKey = true;
      _press();
    }
    if (event is KeyUpEvent) _letGoOfKey(tap: true);
    return KeyEventResult.handled;
  }

  void _letGoOfKey({required bool tap}) {
    if (!_byKey) return;
    _byKey = false;
    _release(tap: tap);
  }

  void _focused(bool now) {
    if (!now) _letGoOfKey(tap: false); // nobody would hear the key come up
    setState(() => _focus = now && FocusManager.instance.highlightMode == FocusHighlightMode.traditional);
  }

  @override
  void dispose() {
    _last?.cancel();
    _held.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, size = widget.small ? 180.0 : 264.0;
    return Center(
      child: Focus(
        onKeyEvent: _key,
        onFocusChange: _focused,
        child: Semantics(
          button: true,
          label: widget.label,
          onTap: widget.onAsked,
          excludeSemantics: true,
          child: Listener(
            onPointerDown: _touch,
            onPointerMove: _move,
            onPointerUp: _lift,
            onPointerCancel: _lift,
            child: SizedBox.square(
              dimension: size,
              child: Relief(
                dent: true,
                deep: 6,
                shape: const ReliefShape.pill(),
                fill: EmdFill.flat(c.well),
                child: AnimatedBuilder(
                  animation: _held,
                  builder: (context, _) => CustomPaint(
                    painter: _HoldLine(_down ? _held.value : 0, c.red),
                    foregroundPainter: _focus ? FocusRing(c.actionText, const ReliefShape.pill(), 3) : null,
                    child: Padding(padding: const EdgeInsets.all(27), child: _dome(c)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dome(EmdColors c) => CustomPaint(
    painter: _DomePainter(c, _down ? _held.value : 0, _down),
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.words,
                style: EmdType.hero.copyWith(
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .96,
                  color: EmdColors.on,
                ),
              ),
              Text(
                _down ? widget.subHeld ?? widget.sub : widget.sub,
                style: EmdType.small.semi.copyWith(color: EmdColors.on),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DomePainter extends CustomPainter {
  const _DomePainter(this.c, this.held, this.down);
  final EmdColors c;
  final double held;
  final bool down;

  @override
  void paint(Canvas canvas, Size size) => paintRelief(
    canvas,
    Offset.zero & size,
    const ReliefShape.pill(),
    c.dome,
    height: 12 * (down ? .25 + .5 * (1 - held) : 1),
    depth: 9 * held,
    light: c.light,
    shade: c.shade,
    lightIn: const Color(0x40FFFFFF),
    shadeIn: EmdColors.redShadeIn,
  );

  @override
  bool shouldRepaint(_DomePainter old) => old.held != held || old.down != down || old.c != c;
}

class _HoldLine extends CustomPainter {
  const _HoldLine(this.held, this.color);
  final double held;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (held <= 0) return;
    final k = size.width / 264;
    canvas.drawArc(
      Rect.fromCircle(center: size.center(Offset.zero), radius: 120 * k),
      -math.pi / 2,
      2 * math.pi * held,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7 * k
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_HoldLine old) => old.held != held;
}
