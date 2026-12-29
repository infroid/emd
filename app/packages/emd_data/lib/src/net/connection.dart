import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import '../local/samples/dose_samples.dart' show samplesProvider;
import 'api.dart';
import 'kept.dart';

/// Whether the server can be reached, as the last calls showed. Nothing asks the phone for its bars: they say little about whether an
/// answer comes.
@immutable
class Connection {
  const Connection({this.offline = false, this.lastAnswer, this.copies = const {}});

  /// The last call did not leave the phone.
  final bool offline;

  /// When the server answered last. Null: never since this person signed in.
  final DateTime? lastAnswer;

  /// The questions that were answered with a saved copy, and not by the server since, with the time each copy is from.
  final Map<String, DateTime> copies;

  DateTime? get oldestCopy => copies.isEmpty ? null : copies.values.reduce((a, b) => a.isBefore(b) ? a : b);

  /// Something on the screens may be older than it could be.
  bool get mayBeOld => offline || copies.isNotEmpty;
}

final connectionProvider = NotifierProvider<ConnectionKeeper, Connection>(ConnectionKeeper.new);

class ConnectionKeeper extends Notifier<Connection> {
  @override
  Connection build() {
    // the pretend phone was used a while ago
    final before = usesMock && ref.read(samplesProvider) && ref.read(mockServerProvider).switches.usedBefore;
    return Connection(lastAnswer: before ? _now.subtract(KeptAnswers.lastUse) : null);
  }

  DateTime get _now => ref.read(clockProvider).now();

  void answered(String question) => state = Connection(lastAnswer: _now, copies: {...state.copies}..remove(question));

  void lost() => state = Connection(offline: true, lastAnswer: state.lastAnswer, copies: state.copies);

  void usedCopy(String question, DateTime from) => state = Connection(
    offline: state.offline,
    lastAnswer: state.lastAnswer,
    copies: {...state.copies, question: from},
  );

  /// Asks the server again for everything that is kept on the phone. What is on the screens stays until the answers are there.
  void tryAgain() {
    state = Connection(offline: state.offline, lastAnswer: state.lastAnswer);
    ref.invalidate(keptApiProvider);
  }
}
