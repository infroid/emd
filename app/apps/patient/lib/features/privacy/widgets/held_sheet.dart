import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/data_copy.dart';
import 'privacy_words.dart';

/// What is held about the person in short, and who gets some of it now. The full copy is sent.
class HeldSheet extends ConsumerWidget {
  const HeldSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdSheet(
      title: w.privacyHeldTitle,
      foot: [
        EmdButton(
          w.privacyHeldCopy,
          onPressed: () async {
            if (await askForDataCopy(context, ref, DataCopyKind.summary) && context.mounted) context.closeSheet<void>();
          },
        ),
        EmdButton.quiet(
          w.privacyWhoSaw,
          onPressed: () {
            context.closeSheet<void>();
            context.open('accessLog');
          },
        ),
      ],
      children: [
        AsyncView(
          ref.watch(heldDataProvider),
          onRetry: () => ref.invalidate(heldDataProvider),
          rows: 3,
          builder: (context, held) => _Held(held),
        ),
      ],
    );
  }
}

class _Held extends StatelessWidget {
  const _Held(this.held);
  final HeldData held;

  /// The names of those who get data, the processors apart.
  String _names({required bool processors}) => {
    for (final r in held.receivers)
      if ((r.kind == DataReceiverKind.processor) == processors) r.name,
  }.join(', ');

  @override
  Widget build(BuildContext context) {
    final w = context.words, linked = held.abhaFacilityCount, shared = _names(processors: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdFacts([
          ('${held.recordCount}', w.privacyHeldRecords),
          ('${held.medicineCount}', w.privacyHeldMedicines),
          ('${held.abhaConsentCount ?? 0}', w.privacyHeldConsents),
        ]),
        const Gap(),
        EmdRow(
          w.privacyHeldProfile,
          obj: Obj.user,
          sub: listed([for (final f in held.profileFacts) w.privacyHeldFact(f == ProfileFact.name2 ? 'name' : f.name)]),
        ),
        EmdRow('ABHA', obj: Obj.abha, sub: linked == null ? w.privacyHeldNoAbha : w.privacyHeldAbha(linked)),
        EmdRow(w.privacyHeldShared, obj: Obj.share, sub: shared.isEmpty ? w.privacyHeldNobody : shared),
        EmdRow(w.privacyHeldProcessors, obj: Obj.mobile, sub: _names(processors: true)),
        const Gap.s(),
        Words.small(w.privacyHeldPhone, center: true),
      ],
    );
  }
}
