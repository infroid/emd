import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/obj.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'object.dart';
import 'tab_bar.dart';
import 'words.dart';

/// The bottom bar of a phone, stood up at the side of a computer: the same raised part, with a well that rolls to the open place.
class EmdRail extends StatelessWidget {
  const EmdRail({
    super.key,
    required this.items,
    required this.at,
    required this.onChanged,
    required this.obj,
    required this.name,
  });
  final List<TabItem> items;
  final int at;
  final ValueChanged<int> onChanged;

  /// What the app is for, on top: a bed for the ward, a flask for the lab.
  final Obj obj;
  final String name;

  static const width = 116.0, _tall = 66.0;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.c.bg,
    child: SizedBox(
      width: width,
      child: SafeArea(
        right: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 24),
          child: Column(
            children: [
              EmdObject(obj, size: 46),
              const SizedBox(height: 2),
              Words.small(name, center: true, strong: true, tone: Tone.plain, lines: 2),
              const SizedBox(height: 18),
              Relief(
                up: true,
                e: 8,
                shape: const ReliefShape.round(30),
                edge: context.keyEdge,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Stack(
                    children: [
                      AnimatedPositioned(
                        duration: context.still ? Duration.zero : EmdMotion.roll,
                        curve: EmdMotion.settle,
                        top: at * _tall,
                        left: 0,
                        right: 0,
                        height: _tall,
                        child: Relief(
                          dent: true,
                          deep: 3,
                          shape: const ReliefShape.round(24),
                          fill: EmdFill.flat(context.c.well),
                        ),
                      ),
                      Column(children: [for (final (i, t) in items.indexed) _place(context, i, t)]),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _place(BuildContext context, int i, TabItem t) {
    final c = context.c, open = i == at, ink = open ? c.actionText : c.muted;
    return Pressable(
      onPressed: () => onChanged(i),
      role: PressRole.tab,
      on: open,
      label: t.say ?? t.label,
      shape: const ReliefShape.round(24),
      ringGap: -3,
      builder: (context, down) => SizedBox(
        height: _tall,
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 5,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Ic(t.icon!, size: 21, color: ink, chosen: open),
                if (t.news)
                  Positioned(
                    top: -4,
                    right: -8,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.action,
                        border: Border.all(color: c.bg, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              t.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
              style: EmdType.tab.copyWith(color: ink, fontWeight: open ? FontWeight.w700 : null),
            ),
          ],
        ),
      ),
    );
  }
}
