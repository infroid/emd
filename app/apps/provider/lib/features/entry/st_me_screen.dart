import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';
import 'widgets/duty.dart';

/// The person at work: on duty until when, another seat, the look, and out. The same last place in every app for staff.
class StMeScreen extends ConsumerWidget {
  const StMeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, role = RoleScope.of(context), seat = seatOf(role);
    final phone = ref.watch(phoneSettingsProvider), keep = ref.read(phoneSettingsProvider.notifier);
    return EmdPage(
      head: EmdBigHead(w.entryMe),
      children: [
        EmdWho(
          initials: initialsOf(seat.person),
          pic: pictureOf(seat.person),
          name: seat.person,
          sub: '${context.roleName(role)}, ${seat.place}',
          small: true,
        ),
        const Gap.slab(),
        if (seat.until != null) ...[Duty(seat), const Gap.slab()],
        EmdSlab(
          children: [
            EmdRow(w.entrySwitch, icon: EmdIcons.grid, onPressed: () => context.open('stWhich')),
            EmdRow(w.entryLock, icon: EmdIcons.lock, onPressed: () => context.open('stPin')),
          ],
        ),
        const Gap.slab(),
        EmdSeg(
          label: w.entryLanguage,
          options: const [('en', 'English'), ('hi', 'हिन्दी')],
          langs: const ['en', 'hi'],
          chosen: Localizations.localeOf(context).languageCode,
          onChanged: (l) => ref.read(languageProvider.notifier).set(l),
        ),
        const Gap(),
        EmdSeg(
          label: w.entryLook,
          options: [(LookChoice.system, w.entryAuto), (LookChoice.light, w.entryLight), (LookChoice.dark, w.entryDark)],
          chosen: phone.look,
          onChanged: keep.setLook,
        ),
        const Gap(),
        EmdRow(
          w.entryEdges,
          sub: w.entryEdgesWhy,
          end: EmdSwitch(label: w.entryEdges, on: phone.clearEdges, onChanged: keep.setClearEdges),
        ),
        const Gap.slab(),
        EmdButton.quiet(w.entrySignOut, red: true, onPressed: () => _signOut(context, ref)),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final w = context.words;
    if (!await context.sure(w.entrySignOutSure, sub: w.entrySignOutWhat, action: w.entrySignOut)) return;
    ref.read(farewellProvider.notifier).set(Farewell(w.entrySignedOut));
    ref.read(sessionProvider.notifier).close();
  }
}
