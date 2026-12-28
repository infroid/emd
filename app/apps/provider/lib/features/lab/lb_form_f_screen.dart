import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'scan_controller.dart';

/// The register of ultrasounds in pregnancy: is every form whole before the monthly report goes out?
class LbFormFScreen extends ConsumerStatefulWidget {
  const LbFormFScreen({super.key});

  @override
  ConsumerState<LbFormFScreen> createState() => _LbFormFScreenState();
}

class _LbFormFScreenState extends ConsumerState<LbFormFScreen> with Busy {
  Future<void> _complete(FormLine f) async {
    final w = context.words;
    if (!await context.sure(w.labFormGapSure(f.name), sub: w.labFormGapWhat, action: w.labFormSigned)) return;
    if (await attempt(() => ref.read(formsProvider.notifier).complete(f.no)) && mounted) context.toast(w.labFormSaved);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labRegister,
      root: true,
      value: ref.watch(formsProvider),
      retry: () => ref.invalidate(formsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.labNoForms, obj: Obj.records)]),
          ];
        }
        final gaps = all.where((f) => !f.whole).length;
        return [
          Pane(
            [
              EmdMoment(
                gaps == 0 ? w.labFormsWhole : w.labFormGaps(gaps),
                obj: Obj.records,
                words: w.labReportDue,
                small: true,
              ),
            ],
            width: 340,
            foot: [
              EmdButton(w.labMakeReport, wide: true, onPressed: gaps > 0 ? null : () => context.toast(w.printing)),
            ],
          ),
          Pane([
            EmdTable<FormLine>(
              rows: all,
              columns: [
                EmdCol(w.labNo, (f) => EmdCell('${f.no}', strong: true)),
                EmdCol(w.labPatient, (f) => EmdCell(f.name), flex: 3),
                EmdCol(w.labDay, (f) => EmdCell(f.day)),
                EmdCol(w.labWeek, (f) => EmdCell(f.week)),
                EmdCol(
                  w.labFormShort,
                  (f) => f.whole
                      ? EmdCell(w.labWhole, tone: Tone.muted)
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: EmdButton.quiet(
                            w.labSignMissing,
                            small: true,
                            onPressed: busy ? null : () => _complete(f),
                          ),
                        ),
                  flex: 3,
                ),
              ],
              row: (f) => EmdRow(
                f.name,
                lead: EmdAvatar('${f.no}'),
                sub: f.whole ? f.day : w.labSignMissing,
                subTone: f.whole ? Tone.muted : Tone.warn,
                onPressed: f.whole || busy ? null : () => _complete(f),
              ),
            ),
          ]),
        ];
      },
    );
  }
}
