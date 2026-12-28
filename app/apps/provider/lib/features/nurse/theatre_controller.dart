import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

/// Where an operation stands.
enum TheatreStage { ward, theatre, recovery, back }

@immutable
class Operation {
  const Operation(this.bed, this.name, this.what, this.at, this.room, this.stage, {this.ready = const {}});
  final String bed, name, what;
  final int at, room;
  final TheatreStage stage;

  /// What the ward has ticked off before the patient leaves it.
  final Set<String> ready;
}

/// The three stops of the surgical checklist of the World Health Organization, shortened. A hospital sets its own lines. For a clinician to
/// confirm.
const theatreStops = {
  'sleep': ['person', 'consent', 'mark', 'allergy', 'airway'],
  'cut': ['names', 'side', 'antibiotic', 'scans', 'blood'],
  'out': ['count', 'label', 'machine', 'plan'],
};

/// What the ward checks before the porter comes.
const wardChecks = ['fasting', 'consent', 'band', 'rings', 'line'];

final theatreProvider = AsyncNotifierProvider<TheatreKeeper, List<Operation>>(TheatreKeeper.new);

class TheatreKeeper extends SampleDesk<List<Operation>> {
  @override
  List<Operation> filled() => const [
    Operation('322', 'Tarun Vaidya', 'Hernia', 12 * 60 + 15, 1, TheatreStage.theatre),
    Operation(
      '310',
      'Lata Mane',
      'Gall bladder, keyhole',
      14 * 60 + 30,
      1,
      TheatreStage.ward,
      ready: {'consent', 'band'},
    ),
    Operation('315', 'Vinod Hegde', 'Cataract, left eye', 16 * 60, 2, TheatreStage.ward),
    Operation('301', 'Deepa Sawant', 'Appendix', 9 * 60 + 30, 1, TheatreStage.back),
  ];
  @override
  List<Operation> empty() => const [];

  Future<void> tick(String bed, String check) => change(
    (all) => all.withOne(
      (o) => o.bed == bed,
      (o) => Operation(
        o.bed,
        o.name,
        o.what,
        o.at,
        o.room,
        o.stage,
        ready: o.ready.contains(check) ? ({...o.ready}..remove(check)) : {...o.ready, check},
      ),
    ),
  );

  Future<void> move(String bed, TheatreStage stage) => change(
    (all) =>
        all.withOne((o) => o.bed == bed, (o) => Operation(o.bed, o.name, o.what, o.at, o.room, stage, ready: o.ready)),
  );
}
