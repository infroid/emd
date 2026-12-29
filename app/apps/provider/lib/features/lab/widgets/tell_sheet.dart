import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';

/// A finding that cannot wait for the report: the doctor is called, and says it back. It answers with the doctor who knows now.
class TellSheet extends StatefulWidget {
  const TellSheet(this.whose, this.finding, {super.key});
  final String whose, finding;

  @override
  State<TellSheet> createState() => _TellSheetState();
}

class _TellSheetState extends State<TellSheet> {
  static const _doctors = ['Dr. Arjun Kulkarni', 'Dr. Neha Sheikh'];
  String _who = _doctors.first;
  bool _back = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: widget.finding,
      sub: widget.whose,
      foot: [EmdButton(w.labReached, onPressed: _back ? () => context.closeSheet(_who) : null)],
      children: [
        EmdSlab(
          children: [
            for (final (i, d) in _doctors.indexed)
              EmdRow(
                d,
                obj: i == 0 ? Obj.doctor : Obj.people,
                sub: i == 0 ? w.labOnDuty : w.labIfNoAnswer,
                picked: _who == d,
                end: EmdKey(
                  EmdIcons.telephone,
                  label: w.labCallWho(d),
                  onPressed: () => context.toast(w.labCallPretend),
                ),
                onPressed: () => setState(() => _who = d),
              ),
          ],
        ),
        const Gap(),
        EmdCheck(w.labSaidBack, on: _back, onChanged: (on) => setState(() => _back = on)),
      ],
    );
  }
}
