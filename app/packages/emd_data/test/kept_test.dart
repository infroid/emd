import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  late Harness h;
  setUp(() => h = Harness());
  Connection connection() => h.read(connectionProvider);

  test('without a connection the last answer is shown, with its age, until there is a new one', () async {
    final before = await h.load(medicinesProvider), at = h.clock.now();
    h.clock.skip(const Duration(hours: 3));
    h.server.switches.offline = true;
    h.app.invalidate(medicinesProvider);
    expect(await h.load(medicinesProvider), hasLength(before.length));
    expect((connection().offline, connection().lastAnswer, connection().oldestCopy), (true, at, at));

    h.server.switches.offline = false;
    h.read(connectionProvider.notifier).tryAgain();
    await h.load(medicinesProvider);
    expect((connection().mayBeOld, connection().lastAnswer), (false, h.clock.now()));
  });

  test('a fault of the server leaves the copy too, and does not say the phone is offline', () async {
    h.server.switches.failingCalls.add('getMedicalId');
    expect((await h.load(medicalIdProvider)).bloodGroup, isNotNull);
    expect((connection().offline, connection().mayBeOld), (false, true));
  });

  test('what has to be true at this moment is never a copy', () async {
    await h.load(consentRequestsProvider);
    h.server.switches.offline = true;
    h.app.invalidate(consentRequestsProvider);
    await expectLater(h.load(consentRequestsProvider), throwsA(isA<Offline>()));
  });

  test('switched off, and after signing out, nothing is kept', () async {
    await h.load(personProvider);
    h.server.switches.usedBefore = false;
    h.read(phoneSettingsProvider.notifier).setKeepsCopies(false);
    h.server.switches.offline = true;
    h.app.invalidate(personProvider);
    await expectLater(h.load(personProvider), throwsA(isA<Offline>()));

    h.server.switches.offline = false;
    h.read(phoneSettingsProvider.notifier).setKeepsCopies(true);
    h.app.invalidate(personProvider);
    await h.load(personProvider);
    await h.read(personRepository).signOut();
    h.server.switches.offline = true;
    await expectLater(h.load(personProvider), throwsA(isA<Offline>()));
  });

  test('a refusal is an answer, and leaves no copy', () async {
    await expectLater(h.load(recordProvider('nope')), refused('not_found'));
    h.server.switches.offline = true;
    h.app.invalidate(recordProvider('nope'));
    await expectLater(h.load(recordProvider('nope')), throwsA(isA<Offline>()));
  });
}
