import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import 'samples/dose_samples.dart' show samplesProvider;

/// Settings that belong to this phone, not to the person.
@immutable
class PhoneSettings {
  const PhoneSettings({
    this.look = LookChoice.system,
    this.clearEdges = false,
    this.faceLock = false,
    this.backup = false,
    this.keepsCopies = true,
    this.searches = const [],
    this.seenBriefOn,
    this.openedVisits = const {},
    this.skippedSteps = const {},
    this.figure,
  });
  final LookChoice look;

  /// A line around everything that can be pressed, for bright sun and weak eyes.
  final bool clearEdges;

  /// Ask for a face or a finger before the app opens.
  final bool faceLock;

  /// Keep an encrypted copy of what was tracked. Off until the person asks for it.
  final bool backup;

  /// Keep a copy of medicines, visits, records and cards, for when there is no internet. Off for a phone that others use too.
  final bool keepsCopies;

  /// What was searched for, the newest first.
  final List<String> searches;

  /// The last day the morning brief was opened.
  final Day? seenBriefOn;

  /// The visits whose prescription was opened from Home, by id.
  final Set<String> openedVisits;

  /// What Home offered as the next step and the person did not want.
  final Set<String> skippedSteps;

  /// The figure of the body map that the person chose there, by its letter. Null: as they gave their sex.
  final String? figure;

  PhoneSettings copyWith({
    LookChoice? look,
    bool? clearEdges,
    bool? faceLock,
    bool? backup,
    bool? keepsCopies,
    List<String>? searches,
    Day? seenBriefOn,
    Set<String>? openedVisits,
    Set<String>? skippedSteps,
    String? figure,
  }) => PhoneSettings(
    look: look ?? this.look,
    clearEdges: clearEdges ?? this.clearEdges,
    faceLock: faceLock ?? this.faceLock,
    backup: backup ?? this.backup,
    keepsCopies: keepsCopies ?? this.keepsCopies,
    searches: searches ?? this.searches,
    seenBriefOn: seenBriefOn ?? this.seenBriefOn,
    openedVisits: openedVisits ?? this.openedVisits,
    skippedSteps: skippedSteps ?? this.skippedSteps,
    figure: figure ?? this.figure,
  );
}

/// Light, dark, or as the phone is set.
enum LookChoice { system, light, dark }

final phoneSettingsProvider = NotifierProvider<PhoneSettingsKeeper, PhoneSettings>(PhoneSettingsKeeper.new);

class PhoneSettingsKeeper extends Notifier<PhoneSettings> {
  @override
  PhoneSettings build() {
    final samples = ref.watch(samplesProvider);
    // the look that was chosen before signing up stays
    return (stateOrNull ?? const PhoneSettings()).copyWith(
      searches: samples ? const ['Lipid panel', 'Heart', 'Metformin'] : const [],
    );
  }

  void setLook(LookChoice look) => state = state.copyWith(look: look);
  void setClearEdges(bool on) => state = state.copyWith(clearEdges: on);
  void setFaceLock(bool on) => state = state.copyWith(faceLock: on);
  void setBackup(bool on) => state = state.copyWith(backup: on);
  void setKeepsCopies(bool on) => state = state.copyWith(keepsCopies: on);
  void sawBrief() => state = state.copyWith(seenBriefOn: ref.read(clockProvider).now().indiaDay);

  void openedVisit(String id) => state = state.copyWith(openedVisits: {...state.openedVisits, id});
  void skipStep(String step) => state = state.copyWith(skippedSteps: {...state.skippedSteps, step});

  void setFigure(String letter) => state = state.copyWith(figure: letter);

  /// Keeps the last six, each once.
  void searchedFor(String words) => state = state.copyWith(
    searches: [words, ...state.searches.where((s) => s.toLowerCase() != words.toLowerCase())].take(6).toList(),
  );
  void forgetSearches() => state = state.copyWith(searches: const []);
}

/// Something that hands over readings: a watch, a meter, the phone itself.
@immutable
class DataSource {
  const DataSource({
    required this.id,
    required this.kind,
    required this.measures,
    required this.seen,
    this.expectedEvery,
  });
  final String id;
  final Source kind;

  /// The measures it brings.
  final List<String> measures;
  final DateTime seen;
  final Duration? expectedEvery;

  bool silentAt(DateTime now) => expectedEvery != null && now.difference(seen) > expectedEvery! * 1.25;
}

final dataSourcesProvider = Provider<List<DataSource>>((ref) {
  final now = ref.watch(clockProvider).now();
  if (!ref.watch(samplesProvider)) return const [];
  return [
    DataSource(
      id: 'watch',
      kind: Source.watch,
      measures: const ['sleep', 'steps', 'hr', 'oxygen'],
      seen: now.subtract(const Duration(minutes: 6)),
    ),
    DataSource(
      id: 'phone',
      kind: Source.phone,
      measures: const ['steps'],
      seen: now.subtract(const Duration(minutes: 6)),
    ),
    DataSource(id: 'meter', kind: Source.meter, measures: const ['glucose'], seen: now.indiaDay.at(460)),
    DataSource(
      id: 'scale',
      kind: Source.scale,
      measures: const ['weight'],
      seen: now.subtract(const Duration(days: 9)),
      expectedEvery: const Duration(days: 7),
    ),
  ];
});

/// Which source counts when two measure the same thing. They are never added up.
final sourceOrderProvider = NotifierProvider<SourceOrder, List<Source>>(SourceOrder.new);

class SourceOrder extends Notifier<List<Source>> {
  @override
  List<Source> build() => const [Source.watch, Source.phone];
  void putFirst(Source source) => state = [source, ...state.where((s) => s != source)];
}

/// What works on the phone itself.
enum PhoneSkill { trends, readReports, speech, plainWords }

enum SkillState { ready, canDownload, downloading, needsNewerPhone }

final phoneSkillsProvider = NotifierProvider<PhoneSkills, Map<PhoneSkill, SkillState>>(PhoneSkills.new);

class PhoneSkills extends Notifier<Map<PhoneSkill, SkillState>> {
  @override
  Map<PhoneSkill, SkillState> build() => const {
    PhoneSkill.trends: SkillState.ready,
    PhoneSkill.readReports: SkillState.ready,
    PhoneSkill.speech: SkillState.canDownload,
    PhoneSkill.plainWords: SkillState.needsNewerPhone,
  };

  /// Only the state for now: the models come with the real backend.
  void download(PhoneSkill skill) => state = {...state, skill: SkillState.ready};
  void remove(PhoneSkill skill) => state = {...state, skill: SkillState.canDownload};
}
