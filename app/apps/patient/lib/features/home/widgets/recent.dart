import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';

/// What was searched for on this phone.
class Recent extends ConsumerWidget {
  const Recent({super.key, required this.onChosen});
  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, last = ref.watch(phoneSettingsProvider.select((s) => s.searches));
    if (last.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.homeRecent,
          action: w.homeForget,
          onAction: () => ref.read(phoneSettingsProvider.notifier).forgetSearches(),
        ),
        EmdSlab(
          children: [
            for (final text in last.take(4))
              EmdRow(text, obj: _pictureOf(context, ref, text), onPressed: () => onChosen(text)),
          ],
        ),
      ],
    );
  }

  /// A medicine, a reading or a part of the body by its name. Anything else is most likely a paper in the records.
  Obj _pictureOf(BuildContext context, WidgetRef ref, String text) {
    final asked = text.toLowerCase();
    bool named(String name) => name.toLowerCase() == asked;
    final medicine = ref.watch(medicinesProvider).value?.where((m) => named(m.name)).firstOrNull;
    final measure = catalogue.where((m) => named(m.name.en) || named(m.name.hi)).firstOrNull;
    final part = BodyPartId.values.where((p) => named(context.words.bodyPart(p.name))).firstOrNull;
    return medicine?.obj ??
        (measure == null ? null : measureObj(measure)) ??
        (part == null ? null : bodyPartObj(part)) ??
        Obj.report;
  }
}
