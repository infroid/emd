import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/api.dart';
import 'clinic.dart';

/// The page of the clinic on the website, with its free times.
final bookingPageProvider = FutureProvider.autoDispose<BookingPage>(
  (ref) => ask(() => ref.watch(apiProvider).clinic.getBookingPage(clinicId: ref.watch(clinicIdProvider))),
);

/// The code that the patient scans at the desk. Making one ends the one before, so it is kept while it is on the screen.
final visitCodeProvider = FutureProvider.autoDispose.family<VisitCode, String>(
  (ref, visitId) =>
      ask(() => ref.watch(apiProvider).clinic.makeVisitCode(clinicId: ref.watch(clinicIdProvider), visitId: visitId)),
);

final clinicPageRepository = Provider(ClinicPageRepository.new);

/// What somebody does without the app and without an account.
class ClinicPageRepository {
  ClinicPageRepository(this._ref);
  final Ref _ref;
  ClinicClient get _api => _ref.read(apiProvider).clinic;
  String get _clinic => _ref.read(clinicIdProvider);

  /// Refused with `time_taken` when somebody else was faster. Also then the free times load again.
  Future<PageBooking> book(BookFromPageRequest who, {required String key}) =>
      _change(() => _api.bookFromPage(clinicId: _clinic, idempotencyKey: key, body: who));

  Future<PageBooking> cancel(String bookingId) =>
      _change(() => _api.cancelPageBooking(clinicId: _clinic, bookingId: bookingId));

  /// Answers with the id of the visit. Refused with `wrong_year` or `code_ended`.
  Future<String> openCode(String code, {required int birthYear}) async {
    final opened = await ask(
      () => _api.openVisitCode(
        code: code,
        body: OpenVisitCodeRequest(birthYear: birthYear),
      ),
    );
    return opened.visitId;
  }

  Future<PageBooking> _change(Future<PageBooking> Function() call) async {
    try {
      return await ask(call);
    } finally {
      _ref
        ..invalidate(bookingPageProvider)
        ..invalidate(clinicDayProvider);
    }
  }
}
