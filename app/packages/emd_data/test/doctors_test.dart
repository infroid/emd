import 'dart:async';
import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:emd_data/src/mock/mock_call.dart' show Json;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _today = (doctorId: 'rao', kind: VisitKind.video);
DateTime _june(int day, int hour, int minute) => DateTime.utc(2026, 6, day, hour, minute);
SendDoctorMessageRequest _text(String text) => SendDoctorMessageRequest(text: text);

void main() {
  late Harness h;
  late DoctorsRepository doctors;
  late VisitsRepository visits;
  setUp(() {
    h = Harness();
    doctors = h.read(doctorsRepository);
    visits = h.read(visitsRepository);
  });

  /// Like `h.load`, for a list that is loaded page by page.
  Future<T> list<T>(AsyncNotifierProvider<AsyncNotifier<T>, T> what) {
    h.app.listen(what, (_, _) {});
    return h.read(what.future);
  }

  Future<List<String>> found(DoctorQuery query) async => [
    for (final d in (await list(doctorSearchProvider(query))).items) d.id,
  ];
  Future<List<Visit>> upcoming() async => (await list(visitsProvider(VisitWhen.upcoming))).items;

  /// Time passes, and whoever looks at the order or the chat asks again.
  Future<T> after<T>(Duration time, FutureProvider<T> what) {
    h.clock.skip(time);
    h.app.invalidate(what);
    return h.load(what);
  }

  const second = Duration(seconds: 1);

  Future<Visit> book(VisitKind kind, {String doctorId = 'rao', DateTime? startsAt}) async {
    final order = await visits.hold(doctorId, kind, startsAt: startsAt, key: newKey());
    await visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: newKey());
    final paid = await after(second * 3, visitOrderProvider(order.id));
    return h.load(visitProvider(paid.visitId!));
  }

  group('finding', () {
    test('the list comes page by page and knows how many there are', () async {
      final search = doctorSearchProvider(const DoctorQuery()), first = await list(search);
      expect((first.items.length, first.total, first.freeTodayCount), (20, 83, 49));
      await h.read(search.notifier).more();
      final ids = {for (final d in h.read(search).value!.items) d.id};
      expect(ids, hasLength(40));
    });

    test('every filter fits, and an everyday word finds the speciality', () async {
      final skin = await list(doctorSearchProvider(const DoctorQuery(text: 'Skin')));
      expect({for (final d in skin.items) d.speciality}, {'dermatology'});
      final knee = await list(doctorSearchProvider(const DoctorQuery(text: 'घुटना')));
      expect({for (final d in knee.items) d.speciality}, {'orthopedics'});
      const strict = DoctorQuery(
        kind: VisitKind.voice,
        maxFeePaise: 30000,
        gender: DoctorGender.female,
        degrees: ['DM', 'DNB'],
        minRating: 4.6,
        minYears: 10,
      );
      final few = await list(doctorSearchProvider(strict));
      expect(few.items, isNotEmpty);
      for (final d in few.items) {
        expect(d.fees.firstWhere((f) => f.kind == VisitKind.voice).feePaise, lessThanOrEqualTo(30000), reason: d.id);
        expect((d.gender, d.rating! >= 4.6, d.yearsOfPractice >= 10), (DoctorGender.female, true, true), reason: d.id);
        expect({for (final g in d.degrees) g.name}.intersection({'DM', 'DNB'}), isNotEmpty, reason: d.id);
      }
      expect(await found(const DoctorQuery(languages: ['ta', 'gu'])), ['iyer', 'desai']);
      final free = await list(doctorSearchProvider(const DoctorQuery(freeToday: true, verifiedOnly: true)));
      expect((free.total, free.freeTodayCount), (49, 49));
    });

    test('sorting puts the asked one on top, and the nearest needs a home', () async {
      Future<Doctor> top(DoctorSort sort) async =>
          (await list(doctorSearchProvider(DoctorQuery(speciality: 'cardiology', sort: sort)))).items.first;
      expect((await top(DoctorSort.soonestFree)).id, 'vikram-bhat');
      expect((await top(DoctorSort.nearest)).id, 'sneha-menon');
      expect((await top(DoctorSort.lowestFee)).id, 'arjun-kumar');
      expect((await top(DoctorSort.topRated)).id, 'rao');
      expect((await top(DoctorSort.mostExperience)).id, 'arjun-kumar');
      h.server.live<Json>('getPerson').remove('address');
      await expectLater(found(const DoctorQuery(sort: DoctorSort.nearest)), refused('no_home_address'));
      expect((await h.load(doctorProvider('rao'))).distanceMetres, isNull);
    });

    test('a saved doctor is found among the saved ones', () async {
      const saved = DoctorQuery(savedOnly: true);
      expect(await found(saved), isEmpty);
      await doctors.setSaved('okafor', saved: true);
      expect(await found(saved), ['okafor']);
      expect((await h.load(doctorProvider('okafor'))).saved, isTrue);
      await expectLater(doctors.setSaved('nobody', saved: true), refused('not_found'));
    });

    test('the free times are those of the samples', () async {
      for (final id in ['rao', 'rivera', 'iyer', 'desai', 'okafor']) {
        final days = await h.load(freeTimesProvider((doctorId: id, kind: VisitKind.video)));
        expect(
          [for (final d in days) d.toJson()],
          [
            for (final d in h.server.sample('listFreeTimes', id == 'rao' ? '' : id) as List)
              FreeDay.fromJson(d as Json).toJson(),
          ],
          reason: id,
        );
      }
      await expectLater(
        h.load(freeTimesProvider((doctorId: 'rao', kind: VisitKind.chat))),
        refused('kind_not_offered'),
      );
      expect(await h.load(freeTimesProvider((doctorId: 'kavya-reddy', kind: VisitKind.video))), isEmpty);
    });

    test('only a doctor from the register becomes the main doctor', () async {
      await h.load(shareDoctorsProvider);
      await doctors.chooseMain('okafor');
      expect((await h.load(personProvider)).mainDoctor?.id, 'okafor');
      expect((await h.load(shareDoctorsProvider)).first.id, 'okafor');
      await expectLater(doctors.chooseMain('kavya-reddy'), refused('doctor_not_verified'));
    });
  });

  group('booking', () {
    test('a held time is paid for and becomes one visit', () async {
      final at = _june(12, 11, 0), order = await visits.hold('rao', VisitKind.video, startsAt: at, key: 'h');
      expect((order.price.totalPaise, order.heldUntil), (54900, _june(12, 7, 45)));
      final waiting = await visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: 'p');
      expect((waiting.payment!.state, waiting.visitId), (PaymentState.waiting, null));
      await expectLater(visits.pay(order.id, PaymentMethod.card, key: 'p2'), refused('payment_waiting'));
      expect(await upcoming(), hasLength(2));

      final paid = await after(second * 3, visitOrderProvider(order.id));
      expect((paid.payment!.state, paid.payment!.chargedPaise), (PaymentState.paid, 54900));
      final visit = (await upcoming()).first;
      expect((visit.id, visit.startsAt, visit.joinFrom), (paid.visitId, at, _june(12, 10, 45)));
      expect(visit.share?.kinds, [RecordKind.diagnosticReport]);
      expect((await visits.invoice(visit.id)).name, 'Invoice ${order.number}.pdf');
      await expectLater(visits.pay(order.id, PaymentMethod.upi, key: 'p3'), refused('already_paid'));
      await expectLater(visits.cancelPayment(order.id), refused('already_paid'));
    });

    test('a booked time is a clash with every doctor, and the next free time moves on', () async {
      final visit = await book(VisitKind.video, startsAt: _june(12, 11, 0));
      final time = (await h.load(freeTimesProvider(_today))).first.times.first;
      expect((time.startsAt, time.clash?.visitId), (_june(12, 11, 0), visit.id));
      expect((await h.load(doctorProvider('rao'))).nextFreeAt, _june(12, 11, 45));
      await expectLater(
        visits.hold('rivera', VisitKind.voice, startsAt: _june(12, 11, 0), key: 'k'),
        refused('visit_clash'),
      );
    });

    test('a hold is refused for a taken time, an unverified doctor and a kind they do not offer', () async {
      final at = _june(12, 11, 0);
      await expectLater(
        visits.hold('rao', VisitKind.video, startsAt: _june(12, 11, 10), key: 'k'),
        refused('slot_taken'),
      );
      await expectLater(
        visits.hold('kavya-reddy', VisitKind.video, startsAt: at, key: 'k'),
        refused('doctor_not_verified'),
      );
      await expectLater(
        visits.hold('meera-krishnan', VisitKind.video, startsAt: at, key: 'k'),
        refused('kind_not_offered'),
      );
    });

    test('a visit from a distance needs consent, and a hold ends', () async {
      final order = await visits.hold('rao', VisitKind.chat, key: 'h');
      expect((order.startsAt, order.price.totalPaise), (null, 14800));
      await expectLater(visits.pay(order.id, PaymentMethod.upi, key: 'k'), refused('consent_missing'));
      await expectLater(
        visits.pay(order.id, PaymentMethod.atClinic, remoteConsent: true, key: 'k'),
        refused('method_not_offered'),
      );
      h.clock.skip(const Duration(minutes: 10));
      await expectLater(
        visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: 'k'),
        refused('hold_expired'),
      );
    });

    test('a stopped or failed payment charges nothing, and the same order can be paid again', () async {
      final order = await visits.hold('rao', VisitKind.video, startsAt: _june(13, 5, 0), key: 'h');
      await expectLater(visits.cancelPayment(order.id), refused('no_payment_waiting'));
      await visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: 'p1');
      final stopped = (await visits.cancelPayment(order.id)).payment!;
      expect((stopped.state, stopped.payUrl), (PaymentState.cancelled, null));

      await visits.pay(order.id, PaymentMethod.card, remoteConsent: true, key: 'p2');
      h.server.switches.bankSaysNo = true;
      final failed = (await after(second * 3, visitOrderProvider(order.id))).payment!;
      expect((failed.method, failed.state, failed.chargedPaise), (PaymentMethod.card, PaymentState.failed, 0));

      h.server.switches.bankSaysNo = false;
      await visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: 'p3');
      expect((await after(second * 3, visitOrderProvider(order.id))).visitId, isNotNull);
      expect(await upcoming(), hasLength(3));
    });

    test('while a payment waits the order asks again by itself, then the visits show it', () async {
      final order = await visits.hold('rao', VisitKind.video, startsAt: _june(12, 11, 0), key: 'h');
      await visits.pay(order.id, PaymentMethod.upi, remoteConsent: true, key: 'p');
      expect(await upcoming(), hasLength(2));
      final booked = Completer<void>();
      h.app.listen(visitOrderProvider(order.id), (_, now) {
        if (now.value?.visitId != null && !booked.isCompleted) booked.complete();
      });
      expect((await h.read(visitOrderProvider(order.id).future)).visitId, isNull);
      h.clock.skip(second * 3);
      await booked.future.timeout(const Duration(seconds: 10));
      expect(await upcoming(), hasLength(3));
    });

    test('two orders are there to look at: the one of the next visit, and one to pay', () async {
      final paid = await h.load(visitOrderProvider('vo1')), visit = await h.load(visitProvider('1'));
      expect((paid.visitId, paid.startsAt, paid.payment!.chargedPaise), (visit.id, visit.startsAt, 54900));
      expect((await visits.invoice('1')).name, 'Invoice ${paid.number}.pdf');
      final held = await h.load(visitOrderProvider('vo4'));
      expect((held.payment, held.heldUntil), (null, _june(12, 7, 45)));
    });

    test('paying at the clinic books at once and has no invoice and no refund', () async {
      final order = await visits.hold('rao', VisitKind.inPerson, startsAt: _june(12, 11, 0), key: 'h');
      final visitId = (await visits.pay(order.id, PaymentMethod.atClinic, key: 'p')).visitId!;
      expect((await h.load(visitProvider(visitId))).location, isNotNull);
      await expectLater(visits.invoice(visitId), refused('invoice_not_ready'));
      final payment = (await visits.cancel(visitId)).payment;
      expect((payment.state, payment.refundDueOn), (PaymentState.cancelled, null));
    });
  });

  group('a visit', () {
    test('moves with everything that hangs on its time', () async {
      final moved = await visits.move('1', _june(17, 11, 0), key: 'k');
      expect(moved.toJson(), Visit.fromJson(h.server.sample('moveVisit') as Json).toJson());
      await expectLater(visits.move('1', _june(17, 11, 5), key: 'k2'), refused('slot_taken'));
      await expectLater(visits.move('1', _june(17, 11, 0), key: 'k3'), refused('visit_clash'));
      await expectLater(visits.move('3', _june(17, 11, 0), key: 'k4'), refused('not_upcoming'));
      h.clock.at = _june(17, 9, 1);
      await expectLater(visits.move('1', _june(19, 11, 0), key: 'k5'), refused('too_late'));
      await expectLater(visits.cancel('1'), refused('too_late'));
    });

    test('is cancelled with a refund within 5 days, and a second try is safe', () async {
      final gone = await visits.cancel('1');
      expect(gone.toJson(), Visit.fromJson(h.server.sample('cancelVisit') as Json).toJson());
      expect((await visits.cancel('1')).toJson(), gone.toJson());
      expect([for (final v in await upcoming()) v.id], ['2']);
      expect([for (final v in (await list(visitsProvider(VisitWhen.past))).items) v.id], ['1', '3']);
      await expectLater(visits.cancel('3'), refused('not_upcoming'));
      final time = (await h.load(freeTimesProvider(_today))).expand((d) => d.times).where((t) => t.clash != null);
      expect(time, isEmpty);
    });

    test('by chat has no time, and is free to cancel until the doctor answers', () async {
      final chat = await book(VisitKind.chat);
      expect((await upcoming()).last.id, chat.id);
      await expectLater(visits.move(chat.id, _june(17, 11, 0), key: 'k'), refused('no_fixed_time'));
      await doctors.send('rao', _text('Hello'), key: 'm');
      h.clock.skip(second * 3);
      await expectLater(visits.cancel(chat.id), refused('too_late'));
    });
  });

  group('the call', () {
    test('opens before the visit, waits for the doctor and ends with the visit', () async {
      await expectLater(h.load(callProvider('1')), refused('not_joined'));
      await expectLater(visits.joinCall('2', recordingConsent: false), refused('not_a_video_visit'));
      await expectLater(visits.joinCall('1', recordingConsent: false), refused('too_early'));
      h.clock.at = _june(16, 9, 15);
      final call = await visits.joinCall('1', recordingConsent: false);
      expect((call.state, call.token != null), (CallState.waitingRoom, true));
      final live = await after(second * 2, callProvider('1'));
      expect((live.state, live.token), (CallState.live, null));
      await expectLater(visits.setRecording('1', running: true), refused('no_recording_consent'));
      expect((await after(const Duration(minutes: 35), callProvider('1'))).state, CallState.ended);
      expect((await h.load(visitProvider('1'))).status, VisitStatus.done);
      await expectLater(visits.joinCall('1', recordingConsent: false), refused('not_upcoming'));
    });

    test('is recorded only live and with consent, and coming back stops it', () async {
      h.clock.at = _june(16, 9, 30);
      await visits.joinCall('1', recordingConsent: true);
      await expectLater(visits.setRecording('1', running: true), refused('not_live'));
      h.clock.skip(second * 2);
      final recording = (await visits.setRecording('1', running: true)).recording;
      expect((recording.running, recording.recipient?.id), (true, 'rao'));
      h.clock.skip(const Duration(minutes: 12));
      final back = await visits.joinCall('1', recordingConsent: true);
      expect((back.state, back.recording.running), (CallState.live, false));
    });

    test('is over when nobody came, unless a tester says it is time', () async {
      h.server.switches.anyTime = true;
      await visits.joinCall('1', recordingConsent: false);
      h.server.switches.anyTime = false;
      await visits.move('1', _june(16, 11, 0), key: 'k');
      h.clock.at = _june(16, 11, 10);
      await expectLater(visits.joinCall('1', recordingConsent: false), refused('call_over'));
    });
  });

  group('the chat', () {
    test('a text is read and answered, and older messages stay loaded', () async {
      final chat = doctorMessagesProvider('rao');
      for (var i = 0; i < 20; i++) {
        await doctors.send('rao', _text('Message $i'), key: 'k$i');
      }
      expect((await list(chat)).replyBy, _june(13, 7, 35));
      await h.read(chat.notifier).more();
      expect(h.read(chat).value!.items, hasLength(24));
      h.clock.skip(second * 3);
      h.app.invalidate(chat);
      final now = await list(chat);
      expect((now.items.length, now.next, now.replyBy), (25, null, null));
      expect((now.items.first.from, now.items[1].readAt), (DoctorMessageSender.doctor, _june(12, 7, 35).add(second)));
    });

    test('a record goes with an end, and only this record', () async {
      const lipid = SendDoctorMessageRequest(recordId: 'lipid');
      await expectLater(doctors.send('desai', lipid, key: 'k'), refused('record_end_missing'));
      final until = _june(19, 7, 35), withEnd = SendDoctorMessageRequest(recordId: 'lipid', recordUntil: until);
      final sent = await doctors.send('desai', withEnd, key: 'k2');
      expect((sent.record?.title, sent.record?.until), ('Lipid panel', until));
      h.clock.skip(second * 3);
      final chat = await list(doctorMessagesProvider('desai'));
      expect((chat.items.single.readAt, chat.replyBy), (_june(12, 7, 35).add(second), _june(13, 7, 35)));
      await expectLater(
        doctors.send(
          'desai',
          SendDoctorMessageRequest(recordId: 'x', recordUntil: until),
          key: 'k3',
        ),
        refused('record_not_found'),
      );
    });

    test('nothing to send and an unverified doctor are refused', () async {
      await expectLater(doctors.send('rao', _text('  '), key: 'k'), refused('nothing_to_send'));
      await expectLater(doctors.send('kavya-reddy', _text('Hello'), key: 'k'), refused('doctor_not_verified'));
    });

    test('a file is uploaded first, and only a photo or a short PDF', () async {
      Future<FileRef> upload(String name, String mime, [int bytes = 9]) =>
          doctors.uploadFile('rao', name: name, mime: mime, bytes: Uint8List(bytes));
      final file = await upload('rash.jpg', 'image/jpeg');
      final sent = await doctors.send('rao', SendDoctorMessageRequest(fileId: file.id), key: 'k');
      expect(sent.file?.name, 'rash.jpg');
      await expectLater(upload('note.txt', 'text/plain'), refused('file_type_not_accepted'));
      await expectLater(upload('big.png', 'image/png', 10000001), refused('file_too_big'));
      await expectLater(upload('scan 21 pages.pdf', 'application/pdf'), refused('too_many_pages'));
      await expectLater(
        doctors.send('rao', const SendDoctorMessageRequest(fileId: 'x'), key: 'k2'),
        refused('file_not_found'),
      );
    });
  });

  test('specialities and hints to look first', () async {
    expect((await h.load(specialitiesProvider)).first.id, 'general_medicine');
    expect(await h.load(specialitySuggestionsProvider), hasLength(2));
  });
}
