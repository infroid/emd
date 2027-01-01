import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';

/// The allergies a medicine may touch. Only names can be compared here, so finding none proves nothing. The names that belong together are
/// for a clinician to confirm.
List<String> clashesOf(String name, String? ingredient, Iterable<String> allergies) {
  final typed = '$name ${ingredient ?? ''}'.toLowerCase();
  if (typed.trim().isEmpty) return const [];
  return [
    for (final allergy in allergies)
      if (allergy.trim().toLowerCase() case final a when a.isNotEmpty && (typed.contains(a) || _sameFamily(a, typed)))
        allergy.trim(),
  ];
}

/// Names and Indian brands of penicillins.
final _penicillins = RegExp(r'cillin|augmentin|amoxyclav|co-amoxiclav|clavam|moxikind|novamox|\bmox\b');
bool _sameFamily(String allergy, String typed) => allergy.contains('penicillin') && _penicillins.hasMatch(typed);

/// The allergies on the medical ID that a medicine in use touches. Empty too while they are not known.
final clashesWithProvider = Provider.autoDispose.family<List<String>, Medicine>(
  (ref, m) => clashesOf(m.name, m.ingredient, ref.watch(medicalIdProvider).value?.allergies ?? const []),
);

/// "You are allergic to Penicillin", wherever a medicine that touches it stands: nothing at all for any other one.
class AllergyNote extends ConsumerWidget {
  const AllergyNote(this.medicine, {super.key});
  final Medicine medicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, clashes = ref.watch(clashesWithProvider(medicine));
    if (clashes.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: EmdSpace.slab),
      child: EmdNote(w.allergyDo, title: w.allergyTo(clashes.join(', ')), tone: Tone.bad, alert: true),
    );
  }
}
