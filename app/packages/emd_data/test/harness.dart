import 'dart:convert';
import 'dart:io';

import 'package:emd_data/emd_data.dart';
import 'package:emd_data/src/mock/mock_server.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

import '../../../tool/src/bundle.dart';
import '../../../tool/src/fits.dart';

final _samples = File('assets/mock.json').readAsStringSync();
final _api = jsonDecode(File('../../../contract/openapi.json').readAsStringSync()) as Map<String, Object?>;
final _calls = {for (final c in callsOf(_api)) c.id: c};

/// The whole data layer over the pretend server, signed in, with a stopped clock and no delay. Every answer is held against the contract.
class Harness {
  Harness({bool signedIn = true}) {
    server = MockServer(
      clock: clock,
      switches: MockSwitches(delay: Duration.zero),
      onAnswer: _check,
    )..loadFrom(_samples);
    app = ProviderContainer(
      retry: (_, _) => null,
      overrides: [clockProvider.overrideWithValue(clock), mockServerProvider.overrideWithValue(server)],
    );
    if (signedIn) app.read(sessionProvider.notifier).open('test');
    addTearDown(app.dispose);
  }

  final clock = StoppedClock();
  late final MockServer server;
  late final ProviderContainer app;

  T read<T>(ProviderListenable<T> what) => app.read(what);

  /// Loads it, or loads it again after a change.
  Future<T> load<T>(FutureProvider<T> what) {
    app.listen(what, (_, _) {});
    return app.read(what.future);
  }

  /// Every answer fits its schema, also after changes.
  static void _check(String operation, Object? answer) {
    final call = _calls[operation]!;
    if (call.schema == null) return expect(answer, isNull, reason: operation);
    expect(Fits(_api).check(jsonDecode(jsonEncode(answer)), call.schema!), isEmpty, reason: operation);
  }
}

/// It is refused with this code.
Matcher refused(String code, [Map<String, String>? fields]) => throwsA(
  isA<Refused>()
      .having((f) => f.code, 'code', code)
      .having((f) => f.fields, 'fields', fields == null ? anything : equals(fields)),
);

/// Every reading operation of the contract that needs no id, for the test that opens them all.
Iterable<Call> get plainReads => _calls.values.where((c) => c.method == 'GET' && !c.path.contains('{'));
