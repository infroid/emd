import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'form_f_controller.dart';
import 'scan_controller.dart';

/// Who comes in next, and what has to be written first?
class LbScansScreen extends ConsumerStatefulWidget {
  const LbScansScreen({super.key});

  @override
  ConsumerState<LbScansScreen> createState() => _LbScansScreenState();
}

class _LbScansScreenState extends ConsumerState<LbScansScreen> with Busy {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.labScans,
      root: true,
      value: ref.watch(scansProvider),
      retry: () => ref.invalidate(scansProvider),
      panes: (context, all) {
        final forms = ref.watch(formsProvider).value ?? const <FormF>[];
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.labNoScans, obj: Obj.scan)]),
          ];
        }
        final now =
            all.where((s) => s.id == _picked).firstOrNull ??
            all.firstWhere((s) => s.state == ScanState.waiting, orElse: () => all.first);
        // no form, no scan: also while the register is still loading
        final form = forms.where((f) => f.scanId == now.id).firstOrNull;
        final locked = now.state == ScanState.waiting && now.kind == ScanKind.pregnancy && !(form?.whole ?? false);
        return [
          Pane([
            EmdSlab.pad(
              children: [
                Center(child: EmdObject(now.obj, size: 92)),
                const Gap(),
                Words.title('${now.name}, ${now.age}', center: true),
                Words(now.what, center: true),
                const Gap(),
                if (locked) ...[EmdStateLine(w.labFormFirst, icon: EmdIcons.lock, tone: Tone.warn), const Gap()],
                _act(context, now, form, locked: locked),
              ],
            ),
          ], flex: 3),
          Pane([
            EmdSection(w.labToday, first: context.wide),
            EmdSlab(
              children: [
                for (final s in all)
                  if (s != now)
                    EmdRow(
                      s.name,
                      obj: s.obj,
                      sub: w.labScanState(s.state.name),
                      subTone: s.state == ScanState.toReport ? Tone.act : Tone.muted,
                      when: context.say.clock(s.at),
                      onPressed: () => setState(() => _picked = s.id),
                    ),
              ],
            ),
          ], flex: 2),
        ];
      },
    );
  }

  Widget _act(BuildContext context, Scan s, FormF? form, {required bool locked}) {
    final w = context.words, keep = ref.read(scansProvider.notifier);
    void to(ScanState state) => attempt(() => keep.set(s.id, state));
    return switch (s.state) {
      ScanState.waiting when locked => EmdButton(
        w.labFillForm,
        wide: true,
        onPressed: form == null ? null : () => context.open('lbForm', {'no': '${form.no}'}),
      ),
      ScanState.waiting => EmdButton(w.labCallIn, wide: true, onPressed: busy ? null : () => to(ScanState.inside)),
      ScanState.inside => EmdButton(w.labScanDone, wide: true, onPressed: busy ? null : () => to(ScanState.toReport)),
      _ => EmdButton(
        s.state == ScanState.signed ? w.labSeeReport : w.labWriteReport,
        wide: true,
        onPressed: () => context.open('lbScanReport', {'id': s.id}),
      ),
    };
  }
}
