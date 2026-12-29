import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/consent_language.dart';
import '../../shared/consent_picture.dart';
import '../../shared/or_gone.dart';
import 'artefact_controller.dart';
import 'widgets/raw_record_sheet.dart';

/// One consent in a picture and a sentence, with its raw record for whoever needs it. [kind] is `request` for one that is only asked for.
class ConsentArtefactScreen extends ConsumerWidget {
  const ConsentArtefactScreen({super.key, required this.id, this.kind});
  final String id;
  final String? kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asked = kind == 'request', of = (id: id, asked: asked);
    return ConsentPage((context, language) {
      final w = context.words;
      return EmdPage(
        head: EmdHead(w.consent, leading: const BackKey(), trailing: [language]),
        children: [
          AsyncView(
            ref.watch(artefactProvider(of)).orGone(),
            onRetry: () => ref
              ..invalidate(asked ? consentRequestProvider(id) : consentProvider(id))
              ..invalidate(consentArtefactProvider),
            refused: (_) => EmdEmpty(
              w.consentGone,
              obj: Obj.lock,
              action: w.privacyArtefactBack,
              onAction: () => context.back<void>(),
            ),
            builder: (context, view) => _Body(view),
          ),
        ],
      );
    });
  }
}

class _Body extends StatelessWidget {
  const _Body(this.view);
  final ArtefactView view;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConsentPicture(view.facts),
        const Gap.slab(),
        EmdSigns([
          SignItem(w.privacyArtefactLogged, icon: EmdIcons.clockHistory),
          view.asked
              ? SignItem(w.consentNothingYet, icon: EmdIcons.lock)
              : SignItem(w.privacyArtefactStop, icon: EmdIcons.xCircle),
          SignItem(view.signed ? w.privacyArtefactSigned : w.privacyArtefactUnsigned, icon: EmdIcons.pen),
        ]),
        const Gap.slab(),
        EmdSlab(
          children: [
            EmdRow(
              w.privacyArtefactDevelopers,
              sub: w.privacyArtefactRaw,
              obj: Obj.pdf,
              onPressed: () => context.sheet<void>((_) => RawRecordSheet(view.raw)),
            ),
          ],
        ),
      ],
    );
  }
}
