import 'dart:async';

import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'body_controller.dart';
import 'body_places.dart';
import 'widgets/body_overview.dart';
import 'widgets/body_words.dart';
import 'widgets/part_menu.dart';
import 'widgets/part_values.dart';
import 'widgets/parts_sheet.dart';
import 'widgets/piece_words.dart';
import 'widgets/pieces_here.dart';
import 'widgets/which_body.dart';

/// The body in 3D. One turns it, sees it with its organs, bones or muscles, and touches a part: it comes out, and its values stand below.
class AnatomyScreen extends ConsumerStatefulWidget {
  const AnatomyScreen({super.key, this.start});

  /// Opens with this part of the records already out.
  final String? start;

  @override
  ConsumerState<AnatomyScreen> createState() => _AnatomyScreenState();
}

class _AnatomyScreenState extends ConsumerState<AnatomyScreen> {
  late final BodyMotion _motion;
  final _page = ScrollController();

  /// The part of the records that was chosen. Null when a finger touched a piece of the body: then the page bears the name of that piece.
  BodyPartId? _chosen;

  BodyPlace? get _start => bodyPlaces[BodyPartId.values.where((p) => p.value == widget.start).firstOrNull];

  @override
  void initState() {
    super.initState();
    final pulse = ref.read(measureProvider('hr')).last, start = _start;
    _motion = BodyMotion(
      pulse: pulse == null ? const Pulse.none() : Pulse(pulse.value.toDouble()),
      first: start?.layer ?? BodyLayer.organs,
    );
    if (start != null) _choose(BodyPartId.fromJson(widget.start));
    _motion.addListener(_moved);
  }

  @override
  void dispose() {
    _motion.dispose();
    _page.dispose();
    super.dispose();
  }

  /// Can be called while a picture is being made, so the page is built again with the next one.
  void _moved() {
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) return setState(() {});
    SchedulerBinding.instance.addPostFrameCallback((_) => mounted ? setState(() {}) : null);
    SchedulerBinding.instance.scheduleFrame();
  }

  void _choose(BodyPartId id) {
    _chosen = id;
    if (bodyPlaces[id] case final place?) _motion.ask(place);
    _up();
  }

  void _touched(BodyTouch? touch) {
    if (touch == null) return _motion.shown == null ? null : _motion.back();
    if (touch.part != _motion.shown) return _bring(touch.part, touch.here);
    if (touch.detail == _motion.detail) return;
    if (touch.detail != null) Buzz.once();
    _motion.pick(touch.detail);
  }

  /// Chosen by its name, so the part turns until one sees it. Once more: the whole part again.
  void _detail(BodyDetail detail) {
    Buzz.once();
    _motion.pick(detail == _motion.detail ? null : detail, find: true);
    _up();
  }

  /// Another piece of those that lie there. The one before stays in the row, so that one can go back to it.
  void _instead(Piece piece) => _bring(piece, [
    ?_motion.shown,
    for (final p in _motion.here)
      if (p != piece) p,
  ]);

  void _bring(Piece piece, List<Piece> here) {
    Buzz.once();
    _chosen = null;
    _motion.show(piece, here: here);
    _up();
  }

  /// What was chosen further down has to be seen.
  void _up() {
    if (!_page.hasClients || _page.offset == 0) return;
    if (context.still) return _page.jumpTo(0);
    unawaited(_page.animateTo(0, duration: EmdMotion.move, curve: Curves.easeOut));
  }

  Future<void> _search(List<BodyPart> parts) async {
    final found = await context.sheet<FoundPart>((_) => PartsSheet(parts, everyPiece(_motion.partsOf)));
    if (found == null || !mounted) return;
    if (found.id case final id?) return _choose(id);
    _chosen = null;
    _motion.ask(found.place!);
    _up();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, m = _motion, piece = m.shown, place = m.asked, out = piece != null || place != null;
    final all = ref.watch(bodyPartsProvider),
        parts = all.value ?? const <BodyPart>[],
        figure = ref.watch(figureProvider),
        asks = ref.watch(asksFigureProvider);
    final id = _chosen ?? _healthOf(piece, place), part = parts.where((p) => p.id == id).firstOrNull;
    // a part that this page was opened with goes with the page
    final step = m.isNear || (out && !(_start != null && _chosen?.value == widget.start));
    return PopScope(
      canPop: !step,
      onPopInvokedWithResult: (gone, _) => gone ? null : m.back(),
      child: EmdPage(
        controller: _page,
        head: Semantics(
          liveRegion: out,
          child: EmdHead(
            out ? _title(id, piece, place) : w.recordsBodyMap,
            sub: out ? _sub(piece) : null,
            leading: BackKey(onPressed: step ? m.back : null),
            trailing: [
              if (out && part != null) PartMenu(part),
              if (!out && !asks) ...[
                EmdKey(EmdIcons.people, label: w.recordsOtherFigure, onPressed: () => _other(figure)),
                EmdKey(EmdIcons.search, label: w.recordsAllParts, onPressed: () => _search(parts)),
              ],
            ],
          ),
        ),
        foot: switch (part) {
          _ when asks => null,
          _ when !out => EmdFoot(children: [BodyViews(m, parts, figure: figure ?? BodyFigure.one)]),
          final p? => EmdFoot(
            children: [
              EmdButton(w.recordsSpecialist, onPressed: () => context.open('specialtyDocs', {'id': p.speciality})),
            ],
          ),
          null => null,
        },
        children: [
          SizedBox(
            height: (MediaQuery.sizeOf(context).height * .46).clamp(250.0, 440.0),
            // out to the edges of the phone, so that from near it is not cut off beside them
            child: figure == null
                ? (asks ? const WhichBody() : null)
                : BodyStage(
                    motion: m,
                    figure: figure,
                    margin: context.side,
                    label: w.recordsFigure(context.viewName(m.layer)),
                    marks: [for (final MapEntry(key: id, value: place) in bodyPlaces.entries) _mark(id, place, parts)],
                    instead: id == null ? null : EmdObject(bodyPartObj(id), size: 150),
                    onTouch: _touched,
                    closer: w.recordsCloser,
                    further: w.recordsFurther,
                  ),
          ),
          if (piece != null && piece.details.isNotEmpty) DetailsHere(piece.details, lit: m.detail, onDetail: _detail),
          if (piece != null && m.here.isNotEmpty) PiecesHere(m.here, onPiece: _instead),
          const Gap(),
          // one question at a time: the values wait until somebody stands there
          if (asks)
            const SizedBox()
          else if (!out)
            AsyncView(
              all,
              part: true,
              rows: 1,
              onRetry: () => ref.invalidate(bodyPartsProvider),
              builder: (_, parts) => ref.watch(bodyIsNewProvider)
                  ? const NoValues()
                  : BodyOverview(parts, view: m.layer, onPart: _choose, onAll: _search),
            )
          else if (id == null || (all.hasValue && part == null))
            const NoValues()
          else ...[
            if (_chosen == null && w.bodyPart(id.name) != _title(id, piece, place)) EmdSection(w.bodyPart(id.name)),
            AsyncView(
              ref.watch(bodyPartProvider(id)),
              onRetry: () => ref.invalidate(bodyPartProvider(id)),
              builder: (_, p) => PartValues(p),
            ),
          ],
        ],
      ),
    );
  }

  BodyPartId? _healthOf(Piece? piece, BodyPlace? place) => piece != null
      ? healthOf(piece.net, piece.name)
      : place == null
      ? null
      : healthOf(place.layer.nets.first, place.name);

  String _title(BodyPartId? id, Piece? piece, BodyPlace? place) => _motion.detail != null
      ? context.pieceName(_motion.detail!.name)
      : _chosen != null
      ? context.words.bodyPart(id!.name)
      : context.pieceName(piece?.name ?? place!.name);

  /// Under "Joints" stands "Kneecap, left", under "Kneecap" its medical name.
  String? _sub(Piece? piece) {
    if (piece == null) return null;
    if (_chosen == null || _motion.detail != null) return context.pieceSub(piece, _motion.detail);
    final name = context.pieceAndSide(piece.name, piece.side);
    return name == context.words.bodyPart(_chosen!.name) ? null : name;
  }

  BodyMark _mark(BodyPartId id, BodyPlace place, List<BodyPart> parts) {
    final part = parts.where((p) => p.id == id).firstOrNull;
    return BodyMark(
      place,
      say: part == null ? context.words.bodyPart(id.name) : context.sayPart(part),
      watch: part?.watched ?? false,
      at: switch (id) {
        BodyPartId.brain => const Alignment(0, -.35),
        BodyPartId.lungs => const Alignment(-.55, -.1),
        BodyPartId.vision || BodyPartId.hearing => const Alignment(-.95, 0),
        BodyPartId.liver => const Alignment(-.4, 0),
        BodyPartId.kidneys => const Alignment(-.7, 0),
        BodyPartId.stomach => const Alignment(.4, 0),
        _ => Alignment.center,
      },
      onPressed: () => _choose(id),
    );
  }

  void _other(BodyFigure? now) => ref
      .read(phoneSettingsProvider.notifier)
      .setFigure((now == BodyFigure.one ? BodyFigure.two : BodyFigure.one).letter);
}
