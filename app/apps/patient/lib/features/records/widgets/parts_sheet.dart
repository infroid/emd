import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../body_controller.dart';
import 'body_words.dart';

/// All parts of the body, with a search by name, by value and by record. It closes with the part that was tapped.
class PartsSheet extends StatefulWidget {
  const PartsSheet(this.parts, {super.key});
  final List<BodyPart> parts;

  @override
  State<PartsSheet> createState() => _PartsSheetState();
}

class _PartsSheetState extends State<PartsSheet> {
  final _search = TextEditingController();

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
    ];
    return EmdSheet(
      title: w.recordsAllParts,
      foot: [EmdButton.secondary(FrameWords.of(context).close, onPressed: context.closeSheet<BodyPartId>)],
      children: [
        EmdSearch(w.recordsPartsHint, controller: _search, onChanged: (_) => setState(() {})),
        if (typed.isEmpty) ...[
          if (all.watched.isNotEmpty) ...[
            EmdSection(all.scored ? w.recordsWatchList : w.recordsAskList),
            _rings(all.watched),
          ],
          if (all.rest.isNotEmpty) ...[EmdSection(w.recordsRest), _rings(all.rest)],
        ] else if (found.isEmpty)
          EmdEmpty(
            w.recordsNoPart(typed),
            icon: EmdIcons.search,
            action: w.recordsClearSearch,
            onAction: () => setState(_search.clear),
          )
        else ...[
          const Gap.slab(),
          _rings(found),
        ],
      ],
    );
  }

  Widget _rings(List<BodyPart> parts) =>
      EmdRings([for (final p in parts) context.partRing(p, onPressed: () => context.closeSheet(p.id))]);

  bool _fits(BodyPart p, String typed) => [
    context.partName(p),
    p.id.value,
    for (final v in p.values) v.name,
    for (final r in p.records) r.title,
  ].any((name) => name.toLowerCase().contains(typed));
}
