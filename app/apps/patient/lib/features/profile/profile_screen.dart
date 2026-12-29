import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'profile_controller.dart';
import 'widgets/profile_keys.dart';

/// You: who you are, what belongs to you, and every setting. What needs no server stays in reach without a connection.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, me = ref.watch(personProvider);
    return EmdPage(
      head: EmdBigHead(w.profileTitle),
      children: [
        AsyncView(
          me,
          rows: 1,
          onRetry: () => ref
            ..invalidate(personProvider)
            ..invalidate(contactsProvider)
            ..invalidate(medicalIdProvider),
          builder: (_, person) => _Who(person),
        ),
        me.hasValue ? const Gap() : const Gap.slab(),
        const PersonKeys(),
        EmdSection(w.profileSettings),
        const SettingsKeys(),
        const Gap.group(),
        EmdButton.quiet(w.profileSignOut, red: true, wide: true, onPressed: () => unawaited(_signOut(context, ref))),
      ],
    );
  }

  /// Signing out empties what this phone keeps, see `AppMemory`. So it says what goes before it asks.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final w = context.words, people = ref.read(personRepository), farewell = ref.read(farewellProvider.notifier);
    final go = await context.sure(
      w.profileSignOutAsk,
      sub: w.profileSignOutSub,
      signs: [
        SignItem(w.profileSignOutReadings, obj: Obj.heartmonitor),
        SignItem(w.profileSignOutDoses, obj: Obj.pillbottle),
        SignItem(w.profileReminders, obj: Obj.bell),
      ],
      action: w.profileSignOut,
      stay: w.profileStay,
    );
    if (!go) return;
    farewell.set(Farewell(w.profileSignedOut));
    try {
      await people.signOut();
    } on Failure catch (e) {
      farewell.set(null);
      if (context.mounted) context.toastFailure(e);
    }
  }
}

class _Who extends StatelessWidget {
  const _Who(this.person);
  final Person person;

  @override
  Widget build(BuildContext context) => Center(
    child: Pressable(
      onPressed: () => context.open('account'),
      label: context.words.profileSayEdit(person.name, person.phone.substring(person.phone.length - 4)),
      shape: const ReliefShape.round(32),
      builder: (context, down) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: EmdSpace.gap),
        child: EmdWho(
          initials: initialsOf(person.name),
          pic: pictureOf(person.name),
          name: person.name,
          sub: hiddenNumber(person.phone),
          small: true,
        ),
      ),
    ),
  );
}
