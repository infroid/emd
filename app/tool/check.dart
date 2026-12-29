import 'dart:convert';
import 'dart:io';

/// Everything that has to pass before a change is done: format, analyse, language files, contract, and all tests.
///
/// `dart run tool/check.dart` checks all of it, `dart run tool/check.dart patient emd_ui` only the tests of these. Parts run side by side.
Future<void> main(List<String> only) async {
  final watch = Stopwatch()..start(), wrong = <String>[];
  Future<void> step(String name, String command, List<String> args, {String? folder}) async {
    final run = await Process.run(command, args, workingDirectory: folder, stdoutEncoding: utf8, stderrEncoding: utf8);
    stdout.writeln('${run.exitCode == 0 ? 'fine ' : 'WRONG'} $name (${watch.elapsed.inSeconds} s)');
    if (run.exitCode != 0) wrong.add('── $name ──\n${_end('${run.stdout}${run.stderr}')}');
  }

  final tests = _tests().where((t) => only.isEmpty || only.contains(t.split('/').last)).toList();
  // the analyser takes most of the memory, so it runs before the tests
  await Future.wait([
    step('format', 'dart', ['format', '--output=none', '--set-exit-if-changed', 'apps', 'packages', 'tool']),
    step('words', 'dart', ['run', 'tool/words.dart', '--check']),
    step('contract', 'dart', ['run', 'tool/contract.dart', '--check']),
    step('analyse', 'dart', ['analyze', '--fatal-infos', '.']),
  ]);
  final waiting = [...tests];
  Future<void> worker() async {
    while (waiting.isNotEmpty) {
      final folder = waiting.removeAt(0);
      await step('tests of $folder', 'flutter', ['test', '--reporter', 'failures-only'], folder: folder);
    }
  }

  await Future.wait([for (var i = 0; i < (Platform.numberOfProcessors / 2).ceil(); i++) worker()]);
  if (wrong.isEmpty) return;
  stderr.writeln('\n${wrong.join('\n\n')}');
  exit(1);
}

/// The large ones first, so that nothing waits for them at the end.
List<String> _tests() => [
  for (final group in ['apps', 'packages'])
    for (final folder in Directory(group).listSync().whereType<Directory>())
      if (Directory('${folder.path}/test').existsSync()) folder.path,
];

/// The last lines, where the reason stands.
String _end(String text) {
  final lines = text.trimRight().split('\n');
  return lines.skip(lines.length > 60 ? lines.length - 60 : 0).join('\n');
}
