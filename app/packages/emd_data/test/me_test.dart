import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _mail = 'aarav.patel@example.com', _phone = '+910000000010';

SignUpRequest _agreed({
  String name = 'Aarav Patel',
  String phone = _phone,
  List<SignUpConsent> consents = const [SignUpConsent.adult, SignUpConsent.healthData],
}) => SignUpRequest(name: name, phone: phone, consents: consents, noticeVersion: '3.0', noticeLanguage: AppLanguage.hi);

ContactRequest _contact(String name, {String phone = '+910000000027', bool first = false}) =>
    ContactRequest(name: name, relation: ContactRelation.parent, phone: phone, callFirst: first);

void main() {
  late Harness h;
  late PersonRepository repo;
  void open({bool signedIn = true}) {
    h = Harness(signedIn: signedIn);
    repo = h.read(personRepository);
  }

  Future<SignInResult> signIn(String proof, [SignInWay way = SignInWay.google]) =>
      repo.signIn(way, proof: proof, deviceName: 'Test phone');

  Future<SignInResult> openMail() async {
    await repo.sendEmailLink(_mail);
    return signIn(repo.mailedToken!, SignInWay.emailLink);
  }

  group('signing up', () {
    late String id;
    setUp(() async {
      open(signedIn: false);
      id = (await signIn('proof')).signUp!.id;
    });

    test('name, consents and the code open the account, and the next sign-in needs nothing more', () async {
      final saved = await repo.agreeToSignUp(
        id,
        _agreed(name: 'Asha Verma', consents: const [.adult, .healthData, .healthTips]),
      );
      expect(saved.phoneChecked, isFalse);
      expect((await repo.sendPhoneCode(id)).triesLeft, 3);
      await repo.finishSignUp(id, code: '123456');

      final person = await h.load(personProvider), settings = await h.load(settingsProvider);
      expect((person.name, person.birthDate), ('Asha Verma', null));
      expect((settings.language, settings.notifications.healthTips), (AppLanguage.hi, true));
      expect((await h.load(devicesProvider)).single.name, 'Test phone');

      await repo.signOut();
      expect((await signIn('proof 2')).state, SignInState.signedIn);
      expect(h.read(sessionProvider), isNotNull);
    });

    test('nothing is sent or opened before the person agreed', () async {
      await expectLater(repo.sendPhoneCode(id), refused('consent_missing'));
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('consent_missing'));
      await expectLater(repo.agreeToSignUp(id, _agreed(consents: const [.adult])), refused('consent_missing'));
      await expectLater(
        repo.agreeToSignUp(id, _agreed(name: ' ', phone: '98 76')),
        refused('invalid_fields', {'name': 'required', 'phone': 'invalid'}),
      );
    });

    test('a code has three tries and ten minutes, and a new one gives both back', () async {
      await repo.agreeToSignUp(id, _agreed());
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('code_missing'));
      await repo.sendPhoneCode(id);
      await expectLater(repo.sendPhoneCode(id), refused('resend_too_early'));
      for (final code in ['code_wrong', 'code_wrong', 'code_locked']) {
        await expectLater(repo.finishSignUp(id, code: '000000'), refused(code));
      }
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('code_locked'));
      h.clock.skip(const Duration(seconds: 30));
      await repo.sendPhoneCode(id);
      h.clock.skip(const Duration(minutes: 10));
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('code_expired'));
      await repo.sendPhoneCode(id);
      await repo.finishSignUp(id, code: '123456');
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('sign_up_ended'));
    });

    test('another number ends the code of the last one, and one number gets five codes a day', () async {
      await repo.agreeToSignUp(id, _agreed());
      await repo.sendPhoneCode(id);
      await repo.agreeToSignUp(id, _agreed(phone: '+910000000099'));
      await expectLater(repo.finishSignUp(id, code: '123456'), refused('code_missing'));
      for (var i = 0; i < 5; i++) {
        await repo.sendPhoneCode(id);
        h.clock.skip(const Duration(minutes: 1));
      }
      await expectLater(repo.sendPhoneCode(id), refused('too_many_codes'));
      h.clock.skip(const Duration(days: 1));
      await repo.sendPhoneCode(id);
    });

    test('a proof and a link work once, and a newer link ends the last one', () async {
      await expectLater(signIn('proof'), refused('proof_refused'));
      await expectLater(signIn('made up', SignInWay.emailLink), refused('proof_refused'));
      await expectLater(repo.sendEmailLink('aarav@example'), refused('invalid_email'));

      expect((await openMail()).signUp!.email, _mail);
      final used = repo.mailedToken!;
      await expectLater(signIn(used, SignInWay.emailLink), refused('link_ended'));
      await expectLater(repo.sendEmailLink(_mail), refused('resend_too_early'));
      h.clock.skip(const Duration(seconds: 30));
      await repo.sendEmailLink(_mail);
      final old = repo.mailedToken!;
      h.clock.skip(const Duration(seconds: 30));
      await repo.sendEmailLink(_mail);
      await expectLater(signIn(old, SignInWay.emailLink), refused('link_ended'));
      h.clock.skip(const Duration(minutes: 10));
      await expectLater(signIn(repo.mailedToken!, SignInWay.emailLink), refused('link_ended'));
    });
  });

  test('an ABHA that was checked fills in name and number, and needs no code', () async {
    open(signedIn: false);
    final abha = h.read(abhaRepository);
    final check = await abha.startCheck(.link, .abhaAddress, 'aarav.patel@abdm', consented: true);
    await expectLater(signIn(check.id, SignInWay.abha), refused('proof_refused'));
    await abha.verifyCode(check.id, '123456');
    final signUp = (await signIn(check.id, SignInWay.abha)).signUp!;
    expect((signUp.name, signUp.phone, signUp.phoneChecked, signUp.email), ('Aarav Patel', _phone, true, null));
    await repo.agreeToSignUp(signUp.id, _agreed());
    await repo.finishSignUp(signUp.id);
    expect((await h.load(personProvider)).abhaNumberEnd, '3369');
  });

  group('signed in', () {
    setUp(open);

    test('signing out ends the session, and the same address opens it again', () async {
      await h.load(personProvider);
      await repo.signOut();
      await expectLater(h.load(personProvider), throwsA(isA<SignedOut>()));
      expect((await openMail()).state, SignInState.signedIn);
      expect((await h.load(personProvider)).name, 'Aarav Patel');
      expect([for (final d in await h.load(devicesProvider)) d.name], ['Test phone', 'Aarav’s tablet']);
      expect((await repo.signOutOtherDevices()).single.thisDevice, isTrue);
      expect(await h.load(devicesProvider), hasLength(1));
    });

    test('a deleted account comes back within 14 days, after agreeing again, without its shares', () async {
      final deleted = await repo.deleteAccount();
      expect(deleted.eraseOn, Day(2026, 6, 26));
      expect(h.read(sessionProvider), isNull);

      h.clock.skip(const Duration(days: 13));
      final back = (await signIn('proof')).signUp!;
      expect((back.name, back.phone, back.phoneChecked), ('Aarav Patel', _phone, true));
      await expectLater(repo.finishSignUp(back.id), refused('consent_missing'));
      await repo.agreeToSignUp(back.id, _agreed());
      await repo.finishSignUp(back.id);
      final person = await h.load(personProvider);
      expect((person.birthDate, person.abhaNumberEnd), (Day(1991, 3, 14), null));
      expect((await h.load(abhaProvider)).account, isNull);
      expect((await repo.stopAllSharing()).endedIds, isEmpty);

      expect((await repo.deleteAccount()).reference, isNot(deleted.reference));
      h.clock.skip(const Duration(days: 14));
      expect((await signIn('late')).signUp!.phoneChecked, isFalse);
    });

    test('saving the details replaces all of them, but not what other areas know', () async {
      await repo.save(const PersonRequest(name: 'Aarav P', phone: _phone));
      final person = await h.load(personProvider);
      expect((person.name, person.email, person.birthDate), ('Aarav P', null, null));
      expect((person.mainDoctor?.id, person.abhaNumberEnd, person.insurer), ('rao', '3369', 'Sample Health'));
      await expectLater(
        repo.save(PersonRequest(name: '', phone: '0', email: 'me', birthDate: Day(2026, 6, 13))),
        refused('invalid_fields', {
          'name': 'required',
          'phone': 'invalid',
          'email': 'invalid',
          'birthDate': 'in_future',
        }),
      );
    });

    test('the Medical ID and what responders may see are saved apart', () async {
      const shown = MedicalIdShown(allergies: true, conditions: false, medicines: true, contacts: true);
      expect((await repo.setMedicalIdShown(shown)).allergies, isNotEmpty);
      await repo.saveMedicalId(const MedicalIdRequest(allergies: [], conditions: ['Asthma'], heightCm: 175));
      final id = await h.load(medicalIdProvider);
      expect((id.shown.conditions, id.bloodGroup, id.weightKg, id.heightCm), (false, null, null, 175));
      await expectLater(
        repo.saveMedicalId(const MedicalIdRequest(allergies: [], conditions: [], heightCm: 1.75, weightKg: 780)),
        refused('invalid_fields', {'heightCm': 'out_of_range', 'weightKg': 'out_of_range'}),
      );
    });

    test('there is always one contact who is called first, on top', () async {
      Future<List<(String, bool)>> now() async => [for (final c in await h.load(contactsProvider)) (c.id, c.callFirst)];
      final id = (await repo.addContact(_contact('Meera Patel', first: true), key: 'k')).first.id;
      await repo.addContact(_contact('Meera Patel', first: true), key: 'k');
      expect(await now(), [(id, true), ('aanya', false), ('raj', false), ('amita', false)]);
      await repo.changeContact(id, _contact('Meera Patel'));
      expect(await now(), [('aanya', true), (id, false), ('raj', false), ('amita', false)]);
      await repo.removeContact('aanya');
      expect(await now(), [(id, true), ('raj', false), ('amita', false)]);
      await repo.removeContact('raj');
      await repo.removeContact('amita');
      await expectLater(repo.removeContact(id), refused('last_contact'));
      await expectLater(repo.removeContact('raj'), refused('not_found'));
      await expectLater(
        repo.addContact(_contact('M', phone: ''), key: 'k2'),
        refused('invalid_fields', {'name': 'required', 'phone': 'required'}),
      );
    });

    test('only the groups of settings that are sent change', () async {
      const privacy = PrivacySettings(sosLocation: false, usageData: false, research: true);
      await repo.changeSettings(privacy: privacy);
      final all = await repo.changeSettings(language: AppLanguage.hi);
      expect((all.privacy.research, all.language, all.notifications.visits), (true, AppLanguage.hi, true));
      expect((await h.load(settingsProvider)).privacy.sosLocation, isFalse);
    });

    test('records of the family can be seen until the share ends', () async {
      expect((await h.load(sharedRecordsProvider('share-aanya'))).records, hasLength(4));
      await expectLater(h.load(sharedRecordsProvider('nobody')), refused('not_found'));
      h.clock.skip(const Duration(days: 81));
      h.app
        ..invalidate(familyProvider)
        ..invalidate(sharedRecordsProvider);
      await expectLater(h.load(sharedRecordsProvider('share-aanya')), refused('share_ended'));
      final family = await h.load(familyProvider);
      expect((family.shares.length, family.nomineeRoles.length), (0, 2));
    });

    test('stopping all sharing ends each share once, and leaves nothing to stop', () async {
      expect(await h.load(recordSharesProvider), isNotEmpty);
      expect((await repo.stopAllSharing()).endedIds, ['c3', 'c2', 'c1', 'ai1', 'carer-aanya']);
      expect(await h.load(consentsProvider), isEmpty);
      final receipts = (await h.read(endedConsentsProvider.future)).items.take(3);
      expect(
        {for (final r in receipts) (r.id, r.outcome.name)},
        {('c1', 'stopped'), ('c2', 'stopped'), ('c3', 'stopped')},
      );
      expect(await h.load(recordSharesProvider), isEmpty);
      expect(await h.load(aiAssistantsProvider), isEmpty);
      expect((await repo.stopAllSharing()).endedIds, isEmpty);
    });
  });

  group('inbox', () {
    late InboxRepository inbox;
    setUp(() {
      open();
      inbox = h.read(inboxRepository);
    });

    test('reading takes one off the count, and a newer notification stays new', () async {
      Future<int> unread() async => (await h.read(notificationsProvider.future)).unread;
      expect(await unread(), 1);
      expect((await inbox.readAll('n4')).unread, 1);
      expect((await inbox.read('n1')).read, isTrue);
      expect(await unread(), 0);
      await expectLater(inbox.read('n99'), refused('not_found'));
      await expectLater(inbox.readAll('n99'), refused('not_found'));
    });

    test('what happened lately comes newest first', () async {
      final days = [for (final e in (await h.read(activityProvider.future)).items) e.at];
      expect(days, days.toList()..sort((a, b) => b.compareTo(a)));
    });

    test('search finds what the samples show, by name and by everyday word', () async {
      Future<Object> find(String text, [SearchKind? kind]) async =>
          (await h.load(searchProvider((text: text, kind: kind)))).toJson();
      Object sample([String of = '']) =>
          SearchResults.fromJson(h.server.sample('search', of) as Map<String, Object?>).toJson();
      expect(await find('Heart'), sample());
      expect(await find('heart', SearchKind.doctor), sample('doctors'));
      expect(await find('metformin', SearchKind.medicine), sample('metformin'));
      expect(await find('zzz'), sample('empty'));
      expect(await find(' '), sample('empty'));
    });

    test('names that start with the text come first', () async {
      final papers = (await h.load(searchProvider((text: 'dis', kind: SearchKind.record)))).groups.single;
      expect(papers.hits.first.thing.name, 'Discharge summary');
      expect(papers.hits.map((x) => x.thing.name), contains('Emergency discharge'));
      final sugar = await h.load(searchProvider((text: 'sugar', kind: null)));
      expect(sugar.groups.map((g) => g.kind), [SearchKind.doctor, SearchKind.speciality]);
      expect(sugar.groups.first.hits, hasLength(3));
      expect(sugar.groups.first.total, 4);
      final hindi = await h.load(searchProvider((text: 'शुगर', kind: null)));
      expect(hindi.toJson(), sugar.toJson());
    });
  });
}
