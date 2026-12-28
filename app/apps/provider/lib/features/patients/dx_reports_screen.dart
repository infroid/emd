import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import 'records_controller.dart';

/// Reports that nobody has read yet, the ones the lab called about first. A report counts as read only when a doctor says so.
class DxReportsScreen extends ConsumerStatefulWidget {
  const DxReportsScreen({super.key});

  @override
  ConsumerState<DxReportsScreen> createState() => _DxReportsScreenState();
}

class _DxReportsScreenState extends ConsumerState<DxReportsScreen> with Busy {
  String? _picked;

  Future<void> _read(NewReport r, {required bool tell}) async {
    final w = context.words;
    if (!await attempt(() => ref.read(reportsProvider.notifier).read(r.id)) || !mounted) return;
    context.toast(tell ? w.patientsTold(r.patient) : w.patientsMarkedRead);
    setState(() => _picked = null);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.patientsReports,
      value: ref.watch(reportsProvider),
      retry: () => ref.invalidate(reportsProvider),
      panes: (context, all) {
        final open = [
          for (final r in all)
            if (!r.seen) r,
        ];
        if (open.isEmpty) {
          return [
            Pane([EmdEmpty(w.patientsNoReports, obj: Obj.lab)]),
          ];
        }
        final now = open.where((r) => r.id == _picked).firstOrNull ?? open.first;
        return [
          Pane(
            [
              EmdRow(now.patient, lead: PatientFace(now.patient), sub: '${now.name}, ${now.when}'),
              const Gap(),
              EmdSlab.pad(
                children: [
                  for (final (i, r) in now.results.indexed) ...[if (i > 0) const Gap.slab(), _Result(r)],
                ],
              ),
              if (now.urgent) ...[const Gap(), EmdNote(w.patientsLabCalled, tone: Tone.bad, icon: EmdIcons.telephone)],
            ],
            flex: 3,
            foot: [
              EmdButtons([
                EmdButton.secondary(w.patientsRead, onPressed: busy ? null : () => _read(now, tell: false)),
                EmdButton(w.patientsTell, onPressed: busy ? null : () => _read(now, tell: true)),
              ]),
            ],
          ),
          if (open.length > 1)
            Pane([
              EmdSection(w.patientsThen, first: context.wide),
              EmdSlab(
                children: [
                  for (final r in open)
                    if (r != now)
                      EmdRow(
                        r.patient,
                        lead: PatientFace(r.patient),
                        sub: r.off == 0 ? w.patientsAllInRange : w.patientsOff(r.off),
                        subTone: r.urgent ? Tone.bad : (r.off == 0 ? Tone.muted : Tone.warn),
                        when: r.when,
                        onPressed: () => setState(() => _picked = r.id),
                      ),
                ],
              ),
            ], flex: 2),
        ];
      },
    );
  }
}

/// A value on the range that the lab has printed.
class _Result extends StatelessWidget {
  const _Result(this.r);
  final LabResult r;

  @override
  Widget build(BuildContext context) {
    final w = context.words, tone = r.urgent ? Tone.bad : (r.off ? Tone.warn : Tone.plain);
    String n(double v) => context.say.number(v, decimals: 1);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SideBySide(
            start: Words(r.name, strong: true),
            end: Words('${n(r.value)} ${r.unit}', strong: true, tone: tone),
          ),
          const Gap.s(),
          EmdRange(r.value, lo: r.lo, hi: r.hi, tone: tone, label: w.patientsRange(n(r.lo), n(r.hi))),
          const Gap.s(),
          Words.small(w.patientsRange(n(r.lo), n(r.hi))),
        ],
      ),
    );
  }
}
