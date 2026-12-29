import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/handlers/records/storage.dart';
import '../net/again.dart';
import '../net/api.dart';
import '../net/paged.dart';
import 'abha.dart';
import 'inbox.dart';
import 'record_shares.dart';
import 'rights.dart';

/// The groups with their counts, the newest result, and when ABHA was last asked.
final recordOverviewProvider = FutureProvider<RecordOverview>(
  (ref) => ask(() => ref.watch(keptApiProvider).records.getRecordOverview()),
);

/// Which records, in which order. Without a category it is all of them.
typedef RecordsQuery = ({RecordCategoryId? category, RecordSort sort});

final recordsProvider = AsyncNotifierProvider.autoDispose.family<RecordsNotifier, Paged<HealthRecord>, RecordsQuery>(
  RecordsNotifier.new,
);

class RecordsNotifier extends KeptPages<HealthRecord> {
  RecordsNotifier(this._query);
  final RecordsQuery _query;

  @override
  Future<Paged<HealthRecord>> load(String? cursor) async {
    final api = ref.read(keptApiProvider).records;
    final page = await ask(() => api.listRecords(category: _query.category, sort: _query.sort, cursor: cursor));
    return Paged(page.items, next: page.next);
  }
}

final recordProvider = FutureProvider.autoDispose.family<HealthRecord, String>(
  (ref, id) => ask(() => ref.watch(keptApiProvider).records.getRecord(recordId: id)),
);

/// A paper that is being added. It loads again by itself while it is read.
final recordDraftProvider = FutureProvider.autoDispose.family<RecordDraft, String>((ref, id) async {
  final draft = await ask(() => ref.watch(apiProvider).records.getRecordDraft(draftId: id));
  if (ref.mounted && draft.state == RecordDraftState.reading) ref.again(const Duration(seconds: 1));
  return draft;
});

/// Files go straight to the storage and not through the API. The address is the permission, so the session is not sent.
final _storage = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(minutes: 5),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  if (usesMock) dio.httpClientAdapter = MockStorage(ref.watch(mockServerProvider));
  ref.onDispose(dio.close);
  return dio;
});

final recordsRepository = Provider(RecordsRepository.new);

/// New records: asked for over ABHA, or a paper the person adds. For a paper: [startDraft], [upload], [read], look at
/// [recordDraftProvider] until it is read, then [save] or [discard].
class RecordsRepository {
  RecordsRepository(this._ref);
  final Ref _ref;
  RecordsClient get _api => _ref.read(apiProvider).records;

  /// Asks all linked hospitals and labs, or only the one with [facilityId].
  Future<RecordOverview> refresh({String? facilityId}) async {
    final overview = await _adds(() => _api.refreshRecords(body: RefreshRecordsRequest(facilityId: facilityId)));
    _ref
      ..invalidate(abhaProvider)
      ..invalidate(abhaFacilitiesProvider)
      ..invalidate(abhaRecordsProvider);
    return overview;
  }

  /// The original, or a PDF made from the record. Its address works for a short time, so ask again each time. A PDF is in the log of
  /// who saw what.
  Future<FileRef> file(String recordId, RecordFileFormat format) async {
    final file = await ask(() => _api.getRecordFile(recordId: recordId, format: format));
    if (format == RecordFileFormat.pdf) _ref.invalidate(recordAccessesProvider);
    return file;
  }

  /// Refused with `file_type_not_supported` or `file_too_large` before anything is sent.
  Future<RecordDraft> startDraft(NewRecordDraftRequest file, {required String key}) =>
      ask(() => _api.createRecordDraft(idempotencyKey: key, body: file));

  /// Sends the file. [onSent] hears how much is out, 0 to 1. When [cancelled] completes, the sending stops with a `CallCancelled`.
  Future<void> upload(
    RecordDraft draft,
    Uint8List bytes, {
    required String mime,
    void Function(double share)? onSent,
    Future<void>? cancelled,
  }) async {
    final token = CancelToken();
    cancelled?.whenComplete(token.cancel).ignore();
    await ask(
      () => _ref
          .read(_storage)
          .put<void>(
            draft.uploadUrl!,
            data: bytes,
            options: Options(contentType: mime),
            cancelToken: token,
            onSendProgress: (sent, total) => onSent?.call(sent / total),
          ),
    );
    _ref.invalidate(recordDraftProvider(draft.id));
  }

  /// After the upload, or once more after it failed.
  Future<RecordDraft> read(String draftId) async {
    final draft = await ask(() => _api.readRecordDraft(draftId: draftId));
    _ref.invalidate(recordDraftProvider(draftId));
    return draft;
  }

  Future<HealthRecord> save(String draftId, SaveRecordDraftRequest checked) =>
      _adds(() => _api.saveRecordDraft(draftId: draftId, body: checked));

  /// Deletes the file and all that was read from it.
  Future<void> discard(String draftId) => ask(() => _api.discardRecordDraft(draftId: draftId));

  Future<T> _adds<T>(Future<T> Function() call) async {
    final done = await ask(call);
    _ref
      ..invalidate(recordOverviewProvider)
      ..invalidate(recordsProvider)
      ..invalidate(bodyPartsProvider)
      ..invalidate(bodyPartProvider)
      ..invalidate(heldDataProvider)
      ..invalidate(searchProvider);
    return done;
  }
}
