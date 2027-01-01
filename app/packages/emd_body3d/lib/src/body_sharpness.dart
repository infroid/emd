/// How finely the body is drawn. At rest every point of the screen is drawn. While it moves a slow phone draws fewer, so that it does not stumble.
///
/// The engine has a rule of its own for this. It measures the time between two pictures, and at rest we ask for fewer pictures to spare the
/// battery: it took that for a slow phone and made everything coarse, for good.
class BodySharpness {
  /// While it moves: 1 draws every point of the screen, .5 one of four.
  double get moving => _moving;
  double _moving = 1;

  static const _least = .55, _step = .8;

  /// So many pictures are looked at together, and each may take so long: 40 a second.
  static const _pictures = 24, _enough = 1 / 40;
  final _times = <double>[];
  int _heldBefore = 0;

  /// A picture was asked for [seconds] after the last one, in the middle of a movement. [held] counts how often the graphics chip was still busy
  /// and the last picture stayed.
  void step(double seconds, {int held = 0}) {
    if (seconds <= 0) return;
    if (_times.isEmpty) _heldBefore = held;
    _times.add(seconds);
    if (_times.length < _pictures) return;
    // The one in the middle: a single long one is something else that the phone did.
    _times.sort();
    final drawn = (_times.length - (held - _heldBefore)).clamp(1, _times.length);
    final each = _times[_pictures ~/ 2] * _times.length / drawn;
    if (each > _enough) _moving = (_moving * _step).clamp(_least, 1);
    _times.clear();
  }

  /// It stands still: the next movement is measured by itself.
  void rest() => _times.clear();
}
