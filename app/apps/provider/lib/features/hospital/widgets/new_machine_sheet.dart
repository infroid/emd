import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../people_controller.dart';

/// A new machine: its name, where it stands, and when somebody has to look at it next.
class NewMachineSheet extends ConsumerStatefulWidget {
  const NewMachineSheet({super.key});

  @override
  ConsumerState<NewMachineSheet> createState() => _NewMachineSheetState();
}

class _NewMachineSheetState extends ConsumerState<NewMachineSheet> with Busy {
  String _name = '', _place = '';
  MachineWhy _why = MachineWhy.calibration;
  Day? _due;

  Future<void> _pick() async {
    final today = context.say.now.indiaDay;
    final d = await context.askDay(
      context.words.hospitalNextCheck,
      start: _due ?? today.add(180),
      first: today.add(1),
      last: today.add(1500),
    );
    if (d != null && mounted) setState(() => _due = d);
  }

  Future<void> _save() async {
    final days = _due!.since(context.say.now.indiaDay);
    final ok = await attempt(() => ref.read(machinesProvider.notifier).add(_name.trim(), _place.trim(), days, _why));
    if (ok && mounted) context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, ready = _name.trim().isNotEmpty && _place.trim().isNotEmpty && _due != null;
    return EmdSheet(
      title: w.hospitalAddMachine,
      foot: [EmdButton(w.save, onPressed: busy || !ready ? null : _save)],
      children: [
        EmdField(
          w.hospitalMachineName,
          hint: w.hospitalMachineNameHint,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _name = t),
        ),
        const Gap(),
        EmdField(
          w.hospitalPlace,
          hint: 'ICU',
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _place = t),
        ),
        const Gap(),
        EmdPills<MachineWhy>(
          label: w.hospitalNextCheck,
          options: [
            for (final y in MachineWhy.values)
              if (y != MachineWhy.broken) (y, w.hospitalMachineWhy(y.name)),
          ],
          chosen: {_why},
          onChanged: (y) => setState(() => _why = y),
        ),
        const Gap(),
        EmdPicker(
          w.hospitalNextCheck,
          value: _due == null ? null : context.say.onDay(_due!),
          hint: w.hospitalChooseDay,
          onPressed: _pick,
        ),
      ],
    );
  }
}
