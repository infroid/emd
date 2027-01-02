import 'package:emd_data/emd_data.dart';
import 'package:emd_data/mock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'preview/desk.dart';

/// Starts an app. With the mock it runs on the day of the samples, else on the real one.
///
/// A release with pretend data only starts as a preview: nobody may mistake a sample dose for their own. [found] is what the app read from
/// the phone before it starts.
Future<void> startEmd(Widget app, {List<Override> found = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kReleaseMode && usesMock && !isPreview) throw StateError('Pretend data only: build with EMD_API or EMD_PREVIEW');
  await initializeDateFormatting();
  runApp(AppMemory(found: found, child: app));
}

/// Holds everything the app knows. A failed call is shown to the person, it is never repeated behind their back.
///
/// When a session ends it forgets everything and the app starts again: the next person must not see a trace of the last one. Only the
/// settings of the phone and the pretend server stay.
class AppMemory extends StatefulWidget {
  const AppMemory({super.key, required this.child, this.server, this.found = const []});
  final Widget child;
  final List<Override> found;

  /// Another pretend server, for a test.
  final MockServer? server;

  @override
  State<AppMemory> createState() => _AppMemoryState();
}

class _AppMemoryState extends State<AppMemory> {
  late final _server = widget.server ?? MockServer(clock: DemoClock());
  var _sessions = 0;
  var _kept = const <Override>[];

  void _startAgain(ProviderContainer last) {
    // the backup is a yes of one person, so it does not hold for the next
    final settings = last.read(phoneSettingsProvider).copyWith(searches: const [], backup: false);
    final language = last.read(languageProvider), farewell = last.read(farewellProvider);
    setState(() {
      _sessions++;
      _kept = [
        phoneSettingsProvider.overrideWithBuild((_, _) => settings),
        languageProvider.overrideWithBuild((_, _) => language),
        farewellProvider.overrideWithBuild((_, _) => farewell ?? Farewell.sessionEnded),
      ];
    });
  }

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: ValueKey(_sessions),
    retry: (_, _) => null,
    overrides: [
      if (usesMock) ...[clockProvider.overrideWithValue(_server.clock), mockServerProvider.overrideWithValue(_server)],
      ...widget.found,
      ..._kept,
    ],
    child: _SessionEnd(onEnd: _startAgain, child: widget.child),
  );
}

class _SessionEnd extends ConsumerWidget {
  const _SessionEnd({required this.onEnd, required this.child});
  final ValueChanged<ProviderContainer> onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionProvider, (before, now) {
      if (before == null || now != null) return;
      final last = ProviderScope.containerOf(context, listen: false);
      WidgetsBinding.instance.addPostFrameCallback((_) => context.mounted ? onEnd(last) : null);
      WidgetsBinding.instance.scheduleFrame();
    });
    return child;
  }
}

/// What to say after a session has ended. A screen that signs out sets it first: [say] in the person's own words.
@immutable
class Farewell {
  const Farewell(String this.say);
  const Farewell._() : say = null;

  /// It ended by itself: the frame has the words.
  static const sessionEnded = Farewell._();
  final String? say;
}

/// Set it just before signing out, the app shows it once it has started again.
final farewellProvider = NotifierProvider<FarewellKeeper, Farewell?>(FarewellKeeper.new);

class FarewellKeeper extends Notifier<Farewell?> {
  @override
  Farewell? build() => null;
  void set(Farewell? farewell) => state = farewell;
}
