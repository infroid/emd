import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../visit_controller.dart';
import 'check_sheet.dart';

/// What can be done about a visit right now: get into it, find the way, write to the doctor, or book the next one.
class VisitFoot extends ConsumerWidget {
  const VisitFoot(this.visit, {super.key});
  final Visit visit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, from = visit.joinFrom, until = visit.joinUntil;
    final act = _act(context, ref);
    return EmdFoot(
      note: from == null || until == null ? null : w.visitsOpenFrom(context.say.time(from), context.say.time(until)),
      children: [
        if (act == null)
          EmdButton(w.visitsMessageDoctor, onPressed: () => _write(context))
        else
          EmdButtons([
            act,
            EmdKey(
              EmdIcons.chatDots,
              label: w.visitsMessage(visit.doctor.name),
              onPressed: () => _write(context),
            ),
          ]),
      ],
    );
  }

  void _write(BuildContext context) => context.open('chat', {'id': visit.doctor.id});

  /// Null: there is only the message.
  Widget? _act(BuildContext context, WidgetRef ref) {
    final w = context.words, doctor = visit.doctor;
    if (!visit.coming) {
      return EmdButton(
        visit.status == VisitStatus.done ? w.visitsFollowUp : w.visitsBookAgain,
        onPressed: () => context.open('booking', {'id': doctor.id, 'kind': visit.kind.name}),
      );
    }
    return switch (visit.kind) {
      VisitKind.video => EmdButton(
        w.visitsJoin,
        kind: ref.watch(gateProvider(visit)) == Gate.open ? ButtonKind.primary : ButtonKind.secondary,
        onPressed: () => joinVisit(context, ref, visit),
      ),
      VisitKind.inPerson => EmdButton(
        w.visitsDirections,
        onPressed: () => ref
            .read(phoneToolsProvider)
            .showOnMap(
              doctor.hospital,
              latitude: visit.location?.latitude.toDouble(),
              longitude: visit.location?.longitude.toDouble(),
            ),
      ),
      VisitKind.voice || VisitKind.chat => null,
    };
  }
}
