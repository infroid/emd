import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _number = '91-4271-8850-3369', _code = '123456';
const _counterCode = 'https://phr.example.com/share-profile?hip-id=lakeside&counter-id=07';

void main() {
  late Harness h;
  late AbhaRepository abha;
  late ConsentsRepository consents;

  void use(Harness harness) {
    h = harness;
    abha = h.read(abhaRepository);
    consents = h.read(consentsRepository);
  }

  setUp(() => use(Harness()));

  Future<AbhaCheck> start(AbhaCheckGoal goal, AbhaCheckMethod method, String id) =>
      abha.startCheck(goal, method, id, consented: true);

  /// The whole way through a code: ask for it, enter it.
  Future<AbhaCheck> prove(AbhaCheckGoal goal, AbhaCheckMethod method, String id) async =>
      abha.verifyCode((await start(goal, method, id)).id, _code);

  Future<List<EndedConsent>> receipts() async {
    h.app.listen(endedConsentsProvider, (_, _) {});
    return (await h.read(endedConsentsProvider.future)).items;
  }

  Future<AbhaCheck> deleteAbha() => prove(AbhaCheckGoal.delete, AbhaCheckMethod.abhaNumber, _number);

  Future<AbhaAccount> createWith(AbhaCheckMethod method, String id) async {
    await deleteAbha();
    final check = await prove(AbhaCheckGoal.create, method, id);
    return abha.create(checkId: check.id, address: 'aarav.new@abdm');
  }

  group('the one-time code', () {
    test('nothing is sent without the tick, or to a number of the wrong form', () async {
      await expectLater(
        abha.startCheck(AbhaCheckGoal.link, AbhaCheckMethod.abhaNumber, _number, consented: false),
        refused('consent_missing'),
      );
      await expectLater(start(AbhaCheckGoal.create, AbhaCheckMethod.aadhaar, '1234'), refused('id_invalid'));
      await expectLater(start(AbhaCheckGoal.create, AbhaCheckMethod.abhaNumber, _number), refused('id_invalid'));
    });

    test('three wrong codes lock it, a new one opens it again', () async {
      final check = await start(AbhaCheckGoal.changeMobile, AbhaCheckMethod.mobile, '00000 00011');
      expect((check.mobileEnding, check.triesLeft), ('0011', 3));
      await expectLater(abha.verifyCode(check.id, '000000'), refused('wrong_code'));
      await expectLater(abha.verifyCode(check.id, '000000'), refused('wrong_code'));
      await expectLater(abha.verifyCode(check.id, '000000'), refused('code_locked'));
      await expectLater(abha.verifyCode(check.id, _code), refused('code_locked'));
      h.clock.skip(const Duration(seconds: 30));
      expect((await abha.resendCode(check.id)).triesLeft, 3);
      final done = await abha.verifyCode(check.id, _code), again = await abha.verifyCode(check.id, _code);
      expect((done.account?.mobile, again.account?.mobile), ('+910000000011', '+910000000011'));
      expect((await h.load(abhaProvider)).account?.qrContent, contains('0000000011'));
    });

    test('a code ends after 10 minutes, and the next one takes 30 seconds and comes 5 times at most', () async {
      final check = await start(AbhaCheckGoal.deactivate, AbhaCheckMethod.abhaNumber, _number);
      expect((await start(AbhaCheckGoal.deactivate, AbhaCheckMethod.abhaNumber, '91427188503369')).id, check.id);
      await expectLater(abha.resendCode(check.id), refused('too_soon'));
      h.clock.skip(const Duration(minutes: 10));
      await expectLater(abha.verifyCode(check.id, _code), refused('code_ended'));
      for (var sent = 1; sent < 5; sent++) {
        await abha.resendCode(check.id);
        h.clock.skip(const Duration(seconds: 30));
      }
      await expectLater(abha.resendCode(check.id), refused('too_many_codes'));
    });

    test('who is signed in cannot link a second ABHA, who signs in with it can', () async {
      use(Harness(signedIn: false));
      final proof = await prove(AbhaCheckGoal.link, AbhaCheckMethod.abhaAddress, 'aarav.patel@abdm');
      expect(proof.account?.number, _number);
      final person = h.read(personRepository);
      final signUp = (await person.signIn(SignInWay.abha, proof: proof.id, deviceName: 'Phone')).signUp!;
      await person.agreeToSignUp(
        signUp.id,
        SignUpRequest(
          name: signUp.name!,
          phone: signUp.phone!,
          consents: const [SignUpConsent.adult, SignUpConsent.healthData],
          noticeVersion: '3.0',
          noticeLanguage: AppLanguage.en,
        ),
      );
      await person.finishSignUp(signUp.id);
      abha = h.read(abhaRepository);
      await expectLater(start(AbhaCheckGoal.link, AbhaCheckMethod.abhaNumber, _number), refused('already_linked'));
    });
  });

  group('the account', () {
    test('a new address is on the card, a short, taken or own one is refused', () async {
      final now = await abha.update(address: 'Aarav.P91@abdm', linkNewRecords: false);
      expect((now.address, now.linkNewRecords), ('aarav.p91@abdm', false));
      expect(now.qrContent, contains('"hid":"aarav.p91@abdm"'));
      await expectLater(abha.update(address: 'ab@abdm'), refused('address_invalid'));
      await expectLater(abha.update(address: 'aarav@abdm'), refused('address_taken'));
      final options = await h.load(abhaAddressOptionsProvider((wanted: 'aarav.p91@abdm', checkId: null)));
      expect(options.wantedIsFree, isFalse);
      expect(options.suggestions, ['aarav.patel@abdm', 'aaravp.blr@abdm']);
    });

    test('unlinked, it is empty here and still on ABDM, so creating one brings it back', () async {
      final left = await abha.unlink();
      expect((left.account, left.facilityCount, left.recordCount, left.waitingRequestCount), (null, 0, 0, 0));
      await expectLater(h.load(abhaFacilitiesProvider), refused('abha_not_linked'));
      await expectLater(h.load(consentRequestsProvider), refused('abha_not_linked'));
      final check = await prove(AbhaCheckGoal.create, AbhaCheckMethod.aadhaar, '0000 0000 0000');
      expect(check.account?.createdOn, Day(2025, 6, 12));
      await expectLater(abha.create(checkId: check.id, address: 'aarav.new@abdm'), refused('check_not_verified'));
      expect((await h.load(abhaProvider)).facilityCount, 5);
      expect(await h.load(consentsProvider), hasLength(3));
    });

    test('deactivated, nothing new is linked or shared until it is linked again', () async {
      await expectLater(
        start(AbhaCheckGoal.deactivate, AbhaCheckMethod.abhaNumber, '91-0000-0000-0000'),
        refused('not_your_abha'),
      );
      await prove(AbhaCheckGoal.deactivate, AbhaCheckMethod.abhaNumber, _number);
      final now = await h.load(abhaProvider);
      expect((now.account?.status, now.waitingRequestCount), (AbhaStatus.deactivated, 0));
      expect(await h.load(consentRequestsProvider), isEmpty);
      final counter = await h.load(abhaCounterProvider(_counterCode));
      await expectLater(abha.shareAtCounter(counter, key: 'k'), refused('abha_deactivated'));
      await expectLater(abha.linkFacility('willow'), refused('abha_deactivated'));
      await consents.stop('c1');
      await prove(AbhaCheckGoal.link, AbhaCheckMethod.abhaNumber, _number);
      expect((await h.load(abhaProvider)).waitingRequestCount, 2);
    });

    test('deleted, it is gone for good and every consent has ended', () async {
      expect((await deleteAbha()).account, isNull);
      expect(await h.load(recordSharesProvider), isEmpty);
      await expectLater(start(AbhaCheckGoal.link, AbhaCheckMethod.abhaNumber, _number), refused('id_not_found'));
      final check = await start(AbhaCheckGoal.create, AbhaCheckMethod.pan, 'ABCDE1234F');
      await expectLater(abha.create(checkId: check.id, address: 'aarav.new@abdm'), refused('check_not_verified'));
      expect((await abha.verifyCode(check.id, _code)).account, isNull);
      await expectLater(abha.create(checkId: check.id, address: 'patel@abdm'), refused('address_taken'));
      final created = await abha.create(checkId: check.id, address: 'aarav.new@abdm');
      expect(
        (created.address, created.createdOn, created.identityCheck),
        ('aarav.new@abdm', Day(2026, 6, 12), AbhaProof.pan),
      );
      expect(await h.load(consentsProvider), isEmpty);
      expect(await receipts(), hasLength(6));
      expect((await h.load(abhaProvider)).facilityCount, 0);
    });

    test('a brand new account has none, and can link one', () async {
      h.server.switches.empty = true;
      expect((await h.load(abhaProvider)).account, isNull);
      await prove(AbhaCheckGoal.link, AbhaCheckMethod.abhaNumber, _number);
      expect((await h.load(abhaProvider)).account?.number, _number);
    });
  });

  test('a hospital is asked, answers later, and can be unlinked', () async {
    final near = await h.load(nearbyAbhaFacilitiesProvider((latitude: 12.97, longitude: 77.59)));
    expect(near.map((f) => f.id), ['willow', 'cedar', 'cornercare']);
    expect((await abha.linkFacility('willow')).link, AbhaFacilityLink.asked);
    await expectLater(abha.linkFacility('willow'), refused('already_linked'));
    await expectLater(abha.linkFacility('nowhere'), refused('facility_not_found'));
    expect((await h.load(nearbyAbhaFacilitiesProvider(null))).map((f) => f.id), ['cedar', 'cornercare']);
    expect((await h.load(abhaProvider)).facilityCount, 5);
    h.clock.skip(const Duration(seconds: 6));
    h.app
      ..invalidate(abhaFacilitiesProvider)
      ..invalidate(abhaProvider);
    final willow = (await h.load(abhaFacilitiesProvider)).firstWhere((f) => f.id == 'willow');
    expect((willow.link, willow.recordCount), (AbhaFacilityLink.linked, 3));
    expect((await h.load(abhaProvider)).facilityCount, 6);
    expect((await abha.unlinkFacility('willow')).link, AbhaFacilityLink.notLinked);
    await expectLater(abha.unlinkFacility('willow'), refused('facility_not_linked'));
    expect((await h.load(abhaProvider)).facilityCount, 5);
  });

  test('the counter gets what was shown and gives one place in the queue', () async {
    await expectLater(h.load(abhaCounterProvider('{"hidn":"$_number"}')), refused('not_a_counter_code'));
    final seen = await h.load(abhaCounterProvider(_counterCode));
    final token = await abha.shareAtCounter(seen, key: 'k'), again = await abha.shareAtCounter(seen, key: 'k');
    expect((again.id, token.aheadCount), (token.id, 3));
    expect(token.shares, seen.shares);
    final other = AbhaCounter(id: 'x', facilityName: '', department: '', shares: seen.shares);
    await expectLater(abha.shareAtCounter(other, key: 'k2'), refused('counter_not_found'));
    h.clock.skip(const Duration(minutes: 1));
    final now = await h.load(abhaCounterTokenProvider(token.id));
    expect((now.aheadCount, now.waitMinutes), (0, 0));
    h.clock.skip(const Duration(hours: 1));
    h.app.invalidate(abhaCounterTokenProvider);
    await expectLater(h.load(abhaCounterTokenProvider(token.id)), refused('token_expired'));
  });

  group('children', () {
    AddAbhaChildRequest child(Day birthDate, {String name = 'Kabir Patel'}) =>
        AddAbhaChildRequest(name: name, birthDate: birthDate, gender: AbhaGender.male, relation: AbhaChildRelation.son);
    Future<AbhaChild> handIn(String id, AbhaChildPaperKind kind, {String name = 'paper.pdf', int size = 9}) =>
        abha.createChildAbha(id, kind, fileName: name, bytes: Uint8List(size));

    test('only a child under 18 can be added, by somebody whose identity was checked', () async {
      await expectLater(
        abha.addChild(child(Day(2027), name: ' ')),
        refused('details_invalid', {'name': 'required', 'birthDate': 'in_future'}),
      );
      await expectLater(abha.addChild(child(Day(2008, 6, 12))), refused('not_a_child'));
      expect((await abha.addChild(child(Day(2008, 6, 13)))).status, AbhaChildStatus.noAbha);
      expect(await h.load(abhaChildrenProvider), hasLength(2));
      h.clock.skip(const Duration(days: 1));
      h.app.invalidate(abhaChildrenProvider);
      expect(await h.load(abhaChildrenProvider), hasLength(1));
      await createWith(AbhaCheckMethod.mobile, '+910000000012');
      await expectLater(abha.addChild(child(Day(2020))), refused('guardian_not_checked'));
    });

    test('the paper is checked, then the ABHA is there', () async {
      final baby = await abha.addChild(child(Day(2026, 6)));
      await expectLater(handIn(baby.id, AbhaChildPaperKind.courtOrder), refused('paper_not_accepted'));
      await expectLater(handIn('ira', AbhaChildPaperKind.courtOrder, name: 'paper.txt'), refused('file_unreadable'));
      await expectLater(
        handIn('ira', AbhaChildPaperKind.courtOrder, size: 25 * 1024 * 1024 + 1),
        refused('file_too_large'),
      );
      expect((await handIn('ira', AbhaChildPaperKind.courtOrder)).status, AbhaChildStatus.checkingPaper);
      h.clock.skip(const Duration(seconds: 6));
      final ira = (await h.load(abhaChildrenProvider)).first;
      expect((ira.status, ira.abhaNumber), (AbhaChildStatus.created, '91-5502-1187-4416'));
      await expectLater(handIn('ira', AbhaChildPaperKind.birthCertificate), refused('abha_exists'));
    });
  });

  group('consent', () {
    final asked = DateRange(from: Day(2026), to: Day(2026, 6, 20));
    Future<Consent> approve({List<RecordKind>? kinds, DateRange? dates, int days = 30}) => consents.approve(
      'q1',
      kinds: kinds ?? const [RecordKind.diagnosticReport],
      recordDates: dates ?? asked,
      accessDays: days,
    );

    test('less than was asked for is given, and the record at ABDM says exactly that', () async {
      final given = await approve(days: 7);
      expect(given.endsAt, h.clock.now().add(const Duration(days: 7)));
      expect((await h.load(consentsProvider)).first.id, given.id);
      expect((await h.load(consentRequestsProvider)).map((r) => r.id), ['q2']);
      expect((await h.load(abhaProvider)).waitingRequestCount, 1);
      final record = await h.load(consentArtefactProvider(given.artefactId));
      expect(
        record.raw,
        allOf(contains('"DiagnosticReport"\n    ]'), contains('"dataEraseAt": "2026-06-19T07:35:00Z"')),
      );
      expect(record.signature, isNotNull);
      await expectLater(approve(), refused('request_gone'));
      await expectLater(h.load(consentRequestProvider('q1')), refused('request_gone'));
    });

    test('nothing beyond what was asked for, and never nothing at all', () async {
      await expectLater(approve(kinds: const []), refused('kinds_empty'));
      await expectLater(approve(kinds: const [RecordKind.invoice]), refused('more_than_asked'));
      await expectLater(approve(days: 31), refused('more_than_asked'));
      await expectLater(
        approve(
          dates: DateRange(from: Day(2025, 12, 31), to: asked.to),
        ),
        refused('more_than_asked'),
      );
      await expectLater(
        approve(
          dates: DateRange(from: asked.to, to: asked.from),
        ),
        refused('dates_reversed'),
      );
      expect(await h.load(consentRequestsProvider), hasLength(2));
      expect(await h.load(consentsProvider), hasLength(3));
    });

    test('a no leaves a receipt', () async {
      final receipt = await consents.deny('q2');
      expect((receipt.id, receipt.outcome), ('q2', ConsentOutcome.denied));
      expect((await receipts()).first.id, 'q2');
      await expectLater(consents.deny('q2'), refused('request_gone'));
    });

    test('stopping ends the share in the records too, once', () async {
      expect((await h.load(recordSharesProvider)).map((s) => s.id), contains('c3'));
      expect((await consents.stop('c3')).outcome, ConsentOutcome.stopped);
      expect(await h.load(recordSharesProvider), isEmpty);
      expect((await h.read(recordSharesRepository).stop('c3')).stoppedAt, h.clock.now());
      await expectLater(consents.stop('c3'), refused('consent_gone'));
      await expectLater(h.load(consentProvider('c3')), refused('consent_gone'));
    });

    test('a consent that runs out becomes a receipt by itself', () async {
      h.clock.skip(const Duration(days: 30));
      expect((await h.load(consentsProvider)).map((x) => x.id), ['c2']);
      final ended = await receipts();
      expect(
        [for (final x in ended.take(2)) (x.id, x.outcome)],
        [('c1', ConsentOutcome.expired), ('c3', ConsentOutcome.expired)],
      );
    });

    test('a report changes nothing, and needs something to be about', () async {
      final request = await h.load(consentRequestProvider('q1'));
      expect((await consents.report(request.artefactId, note: 'Who is this?')).reference, 'CR-1042');
      expect(await h.load(consentRequestsProvider), hasLength(2));
      await consents.deny('q1');
      await expectLater(consents.report(request.artefactId), refused('artefact_gone'));
      await expectLater(h.load(consentArtefactProvider(request.artefactId)), refused('artefact_gone'));
    });
  });
}
