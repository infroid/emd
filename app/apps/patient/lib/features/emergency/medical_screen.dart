import 'package:emd_core/emd_core.dart';
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/medical_id.dart';
import '../../shared/medicine_words.dart';
import 'medical_draft.dart';
import 'widgets/blood_dial.dart';
import 'widgets/call_key.dart';
import 'widgets/shown_sheet.dart';
import 'widgets/sos_words.dart';

/// What a stranger has to read in an emergency: blood group and allergies first.
class MedicalScreen extends ConsumerWidget {
  const MedicalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, id = ref.watch(medicalIdProvider), name = ref.watch(personProvider).value?.name;
    return EmdPage(
      head: EmdHead(
        name ?? w.emergencyMedicalId,
        sub: name == null ? null : w.emergencyMedicalId,
        leading: const BackKey(),
        trailing: [
          EmdKey(
            EmdIcons.pencil,
            label: w.emergencyEditMedicalId,
            onPressed: id.hasValue ? () => context.open('editMedical') : null,
          ),
        ],
      ),
      children: [
        AsyncView(
          id,
          onRetry: ref.reloadMedicalId,
          builder: (context, id) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BloodDial(id.bloodGroup),
              const Gap(),
              _Known(id),
              const _Medicines(),
              const Gap.slab(),
              _Body(id),
              const _FirstCall(),
              const Gap.slab(),
              _Keys(id.shown),
            ],
          ),
        ),
      ],
    );
  }
}

class _Known extends StatelessWidget {
  const _Known(this.id);
  final MedicalId id;

  @override
  Widget build(BuildContext context) {
    final w = context.words, none = id.allergies.isEmpty;
    return Column(
      children: [
        Words.title(
          none ? w.emergencyNoAllergies : w.emergencyAllergicTo(id.allergies.join(', ')),
          tone: none ? Tone.plain : Tone.bad,
          center: true,
        ),
        const Gap(),
        id.conditions.isEmpty
            ? Words(w.emergencyNoConditions, tone: Tone.muted, center: true)
            : _Shelf([for (final c in id.conditions) SignItem(c, obj: conditionObj(c))]),
      ],
    );
  }
}

/// Signs, three to a row. With large letters on a small phone two, so that no name of a medicine is broken.
class _Shelf extends StatelessWidget {
  const _Shelf(this.items);
  final List<SignItem> items;

  @override
  Widget build(BuildContext context) {
    final row = context.tight ? 2 : 3;
    return Column(
      spacing: EmdSpace.gap,
      children: [for (var i = 0; i < items.length; i += row) EmdSigns(items.skip(i).take(row).toList())],
    );
  }
}

class _Medicines extends ConsumerWidget {
  const _Medicines();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(currentMedicinesProvider);
    if (all == null && !ref.watch(medicinesProvider).hasError) return const SizedBox();
    return Column(
      children: [
        all == null
            ? EmdSection(
                w.emergencyNotLoaded(MedicalPart.medicines.name),
                action: w.tryAgain,
                onAction: ref.reloadMedicalId,
              )
            : EmdSection(w.emergencyCountOf(MedicalPart.medicines.name, all.length)),
        if (all != null && all.isNotEmpty)
          _Shelf([
            for (final m in all) SignItem([m.name, ?m.strength].join('\n'), obj: m.obj),
          ]),
      ],
    );
  }
}

/// Age, sex, height and weight, as far as they are known.
class _Body extends ConsumerWidget {
  const _Body(this.id);
  final MedicalId id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, say = context.say, person = ref.watch(personProvider).value;
    final born = person?.birthDate, sex = person?.sex == null ? null : context.sexOf(person!.sex!);
    final age = born == null ? null : w.yearsOld(ageOn(ref.watch(nowProvider).indiaDay, born));
    final facts = [
      if (age != null) (age, sex ?? '') else if (sex != null) (sex, w.emergencySex),
      if (id.heightCm case final cm?) (w.emergencyCm(say.number(cm, decimals: 1)), w.emergencyHeight),
      if (id.weightKg case final kg?) (w.emergencyKg(say.number(kg, decimals: 1)), w.emergencyWeight),
    ];
    return facts.isEmpty ? const SizedBox() : EmdFacts(facts);
  }
}

class _FirstCall extends ConsumerWidget {
  const _FirstCall();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, first = ref.watch(firstContactProvider), contacts = ref.watch(contactsProvider);
    void open() => context.open('contacts');
    if (contacts.hasError && first == null) {
      return EmdSection(
        w.emergencyNotLoaded(MedicalPart.contacts.name),
        action: w.tryAgain,
        onAction: ref.reloadMedicalId,
      );
    }
    final all = contacts.value;
    if (all == null) return const SizedBox();
    if (first == null) return EmdSection(w.emergencyNoContacts, action: w.emergencyAdd, onAction: open);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(
          w.emergencyCallHead,
          action: w.emergencyAll(all.length),
          say: w.emergencySayAllContacts(all.length),
          onAction: open,
        ),
        EmdSlab(children: [CallRow(first)]),
      ],
    );
  }
}

class _Keys extends ConsumerWidget {
  const _Keys(this.shown);
  final MedicalIdShown shown;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, hidden = MedicalPart.values.where((p) => !shown.shows(p)).toList();
    final person = ref.watch(personProvider).value, abha = person?.abhaNumberEnd;
    return EmdKeys.big([
      KeyItem(
        w.emergencyShown,
        obj: Obj.sos,
        sub: switch (hidden) {
          [] => w.emergencyShownAll,
          [final one] => w.emergencyShownNot(one.name),
          _ => w.emergencyShownHidden(hidden.length),
        },
        tone: hidden.isEmpty ? Tone.muted : Tone.warn,
        onPressed: () => context.sheet<void>((_) => const ShownSheet()),
      ),
      KeyItem(
        abha == null ? w.emergencyLinkAbha : w.emergencyAbhaCard,
        obj: Obj.idcard,
        sub: abha != null ? w.emergencyAbhaEnds(abha) : (person == null ? null : w.emergencyAbhaNone),
        onPressed: () => context.open(abha == null ? 'abhaHub' : 'abhaCard'),
      ),
      KeyItem(
        w.emergencyAccess,
        obj: Obj.lock,
        sub: w.emergencyAccessSub,
        onPressed: () => context.open('abhaEmergency'),
      ),
    ]);
  }
}
