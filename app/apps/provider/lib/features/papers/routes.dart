import 'package:emd_frame/emd_frame.dart';

import 'dx_correct_screen.dart';
import 'dx_letter_screen.dart';
import 'dx_letters_screen.dart';
import 'dx_print_screen.dart';
import 'dx_signed_screen.dart';
import 'letters_controller.dart';

List<EmdScreen> papersScreens() => [
  EmdScreen('dxSigned', '/prescriptions/:id', (p) => DxSignedScreen(id: p.id), sample: _rx, wide: true),
  EmdScreen(
    'dxPrint',
    '/prescriptions/:id/print',
    (p) => DxPrintScreen(id: p.id, version: int.tryParse(p['version'] ?? '')),
    sample: _rx,
    wide: true,
  ),
  EmdScreen('dxCorrect', '/prescriptions/:id/correct', (p) => DxCorrectScreen(id: p.id), sample: _rx, wide: true),
  EmdScreen(
    'dxLetters',
    '/patients/:id/letters',
    (p) => DxLettersScreen(id: p.id, name: p['name']),
    sample: _sunita,
    wide: true,
  ),
  EmdScreen(
    'dxLetter',
    '/patients/:id/letters/new',
    (p) => DxLetterScreen(id: p.id, name: p['name'], kind: LetterKind.values.asNameMap()[p['kind']] ?? LetterKind.sick),
    sample: _sunita,
    wide: true,
  ),
];

const _rx = {'id': 'rx-sunita'}, _sunita = {'id': 'sunita', 'name': 'Sunita Deshmukh'};
