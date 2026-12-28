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
    final DioException e when _broke(e) => const TooSlow(),
    DioException(type: DioExceptionType.connectionError) => const Offline(),
    _ => error,
  };

  /// The line broke once the request had left. It may have arrived, so this is not [Offline]. The errors of the phone are told apart by
  /// their words, because the web does not have their types.
  static bool _broke(DioException e) => switch (e.type) {
    DioExceptionType.connectionError => '${e.error}'.startsWith('HttpException'),
    DioExceptionType.unknown => RegExp(r'^(Http|Socket|Handshake|Tls)Exception').hasMatch('${e.error}'),
    _ => false,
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

/// No connection, so nothing left the phone. What is saved on it can still be shown.
class Offline extends Failure {
  const Offline();
}

/// The server did not answer in time, or the line broke on the way. What was asked may or may not have happened.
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
