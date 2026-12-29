import 'dart:typed_data';

import 'package:dio/dio.dart' show DioMediaType, MultipartFile;
import 'package:emd_api/emd_api.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/again.dart';
import '../net/api.dart';
import 'person.dart';
import 'record_shares.dart';

/// The most booked first. The app has the everyday words for them, by id.
final specialitiesProvider = FutureProvider<List<Speciality>>(
  (ref) => ask(() => ref.watch(apiProvider).doctors.listSpecialities()),
);

/// Where to look first, from the person's own records. A hint to book, no diagnosis, and its rule is for a clinician to
/// confirm.
final specialitySuggestionsProvider = FutureProvider.autoDispose<List<SpecialitySuggestion>>(
  (ref) => ask(() => ref.watch(apiProvider).doctors.listSpecialitySuggestions()),
);

/// Doctors can be seen by video, by phone and by chat too. Off until their app can take calls: then nothing in the app speaks of it.
final remoteVisitsProvider = Provider<bool>(
  (ref) =>
      usesMock ? ref.watch(mockServerProvider).switches.remoteVisits : const bool.fromEnvironment('EMD_REMOTE_VISITS'),
);

/// What a doctor has to fit. What is left out does not matter.
@immutable
class DoctorQuery {
  const DoctorQuery({
    this.text = '',
    this.speciality,
    this.kind,
    this.freeToday = false,
    this.verifiedOnly = false,
    this.savedOnly = false,
    this.maxFeePaise,
    this.minYears,
    this.city,
    this.gender,
    this.degrees = const [],
    this.languages = const [],
    this.sort = DoctorSort.bestMatch,
  });

  /// Part of a name, hospital, focus area or speciality, or an everyday word such as skin.
  final String text;
  final String? speciality;

  /// One of the cities of an answer or [everywhere]. Null: where the person lives.
  final String? city;
  final VisitKind? kind;
  final bool freeToday, verifiedOnly, savedOnly;
  final int? maxFeePaise, minYears;
  final DoctorGender? gender;

  static const everywhere = 'all';

  /// Any of them fits.
  final List<String> degrees, languages;
  final DoctorSort sort;

  Object get _all => (
    (text, speciality, city, kind, gender, sort),
    (freeToday, verifiedOnly, savedOnly),
    (maxFeePaise, minYears),
    (degrees.join(','), languages.join(',')),
  );

  @override
  bool operator ==(Object other) => other is DoctorQuery && other._all == _all;
  @override
  int get hashCode => _all.hashCode;
}

/// The doctors that fit, how many there are in all, and how many of them can still be booked today. The filter sheet
/// asks with its draft and reads the total. `savedOnly` gives the saved ones.
final doctorSearchProvider = AsyncNotifierProvider.autoDispose.family<DoctorSearchNotifier, DoctorPage, DoctorQuery>(
  DoctorSearchNotifier.new,
);

class DoctorSearchNotifier extends AsyncNotifier<DoctorPage> {
  DoctorSearchNotifier(this._query);
  final DoctorQuery _query;

  @override
  Future<DoctorPage> build() => _load();

  /// Adds the next page. If that fails, the list stays as it is and the error goes to the caller.
  Future<void> more() async {
    final now = state.value;
    if (now?.next == null) return;
    final page = await _load(now!.next);
    state = AsyncData(
      DoctorPage(
        items: [...now.items, ...page.items],
        next: page.next,
        total: page.total,
        freeTodayCount: page.freeTodayCount,
        cities: page.cities,
        city: page.city,
      ),
    );
  }

  Future<DoctorPage> _load([String? cursor]) {
    final q = _query, text = q.text.trim();
    return ask(
      () => ref
          .read(apiProvider)
          .doctors
          .searchDoctors(
            q: text.isEmpty ? null : text,
            speciality: q.speciality,
            kind: q.kind,
            freeToday: q.freeToday ? true : null,
            verifiedOnly: q.verifiedOnly ? true : null,
            savedOnly: q.savedOnly ? true : null,
            maxFeePaise: q.maxFeePaise,
            minYears: q.minYears,
            city: q.city,
            gender: q.gender,
            degree: q.degrees.isEmpty ? null : q.degrees,
            language: q.languages.isEmpty ? null : q.languages,
            sort: q.sort,
            cursor: cursor,
          ),
    );
  }
}

final doctorProvider = FutureProvider.autoDispose.family<Doctor, String>(
  (ref, id) => ask(() => ref.watch(apiProvider).doctors.getDoctor(doctorId: id)),
);

/// The next 7 days, for every kind of visit but a chat. A time with a `clash` cannot be booked.
final freeTimesProvider = FutureProvider.autoDispose.family<List<FreeDay>, ({String doctorId, VisitKind kind})>(
  (ref, visit) => ask(() => ref.watch(apiProvider).doctors.listFreeTimes(doctorId: visit.doctorId, kind: visit.kind)),
);

/// The chat with one doctor, newest message first. It looks for news while an answer is due.
final doctorMessagesProvider = AsyncNotifierProvider.autoDispose
    .family<DoctorMessagesNotifier, DoctorMessagePage, String>(DoctorMessagesNotifier.new);

class DoctorMessagesNotifier extends AsyncNotifier<DoctorMessagePage> {
  DoctorMessagesNotifier(this._doctorId);
  final String _doctorId;

  /// Older messages that were loaded before stay.
  @override
  Future<DoctorMessagePage> build() async {
    final before = state.value, page = await _load();
    if (ref.mounted && page.replyBy != null) ref.again(const Duration(seconds: 3));
    if (before == null || page.next == null) return page;
    final last = before.items.indexWhere((m) => m.id == page.items.last.id);
    return last < 0 ? page : _joined(page, before.items.skip(last + 1), before.next);
  }

  /// Adds older messages. If that fails, the chat stays as it is and the error goes to the caller.
  Future<void> more() async {
    final now = state.value;
    if (now?.next == null) return;
    final page = await _load(now!.next);
    state = AsyncData(_joined(now, page.items, page.next));
  }

  Future<DoctorMessagePage> _load([String? cursor]) =>
      ask(() => ref.read(apiProvider).doctors.listDoctorMessages(doctorId: _doctorId, cursor: cursor));

  static DoctorMessagePage _joined(DoctorMessagePage page, Iterable<DoctorMessage> older, String? next) =>
      DoctorMessagePage(items: [...page.items, ...older], next: next, hours: page.hours, replyBy: page.replyBy);
}

final doctorsRepository = Provider(DoctorsRepository.new);

/// What the person does with a doctor, apart from visits.
class DoctorsRepository {
  DoctorsRepository(this._ref);
  final Ref _ref;
  DoctorsClient get _api => _ref.read(apiProvider).doctors;

  Future<Doctor> setSaved(String doctorId, {required bool saved}) async {
    final doctor = await ask(
      () => _api.setDoctorSaved(
        doctorId: doctorId,
        body: SetDoctorSavedRequest(saved: saved),
      ),
    );
    _ref
      ..invalidate(doctorProvider(doctorId))
      ..invalidate(doctorSearchProvider);
    return doctor;
  }

  /// The one for referrals and shared records. This alone shares nothing. Refused with `doctor_not_verified`.
  Future<DoctorRef> chooseMain(String doctorId) async {
    final doctor = await ask(() => _api.setMainDoctor(body: SetMainDoctorRequest(doctorId: doctorId)));
    _ref
      ..invalidate(personProvider)
      ..invalidate(shareDoctorsProvider);
    return doctor;
  }

  /// A text, a file of [uploadFile], or one record together with the moment until which the doctor can open it.
  Future<DoctorMessage> send(String doctorId, SendDoctorMessageRequest message, {required String key}) async {
    final sent = await ask(() => _api.sendDoctorMessage(doctorId: doctorId, idempotencyKey: key, body: message));
    _ref.invalidate(doctorMessagesProvider(doctorId));
    return sent;
  }

  /// A photo (JPEG, PNG) of 10 MB at most, or a PDF of 25 MB and 20 pages at most. The doctor sees it once a message
  /// names it.
  Future<FileRef> uploadFile(String doctorId, {required String name, required String mime, required Uint8List bytes}) =>
      ask(
        () => _api.uploadMessageFile(
          doctorId: doctorId,
          file: MultipartFile.fromBytes(bytes, filename: name, contentType: DioMediaType.parse(mime)),
        ),
      );
}
