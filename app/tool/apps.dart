import 'dart:convert';
import 'dart:io';

/// Makes the four staff apps out of the one code, each with its own name and icon.
///
/// `dart run tool/apps.dart web`           all four, for a browser, in `build/apps/web/<app>`
/// `dart run tool/apps.dart apk 3`         all four, for an Android phone, as build number 3, in `build/apps`
/// `dart run tool/apps.dart web nurse`     one of them
///
/// They hold sample data only, so every build is a preview (`EMD_PREVIEW`). The patient app is built as before, in `apps/patient`.
const _names = {'owner': 'EMD Owner', 'reception': 'EMD Reception', 'doctor': 'EMD Doctor', 'nurse': 'EMD Nurse'};

Future<void> main(List<String> args) async {
  final kind = args.firstOrNull, number = args.map(int.tryParse).nonNulls.firstOrNull;
  final named = args.skip(1).where((a) => int.tryParse(a) == null).toList(),
      wrong = named.where((a) => !_names.containsKey(a));
  if (!const {'web', 'apk'}.contains(kind) || wrong.isNotEmpty || (kind == 'apk' && number == null)) {
    stderr.writeln('Say `web` or `apk <build number>`, then maybe one of ${_names.keys.join(', ')}.');
    exit(64);
  }
  final out = Directory('build/apps').absolute..createSync(recursive: true);
  for (final app in named.isEmpty ? _names.keys : named) {
    kind == 'web' ? await _web(app, '${out.path}/web/$app') : await _apk(app, number!, out.path);
  }
}

Future<void> _web(String app, String to) async {
  await _flutter(['web', '--no-web-resources-cdn', '--output=$to'], app);
  final own = Directory('apps/provider/web_apps/$app');
  for (final file in own.listSync(recursive: true).whereType<File>()) {
    file.copySync('$to${file.path.substring(own.path.length)}');
  }
  final page = File('$to/index.html'), manifest = File('$to/manifest.json');
  page.writeAsStringSync(page.readAsStringSync().replaceAll('EMD Clinic', _names[app]!));
  final about = jsonDecode(manifest.readAsStringSync()) as Map<String, Object?>;
  manifest.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({...about, 'name': _names[app], 'short_name': _names[app]}),
  );
  stdout.writeln('${_names[app]}: $to');
}

Future<void> _apk(String app, int number, String out) async {
  await _flutter(['apk', '--target-platform=android-arm,android-arm64', '--build-number=$number'], app);
  final to = '$out/${_names[app]!.replaceAll(' ', '-')}-build-$number.apk';
  File('apps/provider/build/app/outputs/flutter-apk/app-release.apk').copySync(to);
  stdout.writeln('${_names[app]}: $to');
}

Future<void> _flutter(List<String> build, String app) async {
  final run = await Process.start(
    'flutter',
    ['build', ...build, '--release', '--dart-define=EMD_PREVIEW=true', '--dart-define=EMD_APP=$app'],
    workingDirectory: 'apps/provider',
    mode: ProcessStartMode.inheritStdio,
  );
  if (await run.exitCode != 0) exit(1);
}
