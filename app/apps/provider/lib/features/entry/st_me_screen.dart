import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';
import '../../shared/without_internet.dart';
import 'widgets/duty.dart';

/// The person at work: on duty until when, another seat, the look, and out. The same last place in every app for staff.
class StMeScreen extends ConsumerWidget {
  const StMeScreen({super.key});

  /// What a person sets for themselves at this place. In a clinic or a hospital others do that.
  static const _settings = {StaffRole.doctor: 'owClinic', StaffRole.homeDoctor: 'hvArea', StaffRole.ownNurse: 'hvArea'};

  bool _has(BuildContext context, String page) => EmdRoutes.of(context).byName.containsKey(page);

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
          sub: seat.place.isEmpty ? context.roleName(role) : '${context.roleName(role)}, ${seat.place}',
          small: true,
        ),
        const Gap.slab(),
        if (seat.until != null) ...[Duty(seat), const Gap.slab()],
        EmdSlab(
          children: [
            if (_has(context, 'stWeek'))
              EmdRow(w.entryWeek, icon: EmdIcons.calendar3, onPressed: () => context.open('stWeek')),
            EmdRow(w.entryOwn, icon: EmdIcons.personVcard, onPressed: () => context.open('stOwn')),
            EmdRow(w.noticesWhich, icon: EmdIcons.bell, onPressed: () => context.open('stNoticesSet')),
            if (_has(context, 'stWrong'))
              EmdRow(w.wentWrong, icon: EmdIcons.flag, onPressed: () => context.open('stWrong')),
            EmdRow(w.entryHelp, icon: EmdIcons.questionCircle, onPressed: () => context.open('stHelp')),
            EmdRow(
              w.entrySwitch,
              icon: EmdIcons.geoAlt,
              sub: StaffApp.of(role) == null ? null : w.placeOfWork(role.name),
              onPressed: () => context.open('stWhich'),
            ),
            if (role == StaffRole.homeDoctor)
              EmdRow(w.tab('hvMoney'), icon: EmdIcons.cash, onPressed: () => context.open('hvMoney')),
            if (_settings[role] case final page?)
              EmdRow(w.entrySettings(role.name), icon: EmdIcons.gear, onPressed: () => context.open(page)),
            if (RoleScope.sharesScreen(context))
              EmdRow(w.entryLock, icon: EmdIcons.lock, onPressed: ref.read(lockedProvider.notifier).lock),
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
          end: EmdSwitch(label: w.entryEdges, on: phone.clearEdges, onChanged: keep.setClearEdges),
        ),
        const Gap.slab(),
        EmdButton.quiet(w.entrySignOut, red: true, onPressed: () => _signOut(context, ref)),
      ],
    );
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final w = context.words, waits = ref.read(notSentProvider).length;
    // it is only on this device, and goes with the person
    if (waits > 0) return context.toast(w.notSent(waits), kind: ToastKind.news);
    if (!await context.sure(w.entrySignOutSure, action: w.entrySignOut)) return;
    ref.read(farewellProvider.notifier).set(Farewell(w.entrySignedOut));
    ref.read(sessionProvider.notifier).close();
  }
}
