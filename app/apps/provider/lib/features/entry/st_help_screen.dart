import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/role.dart';

/// Short answers for the work of this role, and a person to talk to.
class StHelpScreen extends ConsumerStatefulWidget {
  const StHelpScreen({super.key});

  @override
  ConsumerState<StHelpScreen> createState() => _StHelpScreenState();
}

/// The number of EMD. It is made up: the real one, and the hours, come with the first clinic.
const _emd = '+91 90000 00000';

class _StHelpScreenState extends ConsumerState<StHelpScreen> with Busy {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, text = _search.trim().toLowerCase();
    final shown = [
      for (final t in _topics(RoleScope.of(context)))
        if ('${w.entryAsk(t)} ${w.entryAnswer(t)}'.toLowerCase().contains(text)) t,
    ];
    return EmdPage(
      head: EmdHead(w.entryHelp, leading: const BackKey()),
      children: [
        EmdSearch(w.entryHelpSearch, onChanged: (t) => setState(() => _search = t)),
        const Gap(),
        if (shown.isEmpty)
          EmdEmpty(w.entryNoAnswer, obj: Obj.headset, words: w.entryNoAnswerWhat)
        else
          EmdSlab(
            children: [
              for (final t in shown)
                EmdRow(
                  w.entryAsk(t),
                  onPressed: () =>
                      context.sheet<void>((_) => EmdSheet(title: w.entryAsk(t), children: [Words(w.entryAnswer(t))])),
                ),
            ],
          ),
        EmdSection(w.entryPerson),
        EmdSlab(
          children: [
            EmdRow(
              w.entryCallEmd,
              obj: Obj.headset,
              onPressed: busy ? null : () => attempt(() => ref.read(phoneToolsProvider).call(_emd)),
            ),
            EmdRow(w.entryWriteEmd, obj: Obj.letter, onPressed: () => context.sheet<void>((_) => const _WriteSheet())),
          ],
        ),
      ],
    );
  }

  /// What each job asks about. The answers name the buttons as the app writes them.
  static List<String> _topics(StaffRole role) => switch (role) {
    StaffRole.doctor => const ['correct', 'print', 'away', 'team', 'offline'],
    StaffRole.clinicDoctor || StaffRole.consultant || StaffRole.homeDoctor => const ['correct', 'print', 'offline'],
    StaffRole.desk || StaffRole.hospitalDesk => const ['find', 'late', 'share', 'offline'],
    StaffRole.owner || StaffRole.hospitalOwner || StaffRole.headOffice => const ['team', 'price', 'who', 'offline'],
    StaffRole.nurse ||
    StaffRole.clinicNurse ||
    StaffRole.ownNurse ||
    StaffRole.homeNurse => const ['doctor', 'wrong', 'offline'],
    _ => const ['place', 'offline'],
  };
}

class _WriteSheet extends StatefulWidget {
  const _WriteSheet();

  @override
  State<_WriteSheet> createState() => _WriteSheetState();
}

class _WriteSheetState extends State<_WriteSheet> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.entryWriteEmd,
      sub: w.entryNoNames,
      foot: [
        EmdButton(
          w.send,
          onPressed: _text.trim().isEmpty
              ? null
              : () {
                  context
                    ..toast(w.entrySentEmd)
                    ..closeSheet<void>();
                },
        ),
      ],
      children: [
        EmdField(
          w.entryWhatHappened,
          lines: 4,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _text = t),
        ),
      ],
    );
  }
}
