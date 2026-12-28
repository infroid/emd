import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'owner_controller.dart';
import 'widgets/member_card.dart';

class OwPersonScreen extends ConsumerWidget {
  const OwPersonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CarePage(
    context.words.ownerPeople,
    value: ref.watch(staffProvider),
    retry: () => ref.invalidate(staffProvider),
    panes: (context, all) {
      final m = all.where((m) => m.id == id).firstOrNull;
      return [
        Pane([
          if (m == null)
            EmdEmpty(context.words.ownerNotHere, obj: Obj.people)
          else
            MemberCard(m, onGone: () => context.back<void>()),
        ]),
      ];
    },
  );
}
