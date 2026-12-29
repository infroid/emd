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
  /// From the front: two halves, a few of the folds.
  brain(
    Rect.fromLTWH(135, 20, 72, 56),
    'M168.5 30.4C163.6 26.6 156.4 27.6 153.4 32.6C146.6 32.4 143 39 145 44.6C141.8 49.6 144 56.8 151 58C155 63.4 163.4 64 168.5 58.8Z'
    'M157.4 32.4C158.2 38.6 154.8 44 148.6 46C152.4 42.6 155.4 38 157.4 32.4ZM164 39.4C165.2 46.8 160.8 53.4 152.6 55.2C157.8 51.4 161.6 46 164 39.4Z',
    pair: true,
  ),
  throat(
    Rect.fromLTWH(147, 86, 48, 48),
    'M163 104C168.3 106 173.7 106 179 104L176 115V131C172.7 133 169.3 133 166 131V115Z',
  ),

  /// Three lobes on their right, which is our left, and two on their left with room for the heart.
  lungs(
    Rect.fromLTWH(112, 134, 118, 82),
    'M156 146C149 145 141 153 135 164C131 171 128 178 126 186L160.5 184C162 175 163 160 162 151C162 147 159 146 156 146Z'
    'M125.2 189.5L160.6 187.5C161.6 196 162 204 161.5 211C157 211.5 153 212.3 149.5 213.3C141 207 131 199 124 195C124.3 193 124.7 191.3 125.2 189.5Z'
    'M123.2 199C131 203 139 209 145.5 214.6C138 216.5 130 219 124.5 219.5C119 219.5 119.5 209 123.2 199Z'
    'M186 146C193 145 201 153 207 164C212 172 215 181 217 189.5C209 196 200 205 193.5 213.5C190 213.8 187.5 213 187 211C190 205 193 199 192 193C190 186 182 183 180 176'
    'C179 168 179.5 158 180 151C180 147 183 146 186 146Z'
    'M218.2 193.5C222 205 223.5 219.5 217.5 219.5C211 219 204 216.5 197.5 214.8C203.5 207 210.5 200 218.2 193.5Z',
  ),

  /// The organ, not the sign: its tip points to their left, the aorta bends over it.
  heart(
    Rect.fromLTWH(172, 178, 54, 48),
    'M173.5 181.5H178.7V190.5H181.2V186C181.2 180 185.3 176.6 190 176.6C195 176.6 198.8 180.2 199 185.4L206.5 183.4L208 188.6L200.6 190.8'
    'C205.5 194.5 209 201 211.5 208C214.5 216 213 223.5 206 223.5C196 223.5 184 218 178 212C172 206.5 171.5 199 173.5 195Z',
  ),

  /// The large right lobe and the thin left one.
  liver(
    Rect.fromLTWH(112, 220, 68, 48),
    'M120 236C121 227 137 221.5 153 222.5C154.5 231 153.5 240 150.5 247.5C143 254 133 260 126 261.5C119 262.5 118 246 120 236Z'
    'M156.5 222.7C165 223 173 224 179 226.5C183 228.5 181.5 232 177 234.5C170 238.5 162 242.5 154.5 246C157 238.5 157.8 230.5 156.5 222.7Z',
  ),

  /// The dome is higher than the way in.
  stomach(
    Rect.fromLTWH(181, 222, 50, 48),
    'M188.5 224H194.5C195 228 196.5 230.5 199 231C202 226.5 208 224 214 226C223 229 226 238.5 224 248C221.5 260 211 267.5 199.5 266.5C194 266 190 263.8 186.5 262'
    'C183 260.5 182 257.5 183.5 255C185 252.5 188 252.5 191 253.8C197 256 203 253 204 247C205 241 200 238.5 195 236.5C190.5 234.5 189 230 188.5 224Z',
  ),

  /// Their right one lies a little lower, under the liver.
  kidneys(
    Rect.fromLTWH(112, 268, 118, 48),
    'M139 274C129 273 123 283 123.5 293C124 303 130 310.5 138 310C144 309.5 147 304 144.5 299C142.5 295.5 142.5 290.5 145 287C148.5 281.5 145.5 274.5 139 274Z'
    'M203 269C213 268 219 278 218.5 288C218 298 212 305.5 204 305C198 304.5 195 299 197.5 294C199.5 290.5 199.5 285.5 197 282C193.5 276.5 196.5 269.5 203 269Z',
  ),

  /// The large bowel around the small one.
  gut(
    Rect.fromLTWH(135, 314, 72, 52),
    'M140 353V321.5A4 4 0 0 1 144 317.5H198A4 4 0 0 1 202 321.5V346A5 5 0 0 1 197 351H180A5 5 0 0 0 175 356V361'
    'M150 326H188A3.8 3.8 0 0 1 188 333.6H154A3.8 3.8 0 0 0 154 341.2H190',
    line: 5.5,
  ),

  /// The biceps with its two heads.
  upperArm(
    Rect.fromLTWH(64, 172, 48, 66),
    'M100.6 174C93.5 178 86 189.5 82 203C78.4 215.5 77.8 226 79.8 231.4C85.8 225.6 90.4 213 94.2 200.4C97.4 190 100.6 182 100.6 174Z'
    'M103.6 176C103.8 184 101 192.6 97.8 202.6C94 215 89 226.6 82.8 233.4C91 232.4 98.6 222.4 102.8 210C106.8 198 108 184 103.6 176Z',
  ),

  /// Two bones that meet: the joint.
  elbow(
    Rect.fromLTWH(233, 231, 48, 48),
    'M250.6 232H261.8C262 238.4 264.4 241 268 244C271.4 248.6 267.4 253.8 262 252.8C259 252 257 251.8 254 252.8C248.6 254 244 250.6 246 245.8C249.2 241.8 251 238 250.6 232Z'
    'M247 256.2C251 257 254 255.4 257 255.4C261 255.4 264 256.8 267.8 256C269.2 261 266.4 264.4 265.8 270L265.4 278H253.6C253.4 271.4 252.2 266.4 249.4 263C247.2 260.8 246.4 258.8 247 256.2Z',
  );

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
