import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'setup_controller.dart';

/// From nothing to the first patient on the same day. Only the first four steps are needed, the rest can wait.
class SuHomeScreen extends ConsumerWidget {
  const SuHomeScreen({super.key});

  static const _pictures = {
    SetupStep.you: Obj.idcard,
    SetupStep.clinic: Obj.hospital,
    SetupStep.hours: Obj.clock,
    SetupStep.fee: Obj.cash,
    SetupStep.poster: Obj.poster,
    SetupStep.helper: Obj.people,
    SetupStep.patients: Obj.records,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, loaded = ref.watch(setupProvider(Firm.own)), now = loaded.value;
    final next = now?.nextStep, open = now?.canOpen ?? false;
    return EmdPage(
      head: EmdHead(now == null || now.name.isEmpty ? w.setupTitle : now.name, leading: const BackKey()),
      foot: now == null
          ? null
          : EmdFoot(
              children: [
                if (open)
                  EmdButton(w.setupOpen, onPressed: () => _open(context, ref))
                else
                  EmdButton(
                    now.done.isEmpty ? w.setupStart : w.setupNext(w.setupStep(next!.name)),
                    onPressed: () => context.open(next!.page),
                  ),
              ],
            ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setupProvider(Firm.own)),
          rows: 7,
          builder: (context, now) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EmdSteps(
                at: now.done.length,
                of: SetupStep.values.length,
                label: w.setupDone(now.done.length, SetupStep.values.length),
              ),
              const Gap(),
              Words.title(open ? w.setupReady : w.setupFirstDay, center: true),
              if (now.done.contains(SetupStep.you)) ...[const Gap.slab(), const _CheckLine()],
              const Gap.slab(),
              EmdSlab(children: [for (final s in SetupStep.values) _row(context, s, now)]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, SetupStep s, ClinicSetup now) {
    final w = context.words, done = now.done.contains(s);
    return EmdRow(
      w.setupStep(s.name),
      obj: _pictures[s],
      sub: done
          ? w.done
          : s.needed
          ? w.setupMinutes(s.minutes)
          : w.setupLater,
      end: done ? const EmdTick(on: true) : null,
      onPressed: () => context.open(s.page),
    );
  }

  void _open(BuildContext context, WidgetRef ref) {
    // the pretend server has one clinic with patients, and this one becomes it
    final owner = RoleScope.buildOf(context) == StaffApp.owner;
    if (usesMock) ref.read(roleProvider.notifier).go(owner ? StaffRole.owner : StaffRole.doctor);
  }
}

/// Signing waits for a person at EMD who looks the doctor up in the register. Everything else works from the first minute.
class _CheckLine extends StatelessWidget {
  const _CheckLine();

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      EmdRow(
        context.words.setupChecking,
        obj: Obj.shield,
        sub: context.words.setupCheckingWhat,
        subTone: Tone.warn,
        onPressed: () => context.open('suCheck'),
      ),
    ],
  );
}
