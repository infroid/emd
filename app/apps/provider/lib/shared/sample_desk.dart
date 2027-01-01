import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A part of the work that has no call in `contract/` yet: the ward, the lab, the store. It holds samples, and obeys the switches of the
/// pretend server, so that its pages load, fail and stand empty like the real ones. `app/OPEN.md` lists what has to come from the server.
///
/// With a real server it answers with a fault. Nobody may take a made-up patient for a real one.
abstract class SampleDesk<T> extends AsyncNotifier<T> {
  T filled();

  /// What a new clinic sees.
  T empty();

  @override
  Future<T> build() async {
    final s = await _ask();
    return s.empty ? empty() : filled();
  }

  /// Does something and shows the result. Throws a [Failure] and changes nothing when the server cannot be reached.
  Future<void> change(T Function(T now) next) async {
    await _ask();
    state = AsyncData(next(state.requireValue));
  }

  Future<MockSwitches> _ask() => askPretend(ref, '$runtimeType');
}

/// One question to the pretend server about something that has no call in `contract/` yet. It takes its time, and fails when a switch says so.
Future<MockSwitches> askPretend(Ref ref, String what) async {
  if (!usesMock) throw const ServerDown();
  final s = ref.read(mockServerProvider).switches;
  await Future<void>.delayed(s.delay);
  // the line on top of every page says that there is no internet
  final connection = ref.mounted ? ref.read(connectionProvider.notifier) : null;
  if (s.offline) {
    connection?.lost();
    throw const Offline();
  }
  connection?.answered(what);
  if (s.failing) throw const ServerDown();
  return s;
}

extension ChangeOne<E> on List<E> {
  /// The list with one of its lines changed.
  List<E> withOne(bool Function(E line) isIt, E Function(E line) change) => [
    for (final e in this) isIt(e) ? change(e) : e,
  ];
}
