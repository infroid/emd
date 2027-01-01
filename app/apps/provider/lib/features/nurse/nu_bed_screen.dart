import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/ward.dart';
import 'widgets/bed_more.dart';
import 'widgets/bed_view.dart';

class NuBedScreen extends ConsumerWidget {
  const NuBedScreen({super.key, required this.id});

  /// The bed.
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, b = ref.watch(wardProvider).value?.where((b) => b.no == id).firstOrNull;
    return CarePage(
      w.nurseBed(id),
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      acts: [
        if (b?.isUsed ?? false)
          Act(
            w.nurseBedMore,
            EmdIcons.threeDots,
            () => openBedMore(context, id, onMoved: (to) => context.swap('nuBed', {'id': to})),
          ),
      ],
      panes: (context, _) => [
        if (b?.name == null)
          Pane([EmdEmpty(w.nurseNobody, obj: Obj.bed)])
        else
          Pane([BedView(id)], foot: [BedActs(id)]),
      ],
    );
  }
}
