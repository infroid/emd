import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../stay_controller.dart';

/// Writes an order for a bed. The ward sees it as soon as it is signed, never before.
class OrderSheet extends ConsumerStatefulWidget {
  const OrderSheet(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<OrderSheet> createState() => _OrderSheetState();
}

class _OrderSheetState extends ConsumerState<OrderSheet> with Busy {
  String _kind = 'medicine', _what = '', _how = '';

  Future<void> _add() async {
    final order = StayOrder(_what.trim(), _how.trim(), signed: false);
    if (!await attempt(() => ref.read(staysProvider.notifier).order(widget.bed, order)) || !mounted) return;
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.patientsNewOrder,
      sub: w.patientsBed(widget.bed),
      foot: [
        EmdButton(w.patientsAddOrder, onPressed: busy || _what.trim().isEmpty || _how.trim().isEmpty ? null : _add),
      ],
      children: [
        EmdKeys.big([
          for (final (kind, obj) in const [('medicine', Obj.tablet), ('test', Obj.lab), ('care', Obj.care)])
            KeyItem(
              w.patientsOrderKind(kind),
              obj: obj,
              on: kind == _kind,
              onPressed: () => setState(() => _kind = kind),
            ),
        ]),
        const Gap(),
        EmdField(
          w.patientsWhat,
          hint: w.patientsWhatHint(_kind),
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _what = t),
        ),
        const Gap(),
        EmdField(
          w.patientsHow,
          hint: w.patientsHowHint(_kind),
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _how = t),
        ),
      ],
    );
  }
}
