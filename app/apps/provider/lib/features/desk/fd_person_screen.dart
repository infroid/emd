import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import '../../shared/patient_words.dart';
import 'people.dart';

/// Who somebody is and when they came. The medical record is not here, and no setting brings it here.
class FdPersonScreen extends StatelessWidget {
  const FdPersonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        p = personOf(id),
        family = [
          for (final o in people)
            if (o.phone == p.phone && o != p) o,
        ];
    return EmdPage(
      head: EmdHead(p.name, sub: '${p.age}, ${w.sex(p.sex)}', leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.deskBookVisit, onPressed: () => context.start('fdWeek'))]),
      children: [
        Center(child: PatientFace.large(p.name)),
        const Gap(),
        EmdKeys([
          KeyItem(w.callVerb, icon: EmdIcons.telephone, onPressed: () => context.toast(w.deskCallPretend)),
          KeyItem(w.deskNewNumber, icon: EmdIcons.phone, onPressed: () => _changeNumber(context, p)),
          KeyItem(w.deskCopy, icon: EmdIcons.files, onPressed: () => _askCopy(context)),
        ], columns: 3),
        const Gap.slab(),
        EmdSlab.pad(
          children: [
            EmdFactLines([FactLine(w.deskPhone, '+91 ${p.phone}'), FactLine(w.deskFile, p.file)]),
          ],
        ),
        if (family.isNotEmpty) ...[
          EmdSection(w.deskSamePhone),
          EmdSlab(
            children: [
              for (final o in family)
                EmdRow(
                  '${o.name}, ${o.age}',
                  lead: EmdAvatar(initialsOf(o.name)),
                  onPressed: () => context.swap('fdPerson', {'id': o.id}),
                ),
            ],
          ),
        ],
        EmdSection(w.deskVisits),
        EmdSlab(
          children: [
            for (final (day, doctor, fee) in p.visits)
              EmdRow(day, sub: doctor, end: EmdStatus('${context.say.money(fee * 100)} ${w.deskPaid.toLowerCase()}')),
          ],
        ),
        const Gap(),
        Words.small(w.deskNoRecord, center: true),
      ],
    );
  }

  Future<void> _changeNumber(BuildContext context, Person p) async {
    final w = context.words;
    final done = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.deskNewNumber,
        sub: w.deskNewNumberWhat,
        foot: [EmdButton(w.save, onPressed: () => context.closeSheet(true))],
        children: [EmdField(w.deskPhone, start: p.phone, keyboard: TextInputType.phone)],
      ),
    );
    if ((done ?? false) && context.mounted) context.toast(w.deskNumberChanged);
  }

  /// For a lawyer to confirm: a copy of the record within 72 hours.
  Future<void> _askCopy(BuildContext context) async {
    final w = context.words;
    final done = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.deskCopy,
        sub: w.deskCopyWhat,
        foot: [EmdButton(w.deskCopyAsk, onPressed: () => context.closeSheet(true))],
        children: [
          EmdSigns([SignItem(w.deskCopyTime, obj: Obj.clock), SignItem(w.deskCopyOwner, obj: Obj.shop)]),
        ],
      ),
    );
    if ((done ?? false) && context.mounted) context.toast(w.deskCopyAsked);
  }
}
