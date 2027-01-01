import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../app/words.dart';

/// A new person while they are written down. A name, a number to call, the age and the sex: without them the doctor starts with nothing.
class NewPerson {
  String name = '', phone = '', age = '', guardian = '';

  /// `female`, `male` or `other`. Null: not said yet.
  String? sex;

  int? get years => switch (int.tryParse(age.trim())) {
    final n? when n >= 0 && n <= 120 => n,
    _ => null,
  };
  String get digits => phone.replaceAll(RegExp(r'\D'), '');

  /// As the server takes it: with the code of the country and no spaces.
  String get fullPhone => digits.length == 10 ? '+91$digits' : '+$digits';
  bool get isChild => years != null && years! < 18;

  /// What is missing: `name`, `phone`, `age`, `sex` or `guardian`.
  Set<String> get gaps => {
    if (name.trim().isEmpty) 'name',
    if (digits.length < 10) 'phone',
    if (years == null) 'age',
    if (sex == null) 'sex',
    if (isChild && guardian.trim().isEmpty) 'guardian',
  };
}

/// The four fields, and who is with a child.
class PersonFields extends StatelessWidget {
  const PersonFields(
    this.person, {
    super.key,
    required this.gaps,
    required this.onChanged,
    this.askPhone = true,
    this.onPhone,
  });
  final NewPerson person;

  /// Shown as missing. Empty until somebody tried to save.
  final Set<String> gaps;
  final VoidCallback onChanged;

  /// Not asked again when the phone number was typed before.
  final bool askPhone;

  /// Comes under the phone number: who has this number already.
  final Widget? onPhone;

  @override
  Widget build(BuildContext context) {
    final w = context.words, p = person;
    String? missing(String field, String words) => gaps.contains(field) ? words : null;
    void set(VoidCallback change) {
      change();
      onChanged();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: EmdSpace.gap,
      children: [
        EmdField(
          w.personName,
          start: p.name,
          capitals: TextCapitalization.words,
          error: missing('name', w.personNameNeeded),
          onChanged: (t) => set(() => p.name = t),
        ),
        if (askPhone)
          EmdField(
            w.personPhone,
            start: p.phone,
            hint: '90000 04417',
            keyboard: TextInputType.phone,
            error: missing('phone', w.personPhoneNeeded),
            onChanged: (t) => set(() => p.phone = t),
          ),
        ?onPhone,
        EmdField(
          w.personAge,
          start: p.age,
          keyboard: TextInputType.number,
          error: missing('age', w.personAgeNeeded),
          onChanged: (t) => set(() => p.age = t),
        ),
        EmdSeg(
          label: w.personSex,
          options: [
            for (final s in const ['female', 'male', 'other']) (s, w.personSexOf(s)),
          ],
          chosen: p.sex,
          onChanged: (s) => set(() => p.sex = s),
        ),
        if (gaps.contains('sex')) Words.small(w.personSexNeeded, tone: Tone.bad),
        if (p.isChild)
          EmdField(
            w.personGuardian,
            start: p.guardian,
            capitals: TextCapitalization.words,
            error: missing('guardian', w.personGuardianNeeded),
            onChanged: (t) => set(() => p.guardian = t),
          ),
      ],
    );
  }
}
