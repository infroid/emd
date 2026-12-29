import 'package:emd_data/emd_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';

extension ResearchWords on BuildContext {
  /// A made-up text always says that it is one.
  String noticeTitle(SafetyNotice n) => n.sample ? words.researchSample(n.title) : n.title;

  /// Without a grade from a source it says so. We never give one ourselves.
  String sureOf(ResearchItem r) => words.researchSure(r.strength?.name ?? 'none');
}

/// The notices about what the person takes now. Names are compared as whole words, in the ingredient of the medicine.
final myNoticesProvider = Provider.autoDispose.family<AsyncValue<List<SafetyNotice>>, String>((ref, language) {
  final notices = ref.watch(safetyNoticesProvider(language)), mine = ref.watch(medicinesProvider);
  if (!mine.hasValue) return mine.whenData((_) => const []);
  final taken = [
    for (final m in mine.requireValue)
      if (m.status == MedicineStatus.active) ' ${_plain('${m.ingredient ?? ''} ${m.name}')} ',
  ];
  return notices.whenData(
    (all) => [
      for (final n in all)
        if (n.ingredients.any((i) => taken.any((t) => t.contains(' ${_plain(i)} ')))) n,
    ],
  );
});

String _plain(String words) => words.toLowerCase().split(RegExp(r'[^\p{L}\p{M}\d]+', unicode: true)).join(' ').trim();
