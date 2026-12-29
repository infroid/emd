import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'reports.dart';
import 'sample_desk.dart';

/// One line that a doctor or a nurse wrote about somebody in a bed.
@immutable
class WardNote {
  const WardNote(this.bed, this.text, this.by, this.at);
  final String bed, text, by;
  final DateTime at;
}

final wardNotesProvider = AsyncNotifierProvider<WardNotesKeeper, List<WardNote>>(WardNotesKeeper.new);

class WardNotesKeeper extends SampleDesk<List<WardNote>> {
  @override
  List<WardNote> filled() => [
    WardNote('307', 'Less cough. Still needs 2 litres of oxygen.', 'Dr. Meera Nair', DateTime.utc(2026, 6, 11, 4, 5)),
    WardNote('307', 'Slept badly. Ate half of the breakfast.', 'Rita Dsouza', DateTime.utc(2026, 6, 12, 1, 20)),
    WardNote('318', 'Walks to the door with a frame.', 'Reshma Pawar', DateTime.utc(2026, 6, 12, 4, 45)),
    WardNote('324', 'Wound is clean. No fever for two days.', 'Dr. Meera Nair', DateTime.utc(2026, 6, 11, 4, 30)),
  ];
  @override
  List<WardNote> empty() => const [];

  Future<void> add(String bed, String text, {required String by}) =>
      change((all) => [WardNote(bed, text, by, ref.read(clockProvider).now()), ...all]);
}

/// The results of a stay, the newest first.
typedef BedReport = ({String name, DateTime at, List<LabResult> results, String? words});

final bedReportsProvider = AsyncNotifierProvider<BedReportsKeeper, Map<String, List<BedReport>>>(BedReportsKeeper.new);

class BedReportsKeeper extends SampleDesk<Map<String, List<BedReport>>> {
  @override
  Map<String, List<BedReport>> filled() => {
    '307': [
      (
        name: 'Blood, infection',
        at: DateTime.utc(2026, 6, 12, 4, 10),
        results: const [
          LabResult('White cells', 14.2, '10⁹/L', 4, 11),
          LabResult('CRP', 96, 'mg/L', 0, 5),
          LabResult('Creatinine', 1.1, 'mg/dL', .6, 1.1),
        ],
        words: null,
      ),
      (
        name: 'Chest X-ray',
        at: DateTime.utc(2026, 6, 10, 6, 0),
        results: const [],
        words: 'Shadow in the lower right lung. Signed by Dr. Mahesh Kadam.',
      ),
    ],
    '324': [
      (
        name: 'Sugar',
        at: DateTime.utc(2026, 6, 12, 1, 30),
        results: const [LabResult('Fasting sugar', 148, 'mg/dL', 70, 100)],
        words: null,
      ),
    ],
  };
  @override
  Map<String, List<BedReport>> empty() => const {};
}

/// What went into the body or came out, in ml.
@immutable
class Fluid {
  const Fluid(this.bed, this.kind, this.ml, this.at);
  final String bed;
  final FluidKind kind;
  final int ml;
  final DateTime at;
}

enum FluidKind {
  drink,
  drip,
  urine,
  vomit,
  drain;

  bool get goesIn => this == drink || this == drip;
}

final fluidsProvider = AsyncNotifierProvider<FluidsKeeper, List<Fluid>>(FluidsKeeper.new);

class FluidsKeeper extends SampleDesk<List<Fluid>> {
  @override
  List<Fluid> filled() => [
    Fluid('306', FluidKind.drip, 500, DateTime.utc(2026, 6, 12, 3, 0)),
    Fluid('306', FluidKind.drink, 200, DateTime.utc(2026, 6, 12, 4, 15)),
    Fluid('306', FluidKind.vomit, 150, DateTime.utc(2026, 6, 12, 5, 0)),
    Fluid('306', FluidKind.urine, 300, DateTime.utc(2026, 6, 12, 5, 40)),
    Fluid('307', FluidKind.drip, 375, DateTime.utc(2026, 6, 12, 5, 0)),
    Fluid('307', FluidKind.drink, 250, DateTime.utc(2026, 6, 12, 3, 10)),
    Fluid('307', FluidKind.urine, 420, DateTime.utc(2026, 6, 12, 5, 20)),
  ];
  @override
  List<Fluid> empty() => const [];

  Future<void> add(String bed, FluidKind kind, int ml) =>
      change((all) => [...all, Fluid(bed, kind, ml, ref.read(clockProvider).now())]);
  Future<void> remove(Fluid f) => change(
    (all) => [
      for (final o in all)
        if (o != f) o,
    ],
  );
}

extension FluidSum on Iterable<Fluid> {
  int get taken => where((f) => f.kind.goesIn).fold(0, (sum, f) => sum + f.ml);
  int get lost => where((f) => !f.kind.goesIn).fold(0, (sum, f) => sum + f.ml);
}

/// What a nurse checks when somebody comes to a bed, and shorter in each shift. The questions are samples, for a clinician to confirm. No
/// score is made of them.
@immutable
class Assessment {
  const Assessment(this.at, this.by, {required this.pain, this.falls = const {}, this.sore = '', this.things = ''});
  final DateTime at;
  final String by;

  /// 0 to 10, as the patient says it.
  final int pain;

  /// Which of [fallQuestions] were answered with yes.
  final Set<String> falls;

  /// Where the skin is sore. Empty: nowhere.
  final String sore;

  /// What the patient has brought along.
  final String things;
}

const fallQuestions = ['fell', 'walks', 'confused'];

final assessmentsProvider = AsyncNotifierProvider<AssessmentsKeeper, Map<String, Assessment>>(AssessmentsKeeper.new);

class AssessmentsKeeper extends SampleDesk<Map<String, Assessment>> {
  @override
  Map<String, Assessment> filled() => {
    '307': Assessment(DateTime.utc(2026, 6, 12, 2, 10), 'Rita Dsouza', pain: 3, falls: const {'walks'}),
  };
  @override
  Map<String, Assessment> empty() => const {};

  Future<void> save(String bed, Assessment a) => change((all) => {...all, bed: a});
}
