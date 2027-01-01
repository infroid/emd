import 'package:emd_body3d/emd_body3d.dart' show BodyFigure, BodyLayer;
import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'body_places.dart';

/// Whose body stands there: the choice of the person, or else as they gave their sex. Null as long as neither is known, so that nobody first
/// meets another body than their own.
final figureProvider = Provider.autoDispose<BodyFigure?>((ref) {
  final chosen = ref.watch(phoneSettingsProvider.select((s) => s.figure)), person = ref.watch(personProvider);
  if (chosen != null) return BodyFigure.values.firstWhere((f) => f.letter == chosen, orElse: () => BodyFigure.one);
  return switch (person.value?.sex) {
    PersonSex.male => BodyFigure.two,
    PersonSex.female => BodyFigure.one,
    _ => null,
  };
});

/// Signing up does not ask for the sex. So the page asks once whose body to show, and keeps the answer on this phone.
final asksFigureProvider = Provider.autoDispose<bool>((ref) {
  final person = ref.watch(personProvider);
  return ref.watch(figureProvider) == null && (person.hasValue || !person.isLoading);
});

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

  /// What stands below the body: the first one to keep an eye on in this view, or else in any.
  BodyPart firstIn(BodyLayer view) =>
      watched.where((p) => bodyPlaces[p.id]?.layer == view).firstOrNull ??
      watched.firstOrNull ??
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

/// Nobody has a value, a paper or a reading for any part yet.
final bodyIsNewProvider = Provider.autoDispose<bool>((ref) {
  bool nothing(BodyPart p) => p.values.isEmpty && p.records.isEmpty && ref.watch(partReadingsProvider(p.id)).isEmpty;
  return (ref.watch(bodyPartsProvider).value ?? const []).every(nothing);
});

/// What the person measured for this part, as far as there is something.
final partReadingsProvider = Provider.autoDispose.family<List<MeasureNow>, BodyPartId>(
  (ref, id) => [
    for (final measure in _readings[id] ?? const <String>[])
      if (ref.watch(measureProvider(measure)) case final m when m.last != null) m,
  ],
);
