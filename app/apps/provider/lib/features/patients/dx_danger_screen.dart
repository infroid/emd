import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/prescription_words.dart';
import '../../shared/records.dart';
import '../../shared/reports.dart';

/// A value that cannot wait. It stays on Today until the doctor has written what was done. From which value on a lab calls is for a
/// clinician to confirm.
class DxDangerScreen extends ConsumerStatefulWidget {
  const DxDangerScreen({super.key, required this.id});

  /// The report.
  final String id;

  @override
  ConsumerState<DxDangerScreen> createState() => _DxDangerScreenState();
}

class _DxDangerScreenState extends ConsumerState<DxDangerScreen> with Busy {
  Future<void> _call(NewReport r, String? number) async {
    if (number != null) await attempt(() => ref.read(phoneToolsProvider).call(number));
    if (mounted) context.open('dxDangerDone', {'id': r.id});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, people = ref.watch(recordsProvider).value;
    return CarePage(
      w.patientsNow,
      value: ref.watch(reportsProvider),
      retry: () => ref.invalidate(reportsProvider),
      panes: (context, all) {
        final r = all.where((r) => r.id == widget.id).firstOrNull, bad = r?.danger;
        if (r == null || bad == null || !r.open) {
          return [
            Pane([EmdEmpty(w.patientsNothingNow, obj: Obj.tick, words: r?.did)]),
          ];
        }
        final p = people?.where((p) => p.id == r.person).firstOrNull, who = context.firstNameOf(r.patient);
        String n(double v) => context.say.number(v, decimals: 1);
        final spread = bad.hi - bad.lo;
        return [
          Pane(
            [
              Center(
                child: EmdDial.gauge(
                  bad.value,
                  min: bad.lo - spread,
                  max: bad.hi + spread,
                  lo: bad.lo,
                  hi: bad.hi,
                  size: 220,
                  tone: RingPart.late,
                  label: '${bad.name} ${n(bad.value)} ${bad.unit}. ${w.reportRange(n(bad.lo), n(bad.hi))}',
                  children: [
                    DiscSmall(bad.name, tone: Tone.bad),
                    DiscNumber(n(bad.value)),
                    DiscSmall(bad.unit),
                  ],
                ),
              ),
              const Gap(),
              EmdRow(
                p == null ? r.patient : '${p.name}, ${p.age}',
                lead: PatientFace(r.patient),
                sub: p == null ? null : [...p.about, for (final t in p.taken) t.medicine.fullName].join(', '),
                onPressed: p == null ? null : () => context.open('dxPatient', {'id': p.id}),
              ),
              const Gap.s(),
              EmdStateLine(w.patientsLabCalled(context.say.time(r.at)), icon: EmdIcons.telephone),
              const Gap(),
              EmdKeys([
                KeyItem(w.patientsAllValues, icon: EmdIcons.eyedropper, onPressed: () => _values(context, r)),
                KeyItem(
                  w.patientsAmbulance,
                  icon: EmdIcons.ambulance,
                  sub: '112',
                  onPressed: busy ? null : () => attempt(() => ref.read(phoneToolsProvider).call('112')),
                ),
              ], columns: 2),
            ],
            foot: [
              EmdButton.danger(
                w.patientsCall(who),
                icon: EmdIcons.telephone,
                onPressed: busy ? null : () => _call(r, p?.phone),
              ),
              EmdButton.quiet(w.patientsWriteDone, onPressed: () => context.open('dxDangerDone', {'id': r.id})),
            ],
          ),
        ];
      },
      note: w.patientsStays,
    );
  }

  void _values(BuildContext context, NewReport r) => context.open('dxReports', {'id': r.id});
}
