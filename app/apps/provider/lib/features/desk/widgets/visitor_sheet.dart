import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/ward.dart';

/// "Where is my father?" The desk asks who is asking, says the bed, and prints a pass. Never why somebody is here.
class VisitorSheet extends StatefulWidget {
  const VisitorSheet(this.bed, {super.key});
  final WardBed bed;

  @override
  State<VisitorSheet> createState() => _VisitorSheetState();
}

class _VisitorSheetState extends State<VisitorSheet> {
  String _name = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, b = widget.bed, icu = b.ward == 'ICU';
    return EmdSheet(
      title: '${b.name}, ${b.age}',
      sub: w.deskWardBed(b.ward, b.no),
      foot: [
        EmdButton(
          w.deskPassPrint,
          icon: EmdIcons.printer,
          onPressed: _name.trim().isEmpty
              ? null
              : () => context
                  ..toast(w.deskPassPrinted(_name.trim()))
                  ..closeSheet<void>(),
        ),
      ],
      children: [
        // For a lawyer to confirm: whom the desk may tell that somebody is here.
        EmdNote(w.deskPassAsk, icon: EmdIcons.shieldLock),
        const Gap(),
        EmdField(w.deskPassWho, capitals: TextCapitalization.words, onChanged: (t) => setState(() => _name = t)),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.deskPassHours,
              obj: Obj.clock,
              sub: icu
                  ? w.deskPassFromTo(context.say.clock(17 * 60), context.say.clock(17 * 60 + 30))
                  : w.deskPassFromTo(context.say.clock(16 * 60), context.say.clock(19 * 60)),
            ),
            EmdRow(w.deskPassPeople, obj: Obj.people, value: icu ? '1' : '2'),
          ],
        ),
      ],
    );
  }
}
