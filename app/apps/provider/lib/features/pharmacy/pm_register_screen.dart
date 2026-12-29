import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'register_controller.dart';
import 'widgets/register_sheet.dart';

/// The register an inspector asks for. It writes itself at the counter. A line with a gap opens, and the address is added.
class PmRegisterScreen extends ConsumerStatefulWidget {
  const PmRegisterScreen({super.key});

  @override
  ConsumerState<PmRegisterScreen> createState() => _PmRegisterScreenState();
}

class _PmRegisterScreenState extends ConsumerState<PmRegisterScreen> {
  H1Kind _kind = H1Kind.antibiotic;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    void open(H1Line l) => context.sheet<void>((_) => RegisterSheet(l));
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
        final shown = [
          for (final l in all)
            if (l.kind == _kind) l,
        ];
        return [
          Pane([
            EmdRow(
              gaps == 0 ? w.pharmacyNoGaps : w.pharmacyGaps(gaps),
              obj: Obj.records,
              sub: w.pharmacyKept,
              onPressed: gaps == 0 ? null : () => open(all.firstWhere((l) => !l.whole)),
            ),
            const Gap(),
            EmdSeg(
              label: w.pharmacyShow,
              options: [for (final k in H1Kind.values) (k, w.pharmacyH1Kind(k.name))],
              chosen: _kind,
              onChanged: (k) => setState(() => _kind = k),
            ),
            const Gap(),
            EmdTable<H1Line>(
              rows: shown,
              onOpen: open,
              columns: [
                EmdCol(w.pharmacyNo, (l) => EmdCell('${l.no}', strong: true), by: (l) => l.no),
                EmdCol(w.pharmacyDay, (l) => EmdCell(context.say.date(l.day)), by: (l) => l.day.iso),
                EmdCol(w.pharmacyPatient, (l) => EmdCell(l.patient), flex: 2, by: (l) => l.patient),
                EmdCol(w.pharmacyMedicine, (l) => EmdCell('${l.medicine}, ${l.count}'), flex: 3, by: (l) => l.medicine),
                EmdCol(w.pharmacyDoctor, (l) => EmdCell(l.doctor), flex: 2, from: 700, by: (l) => l.doctor),
                EmdCol(
                  w.pharmacyState,
                  (l) =>
                      EmdCell(l.whole ? w.pharmacyWhole : w.pharmacyNoAddress, tone: l.whole ? Tone.muted : Tone.warn),
                  flex: 2,
                ),
              ],
              row: (l) => EmdRow(
                // the strength is one tap away
                l.medicine.split(' ').first,
                lead: EmdAvatar('${l.no}'),
                sub: l.whole ? l.patient : w.pharmacyNoAddress,
                subTone: l.whole ? Tone.muted : Tone.warn,
                value: '${l.count}',
                opens: true,
                onPressed: () => open(l),
              ),
            ),
          ]),
        ];
      },
    );
  }
}
