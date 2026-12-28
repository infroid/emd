import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/phone_number.dart';

/// Somebody who is no contact yet, as far as it is typed.
@immutable
class NewPerson {
  const NewPerson({this.name = '', this.phone = '', this.relation = ContactRelation.child});
  final String name, phone;
  final ContactRelation relation;

  String get fullPhone => fullNumber(DialCode.india, phone);
  bool get nameFine => name.trim().length > 1;
  bool get phoneFine => isPhoneNumber(fullPhone);
  bool get fine => nameFine && phoneFine;

  NewPerson but({String? name, String? phone, ContactRelation? relation}) =>
      NewPerson(name: name ?? this.name, phone: phone ?? this.phone, relation: relation ?? this.relation);
}

/// The name, the number the link will work for, and who they are.
class NewPersonFields extends StatelessWidget {
  const NewPersonFields(this.person, {super.key, required this.tried, required this.onChanged});
  final NewPerson person;

  /// Only then a fault is shown.
  final bool tried;
  final ValueChanged<NewPerson> onChanged;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          w.familyName,
          start: person.name,
          capitals: TextCapitalization.words,
          error: tried && !person.nameFine ? w.familyNameWrong : null,
          onChanged: (v) => onChanged(person.but(name: v)),
        ),
        const Gap(),
        EmdField(
          w.familyPhone,
          start: person.phone,
          hint: '00000 00000',
          keyboard: TextInputType.phone,
          error: tried && !person.phoneFine ? w.familyPhoneWrong : null,
          onChanged: (v) => onChanged(person.but(phone: v)),
        ),
        const Gap(),
        EmdPills(
          slide: true,
          label: w.familyTheyAre,
          options: [
            for (final r in {ContactRelation.child, ...ContactRelation.values})
              if (r != ContactRelation.doctor) (r, w.contactRelation(r.name)),
          ],
          chosen: {person.relation},
          onChanged: (r) => onChanged(person.but(relation: r)),
        ),
      ],
    );
  }
}
