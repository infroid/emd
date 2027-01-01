import 'package:emd_body3d/emd_body3d.dart' show BodyPlace, bodyCredit;
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/body_health.dart';
import 'body_words.dart';
import 'piece_words.dart';

/// What was found: a part of the records, or a piece of the 3D body by its place.
typedef FoundPart = ({BodyPartId? id, BodyPlace? place});

/// All parts of the records, with a search by name, by value and by record. What is typed also finds each of the pieces of the 3D body, down
/// to a single rib or a chamber of the heart. It is the way to them for people who cannot see or touch the body. It closes with what was tapped.
class PartsSheet extends StatefulWidget {
  const PartsSheet(this.parts, this.pieces, {super.key});
  final List<BodyPart> parts;
  final List<FoundPiece> pieces;

  @override
  State<PartsSheet> createState() => _PartsSheetState();
}

class _PartsSheetState extends State<PartsSheet> {
  final _search = TextEditingController();

  /// Whoever needs more than these types another letter.
  static const _most = 30;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, typed = _search.text.trim(), all = widget.parts;
    final found = [
          for (final p in all)
            if (_fits(p, typed.toLowerCase())) p,
        ],
        pieces = matching(widget.pieces, typed).take(_most).toList();
    return EmdSheet(
      title: w.recordsAllParts,
      foot: [EmdButton.secondary(FrameWords.of(context).close, onPressed: context.closeSheet<FoundPart>)],
      children: [
        EmdSearch(w.recordsPartsHint, controller: _search, onChanged: (_) => setState(() {})),
        if (typed.isEmpty) ...[
          if (all.watched.isNotEmpty) ...[
            EmdSection(all.scored ? w.recordsWatchList : w.recordsAskList),
            _rings(all.watched),
          ],
          if (all.rest.isNotEmpty) ...[EmdSection(w.recordsRest), _rings(all.rest)],
        ] else if (found.isEmpty && pieces.isEmpty)
          EmdEmpty(
            w.recordsNoPart(typed),
            icon: EmdIcons.search,
            action: w.recordsClearSearch,
            onAction: () => setState(_search.clear),
          )
        else ...[
          const Gap.slab(),
          if (found.isNotEmpty) _rings(found),
          if (pieces.isNotEmpty) ...[
            if (found.isNotEmpty) EmdSection(w.recordsPieces),
            EmdSlab(
              children: [
                for (final (view, p, d) in pieces)
                  EmdRow(
                    context.pieceAndSide(d?.name ?? p.name, p.side),
                    sub: switch (d?.medical ?? p.medical) {
                      final medical when medical == (d?.name ?? p.name) => null,
                      final medical => medical,
                    },
                    onPressed: () => context.closeSheet<FoundPart>((
                      id: null,
                      place: BodyPlace(view, p.name, p.side, d?.name ?? ''),
                    )),
                  ),
              ],
            ),
          ],
        ],
        const Gap(),
        // the licence of the models asks for it wherever the body is shown
        const Words.small(bodyCredit, center: true),
      ],
    );
  }

  Widget _rings(List<BodyPart> parts) => EmdRings([
    for (final p in parts) context.partRing(p, onPressed: () => context.closeSheet<FoundPart>((id: p.id, place: null))),
  ]);

  bool _fits(BodyPart p, String typed) => [
    context.partName(p),
    p.id.value,
    for (final v in p.values) v.name,
    for (final r in p.records) r.title,
  ].any((name) => name.toLowerCase().contains(typed));
}
