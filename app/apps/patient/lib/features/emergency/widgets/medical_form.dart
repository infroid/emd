import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';
import '../../../shared/show_field.dart';
import '../medical_draft.dart';
import 'blood_dial.dart';
import 'med_list.dart';

/// Blood group, allergies, conditions, height and weight. Nothing is saved before the button, and leaving asks first.
class MedicalForm extends ConsumerStatefulWidget {
  const MedicalForm(this.saved, {super.key});
  final MedicalId saved;

  @override
  ConsumerState<MedicalForm> createState() => _MedicalFormState();
}

class _MedicalFormState extends ConsumerState<MedicalForm> {
  late final _start = MedicalDraft.of(widget.saved);
  late var _draft = _start;
  final _sizesAt = GlobalKey();
  var _tried = false, _busy = false, _done = false;

  void _change(MedicalDraft draft) => setState(() => _draft = draft);

  Future<void> _save() async {
    if (!_draft.heightFine || !_draft.weightFine) {
      _sizesAt.show();
      return setState(() => _tried = true);
    }
    setState(() => _busy = true);
    try {
      await ref.read(personRepository).saveMedicalId(_draft.request);
      if (!mounted) return;
      context.toast(context.words.emergencyMedicalSaved);
      _close();
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _close() {
    setState(() => _done = true);
    context.back<void>();
  }

  Future<void> _leave() async {
    if (_draft.sameAs(_start)) return _close();
    final w = context.words;
    final save = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.emergencyLeaveTitle,
        sub: w.emergencyLeaveSub,
        foot: [
          EmdButton(w.emergencySaveMedicalId, onPressed: () => context.closeSheet(true)),
          EmdButton.quiet(w.emergencyLeave, red: true, onPressed: () => context.closeSheet(false)),
        ],
      ),
    );
    if (save == null || !mounted) return;
    save ? await _save() : _close();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return PopScope(
      canPop: _done || _draft.sameAs(_start),
      onPopInvokedWithResult: (popped, _) => popped ? null : unawaited(_leave()),
      child: EmdPage(
        head: EmdHead(w.emergencyEditMedicalId, leading: BackKey(onPressed: _leave)),
        foot: EmdFoot(
          children: [EmdButton(_busy ? w.emergencySaving : w.emergencySaveMedicalId, onPressed: _busy ? null : _save)],
        ),
        children: [
          BloodDial(_draft.blood, size: 176),
          const Gap(),
          // What this promises about the people who answer is for a lawyer to confirm.
          Words(w.emergencyRely, tone: Tone.warn, center: true),
          const Gap.s(),
          EmdPills(
            label: w.emergencyBlood,
            options: [for (final g in BloodGroup.values) (g, g.sign)],
            chosen: {?_draft.blood},
            onChanged: (g) => _change(_draft.withBlood(g)),
          ),
          for (final part in const [MedicalPart.allergies, MedicalPart.conditions])
            MedList(
              part,
              items: _draft.listOf(part),
              onAdd: (name) => _change(_draft.add(part, name)),
              onRemove: (name) => _change(_draft.remove(part, name)),
            ),
          const Gap.slab(),
          _sizes(w),
          const Gap.slab(),
          const _FromList(),
        ],
      ),
    );
  }

  Widget _sizes(AppWords w) {
    final (low, high) = MedicalDraft.heights;
    final (light, heavy) = MedicalDraft.weights;
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return Row(
      key: _sizesAt,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: EmdSpace.gap,
      children: [
        Expanded(
          child: EmdField(
            w.emergencyHeight,
            start: _draft.height,
            help: w.emergencyHeightHint,
            error: _tried && !_draft.heightFine ? w.emergencyBetween('$low', '$high') : null,
            keyboard: keyboard,
            onChanged: (v) => _change(_draft.withHeight(v)),
          ),
        ),
        Expanded(
          child: EmdField(
            w.emergencyWeight,
            start: _draft.weight,
            help: w.emergencyWeightHint,
            error: _tried && !_draft.weightFine ? w.emergencyBetween('$light', '$heavy') : null,
            keyboard: keyboard,
            onChanged: (v) => _change(_draft.withWeight(v)),
          ),
        ),
      ],
    );
  }
}

/// The medicines are not typed here: they are the ones on the person's own list.
class _FromList extends ConsumerWidget {
  const _FromList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(currentMedicinesProvider), part = MedicalPart.medicines.name;
    return EmdSlab(
      children: [
        EmdRow(
          all == null ? w.emergencyNotLoaded(part) : w.emergencyCountOf(part, all.length),
          sub: w.emergencyFromList,
          obj: Obj.pillbottle,
          onPressed: () => context.open('rx'),
        ),
      ],
    );
  }
}
