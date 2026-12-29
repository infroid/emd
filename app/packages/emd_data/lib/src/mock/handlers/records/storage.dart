import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../mock_server.dart';
import 'drafts.dart';

/// The storage behind the `uploadUrl` of a draft. It is no operation of the contract, so it has its own small network.
class MockStorage implements HttpClientAdapter {
  MockStorage(this.server);
  final MockServer server;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancelled) async {
    final MockSwitches(:delay, :offline, :failing) = server.switches;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (offline) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    final bytes = BytesBuilder(copy: false);
    await body?.forEach(bytes.add);
    final draft = draftsOf(server)[options.uri.pathSegments.last];
    if (failing || draft == null) return ResponseBody.fromString('', failing ? 500 : 404);
    _keep(draft, options.contentType, bytes.takeBytes());
    return ResponseBody.fromString('', 200);
  }

  void _keep(Draft draft, String? mime, Uint8List bytes) {
    final id = draft.shown['id'];
    final inPdf = RegExp(r'/Type\s*/Page\b').allMatches(latin1.decode(bytes)).length;
    // What is read is always the sample, and that has two pages.
    draft.pages = inPdf > 2 ? inPdf : 2;
    draft.shown['file'] = {
      'id': '$id-original',
      'name': draft.fileName,
      'mime': mime,
      'bytes': bytes.length,
      'url': 'https://files.example.com/$id',
    };
  }

  @override
  void close({bool force = false}) {}
}
