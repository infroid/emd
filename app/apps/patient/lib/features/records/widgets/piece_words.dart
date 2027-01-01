import 'package:emd_body3d/emd_body3d.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/body_places.dart';

/// How a piece of the 3D body is called: in the words people use, and as doctors call it.
extension PieceWords on BuildContext {
  bool get _hindi => Localizations.localeOf(this).languageCode == 'hi';

  String pieceName(String name) => _hindi ? namesHi[name] ?? name : name;

  /// "Kneecap, left"
  String pieceAndSide(String name, String side) =>
      side.isEmpty ? pieceName(name) : words.recordsPiece(pieceName(name), side);

  /// The medical name and the side, as far as the title does not say them. Of the [detail], when one is looked at.
  String? pieceSub(Piece piece, [BodyDetail? detail]) {
    final (name, latin) = detail == null ? (piece.name, piece.medical) : (detail.name, detail.medical);
    final medical = latin == name ? '' : latin;
    if (piece.side.isEmpty) return medical.isEmpty ? null : medical;
    return medical.isEmpty ? words.recordsSide(piece.side) : words.recordsPiece(medical, piece.side);
  }

  String viewName(BodyLayer view) => words.recordsBodyView(view.name);
}

/// A piece that fits what was typed, and the view to see it in. With a detail, that one in it.
typedef FoundPiece = (BodyLayer, Piece, BodyDetail?);

/// Every piece once, in the view where one looks for it: the heart and the brain stand in three. After it come its details.
List<FoundPiece> everyPiece(List<Piece> Function(BodyLayer view) piecesOf) {
  final seen = <String>{};
  return [
    for (final view in const [
      BodyLayer.organs, BodyLayer.bones, BodyLayer.muscles, BodyLayer.vessels, BodyLayer.nerves, BodyLayer.lymph, //
    ])
      for (final piece in [...piecesOf(view)]..sort((a, b) => '$a'.compareTo('$b')))
        for (final detail in [null, ...piece.details])
          if (seen.add('${detail ?? piece} ${piece.side} ${detail?.medical ?? piece.medical}')) (view, piece, detail),
  ];
}

/// Whether the words that were typed are the whole [name]. Their last letter may be missing: "testicle" for "Testicles".
bool _isAll(String name, List<String> asked) {
  final words = name.split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
  bool same(String word, String typed) => word == typed || (word.startsWith(typed) && word.length == typed.length + 1);
  return words.length == asked.length && words.every((w) => asked.any((a) => same(w, a)));
}

/// The pieces whose plain, medical or Hindi name holds every word, those that begin with the first word before the others. A quiet one is only
/// found by whoever types a whole name of it, plain, medical or in Hindi.
List<FoundPiece> matching(List<FoundPiece> all, String typed) {
  final asked = typed.toLowerCase().split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
  if (asked.isEmpty) return const [];
  List<String> names(Piece p, BodyDetail? d) => [
    d == null ? '$p' : '$d, ${p.side}',
    d?.medical ?? p.medical,
    namesHi[d?.name ?? p.name] ?? '',
  ].map((n) => n.toLowerCase()).toList();
  final first = <FoundPiece>[], later = <FoundPiece>[];
  for (final found in all) {
    final n = names(found.$2, found.$3), text = n.join(' ');
    if (found.$2.quiet
        ? !n.any((name) => name.split(',').any((one) => _isAll(one, asked)))
        : !asked.every(text.contains)) {
      continue;
    }
    (n.any((name) => name.startsWith(asked.first)) ? first : later).add(found);
  }
  return [...first, ...later];
}
