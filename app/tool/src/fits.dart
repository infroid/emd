/// Checks a sample against its schema. Knows exactly what `contract/README.md` allows in a schema, and nothing more.
class Fits {
  Fits(this.api);
  final Map<String, Object?> api;

  /// What is wrong, each with the place in the sample. Empty when all is well.
  List<String> check(Object? value, Map<String, Object?> schema, [String at = r'$']) {
    if (schema[r'$ref'] case final String ref) return check(value, _find(ref), at);
    final wrong = switch (schema['type']) {
      'object' => value is Map<String, Object?> ? _object(value, schema, at) : ['$at: an object is needed'],
      'array' =>
        value is List<Object?>
            ? [for (final (i, v) in value.indexed) ...check(v, schema['items']! as Map<String, Object?>, '$at[$i]')]
            : ['$at: a list is needed'],
      'string' => value is String ? _string(value, schema['format'] as String?, at) : ['$at: words are needed'],
      'integer' => value is int ? const <String>[] : ['$at: a whole number is needed'],
      'number' => value is num ? const <String>[] : ['$at: a number is needed'],
      'boolean' => value is bool ? const <String>[] : ['$at: true or false is needed'],
      final other => ['$at: the schema has the type $other'],
    };
    final allowed = schema['enum'] as List<Object?>?;
    if (allowed != null && !allowed.contains(value)) return [...wrong, '$at: $value is not one of $allowed'];
    return wrong;
  }

  List<String> _object(Map<String, Object?> value, Map<String, Object?> schema, String at) {
    final fields = (schema['properties'] ?? const <String, Object?>{}) as Map<String, Object?>;
    final rest = schema['additionalProperties'];
    return [
      for (final name in (schema['required'] ?? const <Object?>[]) as List<Object?>)
        if (!value.containsKey(name)) '$at: $name is missing',
      for (final MapEntry(key: name, value: v) in value.entries)
        if (fields[name] case final Map<String, Object?> field)
          ...check(v, field, '$at.$name')
        else if (rest is Map<String, Object?>)
          ...check(v, rest, '$at.$name')
        else
          '$at: $name is not in the schema',
    ];
  }

  List<String> _string(String value, String? format, String at) {
    final form = switch (format) {
      'date' => RegExp(r'^\d{4}-\d{2}-\d{2}$'),
      'date-time' => RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$'),
      _ => null,
    };
    if (form == null || (form.hasMatch(value) && DateTime.tryParse(value) != null)) return const [];
    return ['$at: $value is not a $format'];
  }

  Map<String, Object?> _find(String ref) {
    Object? node = api;
    for (final step in ref.substring(2).split('/')) {
      node = (node! as Map<String, Object?>)[step];
    }
    return node! as Map<String, Object?>;
  }
}
