import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/sample_desk.dart';

enum ScanState { waiting, inside, toReport, signed }

/// What was looked at. It decides the lines of the report. Which lines a report needs is for a clinician to confirm.
enum ScanKind {
  chest(['lungs', 'heart', 'bones']),
  belly(['liver', 'gallbladder', 'kidneys', 'spleen', 'bladder']),
  limb(['bone', 'joint', 'soft']),
  breast(['right', 'left', 'armpits']),

  /// Nothing here tells the sex of the baby.
  pregnancy(['heartbeat', 'growth', 'water', 'placenta']);

  const ScanKind(this.parts);
  final List<String> parts;
}

@immutable
class Scan {
  const Scan(
    this.id,
    this.name,
    this.age,
    this.what,
    this.kind,
    this.obj,
    this.at,
    this.state, {
    this.pictures = 0,
    this.seen = const {},
    this.report,
    this.told,
  });
  final String id, name, what;
  final int age, at;
  final Obj obj;
  final ScanKind kind;
  final ScanState state;

  /// How many the machine has sent.
  final int pictures;

  /// What was seen at each part. An empty line: as usual.
  final Map<String, String> seen;

  /// The finding in short.
  final String? report;

  /// The doctor who was called about something that could not wait.
  final String? told;

  Scan copyWith({ScanState? state, int? pictures, Map<String, String>? seen, String? report, String? told}) => Scan(
    id,
    name,
    age,
    what,
    kind,
    obj,
    at,
    state ?? this.state,
    pictures: pictures ?? this.pictures,
    seen: seen ?? this.seen,
    report: report ?? this.report,
    told: told ?? this.told,
  );
}

final scansProvider = AsyncNotifierProvider<ScansKeeper, List<Scan>>(ScansKeeper.new);

/// An ultrasound in pregnancy needs Form F first, and the sex of the baby is asked and shown nowhere. That is the law on prenatal
/// diagnostics (PCPNDT Act). For a lawyer to confirm: the fields, who signs, how long it is kept.
class ScansKeeper extends SampleDesk<List<Scan>> {
  @override
  List<Scan> filled() => const [
    Scan(
      's1',
      'Pooja Deshpande',
      28,
      'Ultrasound, week 20',
      ScanKind.pregnancy,
      Obj.scan,
      13 * 60 + 10,
      ScanState.waiting,
    ),
    Scan(
      's2',
      'Kavita Joshi',
      61,
      'Chest X-ray',
      ScanKind.chest,
      Obj.xray,
      12 * 60 + 40,
      ScanState.toReport,
      pictures: 2,
    ),
    Scan('s3', 'Mohan Kale', 57, 'Ultrasound, belly', ScanKind.belly, Obj.scan, 13 * 60 + 30, ScanState.waiting),
    Scan('s4', 'Farhan Qureshi', 28, 'X-ray, wrist', ScanKind.limb, Obj.bone, 12 * 60 + 55, ScanState.inside),
    Scan(
      's5',
      'Hema Dixit',
      49,
      'Mammogram',
      ScanKind.breast,
      Obj.scan,
      11 * 60 + 30,
      ScanState.signed,
      pictures: 4,
      seen: {'right': '', 'left': '', 'armpits': ''},
      report: 'No change since last year.',
    ),
  ];
  @override
  List<Scan> empty() => const [];

  Future<void> set(String id, ScanState state) => change(
    (all) => all.withOne(
      (s) => s.id == id,
      (s) => s.copyWith(state: state, pictures: state == ScanState.toReport && s.pictures == 0 ? 3 : null),
    ),
  );

  /// The report with the name of the doctor under it.
  Future<void> sign(String id, {required Map<String, String> seen, required String report, String? told}) => change(
    (all) => all.withOne(
      (s) => s.id == id,
      (s) => s.copyWith(state: ScanState.signed, seen: seen, report: report, told: told),
    ),
  );
}
