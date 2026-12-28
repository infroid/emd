import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The parts that have a place on the figure. Blood, nerves and the like are only in the list of all parts.
const bodySpots = {
  BodyPartId.brain: BodyShape.brain,
  BodyPartId.larynx: BodyShape.throat,
  BodyPartId.lungs: BodyShape.lungs,
  BodyPartId.heart: BodyShape.heart,
  BodyPartId.liver: BodyShape.liver,
  BodyPartId.stomach: BodyShape.stomach,
  BodyPartId.kidneys: BodyShape.kidneys,
  BodyPartId.digestion: BodyShape.gut,
  BodyPartId.muscles: BodyShape.upperArm,
  BodyPartId.joints: BodyShape.elbow,
};

extension BodyParts on List<BodyPart> {
  /// The ones to keep an eye on, the lowest score first. Without scores: the ones with a value to ask about, the most first.
  List<BodyPart> get watched => [
    for (final p in this)
      if (p.watched) p,
  ]..sort((a, b) => a._order.compareTo(b._order));

  List<BodyPart> get rest => [
    for (final p in this)
      if (!p.watched) p,
  ];

  /// A clinician has approved how scores are worked out, so there are some.
  bool get scored => any((p) => p.score != null);

  /// What the map shows first: the first one to keep an eye on that has a place on the figure.
  BodyPart get shownFirst =>
      watched.where((p) => bodySpots.containsKey(p.id)).firstOrNull ??
      firstWhere((p) => p.id == BodyPartId.heart, orElse: () => first);
}

extension OneBodyPart on BodyPart {
  bool get watched => state == null ? toAsk.isNotEmpty : state == BodyPartState.watch;
  int get _order => score ?? -toAsk.length;

  /// The values to ask a doctor about. A part can have one although its state is fine.
  List<BodyPartValue> get toAsk => [
    for (final v in values)
      if (v.needsLook) v,
  ];
}

/// Which readings of the person belong to a part. They are shown beside the values of the lab and are not in a score. A clinician has to confirm the list.
const _readings = {
  BodyPartId.heart: ['hr', 'bp'],
  BodyPartId.arteries: ['bp'],
  BodyPartId.lungs: ['oxygen'],
  BodyPartId.brain: ['sleep'],
  BodyPartId.metabolism: ['glucose', 'weight'],
};

/// What the person measured for this part, as far as there is something.
final partReadingsProvider = Provider.autoDispose.family<List<MeasureNow>, BodyPartId>(
  (ref, id) => [
    for (final measure in _readings[id] ?? const <String>[])
      if (ref.watch(measureProvider(measure)) case final m when m.last != null) m,
  ],
);
