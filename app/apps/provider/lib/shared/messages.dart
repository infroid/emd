import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// One line between the clinic and a patient.
@immutable
class ClinicLine {
  const ClinicLine(this.text, this.at, {this.mine = false, this.read = false});
  final String text;
  final DateTime at;

  /// Written by the clinic.
  final bool mine, read;
}

/// What the clinic and each patient wrote to each other, by patient. Whoever has the app reads it there.
final messagesProvider = AsyncNotifierProvider<MessagesKeeper, Map<String, List<ClinicLine>>>(MessagesKeeper.new);

class MessagesKeeper extends SampleDesk<Map<String, List<ClinicLine>>> {
  @override
  Map<String, List<ClinicLine>> filled() => {
    'sunita': [
      ClinicLine('I feel dizzy when I get up. Should I stop the new tablet?', DateTime.utc(2026, 6, 12, 5, 50)),
    ],
  };
  @override
  Map<String, List<ClinicLine>> empty() => const {};

  Future<void> write(String person, String text) => change(
    (all) => {
      ...all,
      person: [...?all[person], ClinicLine(text, ref.read(clockProvider).now(), mine: true)],
    },
  );
}

extension Waiting on Map<String, List<ClinicLine>> {
  /// The patients whose last line has no answer.
  Iterable<String> get unanswered => entries.where((e) => e.value.isNotEmpty && !e.value.last.mine).map((e) => e.key);
}
