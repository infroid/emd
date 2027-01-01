import 'dart:async';

import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'patient_words.dart';
import 'people.dart';
import 'person_fields.dart';
import 'records.dart';

/// Somebody who is written down: on file already, or new. When the phone number is known, a person says which of the two it is, because a
/// family often shares one phone.
class Comer {
  final fresh = NewPerson();
  PatientRecord? known;

  /// It is none of those with the same number.
  bool somebodyElse = false;

  List<PatientRecord> onPhone(List<PatientRecord> all) => [
    if (fresh.digits.length >= 10)
      for (final p in all)
        if (p.phone.replaceAll(RegExp(r'\D'), '').endsWith(fresh.digits.substring(fresh.digits.length - 10))) p,
  ];

  /// Nobody has said yet whether it is somebody from the file.
  bool unclear(List<PatientRecord> all) => known == null && !somebodyElse && onPhone(all).isNotEmpty;
  bool ready(List<PatientRecord> all) => known != null || (fresh.gaps.isEmpty && !unclear(all));

  final _question = GlobalKey();

  /// Brings the question into view, when somebody tried to go on without an answer.
  void showQuestion() {
    if (_question.currentContext case final c?) unawaited(Scrollable.ensureVisible(c));
  }

  /// The file, which is made for somebody new.
  Future<PatientRecord> file(WidgetRef ref) async {
    if (known case final p?) return p;
    final id = await ref.read(filesProvider.notifier).add(fresh);
    return ref.read(recordsProvider).requireValue.firstWhere((p) => p.id == id);
  }
}

/// The fields for somebody new, and under the phone number who else has it.
class ComerFields extends ConsumerWidget {
  const ComerFields(this.who, {super.key, required this.tried, required this.onChanged});
  final Comer who;

  /// Somebody tried to go on: what is missing shows.
  final bool tried;
  final VoidCallback onChanged;

  void _pick(PatientRecord? p) {
    who
      ..known = p
      ..somebodyElse = p == null;
    onChanged();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(recordsProvider).value ?? const <PatientRecord>[];
    final found = who.onPhone(all);
    final ask = found.isEmpty
        ? null
        : Column(
            key: who._question,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdStateLine(w.personKnown, icon: EmdIcons.people, tone: who.unclear(all) ? Tone.warn : Tone.muted),
              const Gap.s(),
              EmdSlab(
                choice: true,
                label: w.personKnown,
                children: [
                  for (final p in found)
                    EmdRow(
                      '${p.name}, ${p.age}',
                      lead: PatientFace(p.name),
                      sub: p.last == null ? w.whoNeverHere : w.whoLastHere(context.say.date(p.last!)),
                      picked: p.id == who.known?.id,
                      onPressed: () => _pick(p),
                    ),
                  EmdRow(
                    w.personElse,
                    lead: const EmdAvatar('', icon: EmdIcons.personPlus),
                    picked: who.somebodyElse,
                    onPressed: () => _pick(null),
                  ),
                ],
              ),
            ],
          );
    if (who.known != null && ask != null) return ask;
    return PersonFields(
      who.fresh,
      gaps: tried ? who.fresh.gaps : const {},
      onPhone: ask,
      onChanged: () {
        if (who.onPhone(all).isEmpty) who.somebodyElse = false;
        onChanged();
      },
    );
  }
}

extension QueueUp on WidgetRef {
  /// Puts somebody from the file into the queue of today. The visit knows the patient by the id, and starts with their allergies.
  Future<QueuedVisit> queueUp(PatientRecord p, {String? guardian, String? reason, required String key}) async {
    final clinic = read(clinicRepository);
    final who = AddWalkInRequest(
      patientId: patientIdOf(p.id),
      name: p.name,
      phone: p.phone.isEmpty ? null : (NewPerson()..phone = p.phone).fullPhone,
      age: p.age,
      sex: PatientSex.fromJson(p.sex),
      guardian: guardian,
      reason: reason,
    );
    final added = await clinic.addWalkIn(who, key: key);
    if (p.allergies.status != AllergyStatus.notAsked) await clinic.recordAllergies(added.id, p.allergies);
    return added;
  }
}
