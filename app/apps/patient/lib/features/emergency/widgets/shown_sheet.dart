import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';
import '../medical_draft.dart';

/// What the people who answer an SOS can read. A switch only turns once the server has taken the change.
class ShownSheet extends ConsumerStatefulWidget {
  const ShownSheet({super.key});

  @override
  ConsumerState<ShownSheet> createState() => _ShownSheetState();
}

class _ShownSheetState extends ConsumerState<ShownSheet> {
  var _busy = false;

  Future<void> _set(MedicalIdShown now, MedicalPart part, {required bool shown}) async {
    setState(() => _busy = true);
    try {
      await ref.read(personRepository).setMedicalIdShown(now.but(part, shown: shown));
      await ref.read(medicalIdProvider.future);
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, id = ref.watch(medicalIdProvider);
    return EmdSheet(
      title: w.emergencyShown,
      sub: w.emergencyShownSub,
      foot: [EmdButton(w.emergencyDone, onPressed: () => context.closeSheet<void>())],
      children: [
        AsyncView(
          id,
          onRetry: ref.reloadMedicalId,
          builder: (context, id) => Column(children: [for (final p in MedicalPart.values) _row(id, p)]),
        ),
      ],
    );
  }

  Widget _row(MedicalId id, MedicalPart part) {
    final w = context.words, shown = id.shown.shows(part), count = _count(id, part);
    return EmdRow(
      count == null ? w.emergencyNotLoaded(part.name) : w.emergencyCountOf(part.name, count),
      obj: switch (part) {
        MedicalPart.allergies => Obj.allergy,
        MedicalPart.conditions => Obj.mannequin,
        MedicalPart.medicines => Obj.pillbottle,
        MedicalPart.contacts => Obj.people,
      },
      sub: shown ? null : w.emergencyHidden,
      subTone: Tone.warn,
      end: EmdSwitch(
        on: shown,
        label: w.emergencySayShow(part.name),
        onChanged: _busy ? null : (on) => _set(id.shown, part, shown: on),
      ),
    );
  }

  int? _count(MedicalId id, MedicalPart part) => switch (part) {
    MedicalPart.allergies => id.allergies.length,
    MedicalPart.conditions => id.conditions.length,
    MedicalPart.medicines => ref.watch(currentMedicinesProvider)?.length,
    MedicalPart.contacts => ref.watch(contactsProvider).value?.length,
  };
}
