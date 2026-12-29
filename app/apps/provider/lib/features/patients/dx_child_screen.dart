import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/children.dart';
import '../../shared/patient_words.dart';
import '../../shared/vitals.dart';

/// Is this child growing well, and which vaccine is due? The ranges and the vaccines are samples, for a clinician to confirm.
class DxChildScreen extends ConsumerStatefulWidget {
  const DxChildScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<DxChildScreen> createState() => _DxChildScreenState();
}

class _DxChildScreenState extends ConsumerState<DxChildScreen> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, today = ref.watch(vitalsProvider).value;
    return CarePage(
      ref.watch(childrenProvider).value?.where((c) => c.id == widget.id).firstOrNull?.name ?? w.patientsChild,
      value: ref.watch(childrenProvider),
      retry: () => ref.invalidate(childrenProvider),
      panes: (context, all) {
        final c = all.where((c) => c.id == widget.id).firstOrNull;
        if (c == null) {
          return [
            Pane([EmdEmpty(w.patientsNoMatch, obj: Obj.people)]),
          ];
        }
        final now = today?[c.visitId], measured = now?.at != null;
        final weight = (measured ? now!.values[Vital.weight] : null) ?? c.weights.last;
        final height = now?.values[Vital.height] ?? 126, who = context.firstNameOf(c.name);
        return [
          Pane([
            EmdRow(
              c.guardian,
              lead: PatientFace(c.guardian),
              sub: w.patientsAnswersFor(w.relation(c.relation), who),
              end: EmdKey(
                EmdIcons.telephone,
                kind: KeyKind.flat,
                label: w.patientsCall(context.firstNameOf(c.guardian)),
                onPressed: busy ? null : () => attempt(() => ref.read(phoneToolsProvider).call(c.phone)),
              ),
            ),
            const Gap.slab(),
            EmdRings([
              _ring(context, Vital.weight, weight, c.weightRange),
              _ring(context, Vital.height, height, c.heightRange),
            ], columns: 2),
            const Gap(),
            EmdSlab(
              children: [
                EmdRow(
                  measured ? w.patientsWeighedToday : w.patientsNotWeighed,
                  icon: measured ? EmdIcons.checkCircle : EmdIcons.exclamationTriangle,
                  sub: measured ? null : w.patientsDoseNeeds,
                  subTone: Tone.warn,
                  onPressed: () => context.open('dxVitals', {'id': c.visitId}),
                ),
              ],
            ),
            EmdSection(w.patientsGrew),
            EmdTrend(c.weights, lo: c.weightRange.$1, hi: c.weightRange.$2, label: w.patientsGrewSay(c.weights.length)),
            const Gap.s(),
            Words.small(w.patientsClinician),
          ]),
          Pane([
            EmdSection(w.patientsVaccines(c.given), first: context.wide),
            EmdSlab(
              children: [
                for (final v in c.vaccines)
                  EmdRow(
                    v.name,
                    obj: Obj.vial,
                    sub: v.givenAt == null ? v.when : w.patientsGivenOn(context.say.dayTime(v.givenAt!)),
                    subTone: v.due && v.givenAt == null ? Tone.warn : Tone.muted,
                    end: v.due && v.givenAt == null ? EmdStatus(w.patientsDue, tone: Tone.warn) : null,
                    onPressed: v.givenAt != null
                        ? null
                        : () => context.open('dxVaccine', {'id': c.id, 'vaccine': v.id}),
                  ),
              ],
            ),
          ]),
        ];
      },
    );
  }

  /// A bead on the usual range of this age. Not a word about what it means.
  RingItem _ring(BuildContext context, Vital v, double value, (double, double) range) => RingItem(
    context.vitalName(v),
    number: context.say.number(value, decimals: v.decimals),
    unit: v.unit,
    sub: context.words.reportRange(context.say.number(range.$1), context.say.number(range.$2)),
  );
}
