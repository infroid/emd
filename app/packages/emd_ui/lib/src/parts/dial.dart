import 'dart:async';

import 'package:flutter/widgets.dart';

import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../motion/buzz.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'avatar.dart';
import 'done.dart';
import 'ring.dart';

/// The hero of a screen: a disc with one message, and round it a groove with a tube of colour.
///
/// The ring means one of two things, on every screen of every app: how much of something is **done** ([EmdDial.parts] with a piece for each
/// step, [EmdDial.share] as one line), or where a **reading lies against its target** ([EmdDial.gauge]). Full is finished. Time that is
/// left, a count, an age, a stock, a face or a grade is no progress: that is [EmdDial.plain], a number without a ring.
///
/// With [onPressed] the disc is a button. [EmdDial.plain] shows that too: raised to press, sunk in to read.
class EmdDial extends StatelessWidget {
  const EmdDial.parts(
    List<RingPart> this.parts, {
    super.key,
    required this.label,
    required this.children,
    this.onPressed,
    this.size = 260,
    this.said,
  }) : value = null,
       min = 0,
       max = 1,
       lo = null,
       hi = null,
       tone = RingPart.done,
       plain = false;
  const EmdDial.share(
    double this.value, {
    super.key,
    required this.label,
    required this.children,
    this.onPressed,
    this.size = 260,
    this.tone = RingPart.done,
    this.said,
  }) : parts = null,
       min = 0,
       max = 1,
       lo = null,
       hi = null,
       plain = false;
  const EmdDial.gauge(
    double this.value, {
    super.key,
    required this.min,
    required this.max,
    this.lo,
    this.hi,
    required this.label,
    required this.children,
    this.onPressed,
    this.size = 260,
    this.tone = RingPart.done,
    this.said,
  }) : parts = null,
       plain = false,
       assert(lo != null || hi != null, 'Without a target a reading has no ring: EmdDial.plain');

  /// No ring: one number, one object or one face.
  const EmdDial.plain({
    super.key,
    required this.label,
    required this.children,
    this.onPressed,
    this.size = 184,
    this.said,
  }) : parts = null,
       value = null,
       min = 0,
       max = 1,
       lo = null,
       hi = null,
       tone = RingPart.done,
       plain = true;

  final List<RingPart>? parts;
  final bool plain;
  final double? value, lo, hi;
  final double min, max, size;
  final RingPart tone;

  /// What a screen reader says: the whole message of the dial, and what a press does.
  final String label;

  /// What lies on the disc: [DiscNumber], [DiscTitle], [DiscSmall], [DiscAction], or one object. A single face fills it.
  final List<Widget> children;
  final VoidCallback? onPressed;

  /// A word that shows in place of [children] for a moment after a press, with a tick: "Taken". See [SaidFor].
  final String? said;

  /// On a low phone the ring of a dial this small is thinner, so that its words stay large enough to read.
  bool get _low => size < 150;
  bool get _isFace => children.length == 1 && children.first is EmdAvatar;

  double _at(double v) => ((v - min) / (max - min)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    if (plain) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size, maxHeight: size),
            child: AspectRatio(aspectRatio: 1, child: _disc(context)),
          ),
        ),
      );
    }
    final c = context.c, gauge = lo != null || hi != null, v = value;
    final share = v == null ? 0.0 : _at(v);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: size, maxHeight: size),
          child: AspectRatio(
            aspectRatio: 1,
            child: Relief(
              dent: true,
              deep: 6,
              shape: const ReliefShape.pill(),
              fill: EmdFill.flat(c.well),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: context.still ? share : 0, end: share),
                duration: context.still ? Duration.zero : const Duration(milliseconds: 900),
                curve: EmdMotion.settle,
                builder: (context, drawn, disc) => CustomPaint(
                  painter: RingPainter(
                    c: c,
                    parts: parts,
                    from: gauge ? -135 : 0,
                    to: gauge ? 135 : 360,
                    share: drawn,
                    range: gauge ? (_at(lo ?? min), _at(hi ?? max)) : null,
                    tone: tone,
                  ),
                  child: disc,
                ),
                child: Padding(padding: EdgeInsets.all(_low ? 14 : 32), child: _disc(context)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _disc(BuildContext context) {
    final face = context.c.face, word = said;
    final body = SizedBox.expand(
      child: Padding(
        padding: EdgeInsets.all(_isFace ? 0 : (_low ? 6 : 12)),
        child: FittedBox(
          fit: _isFace ? BoxFit.contain : BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: size - (_isFace ? 0 : (_low || plain ? 40 : 88))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: word == null
                  ? children
                  : [const EmdDone(size: 72), const SizedBox(height: 12), DiscTitle(word)],
            ),
          ),
        ),
      ),
    );
    if (onPressed == null) {
      return Semantics(
        image: true,
        label: label,
        excludeSemantics: true,
        child: plain
            ? Relief(
                dent: true,
                deep: 6,
                shape: const ReliefShape.pill(),
                fill: EmdFill.flat(context.c.well),
                child: body,
              )
            // flush with the sheet: only what can be pressed is raised
            : Relief(shape: const ReliefShape.pill(), child: body),
      );
    }
    return SoftPress(
      onPressed: onPressed,
      role: PressRole.button,
      label: label,
      e: 12,
      deep: 6,
      fill: face,
      child: body,
    );
  }
}

/// The one number on a disc. It never breaks into two lines: a long one, such as 124/79, gets smaller.
class DiscNumber extends StatelessWidget {
  const DiscNumber(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(words, style: EmdType.hero.copyWith(color: context.c.fg)),
  );
}

class DiscTitle extends StatelessWidget {
  const DiscTitle(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) => WholeWords(
    child: Text(
      words,
      textAlign: TextAlign.center,
      style: EmdType.title.copyWith(color: context.c.fg).inTongue(context),
    ),
  );
}

class DiscSmall extends StatelessWidget {
  const DiscSmall(this.words, {super.key, this.tone = Tone.muted});
  final String words;
  final Tone tone;

  @override
  Widget build(BuildContext context) => Text(
    words,
    textAlign: TextAlign.center,
    style: EmdType.small.copyWith(color: tone.of(context.c)),
  );
}

/// What a press on the disc does: "Mark taken".
class DiscAction extends StatelessWidget {
  const DiscAction(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      words,
      textAlign: TextAlign.center,
      style: EmdType.text.strong.copyWith(color: context.c.actionText),
    ),
  );
}

/// Says a word for a moment after something was done, with one buzz: "Taken" on the disc of a dial.
/// It starts with the act. A count that changed for another reason is not a dose you just took.
class SaidFor extends StatefulWidget {
  const SaidFor({super.key, required this.builder});
  final Widget Function(BuildContext context, String? said, ValueChanged<String> say) builder;

  @override
  State<SaidFor> createState() => _SaidForState();
}

class _SaidForState extends State<SaidFor> {
  String? _said;
  Timer? _end;

  void _say(String words) {
    Buzz.once();
    announce(context, words);
    _end?.cancel();
    _end = Timer(const Duration(milliseconds: 1800), () => mounted ? setState(() => _said = null) : null);
    setState(() => _said = words);
  }

  @override
  void dispose() {
    _end?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _said, _say);
}
