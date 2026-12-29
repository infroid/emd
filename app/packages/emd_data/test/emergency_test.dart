import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _travel = Duration(milliseconds: 1600);

EmergencyLocation _at([num north = 12.97]) => EmergencyLocation(
  point: GeoPoint(latitude: north, longitude: 77.59),
  takenAt: StoppedClock().now(),
);

/// In here a timer takes a hundredth of its time.
Future<void> _fast(Future<void> Function() body) => runZoned(
  body,
  zoneSpecification: ZoneSpecification(
    createTimer: (_, parent, zone, after, then) => parent.createTimer(zone, after ~/ 100, then),
  ),
);

void main() {
  late Harness h;
  late EmergencyRepository repo;
  setUp(() {
    h = Harness();
    repo = h.read(emergencyRepository);
  });

  Future<List<EmergencyRequest>> all() async => (await h.app.refresh(emergencyRequestsProvider.future)).items;
  Future<EmergencyRequest> open(String id) {
    h.app.invalidate(emergencyRequestProvider(id));
    return h.load(emergencyRequestProvider(id));
  }

  /// An SOS that has arrived, or not, as [outcome] of `MockSwitches.sos` says.
  Future<EmergencyRequest> sent(String outcome, {EmergencyLocation? location}) async {
    h.server.switches.sos = outcome;
    final sos = await repo.sendSos(key: 'sos $outcome', location: location);
    h.clock.skip(_travel);
    return open(sos.id);
  }

  group('an SOS', () {
    test('goes to the top of the list, on its way, once per key', () async {
      final first = await repo.sendSos(key: 'k', location: _at()), again = await repo.sendSos(key: 'k');
      expect(again.id, first.id);
      expect(first.state, EmergencyRequestState.sending);
      expect(first.attempt!.deliveredAt, isNull);
      expect(first.includes, [EmergencyItem.location, EmergencyItem.medicalId, EmergencyItem.contactList]);
      expect(first.contacts.map((p) => p.contactId), ['aanya', 'raj', 'amita']);
      expect((await all()).map((r) => r.id), [first.id, 'inc2', 'inc3', 'inc1']);
    });

    test('is answered, and the service names only what it got', () async {
      final sos = await sent('answered');
      expect(sos.state, EmergencyRequestState.answered);
      expect(sos.attempt!.deliveredAt, sos.answer!.answeredAt);
      expect(sos.answer!.accepted, [EmergencyItem.medicalId, EmergencyItem.contactList]);
      expect(sos.answer!.crew, isNull);
      expect(sos.timeline.map((e) => e.event), [
        EmergencyEvent.started,
        EmergencyEvent.delivered,
        EmergencyEvent.answered,
      ]);
    });

    test('is answered with a crew, or waits, as the tester picks', () async {
      final crew = await sent('crew'), waiting = await sent('waiting');
      expect(crew.answer!.crew!.unit, crew.timeline.last.name);
      expect(waiting.state, EmergencyRequestState.waiting);
      expect(waiting.attempt!.deliveredAt, isNotNull);
      expect(waiting.answer, isNull);
    });

    test('is never refused because of a position that makes no sense', () async {
      final sos = await repo.sendSos(key: 'k', location: _at(123));
      expect(sos.includes, isNot(contains(EmergencyItem.location)));
    });

    test('of a brand new account goes out without contacts', () async {
      h.server.switches.empty = true;
      final sos = await repo.sendSos(key: 'k');
      expect(sos.contacts, isEmpty);
      expect(sos.includes, [EmergencyItem.medicalId]);
      await expectLater(repo.turnOnAccess(EmergencyAccessLength.oneDay), refused('abha_not_linked'));
    });

    test('that was not sent starts again under the same id', () async {
      final failed = await sent('notSent', location: _at());
      expect(failed.state, EmergencyRequestState.notSent);
      expect(failed.attempt!.deliveredAt, isNull);
      expect(failed.contacts.map((p) => p.state), everyElement(ContactNoticeState.failed));

      h.server.switches.sos = 'answered';
      final again = await repo.retry(failed.id, key: 'k2', location: _at());
      expect(again.state, EmergencyRequestState.sending);
      expect(again.attempt!.number, 2);
      expect(again.startedAt, failed.startedAt);
      expect(again.contacts.map((p) => p.state), everyElement(ContactNoticeState.unconfirmed));
      expect(again.timeline.last.event, EmergencyEvent.triedAgain);
      h.clock.skip(_travel);
      expect((await open(failed.id)).state, EmergencyRequestState.answered);
    });

    test('is only tried again when it was not sent and is not over', () async {
      final sos = await sent('waiting');
      await expectLater(repo.retry(sos.id, key: 'a'), refused('already_sent'));
      await repo.cancel(sos.id);
      await expectLater(repo.retry(sos.id, key: 'b'), refused('request_closed'));
      await expectLater(repo.retry('inc1', key: 'c'), refused('request_closed'));
      await expectLater(repo.retry('inc2', key: 'd'), refused('not_found'));
    });

    test('keeps its answer when it is cancelled, and cancelling twice changes nothing', () async {
      final sos = await sent('answered'), first = await repo.cancel(sos.id);
      expect(first.state, EmergencyRequestState.cancelled);
      expect(first.answer!.service, sos.answer!.service);
      h.clock.skip(const Duration(minutes: 1));
      expect((await repo.cancel(sos.id)).toJson(), first.toJson());
      await expectLater(repo.cancel('inc1'), refused('request_closed'));
      await expectLater(repo.cancel('inc3'), refused('not_found'));
    });

    test('cancelled on its way never arrives', () async {
      final sos = await repo.sendSos(key: 'k');
      await repo.cancel(sos.id);
      h.clock.skip(_travel);
      final now = await open(sos.id);
      expect(now.state, EmergencyRequestState.cancelled);
      expect(now.attempt!.deliveredAt, isNull);
    });
  });

  test('a position can be added later, while the request is open', () async {
    final sos = await sent('waiting');
    await expectLater(repo.updateLocation(sos.id, _at(-91)), refused('invalid_location'));
    await repo.updateLocation(sos.id, _at());
    expect((await h.load(emergencyRequestProvider(sos.id))).includes.first, EmergencyItem.location);
    expect((await repo.updateLocation(sos.id, _at())).includes, hasLength(3));
    await expectLater(repo.updateLocation('inc1', _at()), refused('request_closed'));
    await expectLater(repo.updateLocation('nope', _at()), refused('not_found'));
  });

  test('a test alert tells nobody and is over at once', () async {
    final run = await repo.runTest();
    expect((run.kind, run.state), (EmergencyRequestKind.test, EmergencyRequestState.ended));
    expect([...run.contacts, ...run.includes], isEmpty);
    expect((await all()).first.id, run.id);
    expect((await h.read(activityProvider.future)).items.first.about?.id, run.id);
  });

  group('a shared position', () {
    Future<EmergencyRequest> share({List<String> with_ = const ['aanya'], EmergencyLocation? from, int minutes = 60}) =>
        repo.shareLocation(
          contactIds: with_,
          location: from ?? _at(),
          endsAt: h.clock.now().add(Duration(minutes: minutes)),
          key: newKey(),
        );

    test('ends by itself at the end that was set', () async {
      final shared = await share();
      expect(shared.state, EmergencyRequestState.sharing);
      expect(shared.contacts.single.name, 'Aanya Patel');
      h.clock.skip(const Duration(hours: 2));
      final over = await open(shared.id);
      expect(over.state, EmergencyRequestState.ended);
      expect(over.endsAt, shared.endsAt);
      expect(over.timeline.last.event, EmergencyEvent.sharingExpired);
      expect(over.timeline.last.at, shared.endsAt);
    });

    test('ends now when the person says so, once', () async {
      final shared = await share();
      h.clock.skip(const Duration(minutes: 5));
      final over = await repo.endShare(shared.id);
      expect(over.endsAt, h.clock.now());
      h.clock.skip(const Duration(hours: 2));
      expect((await repo.endShare(shared.id)).toJson(), over.toJson());
      await expectLater(repo.endShare('inc1'), refused('not_found'));
    });

    test('needs a contact, an end that is still to come, and a position', () async {
      await expectLater(share(with_: ['aanya', 'nobody']), refused('contact_not_found'));
      await expectLater(share(with_: []), refused('contact_not_found'));
      await expectLater(share(minutes: 0), refused('end_not_in_future'));
      await expectLater(share(from: _at(91)), refused('invalid_location'));
      expect(await all(), hasLength(3));
    });
  });

  group('emergency access', () {
    test('is off until it is turned on, and then goes with an SOS', () async {
      expect((await h.load(emergencyAccessProvider)).enabled, isFalse);
      await repo.turnOnAccess(EmergencyAccessLength.sevenDays);
      expect((await repo.sendSos(key: 'k')).includes, contains(EmergencyItem.abhaFacts));
      await repo.turnOffAccess();
      final off = await repo.turnOffAccess();
      expect((off.enabled, off.lasts), (false, EmergencyAccessLength.sevenDays));
      expect(off.log.map((l) => l.change), [EmergencyAccessChangeKind.turnedOff, EmergencyAccessChangeKind.turnedOn]);
    });

    test('turns itself off at the date, but not at one that was changed since', () async {
      final now = h.clock.now(), soon = now.add(const Duration(days: 1)), later = now.add(const Duration(days: 9));
      await repo.turnOnAccess(EmergencyAccessLength.untilDate, until: soon);
      expect((await repo.turnOnAccess(EmergencyAccessLength.untilDate, until: later)).until, later);
      h.clock.skip(const Duration(days: 2));
      expect((await h.load(emergencyAccessProvider)).enabled, isTrue);
      h.clock.skip(const Duration(days: 8));
      h.app.invalidate(emergencyAccessProvider);
      final off = await h.load(emergencyAccessProvider);
      expect((off.enabled, off.until), (false, null));
      expect((off.log.first.change, off.log.first.at), (EmergencyAccessChangeKind.expired, later));
    });

    test('needs a date that is still to come, and an ABHA. A refusal changes nothing', () async {
      const untilDate = EmergencyAccessLength.untilDate;
      final on = await repo.turnOnAccess(untilDate, until: h.clock.now().add(const Duration(days: 1)));
      await expectLater(repo.turnOnAccess(untilDate), refused('until_missing'));
      await expectLater(repo.turnOnAccess(untilDate, until: h.clock.now()), refused('until_not_in_future'));
      expect((await h.load(emergencyAccessProvider)).toJson(), on.toJson());
      h.server.live<Map<String, dynamic>>('getAbha').remove('account');
      await expectLater(repo.turnOnAccess(EmergencyAccessLength.oneDay), refused('abha_not_linked'));
    });
  });

  test('a nominee sees what they approved, and nothing else', () async {
    expect((await h.load(emergencyAuthorisationProvider('auth1'))).openedCount, 3);
    await expectLater(h.load(emergencyAuthorisationProvider('auth2')), refused('not_found'));
  });

  test(
    'an open SOS is followed until it is over, also after a lost connection',
    () => _fast(() async {
      h.server.switches.sos = 'waiting';
      final sos = await repo.sendSos(key: 'k');
      final seen = h.app.listen(emergencyRequestProvider(sos.id), (_, _) {});
      Future<void> until(EmergencyRequestState state, {bool lost = false}) async {
        while (seen.read().value?.state != state || (seen.read().error is Offline) != lost) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }

      await until(EmergencyRequestState.sending);
      h.server.switches.offline = true;
      await until(EmergencyRequestState.sending, lost: true);
      h.server.switches.offline = false;
      h.clock.skip(_travel);
      await until(EmergencyRequestState.waiting);
      await repo.cancel(sos.id);
      await until(EmergencyRequestState.cancelled);
    }),
  );
}
