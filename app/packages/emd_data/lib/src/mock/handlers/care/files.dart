import '../../mock_server.dart';

final Map<String, Handler> filesHandlers = {'uploadCareFile': _upload};

const _types = {'image/jpeg', 'image/png', 'image/heic', 'application/pdf'};
const _mostBytes = 25 * 1024 * 1024;

Map<String, Json> _files(MockCall c) => c.server.keep('careFiles', () => <String, Json>{});

/// A file from an earlier upload. Refuses when there is none with this id.
Json takeFile(MockCall c, Object? id) => _files(c)[id] ?? (throw const No.notFound('file_not_found'));

Json fileRef(String id, String name, String mime, int bytes) => {
  'id': id,
  'name': name,
  'mime': mime,
  'bytes': bytes,
  'url': 'https://files.example.com/$id',
};

Object? _upload(MockCall c) {
  final file = c.body['file'] as Json, mime = '${file['mime']}', bytes = file['bytes'] as int;
  if (!_types.contains(mime)) throw const No('file_type_not_allowed', status: 415);
  if (bytes > _mostBytes) throw const No('file_too_large', status: 413);
  if (bytes == 0) throw const No('file_unreadable', status: 422);
  final id = c.server.newId('f');
  return _files(c)[id] = fileRef(id, '${file['name'] ?? id}', mime, bytes);
}
