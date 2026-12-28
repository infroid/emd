import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'mock_server.dart';

/// Stands where the network would be. Everything above it (the generated client, errors, retries) is the real code.
class MockAdapter implements HttpClientAdapter {
  MockAdapter(this.server);
  final MockServer server;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancelled) async {
    final delay = server.switches.delay;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    try {
      final (status, text) = await server.answer(
        options.method,
        options.uri,
        body: _body(options.data),
        key: options.headers['Idempotency-Key'] as String?,
        token: options.headers['Authorization'] as String?,
      );
      return ResponseBody.fromString(
        text == 'null' ? '' : text,
        status,
        headers: {
          Headers.contentTypeHeader: [status < 400 ? Headers.jsonContentType : 'application/problem+json'],
        },
      );
    } on MockOffline {
      throw DioException.connectionError(requestOptions: options, reason: 'offline');
    } on MockLost {
      throw DioException.receiveTimeout(timeout: const Duration(seconds: 20), requestOptions: options);
    }
  }

  static Json _body(Object? data) => switch (data) {
    final FormData form => {
      for (final f in form.fields) f.key: _field(f.value),
      for (final f in form.files)
        f.key: {'name': f.value.filename, 'mime': f.value.contentType?.mimeType, 'bytes': f.value.length},
    },
    final String text => jsonDecode(text) as Json,
    final Map<String, dynamic> map => copy(map) as Json,
    _ => {},
  };

  /// A form sends lists and objects as JSON text.
  static Object? _field(String value) => value.startsWith('[') || value.startsWith('{') ? jsonDecode(value) : value;

  @override
  void close({bool force = false}) {}
}
