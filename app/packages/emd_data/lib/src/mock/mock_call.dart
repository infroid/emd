import 'mock_server.dart';

typedef Json = Map<String, dynamic>;

/// Answers one operation. Returns JSON (a map or a list), or null for "no content". Throws [No] to refuse.
typedef Handler = Object? Function(MockCall call);

/// One request as the pretend server sees it.
class MockCall {
  MockCall(this.server, this.id, {this.path = const {}, this.query = const {}, this.body = const {}, this.key});
  final MockServer server;

  /// The operationId of the contract.
  final String id;
  final Map<String, String> path;
  final Map<String, List<String>> query;

  /// The body. For an upload: its fields, and each file as `{name, mime, bytes}`.
  final Json body;

  /// The Idempotency-Key. The server already gives the first answer again for the same key.
  final String? key;

  DateTime get now => server.clock.now();

  /// The first value of a query parameter.
  String? ask(String name) => query[name]?.firstOrNull;
  bool asked(String name) => ask(name) == 'true';
}

/// "No": what the server answers instead, as a `Problem` with a code from the contract.
class No implements Exception {
  const No(this.code, {this.status = 409, this.fields = const {}});
  const No.notFound([this.code = 'not_found']) : status = 404, fields = const {};
  const No.fields(this.fields) : code = 'invalid_fields', status = 422;
  final String code;
  final int status;
  final Map<String, String> fields;
}

/// A moment as the API writes it: `2026-06-12T07:35:00Z`.
String stamp(DateTime at) => '${at.toUtc().toIso8601String().split('.').first}Z';
