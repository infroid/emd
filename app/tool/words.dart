import 'dart:convert';
import 'dart:io';

/// Puts the words of all features into the language files of an app and writes the Dart code for them.
///
/// Every feature keeps its words beside its screens: `features/<name>/words_en.arb` and `words_hi.arb`. A key starts with the name of its
/// feature. Words that several features use are in `shared/words_en.arb`, those of the frame in `app/words_en.arb`.
///
/// `dart run tool/words.dart` does both apps, `dart run tool/words.dart patient` one, `--check` only compares.
Future<void> main(List<String> args) async {
  final check = args.contains('--check'), named = args.where((a) => !a.startsWith('--'));
  var fine = true;
  for (final app in named.isEmpty ? ['patient', 'provider'] : named) {
    fine = await _app(Directory('apps/$app'), check: check) && fine;
  }
  if (!fine) exit(1);
}

Future<bool> _app(Directory app, {required bool check}) async {
  final wrong = <String>[], all = <String, Map<String, Object?>>{};
  for (final language in ['en', 'hi']) {
    final words = all[language] = <String, Object?>{'@@locale': language};
    for (final file in _files(app, language)) {
      final part = jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
          home = file.parent.uri.pathSegments.reversed.skip(1).first;
      for (final MapEntry(:key, :value) in part.entries) {
        final name = key.replaceFirst('@', '');
        if (words.containsKey(key)) wrong.add('${file.path}: $key is already used');
        if (!const {'app', 'shared'}.contains(home) && !name.startsWith(_camel(home))) {
          wrong.add('${file.path}: $key has to start with ${_camel(home)}');
        }
        words[key] = value;
      }
    }
  }
  final english = all['en'] = _inOrder(all['en']!), hindi = all['hi']!;
  wrong.addAll([
    for (final k in hindi.keys)
      if (!english.containsKey(k)) 'hi: $k has no English words',
  ]);
  if (wrong.isNotEmpty) {
    stderr.writeln(wrong.join('\n'));
    return false;
  }
  var same = true;
  for (final MapEntry(key: language, value: words) in all.entries) {
    final file = File('${app.path}/lib/l10n/app_$language.arb'),
        text = '${const JsonEncoder.withIndent('  ').convert(words)}\n';
    if (file.existsSync() && file.readAsStringSync() == text) continue;
    same = false;
    if (!check) {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(text);
    }
  }
  if (check) {
    if (!same) stderr.writeln('${app.path}: the language files are old. Run `dart run tool/words.dart`.');
    return same;
  }
  final done = await Process.run('flutter', ['gen-l10n'], workingDirectory: app.path);
  if (done.exitCode != 0) stderr.writeln('${done.stdout}${done.stderr}');
  final count = english.keys.where((k) => !k.startsWith('@')).length,
      missing = english.keys.where((k) => !hindi.containsKey(k) && !k.startsWith('@')).length;
  stdout.writeln('${app.path}: $count texts, $missing not in Hindi yet');
  return done.exitCode == 0;
}

/// A text with several gaps gets them in the order of the English words: `{name}, room {n}` is `f(name, n)`. Flutter would sort them by
/// name, so a change of a word could swap two arguments without a warning. What a feature says itself in `@key` stays as it is.
Map<String, Object?> _inOrder(Map<String, Object?> words) => {
  for (final MapEntry(:key, :value) in words.entries) ...{
    key: value,
    if (value is String && !words.containsKey('@$key'))
      if (_gaps(value) case final gaps when gaps.length > 1)
        '@$key': {
          'placeholders': {for (final g in gaps) g: <String, Object?>{}},
        },
  },
};

/// The names of the gaps, in order. Between the braces of a `select` or `plural` stands a text of its own, not a gap.
Set<String> _gaps(String text) {
  final gaps = <String>{}, inChoice = <bool>[false];
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '}') inChoice.removeLast();
    if (text[i] != '{') continue;
    if (inChoice.last) {
      inChoice.add(false);
    } else {
      final name = RegExp(r'\w+').matchAsPrefix(text, i + 1)!.group(0)!;
      gaps.add(name);
      inChoice.add(true);
    }
  }
  return gaps;
}

List<File> _files(Directory app, String language) {
  final files = [
    for (final f in Directory('${app.path}/lib').listSync(recursive: true).whereType<File>())
      if (f.uri.pathSegments.last == 'words_$language.arb') f,
  ];
  return files..sort((a, b) => a.path.compareTo(b.path));
}

/// `ai_access` is `aiAccess`.
String _camel(String folder) => folder.replaceAllMapped(RegExp('_([a-z])'), (m) => m.group(1)!.toUpperCase());
