import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _amoxicillin = PrescribedMedicine(
  name: 'Amoxicillin',
  strength: '500 mg',
  amount: 1,
  unit: PrescribedUnit.capsule,
  times: [PrescribedTime.morning, PrescribedTime.midday, PrescribedTime.night],
  days: 5,
  ongoing: false,
);

PrescribedMedicine _named(String name) => PrescribedMedicine(
  name: name,
  strength: '500 mg',
  amount: 1,
  unit: PrescribedUnit.tablet,
  times: const [PrescribedTime.morning],
  days: 5,
  ongoing: false,
);

/// As on the last prescription of Sunita.
const _metformin = PrescribedMedicine(
  name: 'Metformin',
  strength: '500 mg',
  amount: 1,
  unit: PrescribedUnit.tablet,
  times: [PrescribedTime.morning],
  food: PrescribedFood.afterFood,
  ongoing: true,
);

/// A brand of the same.
const _glycomet = PrescribedMedicine(
  name: 'Glycomet',
  strength: '500 mg',
  amount: 1,
  unit: PrescribedUnit.tablet,
  times: [PrescribedTime.morning, PrescribedTime.night],
  days: 30,
  ongoing: false,
);

/// The line as the last answer had it.
DraftMedicineInput _line(DraftMedicine m, {PrescribedMedicine? now, bool confirmed = false}) =>
    DraftMedicineInput(id: m.id, medicine: now ?? m.medicine, changeConfirmed: confirmed);

SaveVisitDraftRequest _draft(
  List<DraftMedicineInput> medicines, {
  List<String> tests = const [],
  String? advice,
  bool? uncheckedSeen,
}) => SaveVisitDraftRequest(
  medicines: medicines,
  diagnoses: const [],
  tests: tests,
  testsInMonths: 3,
  advice: advice,
  nextVisitInDays: 14,
  remindPatient: true,
  uncheckedSeen: uncheckedSeen,
);

void main() {
  late Harness h;
  late ClinicRepository clinic;
  late MyVisitsRepository mine;
  setUp(() {
    h = Harness();
    clinic = h.read(clinicRepository);
    mine = h.read(myVisitsRepository);
  });

  Future<ClinicVisit> visit(String id) => h.load(clinicVisitProvider(id));
  Future<ClinicVisit> sign(String id, int version) => clinic.sign(id, version: version, key: 'sign $id $version');

  /// Sunita's draft with a yes to her new metformin dose, which is all that is missing.
  Future<VisitDraft> readyDraft() async {
    final draft = (await visit('v-sunita')).draft;
    return clinic.saveDraft(
      'v-sunita',
      _draft([for (final m in draft.medicines) _line(m, confirmed: true)], tests: draft.tests, advice: draft.advice),
    );
  }

  test('a walk-in gets the next free time that has not gone by, once per key', () async {
    final first = await clinic.addWalkIn(
      const AddWalkInRequest(name: ' Meena ', phone: '+910000000046', age: 34, sex: PatientSex.female, reason: 'Cough'),
      key: 'k',
    );
    final again = await clinic.addWalkIn(
      const AddWalkInRequest(name: 'Meena', reason: 'Cough'),
      key: 'k',
    );
    expect(again.id, first.id);
    final day = await h.load(clinicDayProvider);
    expect((day.queue.last.id, day.queue.last.name, day.queue.length), (first.id, 'Meena', 6));
    expect(first.startsAt, DateTime.utc(2026, 6, 12, 8, 45));
    expect(day.nextFreeAt, DateTime.utc(2026, 6, 12, 9));
    expect((day.queue.last.phone, day.queue.last.age), ('+910000000046', 34));
    final opened = await visit(first.id);
    expect((opened.age, opened.sex, opened.allergies.status), (34, PatientSex.female, AllergyStatus.notAsked));
    await expectLater(
      clinic.addWalkIn(
        const AddWalkInRequest(name: 'Meena', phone: '4417', age: 340),
        key: 'k3',
      ),
      refused('invalid_fields', {'phone': 'invalid', 'age': 'invalid'}),
    );
    await expectLater(
      clinic.addWalkIn(const AddWalkInRequest(name: ' '), key: 'k2'),
      refused('invalid_fields', {'name': 'required'}),
    );
    h.clock.skip(const Duration(hours: 2));
    h.app.invalidate(clinicDayProvider);
    expect((await h.load(clinicDayProvider)).nextFreeAt, DateTime.utc(2026, 6, 12, 9, 45));
  });

  test('somebody on file starts the visit with what the clinic knows', () async {
    const meena = AddWalkInRequest(patientId: 'pt-meena', name: 'Meena Joshi', age: 45, sex: PatientSex.female);
    final queued = await clinic.addWalkIn(meena, key: 'k'), opened = await visit(queued.id);
    expect((queued.patientId, opened.patientId), ('pt-meena', 'pt-meena'));
    expect(opened.allergies.status, AllergyStatus.noneKnown);
    expect(opened.history!.medicines.single.name, 'Levothyroxine');
    expect(opened.history!.lastVisitOn, Day(2026, 6, 5));
    expect((opened.signedAt, opened.draft.medicines.length), (null, 0), reason: 'a new visit, not the old one');
  });

  test('a second visit on the same day knows what was signed in the first', () async {
    final ready = await readyDraft();
    await sign('v-sunita', ready.version);
    const sunita = AddWalkInRequest(patientId: 'pt-sunita', name: 'Sunita Deshmukh');
    final again = await visit((await clinic.addWalkIn(sunita, key: 'k')).id);
    expect(again.allergies.names, ['penicillin']);
    expect(again.history!.medicines.map((m) => m.name), ['Metformin', 'Glimepiride', 'Telmisartan']);
  });

  test('nothing is signed for somebody without a name and an age', () async {
    final draft = await clinic.saveDraft('v-walkin', _draft(const [], advice: 'Rest'));
    await expectLater(sign('v-walkin', draft.version), refused('patient_not_known'));
    const who = IdentifyPatientRequest(patientId: 'pt-meena', name: 'Meena Joshi', age: 45, sex: PatientSex.female);
    final known = await clinic.identify('v-walkin', who);
    expect((known.name, known.age, known.allergies.status), ('Meena Joshi', 45, AllergyStatus.noneKnown));
    expect(known.draft.advice, 'Rest', reason: 'what was written stays');
    final day = await h.load(clinicDayProvider), place = day.queue.firstWhere((v) => v.id == 'v-walkin');
    expect((place.name, place.patientId), ('Meena Joshi', 'pt-meena'));
    await expectLater(clinic.identify('v-walkin', who), refused('patient_known'));
    await expectLater(
      clinic.identify('v-arjun', const IdentifyPatientRequest(name: 'Another', age: 30, sex: PatientSex.male)),
      refused('patient_known'),
    );
    expect((await sign('v-walkin', known.draft.version)).signedAt, isNotNull);
  });

  test('somebody who is here can go first, the others keep their order', () async {
    final day = await clinic.takeNext('v-kavya');
    expect(day.queue.map((v) => v.id), ['v-kavya', 'v-sunita', 'v-arjun', 'v-walkin', 'v-rohit']);
    await expectLater(clinic.takeNext('v-rohit'), refused('not_here_yet'));
    await expectLater(clinic.takeNext('nobody'), refused('visit_not_found'));
  });

  test('another clinic is not found', () async {
    final uri = Uri.parse('https://mock.example.com/clinics/another/day');
    final (status, text) = await h.server.answer('GET', uri, token: 'test');
    expect(status, 404);
    expect(text, contains('clinic_not_found'));
  });

  test('nothing is recorded without a yes, and a no deletes what was heard', () async {
    final audio = Uint8List(40000), tooLong = Uint8List(50 * 1024 * 1024 + 1);
    Future<ClinicVisit> send(String id, String name, [Uint8List? other]) =>
        clinic.draftFromRecording(id, other ?? audio, name: name, key: '$id $name');
    await expectLater(send('v-arjun', 'a.m4a'), refused('recording_not_agreed'));
    await clinic.setRecordingConsent('v-arjun', agreed: true);
    await expectLater(send('v-arjun', 'a.pdf'), refused('file_type_not_accepted'));
    await expectLater(send('v-arjun', 'long.m4a', tooLong), refused('file_too_big'));
    final arjun = await send('v-arjun', 'b.m4a');
    expect(arjun.recordedSeconds, 10);
    expect([...arjun.transcript, ...arjun.draft.medicines], isEmpty);

    final silent = await clinic.setRecordingConsent('v-sunita', agreed: false);
    expect((silent.recordedSeconds, silent.transcript.length, silent.draft.medicines.length), (0, 0, 3));
    await clinic.saveDraft('v-sunita', _draft([_line(silent.draft.medicines.last)]));
    await clinic.setRecordingConsent('v-sunita', agreed: true);
    final heard = await send('v-sunita', 'c.wav');
    expect((heard.transcript.length, heard.draft.version, heard.draft.medicines.length), (2, 3, 3));
    h.clock.skip(const Duration(hours: 12));
    await expectLater(send('v-sunita', 'd.ogg'), refused('recording_not_agreed'));
  });

  test('a changed dose needs a yes, and only for the line that was on the screen', () async {
    expect((await visit('v-sunita')).draft.problems.single.code, DraftProblemCode.changeNotConfirmed);
    final ready = await readyDraft(), metformin = ready.medicines.first;
    expect(ready.version, 2);
    expect(ready.problems, isEmpty);
    expect((metformin.change!.wasPerDay!.amount, metformin.change!.nowPerDay!.amount), (500, 1000));

    const heavier = PrescribedMedicine(
      name: 'Glimepiride',
      strength: '2 mg',
      amount: 1,
      unit: PrescribedUnit.tablet,
      times: [PrescribedTime.morning],
      food: PrescribedFood.beforeFood,
      days: 30,
      ongoing: false,
    );
    final glimepiride = ready.medicines[1];
    final edited = await clinic.saveDraft('v-sunita', _draft([_line(glimepiride, now: heavier, confirmed: true)]));
    final change = edited.medicines.single.change!;
    expect((change.against, change.was.strength, change.confirmed), (DoseChangeBase.draft, '1 mg', false));
    expect(edited.medicines.single.said, glimepiride.said);
    await expectLater(sign('v-sunita', edited.version), refused('change_not_confirmed'));
    final confirmed = await clinic.saveDraft('v-sunita', _draft([_line(edited.medicines.single, confirmed: true)]));
    expect(confirmed.problems, isEmpty);
  });

  test('a medicine that the patient is allergic to stops the signature, also by its family', () async {
    const typed = DraftMedicineInput(medicine: _amoxicillin, changeConfirmed: false);
    final draft = await clinic.saveDraft('v-sunita', _draft([typed]));
    final problem = draft.problems.single, line = draft.medicines.single;
    expect(
      (problem.code, problem.draftMedicineId, problem.allergy),
      (DraftProblemCode.allergyHit, line.id, 'penicillin'),
    );
    expect((line.source, line.comparedToLast), (DraftMedicineSource.typed, MedicineComparison.new2));
    await expectLater(sign('v-sunita', draft.version), refused('allergy_hit'));
    final changed = await clinic.recordAllergies(
      'v-sunita',
      const PatientAllergies(status: AllergyStatus.noneKnown, names: []),
    );
    expect(changed.draft.problems, isEmpty);
    expect((await h.load(sharedPatientPageProvider('pt-sunita'))).allergies.status, AllergyStatus.noneKnown);
  });

  /// Writes one medicine for Sunita, whose only allergy is [allergy].
  Future<VisitDraft> writes(String allergy, List<String> medicines) async {
    await clinic.recordAllergies('v-sunita', PatientAllergies(status: AllergyStatus.known, names: [allergy]));
    return clinic.saveDraft(
      'v-sunita',
      _draft([for (final name in medicines) DraftMedicineInput(medicine: _named(name), changeConfirmed: false)]),
    );
  }

  test('each family on the list stops the signature, by name and by brand', () async {
    for (final (allergy, medicine) in const [
      ('Sulfa', 'Cotrimoxazole'),
      ('sulpha drugs', 'Septran DS'),
      ('Penicillin', 'Augmentin 625'),
      ('Penicillin', 'Cefixime'),
      ('Aspirin', 'Brufen'),
      ('Painkillers', 'Diclofenac'),
      ('Ciprofloxacin', 'Levofloxacin'),
      ('Azithromycin', 'Erythromycin'),
      ('Doxycycline', 'Tetracycline'),
      ('Crocin', 'Paracetamol'),
    ]) {
      final draft = await writes(allergy, [medicine]);
      expect(draft.problems.map((p) => p.code), [DraftProblemCode.allergyHit], reason: '$allergy and $medicine');
      expect(draft.uncheckedAllergies, isEmpty);
    }
    expect((await writes('Sulfa', ['Amoxicillin'])).problems, isEmpty);
  });

  test('an allergy that is on no list is said to be not checked, and somebody has to look', () async {
    final draft = await writes('Contrast dye', ['Amoxicillin']);
    expect((draft.uncheckedAllergies.single, draft.uncheckedSeen), ('Contrast dye', false));
    await expectLater(sign('v-sunita', draft.version), refused('allergy_not_checked'));
    final line = draft.medicines.single;
    final seen = await clinic.saveDraft('v-sunita', _draft([_line(line)], uncheckedSeen: true));
    expect(seen.problems, isEmpty);
    const other = DraftMedicineInput(medicine: _metformin, changeConfirmed: false);
    final more = await clinic.saveDraft('v-sunita', _draft([_line(line), other], uncheckedSeen: true));
    expect(more.problems.single.code, DraftProblemCode.allergyNotChecked, reason: 'the look was at one medicine');
  });

  test('a medicine is only given in spite of an allergy with a reason, and the reason stays', () async {
    final draft = await writes('Sulfa', ['Cotrimoxazole']), line = draft.medicines.single;
    DraftMedicineInput because(DraftMedicine m, String name) =>
        DraftMedicineInput(id: m.id, medicine: _named(name), changeConfirmed: false, allergyReason: 'Took it in May');
    final given = await clinic.saveDraft('v-sunita', _draft([because(line, 'Cotrimoxazole')]));
    expect((given.problems.length, given.medicines.single.allergyReason), (0, 'Took it in May'));
    final other = await clinic.saveDraft('v-sunita', _draft([because(line, 'Septran')]));
    expect(other.problems.single.code, DraftProblemCode.allergyHit, reason: 'the reason was for another name');
    final again = await clinic.saveDraft('v-sunita', _draft([because(line, 'Septran')]));
    expect(again.problems, isEmpty);
    await writes('Penicillin', ['Paracetamol']);
  });

  test('a name that is not on the list is not checked, and stops somebody with an allergy until it is clear', () async {
    final draft = await writes('Penicillin', ['Mox 500']), line = draft.medicines.single;
    expect(line.notKnown, isTrue);
    final stops = draft.problems.single;
    expect((stops.code, stops.draftMedicineId), (DraftProblemCode.medicineNotChecked, line.id));
    DraftMedicineInput named(String name) =>
        DraftMedicineInput(id: line.id, medicine: _named(name), changeConfirmed: false);
    final inside = await clinic.saveDraft('v-sunita', _draft([named('Mox 500 (amoxicillin)')]));
    expect(inside.medicines.single.notKnown, isNot(isTrue));
    expect(inside.problems.single.code, DraftProblemCode.allergyHit);
    await clinic.saveDraft('v-sunita', _draft([named('Mox 500')]));
    final looked = await clinic.saveDraft('v-sunita', _draft([named('Mox 500')], uncheckedSeen: true));
    expect((looked.problems.length, looked.medicines.single.notKnown), (0, true));
    await clinic.recordAllergies('v-sunita', const PatientAllergies(status: AllergyStatus.noneKnown, names: []));
    final none = await clinic.saveDraft('v-sunita', _draft([named('Mox 500')]));
    expect((none.problems.length, none.medicines.single.notKnown), (0, true), reason: 'said, but it stops nobody');
  });

  test('why a high dose is given stays with the line until the line changes', () async {
    await clinic.recordAllergies('v-sunita', const PatientAllergies(status: AllergyStatus.noneKnown, names: []));
    final first = await clinic.saveDraft(
      'v-sunita',
      _draft([DraftMedicineInput(medicine: _named('Ibuprofen'), changeConfirmed: false)]),
    );
    DraftMedicineInput because(String name) => DraftMedicineInput(
      id: first.medicines.single.id,
      medicine: _named(name),
      changeConfirmed: false,
      doseReason: 'Gout, two days',
    );
    expect(
      (await clinic.saveDraft('v-sunita', _draft([because('Ibuprofen')]))).medicines.single.doseReason,
      'Gout, two days',
    );
    expect((await clinic.saveDraft('v-sunita', _draft([because('Paracetamol')]))).medicines.single.doseReason, isNull);
  });

  test('the same medicine on two lines needs a yes, also under a brand name', () async {
    await clinic.recordAllergies('v-sunita', const PatientAllergies(status: AllergyStatus.noneKnown, names: []));
    final draft = await clinic.saveDraft(
      'v-sunita',
      _draft(const [
        DraftMedicineInput(medicine: _metformin, changeConfirmed: false),
        DraftMedicineInput(medicine: _glycomet, changeConfirmed: false),
      ]),
    );
    final twice = draft.problems.firstWhere((p) => p.code == DraftProblemCode.medicineTwice);
    expect((twice.draftMedicineId, twice.otherMedicineId), (draft.medicines.last.id, draft.medicines.first.id));
    expect(twice.perDay!.amount, 1500);
    DraftMedicineInput both(DraftMedicine m, PrescribedMedicine now) =>
        DraftMedicineInput(id: m.id, medicine: now, changeConfirmed: true, bothOnPurpose: m == draft.medicines.last);
    final yes = await clinic.saveDraft(
      'v-sunita',
      _draft([both(draft.medicines.first, _metformin), both(draft.medicines.last, _glycomet)]),
    );
    expect(yes.problems, isEmpty);
    final more = await clinic.saveDraft(
      'v-sunita',
      _draft([both(yes.medicines.first, _glycomet), both(yes.medicines.last, _glycomet)]),
    );
    expect(
      more.problems.map((p) => p.code),
      contains(DraftProblemCode.medicineTwice),
      reason: 'the other line changed',
    );
  });

  test('a line has to be complete and allergies asked before a medicine is signed', () async {
    await expectLater(sign('v-arjun', 1), refused('nothing_written'));
    const half = PrescribedMedicine(name: 'Paracetamol', ongoing: false);
    final open = await clinic.saveDraft(
      'v-arjun',
      _draft([const DraftMedicineInput(medicine: half, changeConfirmed: false)]),
    );
    expect(open.problems.map((p) => p.code), [DraftProblemCode.lineIncomplete, DraftProblemCode.allergiesNotAsked]);
    await expectLater(sign('v-arjun', open.version), refused('line_incomplete'));

    Future<ClinicVisit> say(AllergyStatus status) =>
        clinic.recordAllergies('v-arjun', PatientAllergies(status: status, names: const [' ']));
    await expectLater(say(AllergyStatus.known), refused('invalid_fields', {'names': 'required'}));
    await expectLater(say(AllergyStatus.notAsked), refused('invalid_fields', {'status': 'pick_one'}));
    expect((await say(AllergyStatus.noneKnown)).draft.problems.single.code, DraftProblemCode.lineIncomplete);

    const nameless = DraftMedicineInput(medicine: PrescribedMedicine(name: ' ', ongoing: true), changeConfirmed: false);
    await expectLater(
      clinic.saveDraft('v-arjun', _draft([nameless])),
      refused('invalid_fields', {'medicines.0.name': 'required'}),
    );
  });

  test('signing sends what was on the screen, once, and closes the visit', () async {
    final ready = await readyDraft();
    await expectLater(sign('v-sunita', 1), refused('draft_changed'));
    final signed = await sign('v-sunita', ready.version);
    expect((signed.signedAt, signed.audioDeletedAt), (h.clock.now(), h.clock.now()));
    final day = await h.load(clinicDayProvider);
    expect((day.seen, day.queue.first.id), (7, 'v-arjun'));
    expect((await h.load(sharedPatientPageProvider('pt-sunita'))).visitId, isNull);

    await expectLater(clinic.sign('v-sunita', version: ready.version, key: 'k'), refused('visit_signed'));
    await expectLater(clinic.takeNext('v-sunita'), refused('visit_signed'));
    await expectLater(clinic.setRecordingConsent('v-sunita', agreed: false), refused('visit_signed'));
    await expectLater(clinic.saveDraft('v-sunita', _draft(const [])), refused('visit_signed'));
  });

  test('the patient has a visit from the signature on, with exactly what was signed', () async {
    await expectLater(h.load(myVisitProvider('v-kavya')), refused('visit_not_found'));
    final draft = await clinic.saveDraft('v-kavya', _draft(const [], tests: ['Lipid profile'], advice: 'Rest'));
    final signed = await sign('v-kavya', draft.version);
    expect(signed.audioDeletedAt, isNull);
    final visit = await h.load(myVisitProvider('v-kavya'));
    expect(visit.medicines, isEmpty);
    expect(visit.tests, ['Lipid profile']);
    expect(visit.advice!.words.original, 'Rest');
    expect(visit.testsDueOn, Day(2026, 9, 12));
    expect(visit.nextVisitAt, DateTime.utc(2026, 6, 26, 8));
    final sharing = await h.load(myVisitSharingProvider('v-kavya'));
    expect((sharing.shares.length, sharing.followUp.agreed), (0, false));

    final sunita = await readyDraft();
    await sign('v-sunita', sunita.version);
    final names = (await h.load(myVisitProvider('v-sunita'))).medicines.map((m) => m.medicine.name);
    expect(names, ['Glimepiride', 'Metformin', 'Telmisartan']);
  });

  test('a call or a message leaves a reply open, only done closes it', () async {
    await expectLater(clinic.noteCall('nobody'), refused('reply_not_found'));
    expect((await clinic.noteCall('r-arjun')).calledAt, h.clock.now());
    await expectLater(clinic.writeTo('r-arjun', ' ', key: 'k1'), refused('message_empty'));
    final written = await clinic.writeTo('r-arjun', 'Please rest.', key: 'k2');
    expect((written.messages.last.sender, written.messages.last.text), (ClinicMessageSender.doctor, 'Please rest.'));

    Future<Iterable<String>> replies() async => (await h.load(followUpsProvider)).replies.map((r) => r.id);
    expect(await replies(), ['r-arjun', 'r-sunita']);
    expect((await clinic.setReplyDone('r-arjun', done: true)).doneAt, h.clock.now());
    expect(await replies(), ['r-sunita', 'r-arjun']);
    expect((await clinic.setReplyDone('r-arjun', done: false)).doneAt, isNull);
    expect(await replies(), ['r-arjun', 'r-sunita']);
    await clinic.setReplyDone('r-arjun', done: true);
    h.clock.skip(const Duration(days: 8));
    h.app.invalidate(followUpsProvider);
    expect(await replies(), ['r-sunita']);
  });

  test('an offered visit holds a time, and joins the queue with a yes', () async {
    final offered = (await clinic.offerVisit('r-sunita', key: 'k')).offeredVisit!;
    expect((offered.startsAt, offered.answer), (DateTime.utc(2026, 6, 12, 8, 45), VisitOfferAnswer.waiting));
    expect((await h.load(clinicDayProvider)).nextFreeAt, DateTime.utc(2026, 6, 12, 9));
    await expectLater(clinic.offerVisit('r-sunita', key: 'k2'), refused('already_offered'));

    h.clock.skip(const Duration(minutes: 1));
    h.app.invalidate(followUpsProvider);
    h.app.invalidate(clinicDayProvider);
    final reply = (await h.load(followUpsProvider)).replies.last;
    expect((reply.offeredVisit!.answer, reply.doneAt), (VisitOfferAnswer.accepted, null));
    final place = (await h.load(clinicDayProvider)).queue.last;
    expect((place.name, place.startsAt, place.here), ('Sunita Deshmukh', offered.startsAt, false));
    expect((await visit(place.id)).allergies.names, ['penicillin']);
  });

  test('late in the day there is no time to offer', () async {
    h.clock.skip(const Duration(hours: 5));
    await expectLater(clinic.offerVisit('r-arjun', key: 'k'), refused('no_time_today'));
  });

  test('refills are approved all together or not at all', () async {
    await expectLater(clinic.approveRefills([]), refused('none_chosen'));
    await expectLater(clinic.approveRefills(['rf-1', 'nobody']), refused('refill_not_found'));
    Future<int> open() async =>
        (await h.load(followUpsProvider)).refillRequests.where((r) => r.approvedAt == null).length;
    expect(await open(), 2);
    expect(await clinic.approveRefills(['rf-1', 'rf-2']), hasLength(2));
    expect(await open(), 0);
  });

  test('who is on track is marked as read once', () async {
    final group = (await h.load(followUpsProvider)).onTrack.single;
    final read = await clinic.readOnTrack(group);
    h.clock.skip(const Duration(minutes: 5));
    expect((await clinic.readOnTrack(group)).readAt, read.readAt);
    expect((await h.load(followUpsProvider)).onTrack.single.readAt, read.readAt);
  });

  test('a check-in reaches the doctor every time, worse ones first', () async {
    const better = SendCheckInRequest(feeling: CheckInFeeling.better, symptoms: []);
    const worse = SendCheckInRequest(feeling: CheckInFeeling.worse, symptoms: [CheckInSymptom.dizzy], note: 'Chakkar');
    await mine.sendCheckIn('v-sunita', better, key: 'k1');
    await mine.sendCheckIn('v-sunita', worse, key: 'k2');
    expect((await h.load(myVisitProvider('v-sunita'))).checkIn.answer!.note, 'Chakkar');
    final replies = (await h.load(followUpsProvider)).replies;
    expect(replies.map((r) => r.flag.toJson()), [
      'possible_red_flag',
      'possible_red_flag',
      'please_review',
      'please_review',
    ]);
    final (last, first) = (replies[1], replies.last);
    expect((last.name, last.phone), ('Sunita Deshmukh', '+910000000052'));
    expect(last.startedMedicines, ['Glimepiride']);
    expect((last.words!.original, last.messages.single.text), ('Chakkar', 'Chakkar'));
    expect((first.feeling, first.words, first.messages.length), (CheckInFeeling.better, null, 0));
    await expectLater(mine.sendCheckIn('nobody', better, key: 'k3'), refused('visit_not_found'));
  });

  test('a share covers less, never more, and ends when it is withdrawn', () async {
    Future<MyVisitShare> cover(String share, List<RecordKind> kinds) => mine.changeShare('v-sunita', share, kinds);
    expect((await cover('sh-clinic', [RecordKind.prescription])).kinds, [RecordKind.prescription]);
    await expectLater(cover('sh-clinic', []), refused('kinds_empty'));
    await expectLater(cover('sh-clinic', [RecordKind.invoice]), refused('more_than_asked'));
    await expectLater(cover('sh-lab', [RecordKind.prescription]), refused('more_than_asked'));

    expect((await h.load(sharedPatientPageProvider('pt-sunita'))).measures, isNotEmpty);
    expect((await mine.withdrawShare('v-sunita', 'sh-clinic')).withdrawnAt, h.clock.now());
    await expectLater(h.load(sharedPatientPageProvider('pt-sunita')), refused('page_not_shared'));
    await expectLater(cover('sh-clinic', [RecordKind.prescription]), refused('share_not_found'));
    expect((await h.load(myVisitSharingProvider('v-sunita'))).shares.single.id, 'sh-lab');
    h.clock.skip(const Duration(days: 7));
    await expectLater(mine.withdrawShare('v-sunita', 'sh-lab'), refused('share_not_found'));
  });

  test('a page of somebody else, or one that has ended, is not shared', () async {
    await expectLater(h.load(sharedPatientPageProvider('pt-arjun')), refused('page_not_shared'));
    h.clock.skip(const Duration(days: 10));
    await expectLater(h.load(sharedPatientPageProvider('pt-sunita')), refused('page_not_shared'));
  });

  test('who stopped messages gets none from the clinic, and can still write', () async {
    expect((await mine.setFollowUp('v-sunita', agreed: false)).agreed, isFalse);
    expect((await h.load(myVisitSharingProvider('v-sunita'))).followUp.agreed, isFalse);
    await expectLater(clinic.writeTo('r-sunita', 'Hello', key: 'k1'), refused('follow_up_off'));
    await expectLater(clinic.offerVisit('r-sunita', key: 'k2'), refused('follow_up_off'));
    await mine.sendCheckIn(
      'v-sunita',
      const SendCheckInRequest(feeling: CheckInFeeling.same, symptoms: []),
      key: 'k3',
    );
    expect((await h.load(followUpsProvider)).replies, hasLength(3));
    await mine.setFollowUp('v-sunita', agreed: true);
    await clinic.writeTo('r-sunita', 'Hello', key: 'k4');
  });

  test('the sample chat asks a question, and danger signs come with every answer', () async {
    final asked = (await h.load(sampleChatProvider)).messages.single;
    expect(asked.choices, hasLength(3));
    expect(asked.choices!.every((c) => c.then.any((m) => m.text.contains('112'))), isTrue);
  });
}
