import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';
import 'look_sheet.dart';

/// What belongs to the person, by sight: always all six, so that nothing waits behind a line. A second word stands only where something is
/// missing that helps in an emergency. What else is still empty is spoken, and its own page says it.
class PersonKeys extends ConsumerWidget {
  const PersonKeys({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, person = ref.watch(personProvider).value;
    final contacts = ref.watch(contactsProvider).value?.length, doctor = person?.mainDoctor;
    final check = ref.watch(peopleToCheckProvider);
    KeyItem key(String label, Obj obj, String screen, {String? missing, bool helps = false, String? say}) => KeyItem(
      label,
      obj: obj,
      // amber, and only for what is missed in an emergency
      sub: helps ? missing : null,
      tone: Tone.warn,
      say: missing == null ? say : '$label, $missing',
      onPressed: () => context.open(screen),
    );
    String? unless(Object? has, String missing) => person == null || has != null ? null : missing;
    return EmdKeys.big([
      key(
        w.profileMedicalId,
        Obj.idcard,
        'medical',
        missing: ref.watch(medicalIdReadyProvider) == false ? w.profileIncomplete : null,
        helps: true,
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
        helps: true,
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
      // the only door to other people: a number and no name, and only when something needs a look
      key(
        w.profileFamily,
        Obj.people,
        'family',
        missing: check == 0 ? null : w.profileToCheck(check),
        helps: true,
        say: w.profileSayFamily,
      ),
    ]);
  }
}

class SettingsKeys extends StatelessWidget {
  const SettingsKeys({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    KeyItem key(String label, EmdIcon icon, String screen, {String? sub, String? say}) =>
        KeyItem(label, icon: icon, sub: sub, say: say, onPressed: () => context.open(screen));
    return EmdKeys([
      key(w.profilePrivacy, EmdIcons.lock, 'privacy'),
      key(w.profileNotifications, EmdIcons.bell, 'notifPrefs'),
      key(w.profileReminders, EmdIcons.alarm, 'reminders'),
      key(w.profileDevices, EmdIcons.watch, 'sources', say: w.profileSayDevices),
      key(w.profileThisPhone, EmdIcons.phone, 'onPhone', say: w.profileSayThisPhone),
      KeyItem(
        w.profileLook,
        icon: EmdIcons.moon,
        say: w.profileSayLook,
        onPressed: () => context.sheet<void>((_) => const LookSheet()),
      ),
      key(w.profileLanguage, EmdIcons.translate, 'language', sub: w.profileLanguageName),
      key(w.profileHelp, EmdIcons.questionCircle, 'helpCenter'),
      key(w.profileLaws, EmdIcons.shieldCheck, 'compliance', say: w.profileSayLaws),
    ], columns: 3);
  }
}
