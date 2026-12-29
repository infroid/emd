import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  late Harness h;
  setUp(() => h = Harness());
  FamilyRepository repo() => h.read(familyRepository);
  Future<Carer> invite({List<CareItem> items = const [CareItem.missedDose, CareItem.sos], String? phone}) =>
      repo().invite(
        InviteCarerRequest(
          name: 'Meera Patel',
          relation: ContactRelation.sibling,
          phone: phone ?? '+910000000023',
          items: items,
          length: CareLength.thirtyDays,
        ),
        key: newKey(),
      );
  Map<String, dynamic>? sent() => h.server.keep('careDay', () => <String, dynamic>{});

  test('whoever accepts an invitation has to be confirmed, and can be stopped', () async {
    final carer = await invite();
    expect((carer.state, carer.link != null), (CarerState.invited, true));
    await expectLater(repo().confirm(carer.id), refused('not_accepted'));
    h.clock.skip(const Duration(minutes: 1));
    final now = (await h.load(carersProvider)).first;
    expect((now.id, now.state, now.link), (carer.id, CarerState.accepted, null));
    expect((now.acceptedBy?.name, now.acceptedBy?.email), ('Meera Patel', 'meera.patel@example.com'));
    final sure = await repo().confirm(carer.id);
    expect((sure.state, sure.acceptedBy, sure.linkUntil), (CarerState.active, null, null));
    expect((await repo().stop(carer.id)).map((c) => c.name), ['Aanya Patel']);
  });

  test('nothing leaves the phone for somebody who is not confirmed, and after a week they are gone', () async {
    await repo().stop('carer-aanya');
    final carer = await invite(items: const [CareItem.doses]);
    h.clock.skip(const Duration(minutes: 1));
    h.app.listen(careDaySenderProvider, (_, _) {});
    await h.load(medicinesProvider);
    expect((await h.load(carersProvider)).single.state, CarerState.accepted);
    await pumpEventQueue();
    expect(sent(), isEmpty);
    await repo().confirm(carer.id);
    await h.load(carersProvider);
    await pumpEventQueue();
    expect(sent()!['doses'], isNotEmpty);
    await repo().stop(carer.id);
    await invite();
    h.clock.skip(const Duration(days: 8));
    h.app.invalidate(carersProvider);
    expect(await h.load(carersProvider), isEmpty);
  });

  test('nobody is invited for nothing, twice, or to look after themselves', () async {
    await expectLater(invite(items: const []), refused('no_items'));
    await expectLater(invite(phone: '+910000000091'), refused('already_carer'));
    final own = (await h.load(personProvider)).phone;
    await expectLater(invite(phone: own), refused('own_number'));
  });

  test('the phone sends only what a carer may see', () async {
    h.app.listen(careDaySenderProvider, (_, _) {});
    await h.load(medicinesProvider);
    await h.load(carersProvider);
    await pumpEventQueue();
    expect(sent()!['doses'], hasLength(7));
    expect(sent()!.keys, isNot(contains('readings')), reason: 'Aanya was not given them');
    await repo().change('carer-aanya', items: [CareItem.missedDose]);
    await h.load(carersProvider);
    await pumpEventQueue();
    expect((sent()!['doses'] as List).every((d) => (d as Map)['medicine'] == null), isTrue);
  });

  test('without a carer nothing leaves the phone', () async {
    await repo().stop('carer-aanya');
    h.app.listen(careDaySenderProvider, (_, _) {});
    await h.load(medicinesProvider);
    await h.load(carersProvider);
    await pumpEventQueue();
    expect(sent(), isEmpty);
  });

  test('a dose that is not marked is worth asking about after an hour', () async {
    final day = (await h.load(caredDayProvider('cared-raj'))).day!, dose = day.doses![2];
    expect(day.doses!.where((d) => d.isMissed(h.clock.now())).single.medicine, dose.medicine);
    expect(dose.isMissed(dose.at.add(const Duration(minutes: 50))), isFalse);
  });

  test('an invitation is for one person, once', () async {
    await expectLater(h.load(careInviteProvider('NOTYOU')), refused('invite_other_number'));
    expect((await h.load(careInviteProvider('MEE7RA'))).name, 'Meera Patel');
    final person = await repo().accept('MEE7RA');
    expect((person.state, person.phone), (CaredPersonState.waiting, null));
    expect((await h.load(caredPeopleProvider)).map((p) => p.name), ['Raj Patel', 'Meera Patel']);
    await expectLater(h.load(caredDayProvider(person.id)), refused('not_confirmed'));
    h.clock.skip(const Duration(minutes: 1));
    h.app.invalidate(caredDayProvider(person.id));
    expect((await h.load(caredDayProvider(person.id))).person.state, CaredPersonState.active);
    await expectLater(repo().accept('MEE7RA'), refused('invite_over'));
    expect((await repo().leave(person.id)).single.name, 'Raj Patel');
    await expectLater(h.load(caredDayProvider(person.id)), refused('care_ended'));
  });

  test('stopping all sharing ends the carers too', () async {
    final stopped = await h.read(personRepository).stopAllSharing();
    expect(stopped.endedIds, contains('carer-aanya'));
    expect(await h.load(carersProvider), isEmpty);
  });
}
