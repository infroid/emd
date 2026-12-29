import 'dart:math' as math;

/// A value that is always on its way to [target] and can be sent somewhere else at any moment, without a jump and without a stop.
///
/// This is why a movement of the body can be caught, turned round or cut short: there is no animation with a start and an end.
class Spring {
  Spring(this.value, {required this.speed, this.bounce = 0, this.near = .0005}) : target = value;

  double value, target, velocity = 0;

  /// How fast it goes: it has all but arrived after 5 / [speed] seconds.
  final double speed;

  /// 0 arrives without going too far, .2 goes a little too far and comes back.
  final double bounce;

  /// Closer than this counts as arrived.
  final double near;

  bool get atRest => value == target && velocity == 0;

  /// Holds it at a place, as a finger does.
  void hold(double at) {
    value = target = at;
    velocity = 0;
  }

  void step(double seconds) {
    if (atRest) return;
    // Small steps, so that a slow frame does not make it swing.
    final n = math.max(1, (seconds * 240).ceil()), dt = seconds / n, drag = 2 * (1 - bounce) * speed;
    for (var i = 0; i < n; i++) {
      velocity += ((target - value) * speed * speed - velocity * drag) * dt;
      value += velocity * dt;
    }
    if ((target - value).abs() < near && velocity.abs() < near * speed) hold(target);
  }
}
