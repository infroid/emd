import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

final _photo = Uint8List(1200);
const _hba1c = DoctorViewNote(kind: DoctorViewNoteKind.testDue, about: 'hba1c', days: []);

ShareDoctorViewRequest _page({
  String doctor = 'rao',
  DoctorViewFormat format = DoctorViewFormat.link,
  int hours = 24,
  List<DoctorViewNote> notes = const [_hba1c],
}) => ShareDoctorViewRequest(
  doctorId: doctor,
  format: format,
  hours: hours,
  page: DoctorViewPage(
    period: DateRange(from: Day(2026, 5, 22), to: Day(2026, 6, 12)),
    measures: const [],
    notes: notes,
  ),
);

StartReimbursementRequest _bill(
  String file, {
  String policy = 'pol1',
  String title = 'Lipid panel',
  int paise = 90000,
}) => StartReimbursementRequest(
  policyId: policy,
  title: title,
  provider: 'Bluebird Labs',
  amountPaise: paise,
  billFileIds: [file],
);

RequestPreApprovalRequest _stay(Day day, {String hospital = 'hilltop'}) => RequestPreApprovalRequest(
  policyId: 'pol1',
  hospitalId: hospital,
  treatment: 'Planned knee surgery',
  plannedOn: day,
);

void main() {
  late Harness h;
  late CareRepository care;
  late RightsRepository rights;
  setUp(() {
    h = Harness();
    care = h.read(careRepository);
    rights = h.read(rightsRepository);
  });

  Future<String> upload([String name = 'Bill.jpg']) async => (await care.uploadFile(name, _photo)).id;

  Future<List<SupportMessage>> chat() async {
    h.app
      ..listen(supportMessagesProvider, (_, _) {})
      ..invalidate(supportMessagesProvider);
    return (await h.read(supportMessagesProvider.future)).items;
  }

  group('claims', () {
    test('a bill becomes a claim on top of the list, and only once', () async {
      final file = await upload();
      final claim = await care.startReimbursement(_bill(file), key: 'k1');
      expect((await care.startReimbursement(_bill(file), key: 'k1')).id, claim.id);
      expect(
        (claim.kind, claim.status, claim.startedOn),
        (ClaimKind.reimbursement, ClaimStatus.inReview, Day(2026, 6, 12)),
      );
      expect(claim.documents.single.file?.name, 'Bill.jpg');
      expect((await h.load(claimsProvider)).map((c) => c.reference), ['CLM-4531', 'CLM-4520', 'CLM-4512', 'CLM-4471']);
      await expectLater(care.startReimbursement(_bill(file), key: 'k2'), refused('bill_already_claimed'));
      final visit = await care.startReimbursement(_bill(await upload(), title: 'Consultation'), key: 'k3');
      expect(visit.kind, ClaimKind.outpatient);
    });

    test('a claim needs its fields, a file that was sent and a policy in force', () async {
      await expectLater(
        care.startReimbursement(_bill('f-none', title: ' ', paise: 0), key: 'k1'),
        refused('invalid_fields', {'title': 'required', 'amountPaise': 'required'}),
      );
      await expectLater(care.startReimbursement(_bill('f-none'), key: 'k2'), refused('file_not_found'));
      final file = await upload();
      await expectLater(care.startReimbursement(_bill(file, policy: 'pol9'), key: 'k3'), refused('policy_not_active'));
      h.clock.skip(const Duration(days: 293));
      await expectLater(care.startReimbursement(_bill(file), key: 'k4'), refused('policy_not_active'));
    });

    test('a planned stay is asked for once, in a cashless hospital, on a day to come in India', () async {
      final claim = await care.requestPreApproval(_stay(Day(2026, 6, 12)), key: 'k1');
      expect((claim.kind, claim.provider, claim.amountPaise), (ClaimKind.cashless, 'Hilltop Hospital', null));
      expect((await h.load(claimsProvider)).first.id, claim.id);
      await expectLater(care.requestPreApproval(_stay(Day(2026, 6, 12)), key: 'k2'), refused('already_requested'));
      await expectLater(
        care.requestPreApproval(_stay(Day(2026, 6, 20), hospital: 'riverbend'), key: 'k3'),
        refused('hospital_not_cashless'),
      );
      // 12:30 AM on 13 June in India, still 12 June in UTC.
      h.clock.skip(const Duration(hours: 11, minutes: 25));
      await expectLater(
        care.requestPreApproval(_stay(Day(2026, 6, 12), hospital: 'lakeside'), key: 'k4'),
        refused('day_passed'),
      );
    });

    test('the document the insurer asked for sends the claim back to review', () async {
      final file = await upload('Prescription.png');
      Future<Claim> send(String claim, String document, [String? other]) =>
          care.sendClaimDocument(claim, documentId: document, fileId: other ?? file);
      await expectLater(send('clm9', 'doc3b'), refused('claim_not_found'));
      await expectLater(send('clm1', 'doc1a'), refused('claim_closed'));
      await expectLater(send('clm3', 'doc3a'), refused('document_not_asked'));
      await expectLater(send('clm3', 'doc3b', 'f-none'), refused('file_not_found'));
      await send('clm3', 'doc3b');
      final claim = (await h.load(claimsProvider)).first;
      expect((claim.status, claim.documents.last.file?.id), (ClaimStatus.inReview, file));
      expect(claim.steps[2].doneOn, Day(2026, 6, 12));
      expect((claim.steps.last.kind, claim.steps.last.doneOn), (ClaimStepKind.documentsVerified, null));
      await expectLater(send('clm3', 'doc3b'), refused('document_not_asked'));
    });

    test('a file is a photo or a PDF, not empty and at most 25 MB', () async {
      expect((await care.uploadFile('Scan.heic', _photo)).mime, 'image/heic');
      await expectLater(care.uploadFile('Notes.docx', _photo), refused('file_type_not_allowed'));
      await expectLater(care.uploadFile('Bill.pdf', Uint8List(0)), refused('file_unreadable'));
      await expectLater(care.uploadFile('Bill.pdf', Uint8List(25 * 1024 * 1024 + 1)), refused('file_too_large'));
    });
  });

  group('support', () {
    test('a topic gets a prepared answer a second later', () async {
      final sent = await care.sendSupportMessage(
        const SendSupportMessageRequest(topic: SupportTopic.visit, aboutId: '1'),
      );
      expect((await chat()).map((m) => m.id), [sent.id]);
      h.clock.skip(const Duration(seconds: 1));
      final now = await chat();
      expect(now.map((m) => m.sender), [SupportSender.automatic, SupportSender.me]);
      expect(now.first.sentAt.difference(sent.sentAt), const Duration(seconds: 1));
    });

    test('a message has text, a topic or a file, and is not too long', () async {
      final photo = await care.sendSupportMessage(SendSupportMessageRequest(fileId: await upload()));
      expect(photo.file?.name, 'Bill.jpg');
      Future<void> refuses(SendSupportMessageRequest message, String code) =>
          expectLater(care.sendSupportMessage(message), refused(code));
      await refuses(const SendSupportMessageRequest(text: '  '), 'message_empty');
      await refuses(SendSupportMessageRequest(text: 'a' * 2001), 'message_too_long');
      await refuses(const SendSupportMessageRequest(fileId: 'f-none'), 'file_not_found');
    });

    test('new messages do not drop the older pages that were loaded', () async {
      for (var i = 1; i <= 25; i++) {
        await care.sendSupportMessage(SendSupportMessageRequest(text: 'Message $i'));
      }
      expect(await chat(), hasLength(20));
      await h.read(supportMessagesProvider.notifier).more();
      await care.sendSupportMessage(const SendSupportMessageRequest(text: 'Message 26'));
      final page = await h.read(supportMessagesProvider.future);
      expect(page.items.map((m) => m.text), [for (var i = 26; i >= 1; i--) 'Message $i']);
      expect(page.next, isNull);
    });

    test('one call at a time, to the number of the account', () async {
      expect((await care.askForSupportCall(key: 'k1')).phoneEnding, '0010');
      await expectLater(care.askForSupportCall(key: 'k2'), refused('call_already_asked'));
      h.clock.skip(const Duration(minutes: 30));
      await care.askForSupportCall(key: 'k3');
      h.clock.skip(const Duration(minutes: 30));
      h.server.live<Map<String, dynamic>>('getPerson')['phone'] = '';
      await expectLater(care.askForSupportCall(key: 'k4'), refused('phone_missing'));
    });
  });

  group('data rights', () {
    test('a copy of the data comes a day later, one of each kind at a time', () async {
      final download = await rights.askForDataCopy(DataCopyKind.download, key: 'k1');
      final summary = await rights.askForDataCopy(DataCopyKind.summary, key: 'k2');
      expect((download.dueOn, summary.dueOn), (Day(2026, 6, 14), Day(2026, 6, 19)));
      await expectLater(rights.askForDataCopy(DataCopyKind.download, key: 'k3'), refused('already_in_progress'));
      h.clock.skip(const Duration(days: 1));
      h.app.invalidate(dataRightsProvider);
      final requests = (await h.load(dataRightsProvider)).requests;
      expect(requests.map((r) => (r.reference, r.state, r.files?.length)), [
        (summary.reference, DataRequestState.done, 1),
        (download.reference, DataRequestState.done, 2),
      ]);
      await rights.askForDataCopy(DataCopyKind.download, key: 'k4');
    });

    test('a correction is answered within 90 days', () async {
      final request = await rights.askForCorrection('The report of 2 May is not mine', recordId: 'lipid', key: 'k1');
      expect((request.kind, request.dueOn), (DataRequestKind.correction, Day(2026, 9, 10)));
      expect((await h.load(dataRightsProvider)).requests.single.reference, request.reference);
      await expectLater(rights.askForCorrection(' ', key: 'k2'), refused('invalid_fields', {'what': 'required'}));
      await expectLater(
        rights.askForCorrection('a' * 2001, key: 'k3'),
        refused('invalid_fields', {'what': 'too_long'}),
      );
    });

    test('the nominee is one of the contacts and can be taken out again', () async {
      await rights.setNominee('raj');
      expect((await h.load(dataRightsProvider)).nominee?.name, 'Raj Patel');
      await expectLater(rights.setNominee('nobody'), refused('contact_not_found'));
      expect((await rights.removeNominee()).nominee, isNull);
      expect((await rights.removeNominee()).nominee, isNull);
      expect((await h.load(dataRightsProvider)).nominee, isNull);
    });

    test('a complaint has the due dates of the officer', () async {
      final complaint = MakeComplaintRequest(
        topic: ComplaintTopic.payment,
        text: 'I paid twice.',
        fileId: await upload(),
      );
      final sent = await rights.makeComplaint(complaint, key: 'k1');
      expect((sent.reference, sent.state, sent.answerBy), ('GR-4141', ComplaintState.sent, Day(2026, 6, 27)));
      expect(sent.confirmBy.difference(sent.sentAt), const Duration(hours: 24));
      h.clock.skip(const Duration(hours: 2));
      final first = (await h.load(complaintsProvider)).first;
      expect((first.reference, first.state, first.file?.name), ('GR-4141', ComplaintState.confirmed, 'Bill.jpg'));
      Future<void> refuses(String text, String? file, Matcher as) => expectLater(
        rights.makeComplaint(
          MakeComplaintRequest(topic: ComplaintTopic.other, text: text, fileId: file),
          key: '$text $file',
        ),
        as,
      );
      await refuses('', null, refused('invalid_fields', {'text': 'required'}));
      await refuses('a' * 2001, null, refused('invalid_fields', {'text': 'too_long'}));
      await refuses('Look', 'f-none', refused('file_not_found'));
    });

    test('what is held follows the other areas', () async {
      var held = await h.load(heldDataProvider);
      expect((held.recordCount, held.medicineCount, held.abhaConsentCount), (70, 14, 3));
      await h.read(medicinesRepository).delete('med14');
      h.server.live<Map<String, dynamic>>('getAbha').remove('account');
      h.server.list('listConsents').clear();
      h.app.invalidate(heldDataProvider);
      held = await h.load(heldDataProvider);
      expect((held.medicineCount, held.abhaConsentCount), (13, null));
      // The share with the doctor was also a consent. Now only the share is left.
      expect(
        [
          for (final r in held.receivers)
            if (r.kind == DataReceiverKind.doctor) r.name,
        ],
        ['Dr. Amita Rao'],
      );
    });
  });

  group('sharing', () {
    Future<Iterable<String>> receivers() async => (await h.load(heldDataProvider)).receivers.map((r) => r.name);

    test('an assistant can read after the sign-in, for 7 days', () async {
      await expectLater(rights.connectAiAssistant([]), refused('no_kinds'));
      await rights.connectAiAssistant([RecordKind.wellness]);
      expect((await h.load(aiAssistantsProvider)).map((a) => a.id), ['ai1']);
      h.clock.skip(const Duration(seconds: 10));
      h.app.invalidate(aiAssistantsProvider);
      final added = (await h.load(aiAssistantsProvider)).first;
      expect(added.recordKinds, [RecordKind.wellness]);
      expect(added.endsAt.difference(added.connectedAt), const Duration(days: 7));
      h.clock.skip(const Duration(days: 7));
      h.app.invalidate(aiAssistantsProvider);
      expect(await h.load(aiAssistantsProvider), isEmpty);
    });

    test('a stopped assistant is gone at once', () async {
      expect(await receivers(), contains('Your AI assistant'));
      expect((await rights.stopAiAssistant('ai1')).stoppedAt, h.clock.now());
      expect(await h.load(aiAssistantsProvider), isEmpty);
      expect(await receivers(), isNot(contains('Your AI assistant')));
      await expectLater(rights.stopAiAssistant('ai1'), refused('assistant_not_found'));
    });

    test('while the person signs in to an assistant, the list asks again by itself until it is there', () async {
      final lengths = <int>[];
      h.app.listen(aiAssistantsProvider, (_, now) {
        if (now case AsyncData(:final value, isLoading: false)) lengths.add(value.length);
      });
      await h.read(aiAssistantsProvider.future);
      await rights.connectAiAssistant([RecordKind.wellness]);
      await h.read(aiAssistantsProvider.future);
      h.clock.skip(const Duration(seconds: 10));
      await Future<void>.delayed(const Duration(milliseconds: 6500));
      // Before, after opening the page, and once more when the assistant was there. Then it stops.
      expect(lengths, [1, 1, 2]);
    });

    test('an assistant that is still signing in gets nothing once all sharing was stopped', () async {
      await rights.connectAiAssistant([RecordKind.wellness]);
      h.clock.skip(const Duration(seconds: 5));
      await h.read(personRepository).stopAllSharing();
      h.clock.skip(const Duration(seconds: 10));
      expect(await h.load(aiAssistantsProvider), isEmpty);
    });

    test('every reading of an assistant is in the log of who saw the records', () async {
      final assistant = (await h.load(aiAssistantsProvider)).single;
      final reads = h.server.list('listRecordAccesses').where((a) => a['consentId'] == assistant.id);
      expect(reads, isNotEmpty);
      expect(DateTime.parse(reads.first['at'] as String), assistant.lastReadAt);
    });

    test('a doctor can open the page until the person stops it, and the log says so', () async {
      final view = await rights.shareDoctorView(_page(), key: 'k1');
      expect((view.patient.name, view.patient.age, view.patient.sex), ('Aarav Patel', 35, DoctorViewSex.male));
      expect((view.link != null, view.file), (true, null));
      expect((await h.load(doctorViewsProvider)).single.id, view.id);
      expect(await receivers(), contains(view.doctor.name));
      h.clock.skip(const Duration(minutes: 5));
      expect((await h.load(doctorViewProvider(view.id))).page.notes.single.about, 'hba1c');
      final line = h.server.list('listRecordAccesses').first;
      expect((line['viewerName'], line['accessEndsAt']), (view.doctor.name, '2026-06-13T07:35:00Z'));
      expect((await rights.stopDoctorView(view.id)).stoppedAt, h.clock.now());
      expect(await h.load(doctorViewsProvider), isEmpty);
      await expectLater(h.load(doctorViewProvider(view.id)), refused('view_ended'));
      await expectLater(rights.stopDoctorView(view.id), refused('view_not_found'));
      await expectLater(h.load(doctorViewProvider('dv9')), refused('view_not_found'));
    });

    test('a page ends by itself, also the one a patient shared with the clinic', () async {
      final view = await rights.shareDoctorView(_page(format: DoctorViewFormat.pdf), key: 'k1');
      expect((view.link, view.file?.mime), (null, 'application/pdf'));
      expect((await h.load(doctorViewProvider('dv-sd'))).patient.name, 'Sunita Deshmukh');
      h.clock.skip(const Duration(days: 10));
      h.app.invalidate(doctorViewProvider);
      expect(await h.load(doctorViewsProvider), isEmpty);
      await expectLater(h.load(doctorViewProvider(view.id)), refused('view_ended'));
      await expectLater(h.load(doctorViewProvider('dv-sd')), refused('view_ended'));
    });

    test('a page goes to a checked doctor, holds something, and lasts up to 30 days', () async {
      Future<void> refuses(ShareDoctorViewRequest page, String code, [Map<String, String>? fields]) =>
          expectLater(rights.shareDoctorView(page, key: newKey()), refused(code, fields));
      await refuses(_page(doctor: 'nobody'), 'doctor_not_found');
      await refuses(_page(doctor: 'kavya-reddy'), 'doctor_not_verified');
      await refuses(_page(notes: []), 'page_empty');
      await refuses(_page(hours: 0), 'invalid_fields', {'hours': 'out_of_range'});
      await refuses(_page(hours: 721), 'invalid_fields', {'hours': 'out_of_range'});
      h.server.live<Map<String, dynamic>>('getPerson').remove('birthDate');
      expect((await rights.shareDoctorView(_page(hours: 720), key: 'k')).patient.age, isNull);
    });
  });

  test('help, research, notices and the officer are there to read, some before sign-in', () async {
    expect([for (final p in await h.load(insurancePoliciesProvider)) p.id], ['pol1', 'pol2']);
    expect((await h.load(helpTopicsProvider('hi'))).last.emergency, isTrue);
    expect((await h.load(safetyNoticesProvider('en'))).single.sample, isTrue);
    h.app.listen(researchProvider('en'), (_, _) {});
    expect((await h.read(researchProvider('en').future)).items, hasLength(6));
    final visitor = Harness(signedIn: false);
    expect((await visitor.load(noticeVersionsProvider)).first.validUntil, isNull);
    expect((await visitor.load(grievanceOfficerProvider)).answerWithinDays, 15);
  });
}
