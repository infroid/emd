import 'package:flutter/widgets.dart';

import '../tokens/colors.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';

/// Gives every part below it the palette, and says how much room there is and whether things may move.
/// Read it with `context.c` for colours, `context.side` for the side margin and `context.still` for reduced motion.
class EmdTheme extends StatelessWidget {
  const EmdTheme({super.key, required this.brightness, this.still, this.clearEdges = false, required this.child});

  final Brightness brightness;

  /// Switches every movement off. Left out, the setting of the phone decides.
  final bool? still;

  /// A line around everything that can be pressed, for bright sun and weak eyes. The soft edges alone are too faint for that.
  final bool clearEdges;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final base = brightness == Brightness.dark ? EmdColors.night : EmdColors.day;
    return EmdScope(
      colors: media?.highContrast ?? false ? base.moreContrast : base,
      still: still ?? media?.disableAnimations ?? false,
      outlined: media?.highContrast ?? false,
      clearEdges: clearEdges,
      side: EmdSpace.sideFor(media?.size.width ?? 390),
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: EmdType.text.copyWith(color: context.c.fg),
          child: child,
        ),
      ),
    );
  }
}

/// A part of the app that is always dark, such as a camera view.
class EmdNight extends StatelessWidget {
  const EmdNight({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => EmdTheme(
    brightness: Brightness.dark,
    still: context.still,
    clearEdges: EmdScope.of(context).clearEdges,
    child: child,
  );
}

class EmdScope extends InheritedWidget {
  const EmdScope({
    super.key,
    required this.colors,
    required this.still,
    required this.outlined,
    required this.clearEdges,
    required this.side,
    required super.child,
  });
  final EmdColors colors;
  final bool still, outlined, clearEdges;
  final double side;

  static EmdScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<EmdScope>();
    assert(scope != null, 'Put an EmdTheme above this part.');
    return scope!;
  }

  @override
  bool updateShouldNotify(EmdScope old) =>
      old.colors != colors ||
      old.still != still ||
      old.side != side ||
      old.outlined != outlined ||
      old.clearEdges != clearEdges;
}

extension EmdContext on BuildContext {
  /// The palette.
  EmdColors get c => EmdScope.of(this).colors;

  /// The side margin: 24, or 16 on a phone under 360 wide.
  double get side => EmdScope.of(this).side;

  /// Movement is off: the person asked their phone for less motion.
  bool get still => EmdScope.of(this).still;

  /// The person asked for more contrast: raised parts get an edge.
  bool get outlined => EmdScope.of(this).outlined;

  /// The line around a part that can be pressed, when the person asked for clear edges. A filled part needs none, its colour shows it.
  BorderSide? get keyEdge {
    final scope = EmdScope.of(this);
    return scope.clearEdges ? BorderSide(color: scope.colors.edge, width: 1.5) : null;
  }

  /// The free space under the bars at the bottom, for the home line of the phone. Never less than 12.
  double get safeBottom {
    final p = MediaQuery.viewPaddingOf(this).bottom;
    return p < 12 ? 12 : p;
  }
}
