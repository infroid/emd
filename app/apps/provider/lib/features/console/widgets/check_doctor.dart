import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/busy.dart';
import '../console_controller.dart';

/// What the doctor typed beside what the register says. The two lines have to be read by a person, not by a machine.
class CheckDoctor extends ConsumerWidget {
  const CheckDoctor(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, d = ref.watch(checksProvider).requireValue.where((d) => d.id == id).firstOrNull;
    if (d == null) return EmdEmpty(w.consoleNoChecks, obj: Obj.tick);
    final fits = d.says == RegisterSays.same;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.idcard, size: 92)),
        const Gap(),
        Words.title(d.name, center: true),
        Words.small(d.council, center: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(d.name, sub: w.consoleTyped, value: d.number),
            EmdRow(
              d.found ?? w.consoleSays('missing'),
              sub: w.consoleRegister,
              value: d.found == null ? null : d.number,
            ),
          ],
        ),
        const Gap(),
        EmdStateLine(
          d.state == CheckState.open ? w.consoleSays(d.says.name) : w.consoleState(d.state.name),
          icon: fits || d.state != CheckState.open ? EmdIcons.check2 : EmdIcons.eye,
          tone: fits || d.state != CheckState.open ? Tone.act : Tone.warn,
        ),
        const Gap(),
        EmdButton.quiet(w.consoleOpenRegister, onPressed: () => context.toast(w.consoleOpensInBrowser)),
      ],
    );
  }
}

class CheckActs extends ConsumerStatefulWidget {
  const CheckActs(this.id, {super.key});
  final String id;

  @override
  ConsumerState<CheckActs> createState() => _CheckActsState();
}

class _CheckActsState extends ConsumerState<CheckActs> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, d = ref.watch(checksProvider).requireValue.where((d) => d.id == widget.id).firstOrNull;
    if (d == null || d.state != CheckState.open) return const SizedBox();
    void say(CheckState s) => attempt(() => ref.read(checksProvider.notifier).say(d.id, s));
    return switch (d.says) {
      RegisterSays.same => EmdButton(
        w.consoleAllow,
        wide: true,
        onPressed: busy ? null : () => say(CheckState.allowed),
      ),
      RegisterSays.initials => EmdButtons([
        EmdButton.secondary(w.consoleAllow, onPressed: busy ? null : () => say(CheckState.allowed)),
        EmdButton(w.consoleCall, onPressed: busy ? null : () => say(CheckState.called)),
      ]),
      RegisterSays.missing => EmdButton(
        w.consoleAskAgain,
        wide: true,
        onPressed: busy ? null : () => say(CheckState.asked),
      ),
    };
  }
}
