import 'package:emd_data/emd_data.dart' hide recordsProvider;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/prescription_words.dart';
import '../../shared/records.dart';
import '../../shared/reports.dart';
import '../../shared/role.dart';

/// What was done about a dangerous value. "Nobody answered" alone does not close it.
class DxDangerDoneScreen extends ConsumerStatefulWidget {
  const DxDangerDoneScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<DxDangerDoneScreen> createState() => _DxDangerDoneScreenState();
}

const _nobody = 'nobody', _stopped = 'stopped';

class _DxDangerDoneScreenState extends ConsumerState<DxDangerDoneScreen> with Busy {
  final _did = <String>{};
  String _line = '';
  PrescribedMedicine? _medicine;

  /// "Stopped a medicine" has to say which one, as soon as the file knows what they take.
  bool _open(List<Taken> taken) =>
      _did.isEmpty ||
      (_did.length == 1 && _did.contains(_nobody)) ||
      (_did.contains(_stopped) && taken.isNotEmpty && _medicine == null);

  /// The medicine goes out of "Takes now" first: when that fails, the alert stays open.
  Future<void> _close(NewReport r) async {
    final w = context.words, by = seatOf(RoleScope.of(context)).person, medicine = _medicine;
    final did = [
      for (final d in _did) w.patientsDid(d),
      ?medicine?.fullName,
      if (_line.trim().isNotEmpty) _line.trim(),
    ].join(', ');
    final done = await attempt(() async {
      if (medicine != null) await ref.read(filesProvider.notifier).stop(r.person, medicine.name);
      await ref.read(reportsProvider.notifier).answer(r.id, did, by: by);
    });
    if (!done || !mounted) return;
    context.toast(w.patientsClosed);
    context.start(EmdRoutes.of(context).home);
  }

  void _pick(String d) => setState(() {
    if (!_did.remove(d)) _did.add(d);
    if (!_did.contains(_stopped)) _medicine = null;
  });

  @override
  Widget build(BuildContext context) {
    final w = context.words, people = ref.watch(recordsProvider).value;
    return CarePage(
      w.patientsWhatDone,
      value: ref.watch(reportsProvider),
      retry: () => ref.invalidate(reportsProvider),
      note: _did.length == 1 && _did.contains(_nobody) ? w.patientsStays : null,
      panes: (context, all) {
        final r = all.where((r) => r.id == widget.id).firstOrNull;
        if (r == null || !r.urgent || !r.open) {
          return [
            Pane([EmdEmpty(w.patientsNothingNow, obj: Obj.tick, words: r?.did)]),
          ];
        }
        final taken = people?.where((p) => p.id == r.person).firstOrNull?.taken ?? const <Taken>[];
        return [
          Pane(
            [
              EmdRow(
                r.patient,
                lead: PatientFace(r.patient),
                sub: '${r.danger!.name} ${context.say.number(r.danger!.value, decimals: 1)}',
                subTone: Tone.bad,
              ),
              const Gap(),
              EmdPills(
                label: w.patientsWhatDone,
                options: [
                  for (final d in const ['sent', 'again', _stopped, 'talked', _nobody]) (d, w.patientsDid(d)),
                ],
                chosen: _did,
                onChanged: _pick,
              ),
              if (_did.contains(_stopped) && taken.isNotEmpty) ...[
                EmdSection(w.patientsWhichStopped),
                EmdSlab(
                  choice: true,
                  children: [
                    for (final (:medicine, from: _) in taken)
                      EmdRow(
                        medicine.fullName,
                        obj: medicine.obj,
                        sub: context.doseOf(medicine),
                        picked: _medicine == medicine,
                        onPressed: () => setState(() => _medicine = medicine),
                      ),
                  ],
                ),
              ],
              const Gap(),
              EmdField(
                w.patientsOneLine,
                hint: w.patientsWhatTold(context.firstNameOf(r.patient)),
                lines: 2,
                capitals: TextCapitalization.sentences,
                onChanged: (t) => _line = t,
              ),
            ],
            foot: [EmdButton(w.patientsCloseAlert, onPressed: busy || _open(taken) ? null : () => _close(r))],
          ),
        ];
      },
    );
  }
}
