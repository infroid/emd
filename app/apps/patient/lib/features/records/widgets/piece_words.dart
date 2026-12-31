import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../body_places.dart';

/// How a piece of the 3D body is called: in the words people use, and as doctors call it.
extension PieceWords on BuildContext {
  bool get _hindi => Localizations.localeOf(this).languageCode == 'hi';

  String pieceName(String name) => _hindi ? namesHi[name] ?? name : name;

  /// "Kneecap, left"
  String pieceAndSide(String name, String side) =>
      side.isEmpty ? pieceName(name) : words.recordsPiece(pieceName(name), side);

  /// The medical name and the side, as far as the title does not say them.
  String? pieceSub(Piece piece) {
    final medical = piece.medical == piece.name ? '' : piece.medical;
    if (piece.side.isEmpty) return medical.isEmpty ? null : medical;
    return medical.isEmpty ? words.recordsSide(piece.side) : words.recordsPiece(medical, piece.side);
  }

  String viewName(BodyLayer view) => words.recordsBodyView(view.name);
}

/// A piece that fits what was typed, and the view to see it in.
typedef FoundPiece = (BodyLayer, Piece);

/// Every piece once, in the view where one looks for it: the heart and the brain stand in three.
List<FoundPiece> everyPiece(List<Piece> Function(BodyLayer view) piecesOf) {
  final seen = <String>{};
  return [
    for (final view in const [
      BodyLayer.organs, BodyLayer.bones, BodyLayer.muscles, BodyLayer.vessels, BodyLayer.nerves, BodyLayer.lymph, //
    ])
      for (final piece in [...piecesOf(view)]..sort((a, b) => '$a'.compareTo('$b')))
        if (seen.add('$piece ${piece.medical}')) (view, piece),
  ];
}

/// The pieces whose plain, medical or Hindi name holds every word, those that begin with the first word before the others.
List<FoundPiece> matching(List<FoundPiece> all, String typed) {
  final asked = typed.toLowerCase().split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
  if (asked.isEmpty) return const [];
  List<String> names(Piece p) => ['$p', p.medical, namesHi[p.name] ?? ''].map((n) => n.toLowerCase()).toList();
  final first = <FoundPiece>[], later = <FoundPiece>[];
  for (final found in all) {
    final n = names(found.$2), text = n.join(' ');
    if (!asked.every(text.contains)) continue;
    (n.any((name) => name.startsWith(asked.first)) ? first : later).add(found);
  }
  return [...first, ...later];
}
