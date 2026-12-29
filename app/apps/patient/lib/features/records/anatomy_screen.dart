import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'body_controller.dart';
import 'widgets/body_words.dart';
import 'widgets/parts_sheet.dart';

/// Which part of the body needs a look? A tap on the figure chooses a part, the row below opens it.
class AnatomyScreen extends ConsumerStatefulWidget {
  const AnatomyScreen({super.key});

  @override
  ConsumerState<AnatomyScreen> createState() => _AnatomyScreenState();
}

class _AnatomyScreenState extends ConsumerState<AnatomyScreen> {
  BodyPartId? _chosen;

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(bodyPartsProvider), parts = all.value ?? const [];
    return EmdPage(
      head: EmdHead(
        w.recordsBodyMap,
        leading: const BackKey(),
        trailing: [
          if (parts.isNotEmpty) EmdKey(EmdIcons.search, label: w.recordsAllParts, onPressed: () => _search(parts)),
        ],
      ),
      children: [
        AsyncView(
          all,
          onRetry: () => ref.invalidate(bodyPartsProvider),
          builder: (_, parts) => parts.isEmpty ? _empty() : _map(parts),
        ),
      ],
    );
  }

  Widget _empty() => EmdEmpty(
    context.words.recordsNoParts,
    obj: Obj.mannequin,
    words: context.words.recordsNoPartsWords,
    action: context.words.recordsAdd,
    onAction: () => context.open('upload'),
  );

  Widget _map(List<BodyPart> parts) {
    final w = context.words, shown = parts.where((p) => p.id == _chosen).firstOrNull ?? parts.shownFirst;
    final watched = [...parts.watched.where((p) => p != shown)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdBody([
          for (final p in parts)
            if (bodySpots[p.id] case final shape?)
              BodySpot(
                shape,
                say: context.sayPart(p),
                watch: p.watched,
                on: p == shown,
                onPressed: () => setState(() => _chosen = p.id),
              ),
        ], label: w.recordsFigure),
        const Gap(),
        Semantics(liveRegion: true, child: EmdSlab(children: [_row(shown)])),
        EmdSection(
          switch (parts.scored) {
            _ when watched.isNotEmpty && shown.watched => parts.scored ? w.recordsAlsoWatch : w.recordsAlsoAsk,
            true => watched.isEmpty ? w.recordsNothingElse : w.recordsWatchList,
            false => watched.isEmpty ? w.recordsAllParts : w.recordsAskList,
          },
          action: w.recordsAllOf('${parts.length}'),
          onAction: () => _search(parts),
        ),
        if (watched.isNotEmpty) EmdRings([for (final p in watched) context.partRing(p, onPressed: () => _open(p.id))]),
        const Gap(),
        Words.small(parts.scored ? w.recordsScoresNote : w.recordsValuesNote, center: true),
      ],
    );
  }

  Widget _row(BodyPart p) => EmdRow(
    context.partName(p),
    lead: EmdMiniDial(
      obj: bodyPartObj(p.id),
      fill: context.ringOf(p),
      flat: p.score == null,
      tone: p.watched ? RingPart.watch : RingPart.done,
      size: 64,
    ),
    sub: context.partScore(p),
    under: [Words.small(context.partState(p), tone: p.watched ? Tone.warn : Tone.muted)],
    say: context.sayPart(p),
    onPressed: () => _open(p.id),
  );

  void _open(BodyPartId id) => context.open('organ', {'id': id.value});

  Future<void> _search(List<BodyPart> parts) async {
    final id = await context.sheet<BodyPartId>((_) => PartsSheet(parts));
    if (id != null && mounted) _open(id);
  }
}
