import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:emd_data/emd_data.dart';
import 'package:flutter_test/flutter_test.dart';

/// How the real client of the phone reports a bad line. Whether something may have arrived decides what an SOS or a payment may say.
void main() {
  Future<Object> failureOf(int port) async {
    final dio = Dio(BaseOptions(receiveTimeout: const Duration(seconds: 2)));
    try {
      await dio.post<Object?>('http://127.0.0.1:$port/', data: {'a': 1});
      return 'an answer';
    } on DioException catch (e) {
      return Failure.from(e);
    } finally {
      dio.close();
    }
  }

  Future<Object> withServer(void Function(Socket line) then) async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((line) => line.listen((_) => then(line), onError: (_) {}));
    final failure = await failureOf(server.port);
    await server.close();
    return failure;
  }

  test('nobody there: nothing left the phone', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0), port = server.port;
    await server.close();
    expect(await failureOf(port), isA<Offline>());
  });

  test('a line that breaks after the request left is no "offline", because it may have arrived', () async {
    expect(await withServer((line) => line.destroy()), isA<TooSlow>());
    expect(
      await withServer((line) {
        line.setRawOption(RawSocketOption(1, 13, _lingerZero)); // the line is reset and not closed
        line.destroy();
      }),
      isA<TooSlow>(),
    );
  });

  test('no answer in time', () async {
    expect(await withServer((_) {}), isA<TooSlow>());
  });
}

/// `struct linger {1, 0}`, in Linux.
final _lingerZero = (BytesBuilder()..add([1, 0, 0, 0, 0, 0, 0, 0])).toBytes();
