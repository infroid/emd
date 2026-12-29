import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/medical_id.dart';
import 'widgets/medical_form.dart';

/// Changes what responders rely on.
class EditMedicalScreen extends ConsumerWidget {
  const EditMedicalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = ref.watch(medicalIdProvider);
    if (id.value case final saved?) return MedicalForm(saved);
    return EmdPage(
      head: EmdHead(context.words.emergencyEditMedicalId, leading: const BackKey()),
      children: [AsyncView(id, onRetry: ref.reloadMedicalId, builder: (_, _) => const SizedBox())],
    );
  }
}
