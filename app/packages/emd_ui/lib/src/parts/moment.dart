import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../layout/whole_words.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/type.dart';
import 'object.dart';
import 'words.dart';

/// A round well that holds one of our objects, on a screen about one moment.
class EmdDish extends StatelessWidget {
  const EmdDish({super.key, required this.child, this.size = 200});
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: Relief(
      dent: true,
      deep: size < 150 ? 5 : 6,
      shape: const ReliefShape.pill(),
      fill: EmdFill.flat(context.c.well),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: child),
      ),
    ),
  );
}

/// Something finished, or nothing is here yet: one object in a dish, one title, one sentence.
class EmdMoment extends StatelessWidget {
  const EmdMoment(
    this.title, {
    super.key,
    this.obj,
    this.icon,
    this.words,
    this.hero,
    this.children = const [],
    this.small = false,
  });
  final String title;
  final Obj? obj;
  final EmdIcon? icon;
  final String? words;

  /// Another hero in place of the dish, such as a dial.
  final Widget? hero;

  /// Under the sentence: one or two buttons.
  final List<Widget> children;

  /// Inside a page that has more to say.
  final bool small;

  @override
  Widget build(BuildContext context) {
    // a low phone: the words under the picture matter more, above all in an emergency
    final low = MediaQuery.sizeOf(context).height < 700;
    final size = small ? 116.0 : (low ? 132.0 : 200.0);
    final dish = EmdDish(
      size: size,
      child: obj != null
          ? EmdObject(obj!, size: size * (small ? .66 : .7))
          : Ic(icon ?? EmdIcons.inbox, size: 38, color: context.c.muted),
    );
    return Padding(
      padding: low ? EdgeInsets.zero : const EdgeInsets.only(top: 32, bottom: 8),
      child: Column(
        spacing: 8,
        children: [
          hero ?? dish,
          SizedBox(height: small || low ? 4 : 16),
          small
              ? WholeWords(child: Words.title(title, center: true))
              : WholeWords(child: Words.page(title, center: true)),
          if (words != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Words(words!, tone: Tone.muted, center: true),
            ),
          if (children.isNotEmpty) const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

/// Where a longer task stands: step [at] of [of], the first is 1.
class EmdSteps extends StatelessWidget {
  const EmdSteps({super.key, required this.at, required this.of, required this.label});
  final int at, of;

  /// "Step 2 of 4".
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        spacing: 8,
        children: [
          for (var i = 1; i <= of; i++)
            Expanded(
              child: Relief(
                dent: i > at,
                deep: 1.5,
                shape: const ReliefShape.pill(),
                fill: EmdFill.flat(i <= at ? context.c.action : context.c.well),
                child: const SizedBox(height: 7),
              ),
            ),
        ],
      ),
    ),
  );
}

enum StopState { done, now, todo }

/// One event of an [EmdTimeline].
@immutable
class Stop {
  const Stop(this.title, {this.sub, this.state = StopState.done});
  final String title;
  final String? sub;
  final StopState state;
}

/// Events one under the other on one line: an order on its way, an ambulance, a record's history.
class EmdTimeline extends StatelessWidget {
  const EmdTimeline(this.stops, {super.key});
  final List<Stop> stops;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final (i, s) in stops.indexed) _stop(context, s, i == stops.length - 1)]);

  Widget _stop(BuildContext context, Stop s, bool last) {
    final c = context.c, todo = s.state == StopState.todo;
    return MergeSemantics(
      child: Semantics(
        selected: s.state == StopState.now ? true : null,
        child: CustomPaint(
          painter: _StopPainter(c, s.state, last, MediaQuery.textScalerOf(context).scale(16) * 1.35 / 2),
          child: Padding(
            padding: EdgeInsets.only(left: 32, bottom: last ? 0 : 20),
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    s.title,
                    style: EmdType.text.copyWith(
                      height: 1.35,
                      color: todo ? c.muted : c.fg,
                      fontWeight: todo ? FontWeight.w500 : FontWeight.w600,
                    ),
                  ),
                  if (s.sub != null) Text(s.sub!, style: EmdType.small.copyWith(color: c.muted)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopPainter extends CustomPainter {
  const _StopPainter(this.c, this.state, this.last, this.middle);
  final EmdColors c;
  final StopState state;
  final bool last;
  final double middle;

  @override
  void paint(Canvas canvas, Size size) {
    final ink = state == StopState.todo ? c.faint : c.action, at = Offset(8, middle);
    if (!last) {
      canvas.drawLine(
        at + const Offset(0, 12),
        Offset(8, size.height + middle - 12),
        Paint()
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = state == StopState.done ? c.action : c.faint.withValues(alpha: .35),
      );
    }
    canvas
      ..drawCircle(at, 6, Paint()..color = ink)
      ..drawCircle(at, 3, Paint()..color = state == StopState.now ? ink : c.bg);
  }

  @override
  bool shouldRepaint(_StopPainter old) => old.c != c || old.state != state || old.last != last || old.middle != middle;
}
