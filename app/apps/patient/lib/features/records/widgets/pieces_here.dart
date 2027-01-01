import 'package:emd_body3d/emd_body3d.dart' show BodyDetail;
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/body_places.dart';
import 'piece_words.dart';

/// Under a part that has pieces with names of their own: the chambers of the heart, the bones of the wrist. The one that is lit is marked.
class DetailsHere extends StatelessWidget {
  const DetailsHere(this.details, {super.key, required this.lit, required this.onDetail});
  final List<BodyDetail> details;
  final BodyDetail? lit;
  final ValueChanged<BodyDetail> onDetail;

  @override
  Widget build(BuildContext context) => EmdPills(
    label: context.words.recordsItsParts,
    lead: context.words.recordsItsParts,
    options: [for (final d in details) (d, context.pieceName(d.name))],
    chosen: {?lit},
    onChanged: onDetail,
    slide: true,
  );
}

/// Under a part that was touched: what else lies there, before it, behind it or in it. So a finger reaches what no finger can touch.
class PiecesHere extends StatelessWidget {
  const PiecesHere(this.pieces, {super.key, required this.onPiece});
  final List<Piece> pieces;
  final ValueChanged<Piece> onPiece;

  @override
  Widget build(BuildContext context) => EmdPills(
    label: context.words.recordsAlsoHere,
    lead: context.words.recordsAlsoHere,
    options: [for (final p in pieces) (p, context.pieceAndSide(p.name, p.side))],
    chosen: null,
    onChanged: onPiece,
    slide: true,
  );
}
