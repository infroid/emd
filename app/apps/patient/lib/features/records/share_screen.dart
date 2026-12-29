import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'share_controller.dart';
import 'widgets/share_form.dart';

/// Who may look at these records, and for how long. It is a consent: what it covers is said in full before the button.
class ShareScreen extends ConsumerWidget {
  const ShareScreen({super.key, required this.ids, this.category, this.what});
  final List<String> ids;

  /// Instead of [ids]: all records of a category.
  final String? category;

  /// How the page calls them: "Lipid panel".
  final String? what;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, provider = sharePlanProvider((ids: ids.join(','), category: category));
    final plan = ref.watch(provider), name = what ?? plan.value?.name;
    final head = EmdHead(w.recordsShareWhat(name ?? '').trim(), leading: const BackKey());
    if (plan.value case final ready? when ready.doctors.isNotEmpty) return ShareForm(ready, head: head);
    return EmdPage(
      head: head,
      children: [
        AsyncView(
          plan,
          onRetry: () => ref.invalidate(provider),
          builder: (_, plan) => plan == null
              ? EmdEmpty(w.recordsShareNothing, obj: Obj.records)
              : EmdEmpty(
                  w.recordsShareNoDoctor,
                  obj: Obj.doctor,
                  words: w.recordsShareNoDoctorWords,
                  action: w.recordsFindDoctor,
                  onAction: () => context.start('doctors'),
                ),
        ),
      ],
    );
  }
}
