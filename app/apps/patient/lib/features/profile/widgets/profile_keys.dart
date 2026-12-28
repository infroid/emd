import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../profile_controller.dart';

/// What belongs to the person, by sight. A second word stands only where something is missing, and only once that is known.
class PersonKeys extends ConsumerWidget {
  const PersonKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, person = ref.watch(personProvider).value;
    final contacts = ref.watch(contactsProvider).value?.length, doctor = person?.mainDoctor;
    KeyItem key(String label, Obj obj, String screen, {String? missing, String? say}) => KeyItem(
      label,
      obj: obj,
      sub: missing,
      tone: Tone.warn,
      say: missing == null ? say : null,
      onPressed: () => context.open(screen),
    );
    String? unless(Object? has, String missing) => person == null || has != null ? null : missing;
    return EmdKeys.big([
      key(
        w.profileMedicalId,
        Obj.idcard,
        'medical',
        missing: ref.watch(medicalIdReadyProvider) == false ? w.profileIncomplete : null,
      ),
      key(
        w.profileAbha,
        Obj.abha,
        'abhaHub',
        missing: unless(person?.abhaNumberEnd, w.profileNotLinked),
        say: person?.abhaNumberEnd == null ? null : w.profileSayAbha(person!.abhaNumberEnd!),
      ),
      key(
        contacts == null || contacts == 0 ? w.profileContacts : w.profileContactsOf(contacts),
        Obj.phone,
        'contacts',
        missing: contacts == 0 ? w.profileNoneYet : null,
        say: contacts == null ? null : w.profileSayContacts(contacts),
      ),
      key(
        w.profileInsurance,
        Obj.insurance,
        'insurance',
        missing: unless(person?.insurer, w.profileNoneYet),
        say: person?.insurer == null ? null : w.profileSayInsurance(person!.insurer!),
      ),
      key(
        w.profileMainDoctor,
        (doctor == null ? null : pictureOf(doctor.name)) ?? Obj.stethoscope,
        'pcpPicker',
        missing: unless(doctor, w.profileNotChosen),
        say: doctor == null ? null : w.profileSayMainDoctor(doctor.name),
      ),
      key(w.profileFamily, Obj.people, 'family', say: w.profileSayFamily),
    ]);
  }
}

class SettingsKeys extends ConsumerWidget {
  const SettingsKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, dark = context.c.isDark;
    KeyItem key(String label, EmdIcon icon, String screen, {String? sub, String? say}) =>
        KeyItem(label, icon: icon, sub: sub, say: say, onPressed: () => context.open(screen));
    return EmdKeys([
      key(w.profilePrivacy, EmdIcons.lock, 'privacy'),
      key(w.profileNotifications, EmdIcons.bell, 'notifPrefs'),
      key(w.profileReminders, EmdIcons.alarm, 'reminders'),
      key(w.profileDevices, EmdIcons.watch, 'sources', say: w.profileSayDevices),
      key(w.profileThisPhone, EmdIcons.phone, 'onPhone', say: w.profileSayThisPhone),
      KeyItem(
        w.profileDarkTheme,
        icon: EmdIcons.moon,
        on: dark,
        onPressed: () => ref.read(phoneSettingsProvider.notifier).setLook(dark ? LookChoice.light : LookChoice.dark),
      ),
      key(w.profileLanguage, EmdIcons.translate, 'language', sub: w.profileLanguageName),
      key(w.profileHelp, EmdIcons.questionCircle, 'helpCenter'),
      key(w.profileLaws, EmdIcons.shieldCheck, 'compliance', say: w.profileSayLaws),
    ], columns: 3);
  }
}
