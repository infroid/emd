import 'dart:math';

import 'package:dio/dio.dart';
import 'package:emd_api/emd_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../clock.dart';
import '../mock/mock_adapter.dart';
import '../mock/mock_server.dart';
import 'failure.dart';

/// `mock` answers on the phone itself. An address (`--dart-define=EMD_API=https://…`) goes to a real server.
const _address = String.fromEnvironment('EMD_API', defaultValue: 'mock');
const usesMock = _address == 'mock';

/// The pretend server, with its switches for slow, offline, failing and empty. Only there while [usesMock] is true.
final mockServerProvider = Provider<MockServer>((ref) => MockServer(clock: ref.watch(clockProvider)));

/// Who is signed in. Null before sign-in and after signing out.
final sessionProvider = NotifierProvider<SessionKeeper, String?>(SessionKeeper.new);

class SessionKeeper extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String token) => state = token;
  void close() => state = null;
}

/// The client that is generated from `contract/`. Only the files in `areas/` use it, screens never do.
final apiProvider = Provider<EmdApi>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: usesMock ? 'https://mock.example.com' : _address,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );
  if (usesMock) dio.httpClientAdapter = MockAdapter(ref.watch(mockServerProvider));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = ref.read(sessionProvider);
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        handler.next(options);
      },
      onError: (error, handler) {
        final failure = Failure.from(error);
        if (failure is SignedOut) ref.read(sessionProvider.notifier).close();
        handler.next(failure is Failure ? error.copyWith(error: failure) : error);
      },
    ),
  );
  ref.onDispose(dio.close);
  return EmdApi(dio);
});

/// Runs one call and throws a [Failure] when it did not work.
Future<T> ask<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on DioException catch (e, stack) {
    Error.throwWithStackTrace(Failure.from(e), stack);
  }
}

final _dice = Random.secure();

/// A new key for one thing the person asks for: a payment, a booking, an alarm. Make it when the sheet opens and keep it for
/// every retry, then the server never does the same thing twice.
String newKey() => List.generate(16, (_) => _dice.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
