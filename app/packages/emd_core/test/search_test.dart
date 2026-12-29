import 'package:emd_core/emd_core.dart';
import 'package:test/test.dart';

void main() {
  test('every typed word has to start a word', () {
    expect(findsWords('Nail', ['Skin, hair and nails']), isTrue);
    expect(findsWords('hair  skin', ['Skin, hair and nails']), isTrue);
    expect(findsWords('ear', ['Heart']), isFalse);
    expect(findsWords('chest pain', ['knee pain', 'lungs', null]), isFalse);
    expect(findsWords(' ', const []), isTrue);
  });

  test('Hindi is found in either spelling', () {
    expect(findsWords('जुकाम', ['ज़ुकाम']), isTrue);
    expect(findsWords('ज़ुकाम', ['ज\u093Cुकाम']), isTrue);
    expect(findsWords('आंख', ['कान', 'आँख']), isTrue);
    expect(findsWords('हड्डी', ['हड्डियाँ और जोड़']), isFalse);
  });
}
