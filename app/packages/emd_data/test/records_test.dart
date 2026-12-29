import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

const _all = (category: null, sort: RecordSort.newest);
const _asRead = SaveRecordDraftRequest(category: RecordCategoryId.labReports, originalOnly: false, checks: []);

void main() {
  late Harness h;
  late RecordsRepository repo;
  late RecordSharesRepository shares;
  setUp(() {
    h = Harness();
    repo = h.read(recordsRepository);
    shares = h.read(recordSharesRepository);
  });

  Future<Paged<HealthRecord>> records([RecordsQuery query = _all]) {
    h.app.listen(recordsProvider(query), (_, _) {});
    return h.read(recordsProvider(query).future);
  }

  Future<List<RecordAccess>> accesses() async {
    h.app.listen(recordAccessesProvider, (_, _) {});
    return (await h.read(recordAccessesProvider.future)).items;
  }

  Future<int?> labReports() async => (await h.load(recordOverviewProvider)).groups.first.categories.first.count;

  /// A paper up to the point where its file has arrived.
  Future<RecordDraft> sent(
    String name, {
    String mime = 'application/pdf',
    String content = 'paper',
    String key = 'k',
  }) async {
    final bytes = Uint8List.fromList(latin1.encode(content));
    final file = NewRecordDraftRequest(fileName: name, mime: mime, bytes: bytes.length);
    final draft = await repo.startDraft(file, key: key);
    await repo.upload(draft, bytes, mime: mime);
    return draft;
  }

  /// A paper that has been read, or could not be.
  Future<RecordDraft> done(String name, {String key = 'k'}) async {
    final draft = await repo.read((await sent(name, key: key)).id);
    h.clock.skip(const Duration(seconds: 4));
    return h.load(recordDraftProvider(draft.id));
  }

  group('lists', () {
    test('come page by page, and the counts follow them', () async {
      final first = await records();
      expect(first.items, hasLength(30));
      final list = h.read(recordsProvider(_all).notifier);
      await list.more();
      await list.more();
      final all = h.read(recordsProvider(_all)).requireValue;
      expect(all.next, isNull);
      expect({for (final r in all.items) r.id}, hasLength(70));
      final counts = [
        for (final g in (await h.load(recordOverviewProvider)).groups)
          for (final c in g.categories) c.count ?? 0,
      ];
      expect(counts.reduce((a, b) => a + b), 70);
    });

    test('show one category, by title', () async {
      final found = (await records((category: RecordCategoryId.biopsies, sort: RecordSort.title))).items;
      expect(found.map((r) => r.title), ['Colon polyp', 'Cytology smear', 'Skin biopsy']);
    });

    test('one record that is not there', () async {
      expect((await h.load(recordProvider('lipid'))).labReport?.values, hasLength(4));
      await expectLater(h.load(recordProvider('nope')), refused('not_found'));
    });
  });

  test('a download is in the log, and what was typed in has no original', () async {
    final before = await accesses();
    expect((await repo.file('allergy-latex', RecordFileFormat.pdf)).name, 'Latex.pdf');
    final after = await accesses();
    expect(after, hasLength(before.length + 1));
    expect((after.first.action, after.first.record?.id), (RecordAccessAction.exported, 'allergy-latex'));
    expect((await repo.file('lipid', RecordFileFormat.original)).name, 'LP-22841.pdf');
    await expectLater(repo.file('allergy-latex', RecordFileFormat.original), refused('no_original'));
    await expectLater(repo.file('nope', RecordFileFormat.pdf), refused('not_found'));
  });

  test('asking the hospitals moves the moment, and needs an ABHA and a linked hospital that answers', () async {
    h.clock.skip(const Duration(hours: 1));
    await repo.refresh(facilityId: 'lakeside');
    expect((await h.load(recordOverviewProvider)).lastSyncedAt, h.clock.now());
    await expectLater(repo.refresh(facilityId: 'nope'), refused('facility_not_linked'));
    final silent = h.server.keep('notAnswering', () => <String>{})..add('lakeside');
    await expectLater(repo.refresh(), refused('facility_not_answering'));
    await repo.refresh(facilityId: 'bluebird');
    silent.add('abdm');
    await expectLater(repo.refresh(), refused('abdm_unreachable'));
    final abha = h.server.live<Map<String, dynamic>>('getAbha');
    (abha['account'] as Map<String, dynamic>)['status'] = 'deactivated';
    await expectLater(repo.refresh(), refused('abha_deactivated'));
    abha.remove('account');
    await expectLater(repo.refresh(), refused('abha_not_linked'));
  });

  group('adding a paper', () {
    test('the reading goes on by itself until it is done', () async {
      final draft = await sent('Report.pdf');
      expect((await h.load(recordDraftProvider(draft.id))).file?.bytes, 5);
      expect((await repo.read(draft.id)).progress, 0);
      h.clock.skip(const Duration(seconds: 2));
      final half = await h.load(recordDraftProvider(draft.id));
      expect((half.state, half.progress, half.uploadUrl), (RecordDraftState.reading, 0.5, null));
      h.clock.skip(const Duration(seconds: 2));
      // The provider asks again on its own.
      final read = Completer<RecordDraft>();
      h.app.listen(recordDraftProvider(draft.id), (_, now) {
        if (now.value?.state == RecordDraftState.read && !read.isCompleted) read.complete(now.value);
      });
      final paper = await read.future;
      expect(paper.fields.where((f) => f.unsure != null), hasLength(2));
      expect((paper.possibleDuplicate?.id, paper.progress), ('lipid', null));
    });

    test('the same key gives the same draft', () async {
      const file = NewRecordDraftRequest(fileName: 'a.pdf', mime: 'application/pdf', bytes: 9);
      expect((await repo.startDraft(file, key: 'k')).id, (await repo.startDraft(file, key: 'k')).id);
    });

    test('a file that is too large, too long or of the wrong type is refused', () async {
      NewRecordDraftRequest file(String mime, int bytes) =>
          NewRecordDraftRequest(fileName: 'a', mime: mime, bytes: bytes);
      await expectLater(repo.startDraft(file('text/plain', 9), key: 'a'), refused('file_type_not_supported'));
      await expectLater(repo.startDraft(file('image/png', 26 << 20), key: 'b'), refused('file_too_large'));
      final long = await sent('Long.pdf', content: '/Type /Pages ${'/Type /Page ' * 21}');
      await expectLater(repo.read(long.id), refused('too_many_pages'));
    });

    test('nothing is read before the file is there, and a stopped upload can go again', () async {
      const file = NewRecordDraftRequest(fileName: 'a.pdf', mime: 'application/pdf', bytes: 3);
      final draft = await repo.startDraft(file, key: 'k'), bytes = Uint8List(3);
      await expectLater(repo.read(draft.id), refused('file_missing'));
      await expectLater(
        repo.upload(draft, bytes, mime: file.mime, cancelled: Future.value()),
        throwsA(isA<CallCancelled>()),
      );
      h.server.switches.offline = true;
      await expectLater(repo.upload(draft, bytes, mime: file.mime), throwsA(isA<Offline>()));
      h.server.switches.offline = false;
      await expectLater(repo.read(draft.id), refused('file_missing'));
      final out = <double>[];
      await repo.upload(draft, bytes, mime: file.mime, onSent: out.add);
      expect(out.last, 1);
      expect((await repo.read(draft.id)).state, RecordDraftState.reading);
      await expectLater(repo.save(draft.id, _asRead), refused('not_read_yet'));
    });

    test('a paper that cannot be read is read again, or kept without its values', () async {
      final draft = await done('unreadable.pdf');
      expect(draft.state, RecordDraftState.failed);
      await expectLater(repo.save(draft.id, _asRead), refused('not_read_yet'));
      await repo.read(draft.id);
      h.clock.skip(const Duration(seconds: 4));
      expect((await h.load(recordDraftProvider(draft.id))).state, RecordDraftState.read);
      final other = await done('unreadable.pdf', key: 'k2');
      const original = SaveRecordDraftRequest(category: RecordCategoryId.labReports, originalOnly: true, checks: []);
      final kept = await repo.save(other.id, original);
      expect((kept.title, kept.state, kept.labReport), ('unreadable', RecordState.originalOnly, null));
    });

    test('a saved paper is on top, counted, and saved once', () async {
      final before = await labReports(), draft = await done('Report.pdf');
      expect((await records()).items.first.id, 'ar1');
      final saved = await repo.save(draft.id, _asRead);
      expect((await repo.save(draft.id, _asRead)).id, saved.id);
      expect((await records()).items.first.id, saved.id);
      expect(await labReports(), before! + 1);
      expect((await h.load(recordOverviewProvider)).newestResult?.id, saved.id);
      expect((await repo.file(saved.id, RecordFileFormat.original)).name, 'Report.pdf');
      await expectLater(repo.read(draft.id), refused('already_saved'));
      await expectLater(repo.discard(draft.id), refused('already_saved'));
    });

    test('each value says how it got here, and only what the lab said keeps its flag', () async {
      final draft = await done('Report.pdf');
      const checks = [
        RecordDraftCheck(fieldId: 'f5', value: '95'),
        RecordDraftCheck(fieldId: 'f6', value: '64'),
        RecordDraftCheck(fieldId: 'f7'),
      ];
      final report = (await repo.save(
        draft.id,
        const SaveRecordDraftRequest(category: RecordCategoryId.labReports, originalOnly: false, checks: checks),
      )).labReport!;
      expect(report.values.map((v) => (v.value, v.entry, v.flag)), [
        ('95', LabValueEntry.correctedByYou, ResultFlag.notReviewed),
        ('64', LabValueEntry.asReported, ResultFlag.normal),
        (null, LabValueEntry.leftBlank, ResultFlag.notReviewed),
        ('3.4', LabValueEntry.asReported, ResultFlag.normal),
      ]);
      expect((report.note, report.noteEntry), (null, LabValueEntry.notChecked));
    });

    test('a day that is wrong and a category with its own page are refused', () async {
      final draft = await done('clear.pdf');
      Future<HealthRecord> save(String day, [RecordCategoryId category = RecordCategoryId.imaging]) => repo.save(
        draft.id,
        SaveRecordDraftRequest(
          category: category,
          originalOnly: false,
          checks: [RecordDraftCheck(fieldId: 'f3', value: day)],
        ),
      );
      await expectLater(save('2026-02-31'), refused('invalid_fields', {'f3': 'not_a_date'}));
      await expectLater(save('2026-06-13'), refused('invalid_fields', {'f3': 'date_in_future'}));
      await expectLater(
        save('2026-06-12', RecordCategoryId.vitals),
        refused('invalid_fields', {'category': 'pick_one'}),
      );
      final saved = await save('2026-06-12');
      expect((saved.kind, saved.labReport, saved.date), (RecordKind.diagnosticReport, null, Day(2026, 6, 12)));
    });

    test('a discarded paper is gone', () async {
      final draft = await done('Report.pdf');
      await repo.discard(draft.id);
      await expectLater(repo.save(draft.id, _asRead), refused('not_found'));
    });
  });

  group('sharing', () {
    ShareRecordsRequest what({
      String doctor = 'rivera',
      List<RecordKind> kinds = const [RecordKind.diagnosticReport],
      Day? from,
      Day? to,
    }) => ShareRecordsRequest(
      doctorId: doctor,
      kinds: kinds,
      dates: DateRange(from: from ?? Day(2026, 6), to: to ?? Day(2026, 6, 12)),
      endsAfter: ShareLength.sevenDays,
    );

    test('is a consent that ends by itself', () async {
      final before = await h.load(consentsProvider);
      final share = await shares.share(what(to: Day(2026, 7)), key: 'k');
      expect(before.map((x) => x.id), isNot(contains(share.id)));
      expect(share.endsAt.difference(share.startedAt), const Duration(days: 7));
      expect(share.dates.to, Day(2026, 6, 12), reason: 'never the days to come');
      expect((await h.load(recordSharesProvider)).map((s) => s.id), [share.id, 'c3']);
      expect((await h.load(consentsProvider)).first.id, share.id);
      h.clock.skip(const Duration(days: 7));
      h.app.invalidate(recordSharesProvider);
      expect(await h.load(recordSharesProvider), isEmpty);
    });

    test('stopped, it is over here and among the consents', () async {
      final stopped = await shares.stop('c3');
      expect(stopped.stoppedAt, h.clock.now());
      expect(await h.load(recordSharesProvider), isEmpty);
      expect((await h.load(consentsProvider)).map((x) => x.id), isNot(contains('c3')));
      h.app.listen(endedConsentsProvider, (_, _) {});
      expect((await h.read(endedConsentsProvider.future)).items.first.id, 'c3');
      h.clock.skip(const Duration(hours: 1));
      expect((await shares.stop('c3')).stoppedAt, stopped.stoppedAt);
      await expectLater(shares.stop('nope'), refused('not_found'));
    });

    test('ended as a consent, it is over here too', () async {
      await h.read(consentsRepository).stop('c3');
      expect(await h.load(recordSharesProvider), isEmpty);
      expect((await shares.stop('c3')).stoppedAt, h.clock.now());
    });

    test('works without ABHA, then it is no consent', () async {
      h.server.live<Map<String, dynamic>>('getAbha').remove('account');
      final share = await shares.share(what(), key: 'k');
      expect(h.server.list('listConsents').map((x) => x['id']), isNot(contains(share.id)));
      expect((await shares.stop(share.id)).stoppedAt, isNotNull);
    });

    test('needs something to share and a doctor who is in the register', () async {
      final day = Day(2026, 6, 11);
      await expectLater(
        shares.share(
          what(from: day, to: day),
          key: 'a',
        ),
        refused('nothing_to_share'),
      );
      await expectLater(shares.share(what(kinds: []), key: 'b'), refused('nothing_to_share'));
      await expectLater(shares.share(what(doctor: 'nope'), key: 'c'), refused('doctor_not_found'));
      await expectLater(shares.share(what(doctor: 'kavya-reddy'), key: 'd'), refused('doctor_not_verified'));
    });

    test('is offered with the main doctor first, then those with a visit', () async {
      expect((await h.load(shareDoctorsProvider)).map((d) => d.id), ['rao', 'rivera', 'desai']);
      final rivera = h.server.list('listVisits')[1]['doctor'];
      h.server.live<Map<String, dynamic>>('getPerson')['mainDoctor'] = rivera;
      h.app.invalidate(shareDoctorsProvider);
      expect((await h.load(shareDoctorsProvider)).map((d) => d.id), ['rivera', 'rao', 'desai']);
    });
  });

  test('an entry is reported once, and never an own one', () async {
    final first = await shares.report('v1');
    h.clock.skip(const Duration(hours: 1));
    expect((await shares.report('v1')).reportedAt, first.reportedAt);
    expect((await accesses()).firstWhere((a) => a.id == 'v1').reportedAt, isNotNull);
    await expectLater(shares.report('v7'), refused('own_access'));
    await expectLater(shares.report('nope'), refused('not_found'));
  });

  test('a body part that is tracked says so everywhere', () async {
    expect(await h.load(bodyPartsProvider), hasLength(BodyPartId.values.length));
    await shares.track(BodyPartId.heart, on: true);
    expect((await h.load(bodyPartProvider(BodyPartId.heart))).tracked, isTrue);
    expect((await h.load(bodyPartsProvider)).where((p) => p.tracked).map((p) => p.id), [BodyPartId.heart]);
  });
}
