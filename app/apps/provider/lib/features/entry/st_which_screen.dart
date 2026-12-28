import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// One person, several seats: the same doctor owns a clinic and sees patients in a hospital. The records of two places never mix.
class StWhichScreen extends ConsumerWidget {
  const StWhichScreen({super.key});

  /// The seats of the sample person.
  static const _mine = [StaffRole.consultant, StaffRole.owner, StaffRole.doctor];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = RoleScope.of(context);
    return EmdPage(
      head: EmdHead(w.entryWhich, leading: const BackKey()),
      children: [
        EmdSlab(
          choice: true,
          label: w.entryWhich,
          children: [
            for (final role in _mine)
              EmdRow(
                context.roleName(role),
                obj: role.obj,
                sub: seatOf(role).place,
                picked: role == now,
                onPressed: () => ref.read(roleProvider.notifier).go(role),
              ),
          ],
        ),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(w.entryShared, obj: Obj.lock, sub: w.entrySharedWhat, onPressed: () => context.open('stPin')),
            EmdRow(w.entrySamples, obj: Obj.people, onPressed: () => context.open('stApps')),
          ],
        ),
      ],
    );
  }
}
