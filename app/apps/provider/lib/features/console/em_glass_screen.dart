import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'console_controller.dart';

/// To see one record of a clinic, for one ticket: a reason, the owner's yes, thirty minutes, and a line in the patient's log.
/// For a lawyer to confirm.
class EmGlassScreen extends ConsumerStatefulWidget {
  const EmGlassScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<EmGlassScreen> createState() => _EmGlassScreenState();
}

class _EmGlassScreenState extends ConsumerState<EmGlassScreen> with Busy {
  String? _why;

  Future<void> _go(GlassStep step) => attempt(() => ref.read(glassProvider.notifier).go(step));

  Future<void> _ask() async {
    final w = context.words;
    final why = await context.askOne(
      w.consoleWhy,
      const ['pdf', 'missing', 'wrong'],
      say: w.consoleReason,
      chosen: _why,
    );
    if (why != null) setState(() => _why = why);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.consoleOneRecord,
      value: ref.watch(glassProvider),
      retry: () => ref.invalidate(glassProvider),
      panes: (context, step) => [
        Pane(
          [
            Center(child: EmdObject(step == GlassStep.open ? Obj.unlock : Obj.lock, size: 92)),
            const Gap(),
            Words.title(w.consoleGlass(step.name), center: true),
            const Gap(),
            if (step == GlassStep.open) ...[
              // the timer is a sample: the server shuts it
              EmdBig('29:40', over: w.consoleShutsIn, center: true),
              const Gap(),
              const EmdSlab.pad(
                children: [
                  EmdFactLines([FactLine('Metformin 500 mg', '1-0-1'), FactLine('Telmisartan 40 mg', '1-0-0')]),
                ],
              ),
            ] else if (step != GlassStep.shut)
              EmdSlab(
                children: [
                  EmdRow(
                    w.consoleWhy,
                    sub: _why == null ? w.consoleChoose : w.consoleReason(_why!),
                    subTone: _why == null ? Tone.warn : Tone.muted,
                    onPressed: step == GlassStep.reason ? _ask : null,
                  ),
                  EmdRow(w.consoleOnlyOne, obj: Obj.capsule),
                  EmdRow(w.consoleHalfHour, obj: Obj.clock),
                  EmdRow(w.consoleInLog, obj: Obj.seen),
                ],
              ),
          ],
          foot: [
            switch (step) {
              GlassStep.reason => EmdButton(
                w.consoleAskOwner,
                onPressed: busy || _why == null ? null : () => _go(GlassStep.waiting),
              ),
              GlassStep.waiting => EmdButton.secondary(
                w.consolePretendYes,
                onPressed: busy ? null : () => _go(GlassStep.open),
              ),
              GlassStep.open => EmdButton(w.consoleShut, onPressed: busy ? null : () => _go(GlassStep.shut)),
              GlassStep.shut => EmdButton.secondary(w.back, onPressed: () => context.back<void>()),
            },
          ],
        ),
      ],
    );
  }
}
