import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';

/// Who may use the data rights once the person can not. One of the emergency contacts.
class NomineeSheet extends ConsumerStatefulWidget {
  const NomineeSheet({super.key});

  @override
  ConsumerState<NomineeSheet> createState() => _NomineeSheetState();
}

class _NomineeSheetState extends ConsumerState<NomineeSheet> {
  String? _picked;
  var _busy = false;

  Future<void> _save(Future<DataRights> Function(RightsRepository) change, String done) async {
    setState(() => _busy = true);
    try {
      await change(ref.read(rightsRepository));
      if (!mounted) return;
      context
        ..closeSheet<void>()
        ..toast(done, icon: EmdIcons.personCheck);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, contacts = ref.watch(contactsProvider);
    final now = ref.watch(dataRightsProvider).value?.nominee, all = contacts.value ?? const <Contact>[];
    final at = _picked ?? now?.contactId, chosen = all.where((c) => c.id == at).firstOrNull;
    return EmdSheet(
      title: w.privacyNomineeTitle,
      sub: w.privacyNomineeWhat,
      foot: [
        if (_busy)
          EmdWait(w.privacySending)
        else if (contacts.hasValue && all.isEmpty)
          EmdButton(w.privacyNomineeAdd, onPressed: _addContact)
        else ...[
          EmdButton(
            chosen == null
                ? w.privacyNomineePick
                : at == now?.contactId
                ? w.privacyNomineeIs(chosen.name)
                : w.privacyNomineeChoose(chosen.name),
            onPressed: chosen == null || at == now?.contactId
                ? null
                : () => unawaited(_save((r) => r.setNominee(chosen.id), w.privacyNomineeSet(chosen.name))),
          ),
          if (now != null)
            EmdButton.quiet(
              w.privacyNomineeRemove,
              red: true,
              onPressed: () => unawaited(_save((r) => r.removeNominee(), w.privacyNomineeRemoved)),
            ),
        ],
      ],
      children: [
        AsyncView(
          contacts,
          onRetry: () => ref.invalidate(contactsProvider),
          rows: 3,
          builder: (context, all) => all.isEmpty
              ? EmdEmpty(w.privacyNomineeNoContacts, obj: Obj.people)
              : EmdSlab(
                  label: w.privacyNominee,
                  choice: true,
                  children: [for (final c in all) _row(c, picked: c.id == at)],
                ),
        ),
        const Gap.s(),
        Words.small(w.privacyNomineeNever, center: true),
      ],
    );
  }

  void _addContact() {
    context
      ..closeSheet<void>()
      ..open('addContact');
  }

  Widget _row(Contact c, {required bool picked}) => EmdRow(
    c.name,
    lead: EmdAvatar(initialsOf(c.name), pic: pictureOf(c.name)),
    sub: context.words.privacyRelation(c.relation.name),
    picked: picked,
    onPressed: _busy ? null : () => setState(() => _picked = c.id),
  );
}
