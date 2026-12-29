import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/consent_picture.dart';
import '../../../shared/consent_words.dart';

/// The numbers and names behind a request or a consent, folded away, and the way to the raw record of it.
class ConsentDetails extends StatelessWidget {
  const ConsentDetails(this.facts, {super.key, required this.id, this.manager});
  final ConsentFacts facts;

  /// Of the request or of the consent.
  final String id;

  /// Who passes the request on. Only a request says it.
  final String? manager;

  @override
  Widget build(BuildContext context) {
    final w = context.words, asked = facts.given == null;
    return EmdMore(
      w.abhaConsentDetails,
      children: [
        _Lines(facts, manager: manager),
        EmdButton.quiet(
          asked ? w.abhaConsentSeeRawRequest : w.abhaConsentSeeRaw,
          onPressed: () => context.open('consentArtefact', {'id': id, 'kind': asked ? 'request' : 'consent'}),
        ),
      ],
    );
  }
}

class _Lines extends ConsumerWidget {
  const _Lines(this.facts, {required this.manager});
  final ConsentFacts facts;
  final String? manager;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, f = facts, given = f.given, claim = f.who.claimId, by = manager;
    final address = given == null ? ref.watch(abhaProvider).value?.account?.address : null;
    return EmdFactLines([
      FactLine(w.abhaConsentPurpose, w.consentPurpose(f.purpose.name)),
      FactLine(w.abhaConsentWho, context.whatIs(f.who)),
      FactLine(w.abhaConsentAccess, w.abhaConsentNoDownload),
      if (given != null) FactLine(w.abhaConsentEnds, context.say.dayTime(given.endsAt)),
      ..._check(context),
      if (claim != null) FactLine(w.abhaConsentClaim, claim),
      if (address != null) FactLine(w.abhaConsentYourAddress, address),
      if (given == null)
        FactLine(w.abhaConsentType, w.abhaConsentInformationUser)
      else ...[
        FactLine(w.abhaConsentId, f.artefactId),
        ?_signature(w, ref.watch(consentArtefactProvider(f.artefactId)).value),
      ],
      if (by != null) FactLine(w.abhaConsentManager, by),
    ]);
  }

  /// In which register they were found, when, and under which number.
  List<FactLine> _check(BuildContext context) {
    final w = context.words, check = facts.who.registryCheck;
    if (check == null) return [FactLine(w.abhaConsentCheck, w.consentNotVerified, Tone.warn)];
    final day = context.say.date(check.checkedOn), doctor = check.registry == ConsentRegistry.doctorRegister;
    return [
      FactLine(w.abhaConsentCheck, doctor ? w.abhaConsentInRegister(day) : w.abhaConsentInFacilities(day)),
      FactLine(
        doctor ? w.abhaConsentRegistration : w.abhaConsentFacilityId,
        [check.registrationId, ?check.council].join(', '),
      ),
    ];
  }

  /// Null: the raw record could not be loaded, so nothing is said about it.
  static FactLine? _signature(AppWords w, ConsentArtefact? raw) => raw == null
      ? null
      : FactLine(w.abhaConsentSignature, raw.signature == null ? w.abhaConsentUnsigned : w.abhaConsentSigned);
}
