import 'package:flutter/widgets.dart';

import '../tokens/motion.dart';

/// How far the whole relief of a page is out, 0 to 1. One number flattens a page, for example when a sheet lies on it.
abstract class Lift extends ChangeNotifier {
  Lift();

  /// The lift for a part whose centre is at [centre] on the screen.
  double at(Offset Function() centre);

  static final Lift full = _Full();
}

class _Full extends Lift {
  @override
  double at(Offset Function() centre) => 1;
}

/// The relief of a page that comes in, goes, or lies under a sheet.
///
/// While [entering] runs, a ridge travels out from [origin] and every part rises as the ridge passes it. While [covered]
/// runs, something comes on top and this one sinks to [under].
class PageLift extends Lift {
  PageLift({required this.entering, required this.covered, required this.origin, required this.reach}) {
    entering.addListener(notifyListeners);
    covered.addListener(notifyListeners);
  }

  final Animation<double> entering, covered;
  Offset origin;
  double reach;

  /// What is left of the relief once something lies on top: nothing under a page, a trace under a sheet.
  double under = 0;

  @override
  double at(Offset Function() centre) {
    var lift = 1.0;
    if (entering.value < 1 && entering.status != AnimationStatus.dismissed) {
      final far = ((centre() - origin).distance / reach).clamp(0.0, 1.0);
      final begin = _arrives(far) * .62;
      lift = EmdMotion.spring.transform(((entering.value - begin) / (1 - begin)).clamp(0.0, 1.0));
    }
    return lift * (1 - (1 - under) * covered.value.clamp(0.0, 1.0));
  }

  /// When, 0 to 1, the ridge has covered a share [f] of its way: the curve it runs on, read backwards.
  static double _arrives(double f) {
    var lo = 0.0, hi = 1.0;
    for (var i = 0; i < 10; i++) {
      final m = (lo + hi) / 2;
      EmdMotion.run.transform(m) < f ? lo = m : hi = m;
    }
    return lo;
  }

  @override
  void dispose() {
    entering.removeListener(notifyListeners);
    covered.removeListener(notifyListeners);
    super.dispose();
  }
}

/// A lift that follows one animation from [from] to [to].
class TweenLift extends Lift {
  TweenLift(this.by, {this.from = 0, this.to = 1}) {
    by.addListener(notifyListeners);
  }
  final Animation<double> by;
  final double from, to;

  @override
  double at(Offset Function() centre) => from + (to - from) * by.value;

  @override
  void dispose() {
    by.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Hands a [Lift] to the relief below it.
class LiftScope extends InheritedWidget {
  const LiftScope({super.key, required this.lift, required super.child});
  final Lift lift;

  static Lift of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<LiftScope>()?.lift ?? Lift.full;

  @override
  bool updateShouldNotify(LiftScope old) => old.lift != lift;
}
