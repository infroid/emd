import 'package:flutter/foundation.dart';

import 'body_part.dart';

/// Where a part is found: the view one sees it in, its plain name, and the side when there are two. It says which part is meant before any
/// file has been read, and it means the same in both figures.
@immutable
class BodyPlace {
  const BodyPlace(this.layer, this.name, [this.side = '']);
  final BodyLayer layer;
  final String name, side;

  bool isOf(BodyPart part) => part.name == name && (side.isEmpty || part.side == side);

  @override
  bool operator ==(Object other) =>
      other is BodyPlace && other.layer == layer && other.name == name && other.side == side;

  @override
  int get hashCode => Object.hash(layer, name, side);

  @override
  String toString() => side.isEmpty ? name : '$name, ${side.toLowerCase()}';
}
