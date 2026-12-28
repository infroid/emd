import 'dart:io';

import 'package:yaml/yaml.dart';

const methods = ['get', 'post', 'put', 'patch', 'delete'];

/// One call of the API, as the mock and the check of the samples need it.
typedef Call = ({
  String id,
  String area,
  String method,
  String path,
  int status,
  bool open,
  Map<String, Object?>? schema,
});

/// Puts `contract/parts/*.yaml` into one OpenAPI document.
Map<String, Object?> bundle(Directory parts) {
  final paths = <String, Object?>{}, components = <String, Map<String, Object?>>{}, tags = <String>[];
  final files = parts.listSync().whereType<File>().where((f) => f.path.endsWith('.yaml')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final name = file.uri.pathSegments.last, part = _plain(loadYaml(file.readAsStringSync(), sourceUrl: file.uri));
    final doc = part! as Map<String, Object?>;
    if (doc['paths'] case final Map<String, Object?> own) {
      tags.add(name.split('.').first);
      for (final MapEntry(:key, :value) in own.entries) {
        final there = paths.putIfAbsent(key, () => <String, Object?>{})! as Map<String, Object?>;
        for (final MapEntry(key: method, value: call) in (value! as Map<String, Object?>).entries) {
          if (there.containsKey(method)) throw StateError('$method $key is in two parts, the second is $name');
          there[method] = call;
        }
      }
    }
    for (final MapEntry(key: kind, value: entries) in (doc['components']! as Map<String, Object?>).entries) {
      final there = components.putIfAbsent(kind, () => {});
      for (final MapEntry(key: id, :value) in (entries! as Map<String, Object?>).entries) {
        if (there.containsKey(id)) throw StateError('$kind/$id is in two parts, the second is $name');
        there[id] = value;
      }
    }
  }
  components['securitySchemes'] = {
    'session': {'type': 'http', 'scheme': 'bearer'},
  };
  return {
    'openapi': '3.0.3',
    'info': {
      'title': 'EaseMyDisease',
      'version': '0.1.0',
      'description': 'Made by app/tool/contract.dart from contract/parts. Do not edit. All sample data is invented.',
    },
    'servers': [
      {'url': '/'},
    ],
    'security': [
      {'session': <Object?>[]},
    ],
    'tags': [
      for (final t in tags) {'name': t},
    ],
    'paths': paths,
    'components': components,
  };
}

/// Every call, with the schema of its answer.
List<Call> callsOf(Map<String, Object?> api) => [
  for (final MapEntry(key: path, value: item) in (api['paths']! as Map<String, Object?>).entries)
    for (final MapEntry(key: method, value: call) in (item! as Map<String, Object?>).entries)
      if (methods.contains(method)) _call(path, method, call! as Map<String, Object?>),
];

Call _call(String path, String method, Map<String, Object?> call) {
  final MapEntry(key: code, value: answer) = (call['responses']! as Map<String, Object?>).entries.singleWhere(
    (r) => r.key.startsWith('2'),
  );
  final content = (answer! as Map<String, Object?>)['content'] as Map<String, Object?>?;
  return (
    id: call['operationId']! as String,
    area: (call['tags']! as List<Object?>).single! as String,
    method: method.toUpperCase(),
    path: path,
    status: int.parse(code),
    open: switch (call['security']) {
      final List<Object?> asked => asked.isEmpty,
      _ => false,
    },
    schema: (content?['application/json'] as Map<String, Object?>?)?['schema'] as Map<String, Object?>?,
  );
}

/// YAML nodes as plain maps and lists. A reference into another part becomes one into the bundle.
Object? _plain(Object? node) => switch (node) {
  YamlMap() => {
    for (final e in node.entries) '${e.key}': e.key == r'$ref' ? _here(e.value as String) : _plain(e.value),
  },
  YamlList() => [for (final v in node) _plain(v)],
  _ => node,
};

String _here(String ref) => ref.substring(ref.indexOf('#'));
