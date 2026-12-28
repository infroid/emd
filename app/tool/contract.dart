/// Turns the contract into everything that follows from it. Run it in `app/` after a change in `contract/`.
///
/// 1. puts `contract/parts` into one `contract/openapi.json`
/// 2. checks that every sample in `contract/fixtures` fits its schema
/// 3. writes the data of the mock server, `packages/emd_data/assets/mock.json`
/// 4. generates the client in `packages/emd_api`
///
/// With `--check` it changes nothing and fails when something is out of date.
library;

import 'dart:convert';
import 'dart:io';

import 'src/bundle.dart';
import 'src/fits.dart';

const _contract = '../contract', _mock = 'packages/emd_data/assets/mock.json';

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final api = bundle(Directory('$_contract/parts')), calls = callsOf(api);
  final (samples, wrong) = _samples(api, calls);
  if (wrong.isNotEmpty) _stop('These samples do not fit the contract:\n${wrong.join('\n')}');
  final stale = [
    if (!_write('$_contract/openapi.json', '${const JsonEncoder.withIndent(' ').convert(api)}\n', check))
      'openapi.json',
    if (!_write(_mock, '${jsonEncode({'calls': _routes(calls), 'samples': samples})}\n', check)) _mock,
  ];
  if (stale.isNotEmpty) _stop('Out of date: ${stale.join(', ')}. Run `dart run tool/contract.dart`.');
  final run = await Process.start(Platform.resolvedExecutable, [
    'run',
    'swagger_parser',
    '-f',
    'packages/emd_api/swagger_parser.yaml',
    if (check) '--check',
  ], mode: ProcessStartMode.inheritStdio);
  if (await run.exitCode != 0) _stop('The client in packages/emd_api is ${check ? 'out of date' : 'not generated'}.');
  stdout.writeln('${calls.length} calls, ${samples.values.expand((s) => s.keys).length} samples: fine');
}

/// The samples of each call by their case. The usual one has the case `''`.
(Map<String, Map<String, Object?>>, List<String>) _samples(Map<String, Object?> api, List<Call> calls) {
  final byId = {for (final c in calls) c.id: c}, fits = Fits(api);
  final samples = <String, Map<String, Object?>>{}, wrong = <String>[];
  final files = Directory('$_contract/fixtures').listSync(recursive: true).whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final [id, ...rest] = file.uri.pathSegments.last.split('.');
    final call = byId[id], schema = call?.schema;
    if (schema == null || file.parent.uri.pathSegments.reversed.elementAt(1) != call!.area) {
      wrong.add('${file.path}: no call of this area has this name and an answer');
      continue;
    }
    final value = jsonDecode(file.readAsStringSync());
    wrong.addAll(fits.check(value, schema).map((w) => '${file.path}: $w'));
    samples.putIfAbsent(id, () => {})[rest.length > 1 ? rest.first : ''] = value;
  }
  for (final c in calls) {
    if (c.schema != null && samples[c.id]?[''] == null) wrong.add('${c.area}/${c.id}: has no usual sample');
  }
  return (samples, wrong);
}

List<Map<String, Object?>> _routes(List<Call> calls) => [
  for (final c in calls)
    {'id': c.id, 'area': c.area, 'method': c.method, 'path': c.path, 'status': c.status, if (c.open) 'open': true},
];

/// Writes a file, or with [check] only says whether it is up to date.
bool _write(String path, String words, bool check) {
  final file = File(path), same = file.existsSync() && file.readAsStringSync() == words;
  if (!check && !same) {
    file
      ..createSync(recursive: true)
      ..writeAsStringSync(words);
  }
  return same || !check;
}

Never _stop(String words) {
  stderr.writeln(words);
  exit(1);
}
