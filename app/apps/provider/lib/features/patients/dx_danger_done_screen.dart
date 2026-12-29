import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/reports.dart';
import 'records_controller.dart';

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
  String? _medicine;
  bool get _open => _did.isEmpty || (_did.length == 1 && _did.contains(_nobody));

  Future<void> _close(NewReport r) async {
    final w = context.words;
    final did = [for (final d in _did) w.patientsDid(d), ?_medicine, if (_line.trim().isNotEmpty) _line.trim()];
    if (!await attempt(() => ref.read(reportsProvider.notifier).answer(r.id, did.join(', '))) || !mounted) return;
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
        final taken = people?.where((p) => p.id == r.person).firstOrNull?.medicines ?? const [];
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
                    for (final (name, how) in taken)
                      EmdRow(
                        name,
                        obj: Obj.tablet,
                        sub: how,
                        picked: _medicine == name,
                        onPressed: () => setState(() => _medicine = name),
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
            foot: [EmdButton(w.patientsCloseAlert, onPressed: busy || _open ? null : () => _close(r))],
          ),
        ];
      },
    );
  }
}
