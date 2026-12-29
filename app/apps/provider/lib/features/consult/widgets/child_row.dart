import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/children.dart';
import '../../../shared/vitals.dart';

/// The file of the child of a visit. Null: the clinic has none.
final childFileProvider = Provider.family<ChildFile?, String>(
  (ref, visit) => ref.watch(childrenProvider).value?.where((c) => c.visitId == visit).firstOrNull,
);

/// Who came with a child, and the weight of today. Behind it: growth and vaccines.
class ChildRow extends ConsumerWidget {
  const ChildRow(this.visit, {super.key});
  final ClinicVisit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, child = ref.watch(childFileProvider(visit.id));
    final now = ref.watch(vitalsProvider).value?[visit.id], weight = now?.at == null ? null : now!.values[Vital.weight];
    return EmdRow(
      weight == null ? w.consultNoWeight : w.consultWeighs(context.vitalShown(Vital.weight, weight)),
      obj: Obj.scale,
      sub: child == null ? null : w.consultWith(child.guardian, w.relation(child.relation)),
      onPressed: () =>
          child == null ? context.open('dxVitals', {'id': visit.id}) : context.open('dxChild', {'id': child.id}),
    );
  }
}
