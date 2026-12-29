import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'staff_controller.dart';
import 'widgets/member_card.dart';

class OwPersonScreen extends ConsumerWidget {
  const OwPersonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firm = RoleScope.of(context).firm;
    return CarePage(
      context.words.ownerPerson,
      value: ref.watch(staffProvider(firm)),
      retry: () => ref.invalidate(staffProvider(firm)),
      panes: (context, all) {
        final m = all.where((m) => m.id == id).firstOrNull;
        return [
          Pane([
            if (m == null)
              EmdEmpty(context.words.ownerNotHere, obj: Obj.people)
            else
              MemberCard(m, firm, onGone: () => context.back<void>()),
          ]),
        ];
      },
    );
  }
}
