import 'package:dio/dio.dart';
import 'package:emd_api/emd_api.dart' show Problem;

/// Why a call did not work, in the few kinds a screen has an answer for.
sealed class Failure implements Exception {
  const Failure();

  /// Turns whatever a call threw into one of the kinds. An error in our own code stays what it is.
  static Object from(Object error) => switch (error) {
    Failure() => error,
    DioException(error: final Failure f) => f,
    DioException(type: DioExceptionType.badResponse, response: final r?) => _answered(r),
    DioException(type: DioExceptionType.cancel) => const CallCancelled(),
    DioException(
      type: DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout,
    ) =>
      const TooSlow(),
    DioException(type: DioExceptionType.connectionError) => const Offline(),
    _ => error,
  };

  static Failure _answered(Response<dynamic> r) {
    final data = r.data;
    if (data is Map<String, dynamic> && data['code'] is String) {
      final p = Problem.fromJson(data);
      return p.code == 'signed_out' ? const SignedOut() : Refused(p.code, p.fields ?? const {});
    }
    return const ServerDown();
  }
}

/// No connection. What is saved on the phone can still be shown.
class Offline extends Failure {
  const Offline();
}

/// The server did not answer in time. What was asked may or may not have happened.
class TooSlow extends Failure {
  const TooSlow();
}

/// The server has a fault of its own.
class ServerDown extends Failure {
  const ServerDown();
}

/// The session is over on this phone.
class SignedOut extends Failure {
  const SignedOut();
}

/// The screen was left before the answer came.
class CallCancelled extends Failure {
  const CallCancelled();
}

/// The server understood, and said no. [code] is listed with the operation in `contract/parts/`.
class Refused extends Failure {
  const Refused(this.code, [this.fields = const {}]);
  final String code;

  /// Field name to error code, for a form.
  final Map<String, String> fields;

  @override
  String toString() => 'Refused($code${fields.isEmpty ? '' : ', $fields'})';
}
