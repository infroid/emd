import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../layout/whole_words.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/motion.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'roll_well.dart';

/// One place in the bottom bar. Without an [icon] it is the red SOS dome.
@immutable
class TabItem {
  const TabItem(this.label, {this.icon, this.news = false, this.say});
  final String label;
  final EmdIcon? icon;
  final bool news;

  /// The spoken name: "Follow-ups, 3 new".
  final String? say;
}

/// The bar at the bottom: one raised part, a well that rolls under the open tab, and the dome in the middle. The well takes the shape of
/// what it holds: a pill under a sign with its word, a circle under the round dome.
/// It sinks out of the way on pages that are not the root of a tab.
class EmdTabBar extends StatelessWidget {
  const EmdTabBar({super.key, required this.items, required this.at, required this.onChanged, this.sunk = false});
  final List<TabItem> items;
  final int at;
  final ValueChanged<int> onChanged;
  final bool sunk;

  @override
  Widget build(BuildContext context) {
    final c = context.c, room = EmdSpace.tabBar + context.safeBottom;
    final time = context.still ? Duration.zero : const Duration(milliseconds: 500);
    return IgnorePointer(
      ignoring: sunk,
      child: ExcludeSemantics(
        excluding: sunk,
        child: ExcludeFocus(
          excluding: sunk,
          child: SizedBox(
            height: room + 24,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 350),
                    opacity: sunk ? 0 : 1,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [c.bg.withValues(alpha: 0), c.bg],
                            stops: const [0, .62],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedPositioned(
                  duration: time,
                  curve: EmdMotion.spring,
                  left: 20,
                  right: 20,
                  height: EmdSpace.tabBar,
                  bottom: sunk ? -EmdSpace.tabBar - 24 : context.safeBottom,
                  child: _bar(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) => Relief(
    up: !sunk,
    e: 8,
    shape: const ReliefShape.round(34),
    child: Padding(
      padding: const EdgeInsets.all(6),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RollWell(
            at: at,
            count: items.length,
            shape: const ReliefShape.round(28),
            disc: at >= 0 && items[at].icon == null,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, t) in items.indexed)
                Expanded(
                  child: Pressable(
                    onPressed: () => onChanged(i),
                    role: PressRole.tab,
                    on: i == at,
                    label: t.say ?? t.label,
                    shape: t.icon == null ? const ReliefShape.disc() : const ReliefShape.round(28),
                    ringGap: t.icon == null ? -1.5 : -3,
                    builder: (context, down) => t.icon == null
                        ? _TabDome(t.label, open: i == at, down: down)
                        : _TabFace(t, open: i == at, down: down),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _TabFace extends StatelessWidget {
  const _TabFace(this.item, {required this.open, required this.down});
  final TabItem item;
  final bool open, down;

  @override
  Widget build(BuildContext context) {
    final ink = open ? context.c.actionText : context.c.muted;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 4,
      children: [
        AnimatedScale(
          scale: down ? .86 : 1,
          duration: context.still ? Duration.zero : EmdMotion.move,
          curve: EmdMotion.spring,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Ic(item.icon!, size: 20, color: ink, chosen: open),
              if (item.news)
                Positioned(
                  top: -5,
                  right: -8,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.c.action,
                      border: Border.all(color: context.c.bg, width: 3),
                    ),
                  ),
                ),
            ],
          ),
        ),
        WholeWords(
          child: Text(
            item.label,
            maxLines: 1,
            // the bar has one height: its words grow a little with the setting of the phone, not all the way
            textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
            style: EmdType.tab.copyWith(color: ink, fontWeight: open ? FontWeight.w700 : null),
          ),
        ),
      ],
    );
  }
}

class _TabDome extends StatelessWidget {
  const _TabDome(this.label, {required this.open, required this.down});
  final String label;
  final bool open, down;

  @override
  Widget build(BuildContext context) {
    final c = context.c, inward = open || down;
    return Center(
      child: Container(
        padding: const EdgeInsets.all(2),
        // the open tab is the round dish it lies in. It has no words to colour, so whoever asked for clear edges gets a ring too
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: open && context.outlined ? c.redText : const Color(0x00000000), width: 2),
        ),
        child: Relief(
          up: !inward,
          dent: inward,
          e: 3,
          deep: 3,
          shape: const ReliefShape.disc(),
          fill: c.tabDome,
          shadeIn: EmdColors.redShadeIn,
          lightIn: const Color(0x40FFFFFF),
          child: SizedBox.square(
            dimension: 46,
            child: Center(
              child: Text(
                label,
                textScaler: TextScaler.noScaling,
                style: EmdType.small.copyWith(fontWeight: FontWeight.w800, letterSpacing: .56, color: EmdColors.on),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
