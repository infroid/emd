import 'package:emd_data/emd_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/consent_picture.dart';

/// A request that waits, or a consent that runs, by its own id.
typedef ArtefactOf = ({String id, bool asked});

/// What people agree to, and the record of it as computers pass it on.
@immutable
class ArtefactView {
  const ArtefactView(this.facts, this.raw);
  final ConsentFacts facts;
  final ConsentArtefact raw;

  bool get asked => facts.given == null;
  bool get signed => raw.signature != null;
}

/// Refused with `request_gone`, `consent_gone` or `artefact_gone` once it is over.
final artefactProvider = FutureProvider.autoDispose.family<ArtefactView, ArtefactOf>((ref, of) async {
  final facts = of.asked
      ? ConsentFacts.asked(await ref.watch(consentRequestProvider(of.id).future))
      : ConsentFacts.given(await ref.watch(consentProvider(of.id).future));
  return ArtefactView(facts, await ref.watch(consentArtefactProvider(facts.artefactId).future));
});
