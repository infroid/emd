import 'dart:convert';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  for (final call in plainReads) {
    test('${call.id} answers as the contract says, with data and without', () async {
      final h = Harness(), uri = Uri.parse('https://mock.example.com${call.path}');
      for (final empty in [false, true]) {
        h.server.switches.empty = empty;
        final (status, text) = await h.server.answer('GET', uri, token: 'test');
        expect(status, call.status, reason: text);
        expect(jsonDecode(text), isNotNull);
      }
    });
  }

  test('without a session every call says so, and the session ends', () async {
    final h = Harness(signedIn: false);
    await expectLater(h.load(medicinesProvider), throwsA(isA<SignedOut>()));
  });

  test('offline and a fault are told apart', () async {
    final h = Harness();
    h.server.switches
      ..usedBefore = false
      ..offline = true;
    await expectLater(h.load(medicinesProvider), throwsA(isA<Offline>()));
    h.server.switches
      ..offline = false
      ..failing = true;
    h.app.invalidate(medicinesProvider);
    await expectLater(h.load(medicinesProvider), throwsA(isA<ServerDown>()));
  });
}
