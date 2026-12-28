import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A condition that research is picked by. The server sends the same list to everybody and only this phone compares, so nobody learns
/// from here what a person has. [_written] finds it in the words people use for it. For a clinician to confirm.
enum Condition {
  diabetes(
    'type_2_diabetes',
    Obj.glucose,
    r'^(?!.*(type ?(1|i)\b|gestational|insipidus|pre-?diab)).*(diabet|sugar|मधुमेह|डायबिटीज|शुगर)',
  ),
  bloodPressure(
    'hypertension',
    Obj.cuff,
    r'^(?!.*pulmonary).*(hypertension|high (blood pressure|bp)|हाई बीपी|उच्च रक्तचाप)',
  ),
  asthma('asthma', Obj.lungs, r'asthma|दमा|अस्थमा');

  const Condition(this.id, this.obj, this._written);

  /// The id in the list of the server.
  final String id;
  final Obj obj;
  final String _written;

  static Set<Condition> inWords(Iterable<String> written) => {
    for (final c in values)
      if (written.any((w) => RegExp(c._written, caseSensitive: false).hasMatch(w))) c,
  };
}

/// What the person chose to see research on. Null: what their Medical ID says. Stays on the phone.
final chosenConditionsProvider = NotifierProvider<ChosenConditions, Set<Condition>?>(ChosenConditions.new);

class ChosenConditions extends Notifier<Set<Condition>?> {
  @override
  Set<Condition>? build() => null;
  void set(Set<Condition> conditions) => state = conditions;
}

final myConditionsProvider = Provider.autoDispose<AsyncValue<Set<Condition>>>((ref) {
  final chosen = ref.watch(chosenConditionsProvider);
  if (chosen != null) return AsyncData(chosen);
  return ref.watch(medicalIdProvider).whenData((id) => Condition.inWords(id.conditions));
});

/// The research that fits the person, newest first, in this language.
final myResearchProvider = Provider.autoDispose.family<AsyncValue<List<ResearchItem>>, String>((ref, language) {
  final mine = ref.watch(myConditionsProvider), all = ref.watch(researchProvider(language));
  if (!mine.hasValue) return mine.whenData((_) => const []);
  final ids = {for (final c in mine.requireValue) c.id};
  return all.whenData(
    (page) =>
        page.items.where((s) => s.conditions.any(ids.contains)).toList()..sort((a, b) => b.addedOn.since(a.addedOn)),
  );
});

/// The studies that were opened on this phone, by their id. The server does not hear of it.
final openedStudiesProvider = NotifierProvider<OpenedStudies, Set<String>>(OpenedStudies.new);

class OpenedStudies extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};
  void opened(String id) => state = {...state, id};
}

/// The one study the morning brief may name: the newest that came in the last week and was not opened yet. At most one a week.
ResearchItem? studyOfTheWeek(List<ResearchItem> mine, {required Set<String> opened, required Day today}) {
  final newest = mine.where((s) => s.addedOn > today.add(-7)).firstOrNull;
  return newest == null || opened.contains(newest.id) ? null : newest;
}
