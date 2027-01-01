import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// `clockProvider` tells the time of the world, five and a half hours behind India. Whoever needs the hour on an Indian wall asks for
/// `minuteOfDay`. Reading `.hour` by itself wrote the time of death, of a dose and of a control into the past.
void main() {
  test('nobody reads an hour from the clock of the world', () {
    final hour = RegExp(r'\.(hour|minute)\b(?! *[:,])');
    final wrong = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.contains('l10n/gen') && !f.path.endsWith('app/words.dart'))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (hour.hasMatch(line)) '${f.path}:${i + 1}',
    ];
    expect(wrong, isEmpty);
  });
}
