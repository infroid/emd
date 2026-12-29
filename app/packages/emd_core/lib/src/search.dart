/// Letters as a search compares them: small, with single spaces, and one spelling for Hindi, where many leave out the dot of ज़ and
/// write ँ as ं.
String searchable(String text) => text
    .toLowerCase()
    .replaceAllMapped(RegExp('[\u0958-\u095F]'), (m) => _withoutDot[m[0]!.codeUnitAt(0) - 0x0958])
    .replaceAll('\u0901', '\u0902')
    .replaceAll(RegExp('[\u093C\u200C\u200D]'), '')
    .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true), ' ')
    .trim();

const _withoutDot = ['क', 'ख', 'ग', 'ज', 'ड', 'ढ', 'फ', 'य'];

/// Whether every word in [typed] is the start of a word in [texts]: "nail" finds "Skin, hair and nails", "ear" does not find "heart".
bool findsWords(String typed, Iterable<String?> texts) {
  final text = ' ${searchable(texts.nonNulls.join(' '))}';
  return searchable(typed).split(' ').every((word) => text.contains(' $word'));
}
