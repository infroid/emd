/// The countries whose code can be chosen for a mobile number.
enum DialCode {
  india('+91', digits: 10),
  northAmerica('+1', digits: 10),
  britain('+44'),
  spain('+34'),
  emirates('+971'),
  singapore('+65'),
  australia('+61');

  const DialCode(this.code, {this.digits});
  final String code;

  /// How many digits follow the code, where that never changes.
  final int? digits;
}

/// What was typed, with the code of the country and no spaces: "+919876543210". Typed with a + it has a code of its own. Empty when
/// nothing was typed.
String fullNumber(DialCode country, String typed) {
  final bare = typed.replaceAll(RegExp(r'[\s\-()]'), '');
  return bare.isEmpty || bare.startsWith('+') ? bare : '${country.code}$bare';
}

/// Whether it can be a number at all. Whether it is the person's own, only a code can tell.
bool isPhoneNumber(String full) {
  if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(full)) return false;
  final country = _countryOf(full);
  return country?.digits == null || full.length == country!.code.length + country.digits!;
}

/// Takes "+919876543210" apart: the country, and what stands in the field.
(DialCode, String) partsOfNumber(String full) {
  final country = _countryOf(full);
  if (country == null) return (DialCode.india, full);
  return (country, _spaced(country, full.substring(country.code.length)));
}

/// "+91 98765 43210".
String sayNumber(String full) {
  final country = _countryOf(full);
  return country == null ? full : '${country.code} ${_spaced(country, full.substring(country.code.length))}';
}

DialCode? _countryOf(String full) => DialCode.values.where((c) => full.startsWith(c.code)).firstOrNull;

String _spaced(DialCode country, String rest) =>
    country == DialCode.india && rest.length == 10 ? '${rest.substring(0, 5)} ${rest.substring(5)}' : rest;
