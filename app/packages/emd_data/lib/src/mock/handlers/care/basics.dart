import 'dart:math';

import 'package:emd_core/emd_core.dart';

import '../../mock_server.dart';

/// The longest text of a support message, a complaint or a correction.
const longestText = 2000;

/// Today in India, or some days later.
String day(MockCall c, {int after = 0}) => c.now.indiaDay.add(after).iso;

/// Whether something with `endsAt` still lasts.
bool lasts(MockCall c, Json what) => DateTime.parse(what['endsAt'] as String).isAfter(c.now);

/// The number after the highest one in [all], for example CLM-4531. [last] is the highest number given to anybody.
String nextReference(String letters, Iterable<Json> all, {required int last}) {
  final numbers = all.map((x) => int.parse('${x['reference']}'.split('-').last));
  return '$letters-${numbers.fold(last, max) + 1}';
}

/// Refuses a text field that is empty or too long.
void checkText(MockCall c, String field) {
  final length = '${c.body[field] ?? ''}'.trim().length;
  if (length == 0) throw No.fields({field: 'required'});
  if (length > longestText) throw No.fields({field: 'too_long'});
}
