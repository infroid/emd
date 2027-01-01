import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/patient_words.dart';
import '../../shared/sample_desk.dart';
import '../../shared/stays.dart';
import 'widgets/leave_lines.dart';

/// A stay that is over, with the paper that ended it. From now on it is only read.
@immutable
class EndedStay {
  const EndedStay(this.stay, this.kind, this.lines, {required this.by, required this.at});
  final Stay stay;
  final LeaveKind kind;

  /// What the paper says, line by line.
  final List<(Obj obj, String name, String text)> lines;
  final String by;
  final DateTime at;

  /// A bed has many stays, one after the other.
  String get id => '${stay.bed}-${at.millisecondsSinceEpoch}';
}

final endedStaysProvider = AsyncNotifierProvider<EndedKeeper, List<EndedStay>>(EndedKeeper.new);

class EndedKeeper extends SampleDesk<List<EndedStay>> {
  @override
  List<EndedStay> filled() => const [];
  @override
  List<EndedStay> empty() => const [];

  Future<void> add(EndedStay ended) => change((all) => [ended, ...all]);
}

/// The papers of those who left the round, all of them or those of one [bed]. Nothing else can be done for them here.
class EndedRows extends ConsumerWidget {
  const EndedRows({super.key, this.bed});
  final String? bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final all = [
      for (final e in ref.watch(endedStaysProvider).value ?? const <EndedStay>[])
        if (bed == null || e.stay.bed == bed) e,
    ];
    if (all.isEmpty) return bed == null ? const SizedBox() : EmdEmpty(w.patientsNotOnRound, obj: Obj.bed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection(w.patientsOffRound, first: bed != null),
        EmdSlab(
          children: [
            for (final e in all)
              EmdRow(
                '${e.stay.name}, ${e.stay.age}',
                lead: EmdAvatar(e.stay.bed),
                sub: w.patientsLeaveNews(e.kind.name),
                onPressed: () => context.open('dxDischarge', {'id': e.stay.bed, 'paper': e.id}),
              ),
          ],
        ),
      ],
    );
  }
}

/// A signed paper as it was signed.
class EndedPaper extends StatelessWidget {
  const EndedPaper(this.ended, {super.key});
  final EndedStay ended;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EmdStateLine(
        context.words.patientsSignedBy(shortName(ended.by), context.say.dayTime(ended.at)),
        icon: EmdIcons.pen,
        tone: Tone.muted,
      ),
      const Gap(),
      EmdSlab(
        children: [for (final (obj, name, text) in ended.lines) EmdRow(name, obj: obj, fact: text)],
      ),
    ],
  );
}
