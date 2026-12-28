/// Writes the names of the icons and the 3D objects as Dart, so a wrong name does not compile.
///
/// A new icon: how it is drawn is in `mockup/neu/DESIGN.md`. Copy the new font and `icons.json`, and add the name to
/// `packages/emd_ui/tool/icons.txt`.
/// A new object: put the picture in `packages/emd_ui/assets/obj/`. Then run `dart run tool/icons.dart`.
library;

import 'dart:convert';
import 'dart:io';

const _ui = 'packages/emd_ui';

void main(List<String> args) {
  final codes = (jsonDecode(File('$_ui/tool/icons.json').readAsStringSync()) as Map).cast<String, List<dynamic>>();
  final names = File('$_ui/tool/icons.txt').readAsLinesSync().map((l) => l.trim()).where((l) => l.isNotEmpty).toSet();
  final unknown = names.where((n) => !codes.containsKey(n));
  if (unknown.isNotEmpty) {
    stderr.writeln('No drawing for: ${unknown.join(', ')}');
    exit(1);
  }
  final icons = StringBuffer('''
// Written by tool/icons.dart from tool/icons.txt. Do not edit.
import 'package:flutter/widgets.dart';

import 'emd_icon.dart';

/// One family of line icons, in ink, each over a soft fill of its own colour.
abstract final class EmdIcons {
''');
  for (final name in names.toList()..sort()) {
    final [line as int, fill as int] = codes[name]!;
    final under = fill == 0 ? '' : ', ${_letter(fill)}';
    icons.writeln('  static const ${camel(name)} = EmdIcon(${_letter(line)}$under);');
  }
  icons.write('''

  static const _font = 'EmdIcons', _package = 'emd_ui';
}
''');

  final objects = Directory('$_ui/assets/obj').listSync().whereType<File>().map((f) => f.uri.pathSegments.last).toList()
    ..sort();
  final obj = StringBuffer('''
// Written by tool/icons.dart from the pictures in assets/obj. Do not edit.

/// Our own 3D objects. One object, one meaning, everywhere: the table is in `README.md`.
enum Obj {
''');
  final seen = <String>{};
  for (final file in objects) {
    if (!file.endsWith('.webp')) continue;
    final name = file.split('.').first;
    if (seen.add(name)) obj.writeln("  ${camel(name)}('$file'),");
  }
  obj.write('''
  ;

  const Obj(this.file);
  final String file;

  /// A made-up person, where the real app shows a photo.
  bool get isFace => file.startsWith('face-');
}
''');

  var stale = false;
  for (final (path, words) in [
    ('$_ui/lib/src/icons/emd_icons.dart', '$icons'),
    ('$_ui/lib/src/icons/obj.dart', '$obj'),
  ]) {
    final file = File(path), made = _format(words);
    if (args.contains('--check')) {
      if (!file.existsSync() || file.readAsStringSync() != made) {
        stderr.writeln('$path is out of date: run `dart run tool/icons.dart`');
        stale = true;
      }
    } else {
      file.writeAsStringSync(made);
    }
  }
  if (stale) exit(1);
}

String _letter(int code) => 'IconData(0x${code.toRadixString(16)}, fontFamily: _font, fontPackage: _package)';

String camel(String name) {
  final parts = name.split(RegExp('[-_]'));
  final word = parts.first + parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
  return const {'switch', 'in', 'is', 'do', 'for'}.contains(word) ? '${word}_' : word;
}

String _format(String source) {
  final tmp = File('${Directory.systemTemp.createTempSync().path}/made.dart')..writeAsStringSync(source);
  final run = Process.runSync(Platform.resolvedExecutable, ['format', '--page-width', '120', tmp.path]);
  if (run.exitCode != 0) throw StateError('${run.stderr}');
  return tmp.readAsStringSync();
}
