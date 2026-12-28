import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'privacy_controller.dart';

/// Everything one viewer opened on one day, newest first. An emergency never hides among the rest.
class Opened {
  Opened(this.entries);
  final List<RecordAccess> entries;
  RecordAccess get first => entries.first;
  bool get emergency => first.allowedBy == RecordAccessBasis.emergency;
  bool get yourself => first.viewerKind == RecordViewerKind.you;
  bool get reported => entries.every((e) => e.reportedAt != null);

  /// The kinds of records that were seen, each once.
  Set<RecordKind> get kinds => {
    for (final e in entries) ...e.record == null ? e.kinds : [e.record!.kind],
  };

  bool _takes(RecordAccess e) =>
      e.viewerName == first.viewerName && e.viewerKind == first.viewerKind && e.allowedBy == first.allowedBy;
}

/// One row for a viewer and a day. [all] is newest first.
List<({Day day, List<Opened> viewers})> byDay(List<RecordAccess> all) {
  final days = <Day, List<Opened>>{};
  for (final e in all) {
    final viewers = days.putIfAbsent(e.at.indiaDay, () => []);
    final same = viewers.where((v) => v._takes(e)).firstOrNull;
    same == null ? viewers.add(Opened([e])) : same.entries.add(e);
  }
  return [for (final MapEntry(:key, :value) in days.entries) (day: key, viewers: value)];
}

/// What still lets the viewer of [entry] in. Null: it has ended, or it never was a share.
final openAccessProvider = Provider.autoDispose.family<Viewer?, String?>(
  (ref, consentId) => ref.watch(viewersProvider).value?.where((v) => v.id == consentId).firstOrNull,
);

/// Tells us that the person does not know this viewer. It ends no consent.
Future<void> reportAll(RecordSharesRepository repository, Opened opened) async {
  for (final e in opened.entries) {
    if (e.reportedAt == null) await repository.report(e.id);
  }
}
