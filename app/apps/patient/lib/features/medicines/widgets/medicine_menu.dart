import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medicine_words.dart';
import '../medicine_texts.dart';
import '../medicines_controller.dart';
import 'count_sheet.dart';

/// What is done rarely with a medicine: correct its count, change it, stop it, delete it.
class MedicineMenu extends ConsumerStatefulWidget {
  const MedicineMenu(this.medicine, {super.key});
  final Medicine medicine;

  @override
  ConsumerState<MedicineMenu> createState() => _MedicineMenuState();
}

class _MedicineMenuState extends ConsumerState<MedicineMenu> {
  bool _busy = false;
  Medicine get _m => widget.medicine;

  void _open() {
    final w = context.words, active = _m.status == MedicineStatus.active, actions = ref.read(medicineActions);
    showEmdMenu(
      context,
      close: w.close,
      items: [
        if (active) MenuItem(w.medicinesCorrect, icon: EmdIcons.boxSeam, onPressed: _correct),
        // what a doctor of this app prescribed is theirs to change
        if (active && _m.prescriber?.doctorId == null)
          MenuItem(w.medicinesEdit, icon: EmdIcons.pencil, onPressed: () => context.open('rxNew', {'id': _m.id})),
        if (active)
          MenuItem(
            w.medicinesFinish,
            icon: EmdIcons.check2Circle,
            onPressed: () => _leave(() => actions.finish(_m), w.medicinesMovedPast(_m.name)),
          )
        else
          MenuItem(
            w.medicinesAgain,
            icon: EmdIcons.arrowCounterclockwise,
            onPressed: () => _leave(() => actions.takeAgain(_m), w.medicinesMovedNow(_m.name)),
          ),
        MenuItem(w.medicinesDelete, icon: EmdIcons.trash3, danger: true, onPressed: _delete),
      ],
    );
  }

  Future<void> _correct() async {
    final w = context.words, stock = ref.read(stockProvider.notifier), left = stock.of(_m.id).left;
    final whole = wholeOf(_m, left);
    final count = await askCount(
      context,
      _m,
      title: w.medicinesHowManyLeft,
      start: left,
      max: whole < 999 ? 999 : whole,
    );
    if (count == null || !mounted) return;
    stock.setLeft(_m.id, count);
    context.toast(w.medicinesCountSet(context.counted(_m, count)));
  }

  Future<void> _delete() async {
    final w = context.words;
    final yes = await context.sure(
      w.medicinesDeleteAsk(_m.name),
      sub: _m.status == MedicineStatus.active ? w.medicinesDeleteSub : null,
      signs: [
        SignItem(w.medicinesCountToo, obj: _m.obj),
        SignItem(w.medicinesDosesToo, obj: Obj.calendar),
        SignItem(w.medicinesRemindersToo, obj: Obj.bell),
      ],
      action: w.medicinesDelete,
    );
    if (!yes) return;
    await _leave(() => ref.read(medicineActions).delete(_m), w.medicinesDeleted(_m.name), icon: EmdIcons.trash3);
  }

  /// The page closes only once the server has it.
  Future<void> _leave(Future<void> Function() act, String said, {EmdIcon? icon}) async {
    if (_busy || !mounted) return;
    setState(() => _busy = true);
    try {
      await act();
      if (!mounted) return;
      context.toast(said, icon: icon);
      context.back<void>();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      EmdKey(EmdIcons.threeDots, label: context.words.medicinesMore, onPressed: _busy ? null : _open);
}
