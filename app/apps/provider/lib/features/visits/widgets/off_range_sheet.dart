import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../visits_controller.dart';

/// A value outside the usual range: the doctor hears of it before the nurse leaves, and it is written down what was said. It answers true when
/// the nurse wants to measure again. For a clinician to confirm.
class OffRangeSheet extends ConsumerStatefulWidget {
  const OffRangeSheet(this.visit, this.task, {super.key});
  final String visit;
  final HomeTask task;

  @override
  ConsumerState<OffRangeSheet> createState() => _OffRangeSheetState();
}

class _OffRangeSheetState extends ConsumerState<OffRangeSheet> with Busy {
  String? _who;
  String _said = '';

  Future<void> _save() async {
    final told = (who: _who!, said: _said.trim(), at: ref.read(clockProvider).now());
    final day = ref.read(homeDayProvider(context.carer).notifier);
    if (await attempt(() => day.told(widget.visit, told)) && mounted) context.closeSheet(false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, phone = ref.read(phoneToolsProvider), danger = widget.task.danger;
    return EmdSheet(
      title: widget.task.off!,
      sub: danger ? w.visitsOffWhat : w.visitsOffRange,
      foot: [
        EmdButton(w.save, onPressed: busy || _who == null || _said.trim().isEmpty ? null : _save),
        EmdButton.quiet(w.visitsAgain, onPressed: busy ? null : () => context.closeSheet(true)),
      ],
      children: [
        EmdKeys(columns: 2, [
          KeyItem(w.visitsCallDoctor, icon: EmdIcons.telephone, onPressed: () => phone.call('+91 90000 00001')),
          KeyItem(w.visitsCall112, icon: EmdIcons.shieldFillPlus, tone: Tone.bad, onPressed: () => phone.call('112')),
        ]),
        const Gap(),
        Words.small(w.visitsWhoTold),
        const Gap.s(),
        EmdPills<String>(
          label: w.visitsWhoTold,
          options: [
            for (final who in homeTold)
              if (!danger || who != 'none') (who, w.visitsTold(who)),
          ],
          chosen: {?_who},
          onChanged: (who) => setState(() => _who = who),
        ),
        const Gap(),
        EmdField(w.visitsSaid, capitals: TextCapitalization.sentences, onChanged: (t) => setState(() => _said = t)),
      ],
    );
  }
}
