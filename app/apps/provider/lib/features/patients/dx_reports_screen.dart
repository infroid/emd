import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/reports.dart';
import '../../shared/result_range.dart';
import '../../shared/role.dart';

/// Reports that nobody has read yet, the ones the lab called about first. A report counts as read only when a doctor says so.
class DxReportsScreen extends ConsumerStatefulWidget {
  const DxReportsScreen({super.key, this.id});

  /// The one to open first.
  final String? id;

  @override
  ConsumerState<DxReportsScreen> createState() => _DxReportsScreenState();
}

class _DxReportsScreenState extends ConsumerState<DxReportsScreen> with Busy {
  late String? _picked = widget.id;

  Future<void> _read(NewReport r, {required bool tell}) async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, keeper = ref.read(reportsProvider.notifier);
    if (!await attempt(() => keeper.read(r.id, by: by, told: tell)) || !mounted) return;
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
            if (r.open) r,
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
              EmdRow(
                now.patient,
                lead: PatientFace(now.patient),
                sub: now.name,
                when: context.say.time(now.at),
                onPressed: () => context.open('dxPatient', {'id': now.person}),
              ),
              const Gap(),
              EmdSlab.pad(
                children: [
                  for (final (i, r) in now.results.indexed) ...[if (i > 0) const Gap.slab(), ResultRange(r)],
                ],
              ),
              if (now.urgent) ...[
                const Gap(),
                EmdNote(w.patientsLabCalled(context.say.time(now.at)), tone: Tone.bad, icon: EmdIcons.telephone),
              ],
            ],
            flex: 3,
            foot: [
              if (now.urgent)
                EmdButton(w.patientsActNow, onPressed: () => context.open('dxDanger', {'id': now.id}))
              else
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
                        when: context.say.time(r.at),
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
