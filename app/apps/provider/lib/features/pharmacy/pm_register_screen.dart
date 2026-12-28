import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'stock_controller.dart';

/// The register an inspector asks for. It writes itself at the counter, so this page only shows what has a gap.
class PmRegisterScreen extends ConsumerWidget {
  const PmRegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return CarePage(
      w.pharmacyRegister,
      root: true,
      value: ref.watch(registerProvider),
      retry: () => ref.invalidate(registerProvider),
      acts: [Act(w.print, EmdIcons.printer, () => context.toast(w.printing))],
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.pharmacyNoRegister, obj: Obj.records)]),
          ];
        }
        final gaps = all.where((l) => !l.whole).length;
        return [
          Pane([
            EmdRow(gaps == 0 ? w.pharmacyNoGaps : w.pharmacyGaps(gaps), obj: Obj.records, sub: w.pharmacyKept),
            const Gap(),
            EmdTable<H1Line>(
              rows: all,
              columns: [
                EmdCol(w.pharmacyNo, (l) => EmdCell('${l.no}', strong: true)),
                EmdCol(w.pharmacyDay, (l) => EmdCell(l.day)),
                EmdCol(w.pharmacyPatient, (l) => EmdCell(l.patient), flex: 2),
                EmdCol(w.pharmacyMedicine, (l) => EmdCell('${l.medicine}, ${l.count}'), flex: 3),
                EmdCol(w.pharmacyDoctor, (l) => EmdCell(l.doctor), flex: 2, from: 700),
                EmdCol(
                  w.pharmacyState,
                  (l) =>
                      EmdCell(l.whole ? w.pharmacyWhole : w.pharmacyNoAddress, tone: l.whole ? Tone.muted : Tone.warn),
                  flex: 2,
                ),
              ],
              row: (l) => EmdRow(
                l.medicine,
                lead: EmdAvatar('${l.no}'),
                sub: l.whole ? l.patient : w.pharmacyNoAddress,
                subTone: l.whole ? Tone.muted : Tone.warn,
                value: '${l.count}',
              ),
            ),
          ]),
        ];
      },
    );
  }
}
