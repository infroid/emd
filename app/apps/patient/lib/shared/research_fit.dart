import 'package:emd_core/emd_core.dart';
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

/// What the person wants to read about: what their Medical ID says, which is a consent of its own, or what they picked themselves.
class ReadTopics {
  const ReadTopics.fromMedicalId() : own = null;
  const ReadTopics.own(Set<Condition> this.own);
  final Set<Condition>? own;
  bool get fromMedicalId => own == null;
}

/// Null: nobody asked the person yet, so nothing is picked and their Medical ID is not looked at. Stays on the phone.
/// For a lawyer to confirm: that this consent is enough where nothing leaves the phone, and what has to be kept of it.
final readTopicsProvider = NotifierProvider<ReadTopicsKeeper, ReadTopics?>(ReadTopicsKeeper.new);

class ReadTopicsKeeper extends Notifier<ReadTopics?> {
  @override
  ReadTopics? build() => null;
  void useMedicalId() => state = const ReadTopics.fromMedicalId();
  void pick(Set<Condition> own) => state = ReadTopics.own(own);
}

final myConditionsProvider = Provider.autoDispose<AsyncValue<Set<Condition>>>((ref) {
  final topics = ref.watch(readTopicsProvider);
  if (topics == null || !topics.fromMedicalId) return AsyncData(topics?.own ?? const {});
  return ref.watch(medicalIdProvider).whenData((id) => Condition.inWords(id.conditions));
});

/// The pages that fit the person, the last one written or written again in front, in this language.
final myResearchProvider = Provider.autoDispose.family<AsyncValue<List<ResearchItem>>, String>((ref, language) {
  final mine = ref.watch(myConditionsProvider);
  if (!mine.hasValue) return mine.whenData((_) => const []);
  final ids = {for (final c in mine.requireValue) c.id};
  if (ids.isEmpty) return const AsyncData([]);
  return ref
      .watch(researchProvider(language))
      .whenData(
        (page) =>
            page.items.where((r) => r.conditions.any(ids.contains)).toList()
              ..sort((a, b) => b.writtenOn.since(a.writtenOn)),
      );
});

extension ReadFacts on ResearchItem {
  Day get writtenOn => changedOn ?? addedOn;

  /// The condition a page is about, by its picture.
  Obj get obj => Condition.values.where((c) => conditions.contains(c.id)).firstOrNull?.obj ?? Obj.report;
}

/// The day each page was last opened on this phone, by its id, the last one at the end. The server does not hear of it.
final openedReadsProvider = NotifierProvider<OpenedReads, Map<String, Day>>(OpenedReads.new);

class OpenedReads extends Notifier<Map<String, Day>> {
  @override
  Map<String, Day> build() => const {};
  void opened(String id) {
    final today = ref.read(clockProvider).now().indiaDay;
    if (state[id] == today) return;
    // put in again, so that it stands at the end
    state = {...state}
      ..remove(id)
      ..[id] = today;
  }
}

/// Not opened yet, or written again since then.
bool isNewRead(ResearchItem r, Map<String, Day> opened) => switch (opened[r.id]) {
  null => true,
  final day => r.changedOn != null && r.changedOn! > day,
};

/// One page a day. The first one opened today stays until tomorrow. Else the newest of [mine] that is new to the person. Null: all are
/// read, and then nothing is shown rather than an old page again.
ResearchItem? readOfTheDay(List<ResearchItem> mine, {required Map<String, Day> opened, required Day today}) {
  final done = opened.entries.where((e) => e.value == today).map((e) => e.key);
  return done.map((id) => mine.where((r) => r.id == id).firstOrNull).nonNulls.firstOrNull ??
      mine.where((r) => isNewRead(r, opened)).firstOrNull;
}

/// The read of today in this language. Null: there is none, the person was not asked, or is a child.
final todaysReadProvider = Provider.autoDispose.family<AsyncValue<ResearchItem?>, String>((ref, language) {
  if (ref.watch(readTopicsProvider) == null || ref.watch(isAdultProvider).value == false) return const AsyncData(null);
  final opened = ref.watch(openedReadsProvider), today = ref.watch(nowProvider).indiaDay;
  return ref.watch(myResearchProvider(language)).whenData((all) => readOfTheDay(all, opened: opened, today: today));
});

/// The same while nobody opened it today: what Home and the morning brief show.
final newReadProvider = Provider.autoDispose.family<AsyncValue<ResearchItem?>, String>((ref, language) {
  final opened = ref.watch(openedReadsProvider);
  return ref.watch(todaysReadProvider(language)).whenData((r) => r != null && isNewRead(r, opened) ? r : null);
});
