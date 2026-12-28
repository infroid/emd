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

  test('an invitation shows nothing before it is accepted, and it can be stopped', () async {
    final carer = await invite();
    expect((carer.state, carer.link != null), (CarerState.invited, true));
    h.clock.skip(const Duration(minutes: 1));
    final now = (await h.load(carersProvider)).first;
    expect((now.id, now.state, now.link), (carer.id, CarerState.active, null));
    expect((await repo().stop(carer.id)).map((c) => c.name), ['Aanya Patel']);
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
    expect((await h.load(caredPeopleProvider)).map((p) => p.name), ['Raj Patel', 'Meera Patel']);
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
