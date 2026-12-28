import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../medicine_draft.dart';

/// What the pages of a new medicine have in common: the answers, how to change them, and what is wrong after a try to go on.
@immutable
class NewForm {
  const NewForm({
    required this.draft,
    required this.set,
    required this.wrong,
    required this.spots,
    required this.isNew,
  });
  final MedicineDraft draft;
  final void Function(void Function(MedicineDraft draft) change) set;
  final Set<Missing> wrong;

  /// Where each answer stands on the page, to bring it into view.
  final Map<Missing, GlobalKey> spots;
  final bool isNew;
}

/// One answer on the page. [error] stands under it when it is missing.
class NewSpot extends StatelessWidget {
  const NewSpot(this.form, this.missing, {super.key, this.error, required this.child});
  final NewForm form;
  final Missing missing;

  /// Leave it out for a field, which says itself what is wrong.
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    key: form.spots[missing],
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      child,
      if (error != null && form.wrong.contains(missing)) ...[
        const Gap.s(),
        EmdNote(error!, tone: Tone.bad, alert: true),
      ],
    ],
  );
}
