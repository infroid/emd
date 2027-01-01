import 'package:flutter/foundation.dart';

import 'body_part.dart';

/// Where a part is found: the view one sees it in, its plain name, and the side when there are two. It says which part is meant before any
/// file has been read, and it means the same in both figures. [detail] is the name of a piece in it, such as a chamber of the heart.
@immutable
class BodyPlace {
  const BodyPlace(this.layer, this.name, [this.side = '', this.detail = '']);
  final BodyLayer layer;
  final String name, side, detail;

  bool isOf(BodyPart part) => part.name == name && (side.isEmpty || part.side == side);

  @override
  bool operator ==(Object other) =>
      other is BodyPlace && other.layer == layer && other.name == name && other.side == side && other.detail == detail;

  @override
  int get hashCode => Object.hash(layer, name, side, detail);

  @override
  String toString() => side.isEmpty ? name : '$name, ${side.toLowerCase()}';
}
