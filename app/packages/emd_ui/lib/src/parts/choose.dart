import 'dart:async';

import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../material/soft_press.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'roll_well.dart';
import 'words.dart';

/// One choice as a pill. Pressed in and ticked when it is chosen. Leave [on] out for a pill that only does something.
class EmdPill extends StatelessWidget {
  const EmdPill(
    this.words, {
    super.key,
    this.on,
    this.icon,
    this.iconAfter,
    required this.onPressed,
    this.say,
    this.tight = false,
  });
  final String words;
  final bool? on;
  final EmdIcon? icon;

  /// Behind the words: the cross of something you take off a list.
  final EmdIcon? iconAfter;
  final VoidCallback? onPressed;
  final String? say;

  /// No room at the sides and no tick, for seven in a row.
  final bool tight;

  @override
  Widget build(BuildContext context) {
    final chosen = on ?? false, sign = chosen && !tight ? EmdIcons.checkLg : icon;
    return SoftPress(
      onPressed: onPressed,
      on: on,
      label: say,
      held: chosen,
      e: 4,
      deep: 3,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: EmdSpace.target),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tight ? 0 : 18, vertical: 6),
          child: DefaultTextStyle(
            style: EmdType.small.semi.copyWith(color: chosen ? context.c.actionText : context.c.fg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 8,
              children: [
                if (sign != null) Ic(sign, size: 14),
                Flexible(
                  child: WholeWords(child: Text(words, textAlign: TextAlign.center)),
                ),
                if (iconAfter != null) Ic(iconAfter!, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A set of pills to choose from. [T] is what a pill stands for.
class EmdPills<T> extends StatelessWidget {
  const EmdPills({
    super.key,
    required this.label,
    required this.options,
    required this.chosen,
    required this.onChanged,
    this.slide = false,
    this.lead,
  });

  /// What is chosen here, for a screen reader.
  final String label;
  final List<(T, String)> options;

  /// Null: the pills do something at once instead of being chosen.
  final Set<T>? chosen;
  final ValueChanged<T> onChanged;

  /// All on one line that scrolls sideways, out to the edges of the phone.
  final bool slide;

  /// Words at the start of such a line, where a heading over it would take too much room.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    Widget pill(T value, String words) =>
        EmdPill(words, on: chosen?.contains(value), onPressed: () => onChanged(value));
    final pills = [
      for (final (value, words) in options)
        slide ? _InSight(when: chosen?.contains(value) ?? false, child: pill(value, words)) : pill(value, words),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: slide ? _slide(context, pills) : Wrap(spacing: 12, runSpacing: 14, children: pills),
    );
  }

  /// The line leaves the side margin of the page: it starts under the words and runs out at the edge of the phone.
  Widget _slide(BuildContext context, List<Widget> pills) => _Bleed(
    by: context.side,
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.fromLTRB(context.side, 12, context.side, 18),
      child: Row(
        spacing: 12,
        children: [
          if (lead case final lead?) ExcludeSemantics(child: Words.small(lead)),
          ...pills,
        ],
      ),
    ),
  );
}

/// Rolls the line until its child is seen, as soon as [when] says so: what was chosen elsewhere may lie far along the line.
class _InSight extends StatefulWidget {
  const _InSight({required this.when, required this.child});
  final bool when;
  final Widget child;

  @override
  State<_InSight> createState() => _InSightState();
}

class _InSightState extends State<_InSight> {
  @override
  void initState() {
    super.initState();
    if (widget.when) _roll();
  }

  @override
  void didUpdateWidget(_InSight old) {
    super.didUpdateWidget(old);
    if (widget.when && !old.when) _roll();
  }

  /// Only the line moves. `Scrollable.ensureVisible` would take the page along.
  void _roll() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final line = Scrollable.maybeOf(context, axis: Axis.horizontal)?.position, box = context.findRenderObject();
    if (line == null || box == null) return;
    unawaited(
      line.ensureVisible(
        box,
        alignment: .5,
        duration: context.still ? Duration.zero : EmdMotion.move,
        curve: Curves.easeOut,
      ),
    );
  });

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Lets its child be wider than the page column by [by] on both sides.
class _Bleed extends StatelessWidget {
  const _Bleed({required this.by, required this.child});
  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomSingleChildLayout(delegate: _BleedLayout(by, MediaQuery.textScalerOf(context).scale(14)), child: child);
}

class _BleedLayout extends SingleChildLayoutDelegate {
  _BleedLayout(this.by, this.text);
  final double by, text;

  @override
  Size getSize(BoxConstraints constraints) => Size(constraints.maxWidth, 30 + (12 + text * 1.4).clamp(46, 200));
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: constraints.maxWidth + 2 * by);
  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(-by, 0);
  @override
  bool shouldRelayout(_BleedLayout old) => old.by != by || old.text != text;
}

/// What is on a short list, such as allergies: each a pill with a cross, and a press takes it off.
class EmdPillsOff<T> extends EmdPills<T> {
  const EmdPillsOff({
    super.key,
    required super.label,
    required super.options,
    required this.say,
    required ValueChanged<T> onOff,
  }) : super(chosen: const {}, onChanged: onOff);

  /// The spoken name of a pill: "Remove Penicillin".
  final String Function(String words) say;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Wrap(
      spacing: 12,
      runSpacing: 14,
      children: [
        for (final (value, words) in options)
          EmdPill(words, iconAfter: EmdIcons.xLg, say: say(words), onPressed: () => onChanged(value)),
      ],
    ),
  );
}

/// On or off, at once. Next to it stands what it switches; [label] says the same to a screen reader.
class EmdSwitch extends StatelessWidget {
  const EmdSwitch({super.key, required this.on, required this.onChanged, required this.label});
  final bool on;
  final ValueChanged<bool>? onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.c, able = onChanged != null;
    return Pressable(
      onPressed: able ? () => onChanged!(!on) : null,
      role: PressRole.toggle,
      on: on,
      label: label,
      buzz: true,
      shape: const ReliefShape.pill(),
      ringGap: -2,
      builder: (context, down) => Opacity(
        opacity: able ? 1 : .55,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          child: Relief(
            dent: true,
            deep: 3,
            shape: const ReliefShape.pill(),
            fill: on ? EmdFill.slope(145, [c.actionLo, c.action]) : EmdFill.flat(c.well),
            shadeIn: on ? EmdColors.violetShadeIn : null,
            lightIn: on ? EmdColors.fillLightIn : null,
            edge: on ? null : BorderSide(color: c.edge),
            child: SizedBox(
              width: 56,
              height: 34,
              child: AnimatedAlign(
                duration: context.still ? Duration.zero : EmdMotion.move,
                curve: EmdMotion.spring,
                alignment: on ? Alignment.centerRight : Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: AnimatedContainer(
                    duration: context.still ? Duration.zero : EmdMotion.settleTime,
                    width: down ? 31 : 26,
                    height: 26,
                    child: const Relief(
                      up: true,
                      e: 2,
                      light: Color(0x00000000),
                      shape: ReliefShape.pill(),
                      fill: EmdColors.knob,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two to four views of the same thing: a groove with a face in it that rolls to the chosen one.
class EmdSeg<T> extends StatelessWidget {
  const EmdSeg({
    super.key,
    required this.label,
    required this.options,
    required this.chosen,
    required this.onChanged,
    this.langs,
  });
  final String label;
  final List<(T, String)> options;
  final T chosen;
  final ValueChanged<T> onChanged;

  /// The language of each word, for a choice of languages.
  final List<String>? langs;

  @override
  Widget build(BuildContext context) {
    final c = context.c, at = options.indexWhere((o) => o.$1 == chosen);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Relief(
        dent: true,
        edge: context.keyEdge,
        shape: const ReliefShape.pill(),
        fill: EmdFill.flat(c.well),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Stack(
            children: [
              Positioned.fill(
                child: RollWell(at: at, count: options.length, raised: true, shape: const ReliefShape.pill()),
              ),
              Row(
                children: [
                  for (final (i, (value, words)) in options.indexed)
                    Expanded(
                      child: Pressable(
                        onPressed: () => onChanged(value),
                        on: value == chosen,
                        shape: const ReliefShape.pill(),
                        ringGap: -3,
                        builder: (context, down) => ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: EmdSpace.target),
                          child: Center(
                            heightFactor: 1,
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: context.side < 24 ? 2 : 8, vertical: 6),
                              child: WholeWords(
                                child: Text(
                                  words,
                                  textAlign: TextAlign.center,
                                  locale: langs == null ? null : Locale(langs![i]),
                                  style: EmdType.small.copyWith(
                                    color: value == chosen ? c.actionText : c.muted,
                                    fontWeight: value == chosen ? FontWeight.w700 : FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
