import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'form_f_controller.dart';

/// The register of ultrasounds in pregnancy: is every form whole before the monthly report goes out?
class LbFormFScreen extends ConsumerWidget {
  const LbFormFScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    void open(FormF f) => context.open('lbForm', {'no': '${f.no}'});
    String gap(FormF f) => f.waitsForDoctor ? w.labSignMissing : w.labGapsIn(f.gaps.length);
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
            EmdTable<FormF>(
              rows: all,
              onOpen: open,
              columns: [
                EmdCol(w.labNo, (f) => EmdCell('${f.no}', strong: true), by: (f) => f.no),
                EmdCol(w.labPatient, (f) => EmdCell(f.name), flex: 3, by: (f) => f.name),
                EmdCol(w.labDay, (f) => EmdCell(context.say.date(f.day)), by: (f) => f.day.iso),
                EmdCol(w.labWeek, (f) => EmdCell('${f.week}'), by: (f) => f.week),
                EmdCol(
                  w.labFormShort,
                  (f) => f.whole ? EmdCell(w.labWhole, tone: Tone.muted) : EmdCell(gap(f), tone: Tone.warn),
                  flex: 3,
                ),
              ],
              row: (f) => EmdRow(
                f.name,
                lead: EmdAvatar('${f.no}'),
                sub: f.whole ? context.say.date(f.day) : gap(f),
                subTone: f.whole ? Tone.muted : Tone.warn,
                onPressed: () => open(f),
              ),
            ),
          ]),
        ];
      },
    );
  }
}
