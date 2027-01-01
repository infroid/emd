import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/prescription_words.dart';
import '../../shared/records.dart';
import '../../shared/signed_rx.dart';

/// A signed prescription, opened again. It never changes: a correction makes a new version, and the old one stays readable.
class DxSignedScreen extends ConsumerStatefulWidget {
  const DxSignedScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<DxSignedScreen> createState() => _DxSignedScreenState();
}

class _DxSignedScreenState extends ConsumerState<DxSignedScreen> {
  /// The version that is open. Null: the newest.
  int? _version;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    final rx = ref.watch(signedRxProvider).value?.where((r) => r.id == widget.id).firstOrNull;
    final v = rx?.versions.where((v) => v.number == _version).firstOrNull ?? rx?.now;
    return CarePage(
      w.papersPrescription,
      sub: v == null ? null : w.papersSignedAt(context.say.dayTime(v.signedAt)),
      value: ref.watch(signedRxProvider),
      retry: () => ref.invalidate(signedRxProvider),
      panes: (context, _) => rx == null || v == null
          ? [
              Pane([EmdEmpty(w.papersNotFound, obj: Obj.prescription)]),
            ]
          : [
              Pane(_what(context, rx, v), flex: 3),
              Pane(
                [if (rx.versions.length > 1) ..._versions(context, rx, v)],
                flex: 2,
                foot: [
                  EmdButtons([
                    EmdButton.secondary(
                      w.papersCorrect,
                      icon: EmdIcons.pencil,
                      onPressed: v == rx.now ? () => context.open('dxCorrect', {'id': rx.id}) : null,
                    ),
                    EmdButton(
                      w.print,
                      icon: EmdIcons.printer,
                      onPressed: () => context.open('dxPrint', {'id': rx.id, 'version': '${v.number}'}),
                    ),
                  ]),
                ],
              ),
            ],
    );
  }

  List<Widget> _what(BuildContext context, SignedRx rx, RxVersion v) {
    final w = context.words;
    return [
      EmdRow(
        [context.patientName(rx.name), if (rx.age != null) '${rx.age}'].join(', '),
        lead: PatientFace(rx.name),
        sub: context.allergyLine(rx.allergies),
        subTone: rx.allergies.status == AllergyStatus.known ? Tone.bad : Tone.muted,
        onPressed: ref.recordOf(rx.person) == null ? null : () => context.open('dxPatient', {'id': rx.person}),
      ),
      const Gap(),
      if (v.medicines.isNotEmpty) ...[
        EmdSlab(
          children: [
            for (final m in v.medicines)
              EmdRow(
                m.fullName,
                obj: m.obj,
                sub: [context.doseOf(m), ?context.lengthOf(m)?.toLowerCase()].join(', '),
                fact: v.inSpite[m.name],
              ),
          ],
        ),
        const Gap(),
      ],
      EmdFactLines([
        if (v.diagnoses.isNotEmpty)
          FactLine(
            w.papersDiagnosis,
            [for (final d in v.diagnoses) d.suspected ? w.papersSuspected(d.name) : d.name].join(', '),
          ),
        if (v.tests.isNotEmpty)
          FactLine(v.testsInMonths == null ? w.papersTests : w.papersTestsIn(v.testsInMonths!), v.tests.join(', ')),
        if (v.advice != null) FactLine(w.papersAdvice, v.advice!),
        if (v.nextVisit case final day?) FactLine(w.papersNext, context.say.date(day, weekday: true)),
      ]),
    ];
  }

  List<Widget> _versions(BuildContext context, SignedRx rx, RxVersion open) {
    final w = context.words;
    return [
      EmdSection(w.papersVersions, first: context.wide),
      EmdSlab(
        choice: true,
        children: [
          for (final v in rx.versions.reversed)
            EmdRow(
              w.papersVersion(v.number),
              sub: v.why == null ? context.say.dayTime(v.signedAt) : w.papersWas(v.why!.toLowerCase()),
              picked: v == open,
              onPressed: () => setState(() => _version = v.number),
            ),
        ],
      ),
      const Gap(),
    ];
  }
}
