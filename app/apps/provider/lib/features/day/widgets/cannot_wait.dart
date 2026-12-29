import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/calls.dart';
import '../../../shared/notices.dart';
import '../../../shared/reports.dart';
import '../../../shared/role.dart';

/// Calls of a nurse and dangerous results that nobody has answered. They stand above the queue. Without one there is nothing here.
class CannotWait extends ConsumerWidget {
  const CannotWait({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final open = [
      for (final r in ref.watch(reportsProvider).value ?? const <NewReport>[])
        if (r.urgent && r.open) r,
    ];
    final calls = (ref.watch(callsProvider).value ?? const <DoctorCall>[]).openFor(RoleScope.of(context));
    if (open.isEmpty && calls.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: EmdSpace.gap),
      child: EmdSlab(
        children: [
          for (final c in calls)
            EmdRow(
              c.patient,
              icon: EmdIcons.bell,
              sub: '${c.what}. ${c.where}',
              subTone: Tone.bad,
              onPressed: () => context.open('stCall', {'id': c.id}),
            ),
          for (final r in open)
            EmdRow(
              '${r.danger!.name} ${context.say.number(r.danger!.value, decimals: 1)}',
              icon: EmdIcons.exclamationOctagon,
              sub: context.words.dayLabCalled(r.patient, context.say.time(r.at)),
              subTone: Tone.bad,
              onPressed: () => context.open('dxDanger', {'id': r.id}),
            ),
        ],
      ),
    );
  }
}
