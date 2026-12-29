import 'package:emd_core/emd_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import 'samples/dose_samples.dart' show usesSamples;

/// Settings that belong to this phone, not to the person.
@immutable
class PhoneSettings {
  const PhoneSettings({
    this.look = LookChoice.system,
    this.faceLock = false,
    this.backup = false,
    this.searches = const [],
    this.seenBriefOn,
  });
  final LookChoice look;

  /// Ask for a face or a finger before the app opens.
  final bool faceLock;

  /// Keep an encrypted copy of what was tracked. Off until the person asks for it.
  final bool backup;

  /// What was searched for, the newest first.
  final List<String> searches;

  /// The last day the morning brief was opened.
  final Day? seenBriefOn;

  PhoneSettings copyWith({LookChoice? look, bool? faceLock, bool? backup, List<String>? searches, Day? seenBriefOn}) =>
      PhoneSettings(
        look: look ?? this.look,
        faceLock: faceLock ?? this.faceLock,
        backup: backup ?? this.backup,
        searches: searches ?? this.searches,
        seenBriefOn: seenBriefOn ?? this.seenBriefOn,
      );
}

/// Light, dark, or as the phone is set.
enum LookChoice { system, light, dark }

final phoneSettingsProvider = NotifierProvider<PhoneSettingsKeeper, PhoneSettings>(PhoneSettingsKeeper.new);

class PhoneSettingsKeeper extends Notifier<PhoneSettings> {
  @override
  PhoneSettings build() =>
      usesSamples ? const PhoneSettings(searches: ['Lipid panel', 'Heart', 'Metformin']) : const PhoneSettings();

  void setLook(LookChoice look) => state = state.copyWith(look: look);
  void setFaceLock(bool on) => state = state.copyWith(faceLock: on);
  void setBackup(bool on) => state = state.copyWith(backup: on);
  void sawBrief() => state = state.copyWith(seenBriefOn: ref.read(clockProvider).now().indiaDay);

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
  if (!usesSamples) return const [];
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
