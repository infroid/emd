import 'package:flutter/widgets.dart';

import '../icons/svg_path.dart';

/// The line down the middle of the figure, in its own numbers.
const bodyMiddle = 171.0;

/// The left half, down to where the figure fades out. The right one is the same.
final bodyOutline = _both(
  svgPath(
    'M171 15.3C161.3 15.3 152.3 19.8 145.8 26.8C132.3 41.4 134.3 56.4 139.1 73.2C140.3 77.2 141.3 81.8 143.2 85.5'
    'C145.9 90.8 149.8 94.1 151.4 99.7C152.7 104.5 152.8 118 150.8 122.5C147.2 131 126.1 139.6 117.4 141.8'
    'C111.3 143.3 105.5 142.3 100.1 144.2C96.3 145.5 93 148 90.6 151.3C88.5 154.2 87.1 157.8 86.1 161.2'
    'C83.6 169.7 81.7 180.3 79.9 189C69 241.6 61.7 293.8 53.9 346.8C51.8 360.8 47.3 387.3 47.1 400.3L85.7 400'
    'C92.1 358.7 97.3 317.4 104 275.9C104.9 270.7 108.7 244.8 112.1 242.6C117 239.4 118.4 255.7 118.6 258.2'
    'C120.4 281 116.7 302.4 110.8 324.4C109.4 329.9 107.1 336.8 106.4 342.3C105.3 351.4 106 388.9 106 400.8H171Z',
  ),
);

/// The shapes on the figure, and the area around each that takes a tap. In this order they lie on each other: the heart is over the lungs.
enum BodyShape {
  brain(
    Rect.fromLTWH(135, 20, 72, 56),
    'M168.5 31c-5-4-12-3-15 2-7 0-10 7-8 12-3 5-1 12 6 13 4 5 12 6 17 1z',
    pair: true,
  ),
  throat(
    Rect.fromLTWH(147, 86, 48, 48),
    'M163 104C168.3 106 173.7 106 179 104L176 115V131C172.7 133 169.3 133 166 131V115Z',
  ),
  lungs(
    Rect.fromLTWH(112, 134, 118, 82),
    'M161 147c-6-4-15 0-21 9-12 16-18 33-18 49 0 9 8 11 16 8l17-6c5-2 8-5 8-11v-42c0-4 0-6-2-7z',
    pair: true,
  ),
  heart(
    Rect.fromLTWH(172, 178, 54, 48),
    'M185 217.6C162.9 196.5 169.5 175.4 182.2 178.1 188.1 179.4 191.1 184.1 191.1 189.2 193.1 184.5 197.8 181.5 203.7 182.7 216.4 185.4 213.8 207.3 185 217.6Z',
  ),
  liver(
    Rect.fromLTWH(112, 220, 68, 48),
    'M122 229c14-9 40-11 58-4 5 2 5 6 0 9-13 6-23 18-38 23-14 5-23 2-24-8-1-8 0-16 4-20z',
  ),
  stomach(
    Rect.fromLTWH(181, 222, 50, 48),
    'M198 229c12-5 24 2 25 16 1 15-11 24-25 22-8-1-12-6-9-10 3-3 8-2 10-8 3-7-7-16-1-20z',
  ),
  kidneys(
    Rect.fromLTWH(112, 268, 118, 48),
    'M139 269c-10 0-16 9-16 18s6 18 15 18c6 0 8-5 5-10-2-4-2-8 1-12 4-6 1-14-5-14z',
    pair: true,
  ),
  gut(Rect.fromLTWH(140, 314, 62, 48), 'M152 316h36a8.5 8.5 0 0 1 0 17h-34a8.5 8.5 0 0 0 0 17h36', line: 10),
  upperArm(Rect.fromLTWH(64, 172, 48, 66), 'M98 176c9 4 10 20 5 34-4 13-13 22-19 20-7-3-7-18-3-31 4-14 11-26 17-23z'),
  elbow(Rect.fromLTWH(233, 231, 48, 48), 'M257 243a11 11 0 0 1 0 22a11 11 0 0 1 0-22z');

  const BodyShape(this.hit, this._data, {this.pair = false, this.line});
  final Rect hit;
  final String _data;

  /// Drawn on both sides.
  final bool pair;

  /// How wide the line is, for a shape that is a line.
  final double? line;

  static final _paths = <BodyShape, Path>{};
  Path get path => _paths[this] ??= pair ? _both(svgPath(_data)) : svgPath(_data);
}

/// With its mirror image: the body is the same on both sides.
Path _both(Path left) {
  final mirror = Matrix4.identity()
    ..setEntry(0, 0, -1)
    ..setEntry(0, 3, 2 * bodyMiddle);
  return Path.combine(PathOperation.union, left, left.transform(mirror.storage));
}
