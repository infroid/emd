import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show AutofillHints, TextCapitalization, TextInputType;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../account_controller.dart';

class AccountFields extends ConsumerWidget {
  const AccountFields({super.key});

  Future<void> _pickDay(BuildContext context, AccountKeeper keeper, Day? now) async {
    final today = context.say.now.indiaDay;
    final day = await context.askDay(
      context.words.profileBirthDate,
      // only where the wheels stand at first
      start: now ?? Day(today.year - 35, 1, 1),
      first: Day(today.year - 120, 1, 1),
      last: today,
    );
    if (day != null && context.mounted) keeper.write(birthDate: day);
  }

  Future<void> _pickSex(BuildContext context, AccountKeeper keeper, PersonSex? now) async {
    final w = context.words;
    final sex = await context.askOne(w.profileSex, PersonSex.values, say: (s) => w.profileSexIs(s.name), chosen: now);
    if (sex != null && context.mounted) keeper.write(sex: sex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, form = ref.watch(accountFormProvider), keeper = ref.read(accountFormProvider.notifier);
    String? fault(String field) => form.faults.contains(field) ? w.profileFault(field) : null;
    final born = form.birthDate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.gap,
      children: [
        Center(child: EmdAvatar(initialsOf(form.was.name), pic: pictureOf(form.was.name), size: 92)),
        EmdField(
          w.profileName,
          start: form.name,
          error: fault('name'),
          autofill: const [AutofillHints.name],
          capitals: TextCapitalization.words,
          onChanged: (name) => keeper.write(name: name),
        ),
        EmdField(
          w.profilePhone,
          start: form.phone,
          error: fault('phone'),
          help: form.newPhone ? w.profileUnchecked : null,
          keyboard: TextInputType.phone,
          autofill: const [AutofillHints.telephoneNumber],
          onChanged: (phone) => keeper.write(phone: phone),
        ),
        EmdField(
          w.profileEmail,
          start: form.email,
          error: fault('email'),
          help: form.newEmail ? w.profileUnchecked : null,
          keyboard: TextInputType.emailAddress,
          autofill: const [AutofillHints.email],
          onChanged: (email) => keeper.write(email: email),
        ),
        EmdGrid(
          columns: 2,
          gap: EmdSpace.gap,
          rowGap: EmdSpace.gap,
          least: 120,
          children: [
            EmdPicker(
              w.profileBirthDate,
              value: born == null ? null : context.say.date(born, year: true),
              hint: w.profileNotGiven,
              onPressed: () => _pickDay(context, keeper, born),
            ),
            EmdPicker(
              w.profileSex,
              value: form.sex == null ? null : w.profileSexIs(form.sex!.name),
              hint: w.profileNotGiven,
              onPressed: () => _pickSex(context, keeper, form.sex),
            ),
          ],
        ),
        if (fault('birthDate') case final wrong?) EmdNote(wrong, tone: Tone.bad),
        EmdField(
          w.profileAddress,
          start: form.address,
          lines: 2,
          keyboard: TextInputType.streetAddress,
          autofill: const [AutofillHints.fullStreetAddress],
          capitals: TextCapitalization.words,
          onChanged: (address) => keeper.write(address: address),
        ),
      ],
    );
  }
}
