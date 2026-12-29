import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sample_desk.dart';

/// What the patient complains of and what the doctor found, in the words of the doctor. Both stand on the paper.
@immutable
class VisitNote {
  const VisitNote({this.complaint = '', this.found = ''});
  final String complaint, found;
}

/// By visit.
final visitNotesProvider = AsyncNotifierProvider<VisitNotesKeeper, Map<String, VisitNote>>(VisitNotesKeeper.new);

class VisitNotesKeeper extends SampleDesk<Map<String, VisitNote>> {
  @override
  Map<String, VisitNote> filled() => const {'v-sunita': VisitNote(complaint: 'Dizzy in the morning for 5 days')};
  @override
  Map<String, VisitNote> empty() => const {};
  Future<void> save(String visit, VisitNote note) => change((all) => {...all, visit: note});
}
