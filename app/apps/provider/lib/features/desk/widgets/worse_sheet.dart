import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// Somebody feels worse after the visit. The desk writes down their words and gives no advice: the doctor calls back.
/// For a clinician to confirm: when the desk says 112 on the phone.
class WorseSheet extends StatefulWidget {
  const WorseSheet(this.name, {super.key});
  final String name;

  @override
  State<WorseSheet> createState() => _WorseSheetState();
}

class _WorseSheetState extends State<WorseSheet> {
  String _words = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.deskWorseTitle(widget.name),
      foot: [
        EmdButton(w.deskWorseTell, onPressed: _words.trim().isEmpty ? null : () => context.closeSheet(_words.trim())),
      ],
      children: [
        EmdSigns([
          SignItem(w.deskWorseDanger, icon: EmdIcons.telephone, tone: Tone.bad),
          SignItem(w.deskWorseNoAdvice, obj: Obj.doctor),
        ]),
        const Gap(),
        EmdField(
          w.deskWorseWords,
          hint: w.deskWorseHint,
          lines: 2,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _words = t),
        ),
      ],
    );
  }
}
