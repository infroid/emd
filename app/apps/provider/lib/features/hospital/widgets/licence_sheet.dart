import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../licences_controller.dart';

/// One more paper with an end date.
class LicenceSheet extends ConsumerStatefulWidget {
  const LicenceSheet({super.key});

  @override
  ConsumerState<LicenceSheet> createState() => _LicenceSheetState();
}

class _LicenceSheetState extends ConsumerState<LicenceSheet> with Busy {
  String _name = '', _no = '';
  Day? _ends;

  Future<void> _pick() async {
    final today = context.say.now.indiaDay;
    final d = await context.askDay(
      context.words.hospitalEnds,
      start: _ends ?? today.add(365),
      first: today.add(1),
      last: today.add(3650),
    );
    if (d != null && mounted) setState(() => _ends = d);
  }

  Future<void> _save() async {
    final ok = await attempt(() => ref.read(licencesProvider.notifier).add(_name.trim(), _no.trim(), _ends!));
    if (ok && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.hospitalAddPaper,
      foot: [EmdButton(w.save, onPressed: busy || _name.trim().isEmpty || _ends == null ? null : _save)],
      children: [
        EmdField(
          w.hospitalPaperName,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _name = t),
        ),
        const Gap(),
        EmdField(w.hospitalPaperNo, onChanged: (t) => _no = t),
        const Gap(),
        EmdPicker(
          w.hospitalEnds,
          value: _ends == null ? null : context.say.onDay(_ends!),
          hint: w.hospitalChooseDay,
          onPressed: _pick,
        ),
      ],
    );
  }
}
