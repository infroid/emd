import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../location_controller.dart';
import '../sos_run.dart';
import 'request_words.dart';

/// What is known of this attempt, line by line.
class SosDetails extends ConsumerWidget {
  const SosDetails(this.now, {super.key});
  final SosNow now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, say = context.say, run = now.run, answer = now.answer, crew = now.crew;
    final sent = now.request?.includes;
    return EmdMore(
      w.emergencyDetails,
      children: [
        EmdFactLines([
          FactLine(w.emergencyAttempt, '${run.tries}, ${say.time(run.triedAt)}'),
          if (answer != null) FactLine(w.emergencyAnswered, say.time(answer.answeredAt)),
          if (answer?.caseNumber case final number?) FactLine(w.emergencyCase, number),
          if (crew != null)
            FactLine(
              w.emergencyCrew,
              [
                crew.unit,
                if (crew.level != null) w.emergencyLevel(crew.level!.name),
                w.emergencyConfirmedAt(say.time(crew.confirmedAt)),
              ].join(', '),
            ),
          FactLine(w.emergencyConnection, w.emergencyConnectionIs(_connection)),
          FactLine(w.emergencyLocation, _location(context, ref.watch(placeProvider))),
          if (answer != null)
            FactLine(w.emergencyTheyAccepted, context.itemsOf(answer.accepted))
          else if (sent != null)
            FactLine(now.phase.failed ? w.emergencyTriedToSend : w.emergencyGoesWithIt, context.itemsOf(sent)),
        ]),
      ],
    );
  }

  String get _connection => switch (now.phase) {
    SosPhase.offline => 'offline',
    SosPhase.unsure => 'dropped',
    _ => now.offline ? 'lost' : 'online',
  };

  String _location(BuildContext context, Place place) {
    final w = context.words, state = w.emergencyPlace(place.name);
    if (now.request != null && now.located) return now.phase.failed ? state : w.emergencySent;
    return place == Place.on ? state : w.emergencyPlaceNotSent(state);
  }
}
