import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'allergies.dart';
import 'patient_record.dart';
import 'people.dart';
import 'person_fields.dart';
import 'record_samples.dart';
import 'reports.dart';
import 'sample_desk.dart';
import 'signed_rx.dart';

export 'patient_record.dart';

/// What the clinic itself keeps of each patient. Pages read [recordsProvider].
final filesProvider = AsyncNotifierProvider<FilesKeeper, List<PatientRecord>>(FilesKeeper.new);

class FilesKeeper extends SampleDesk<List<PatientRecord>> {
  @override
  List<PatientRecord> filled() => sampleRecords;
  @override
  List<PatientRecord> empty() => const [];

  /// Somebody who was never here, with an id of their own: a family often shares one phone. It answers with that id.
  Future<String> add(NewPerson p) async {
    final list = ref.read(peopleProvider.notifier), phone = p.phone.trim();
    final who = await list.add(p.name.trim(), p.years!, p.sex!, phone, guardian: p.guardian.trim());
    await change(
      (all) => [
        if (!all.any((f) => f.id == who.id)) PatientRecord(who.id, who.name, who.age, who.sex, phone: phone),
        ...all,
      ],
    );
    return who.id;
  }

  /// From now on they do not take it any more.
  Future<void> stop(String id, String medicine) {
    final now = ref.read(clockProvider).now();
    return change((all) => all.withOne((p) => p.id == id, (p) => p.stopped(medicine, now)));
  }
}

/// Every patient of this doctor, with all that is known of them. When one part cannot be loaded there is no record at all: a file without
/// its allergies would read as if there were none.
final recordsProvider = Provider<AsyncValue<List<PatientRecord>>>((ref) {
  final parts = [
    ref.watch(filesProvider),
    ref.watch(signedRxProvider),
    ref.watch(reportsProvider),
    ref.watch(allergiesProvider),
  ];
  for (final p in parts) {
    if (p.hasError && !p.hasValue) return AsyncError(p.error!, p.stackTrace!);
  }
  if (parts.any((p) => !p.hasValue)) return const AsyncLoading();
  final [files, signed, reports, allergies] = [for (final p in parts) p.value];
  final today = ref.watch(clockProvider).now().indiaDay;
  return AsyncData([
    for (final p in files! as List<PatientRecord>)
      p.joined(
        (allergies! as Map<String, PatientAllergies>).of(p.id),
        [...(signed! as List<SignedRx>).where((r) => r.person == p.id)]
          ..sort((a, b) => b.signedAt.compareTo(a.signedAt)),
        [...(reports! as List<NewReport>).where((r) => r.person == p.id)],
        today,
      ),
  ]);
});

extension ReadRecords on WidgetRef {
  /// The record of one patient while the page is open. Null: loading, or no file yet.
  PatientRecord? recordOf(String? person) => watch(recordsProvider).value?.where((p) => p.id == person).firstOrNull;

  void reloadRecords() => this
    ..invalidate(filesProvider)
    ..invalidate(signedRxProvider)
    ..invalidate(reportsProvider)
    ..invalidate(allergiesProvider);
}
