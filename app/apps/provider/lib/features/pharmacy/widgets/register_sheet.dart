import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../../../shared/role.dart';
import '../register_controller.dart';

/// One line of the register. Only a missing address can be added, and the line keeps who did it and when.
class RegisterSheet extends ConsumerStatefulWidget {
  const RegisterSheet(this.line, {super.key});
  final H1Line line;

  @override
  ConsumerState<RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends ConsumerState<RegisterSheet> with Busy {
  String _address = '';

  Future<void> _save() async {
    final by = seatOf(RoleScope.of(context)).person, said = context.words.pharmacyLineWhole(widget.line.no);
    final ok = await attempt(
      () => ref.read(registerProvider.notifier).address(widget.line.no, _address.trim(), by: by),
    );
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, l = widget.line;
    return EmdSheet(
      title: '${l.no}, ${l.medicine}',
      sub: context.say.onDay(l.day),
      foot: [if (!l.whole) EmdButton(w.save, onPressed: busy || _address.trim().length < 5 ? null : _save)],
      children: [
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.pharmacyPatient, l.patient),
              FactLine(w.pharmacyHowManyWord, '${l.count}'),
              FactLine(w.pharmacyDoctor, l.doctor),
              if (l.whole) FactLine(w.pharmacyAddress, l.address),
              if (l.addedBy case final by?)
                FactLine(w.pharmacyAddedLater, '$by, ${context.say.dayTime(l.addedAt!)}', Tone.act),
            ]),
          ],
        ),
        if (!l.whole) ...[
          const Gap(),
          EmdField(
            w.pharmacyAddress,
            hint: w.pharmacyAddressHint,
            help: w.pharmacyAddressWhat,
            capitals: TextCapitalization.words,
            onChanged: (t) => setState(() => _address = t),
          ),
        ],
      ],
    );
  }
}
