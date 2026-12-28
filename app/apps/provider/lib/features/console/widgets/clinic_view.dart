import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../console_controller.dart';

String clinicState(BuildContext context, Clinic c) =>
    c.days == null ? context.words.consoleClinicState(c.state.name) : context.words.consoleTrial(c.days!);

Tone clinicTone(Clinic c) => c.state == ClinicState.late ? Tone.bad : Tone.muted;

/// One clinic: how it stands, and what it asked us.
class ClinicView extends ConsumerWidget {
  const ClinicView(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, c = ref.watch(clinicsProvider).requireValue.where((c) => c.id == id).firstOrNull;
    if (c == null) return EmdEmpty(w.consoleNoClinics, obj: Obj.shop);
    final ticket = c.ticket;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: EmdObject(c.doctors > 1 ? Obj.hospital : Obj.stethoscope, size: 92)),
        const Gap(),
        Words.title(c.name, center: true),
        Words.small('${c.city}, ${clinicState(context, c)}', center: true, tone: clinicTone(c)),
        const Gap(),
        EmdFacts([
          ('${c.doctors}', w.consoleDoctorsWord),
          ('${c.visits}', w.consoleVisits),
          ('${c.setUp}/7', w.consoleSetUp),
        ]),
        if (c.setUp < 7) ...[const Gap(), EmdSteps(at: c.setUp, of: 7, label: '${c.setUp}/7 ${w.consoleSetUp}')],
        if (ticket != null) ...[
          EmdSection(w.consoleTicketNo(ticket.no)),
          EmdSlab(children: [EmdRow(ticket.words, obj: Obj.chat)]),
          const Gap(),
          EmdButton.secondary(
            w.consoleLook,
            icon: EmdIcons.eye,
            wide: true,
            onPressed: () => context.open('emGlass', {'id': c.id}),
          ),
        ],
        const Gap(),
        EmdButton(w.consoleWrite, wide: true, onPressed: () => context.toast(w.consoleWritten)),
      ],
    );
  }
}
