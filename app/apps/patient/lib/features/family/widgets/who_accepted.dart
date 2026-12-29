import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/visit_words.dart';

/// Somebody used the link. Signing in proves no phone number, so this person looks who it was, or calls the one they asked, before
/// anything is shown.
class WhoAccepted extends ConsumerWidget {
  const WhoAccepted(this.carer, {super.key});
  final Carer carer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, name = callName(carer.name), by = carer.acceptedBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: EmdObject(Obj.people, size: 120)),
        const Gap(),
        Words.title(w.familyIsIt(name), center: true),
        const Gap.slab(),
        EmdSlab(
          children: [
            if (by != null)
              EmdRow(by.name, lead: EmdAvatar(initialsOf(by.name)), sub: by.email, when: context.say.time(by.at)),
            EmdRow(
              w.familyCall(name),
              icon: EmdIcons.telephone,
              onPressed: () => ref.read(phoneToolsProvider).call(carer.phone),
            ),
          ],
        ),
      ],
    );
  }
}
