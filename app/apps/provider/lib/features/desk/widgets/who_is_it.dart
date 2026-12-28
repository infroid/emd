import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../people.dart';

/// Finds a person by the phone number. A close match is shown and never put together by itself.
class WhoIsIt extends StatelessWidget {
  const WhoIsIt({
    super.key,
    required this.phone,
    required this.chosen,
    required this.isNew,
    required this.onPhone,
    required this.onChosen,
    required this.onNew,
    required this.onName,
  });
  final String phone;
  final Person? chosen;
  final bool isNew;
  final ValueChanged<String> onPhone, onName;
  final ValueChanged<Person> onChosen;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final w = context.words, found = onPhoneNumber(phone), typed = phone.replaceAll(RegExp(r'\D'), '').length >= 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdField(
          w.deskPhone,
          start: phone,
          hint: '90000 04417',
          keyboard: TextInputType.phone,
          help: w.deskPhoneHelp,
          onChanged: onPhone,
        ),
        const Gap(),
        if (typed)
          EmdSlab(
            choice: true,
            label: w.deskWho,
            children: [
              for (final p in found)
                EmdRow(
                  '${p.name}, ${p.age}',
                  lead: EmdAvatar(initialsOf(p.name)),
                  sub: p.last == null ? w.deskNeverHere : w.deskLastHere(p.last!),
                  picked: p == chosen,
                  onPressed: () => onChosen(p),
                ),
              EmdRow(
                w.deskNewPerson,
                lead: const EmdAvatar('', icon: EmdIcons.personPlus),
                picked: isNew,
                onPressed: onNew,
              ),
            ],
          )
        else
          EmdKeys([
            // For a lawyer to confirm: what the desk may keep of a card it was shown.
            KeyItem(w.deskScanAbha, icon: EmdIcons.qrCodeScan, onPressed: () => onPhone('90000 04417')),
            KeyItem(w.deskNewPerson, icon: EmdIcons.personPlus, onPressed: onNew),
          ], columns: 2),
        if (isNew) ...[const Gap(), EmdField(w.deskName, capitals: TextCapitalization.words, onChanged: onName)],
        if (chosen?.id == 'sushma') ...[
          const Gap(),
          EmdNote(
            w.deskTwiceWhat('Sushama Kadam'),
            title: w.deskTwice,
            tone: Tone.warn,
            action: w.deskCompare,
            onAction: () => context.sheet<void>((_) => const _Compare()),
          ),
        ],
      ],
    );
  }
}

/// Two files that may be one person. A person decides, and it can be undone.
class _Compare extends StatelessWidget {
  const _Compare();

  @override
  Widget build(BuildContext context) {
    final w = context.words, a = personOf('sushma'), b = personOf('sushama');
    return EmdSheet(
      title: w.deskSamePerson,
      foot: [
        EmdButton(
          w.deskAskMerge,
          onPressed: () {
            context
              ..toast(w.deskMergeAsked)
              ..closeSheet<void>();
          },
        ),
        EmdButton.quiet(w.deskTwoPeople, onPressed: () => context.closeSheet<void>()),
      ],
      children: [
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.deskName, '${a.name}\n${b.name}'),
              FactLine(w.deskPhone, '${a.phone}\n${b.phone}', Tone.warn),
              FactLine(w.deskAge, '${a.age}\n${b.age}'),
              FactLine(w.deskFile, '${a.file}\n${b.file}'),
            ]),
          ],
        ),
      ],
    );
  }
}
