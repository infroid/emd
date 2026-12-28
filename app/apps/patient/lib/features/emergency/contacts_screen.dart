import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/medical_id.dart';
import '../../shared/visit_words.dart';
import 'widgets/call_key.dart';

/// Who is told in an SOS, and who is called first.
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, contacts = ref.watch(contactsProvider), none = contacts.value?.isEmpty ?? false;
    return EmdPage(
      head: EmdHead(w.emergencyContactsTitle, leading: const BackKey()),
      foot: none
          ? null
          : EmdFoot(
              children: [
                EmdButton.secondary(
                  w.emergencyAddContact,
                  icon: EmdIcons.plusLg,
                  onPressed: () => context.open('addContact'),
                ),
              ],
            ),
      children: [
        AsyncView(
          contacts,
          onRetry: () => ref.invalidate(contactsProvider),
          builder: (context, all) => all.isEmpty
              ? EmdEmpty(
                  w.emergencyNoContacts,
                  obj: Obj.people,
                  words: w.emergencyNoContactsSub,
                  action: w.emergencyAddContact,
                  onAction: () => context.open('addContact'),
                )
              : _InOrder(all),
        ),
      ],
    );
  }
}

/// The first one large, the others in the order they are called.
class _InOrder extends ConsumerWidget {
  const _InOrder(this.all);
  final List<Contact> all;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, first = all.first, relation = context.relationOf(first.relation);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdDial.plain(
          size: 148,
          label: w.emergencySayFirst(first.name, relation),
          onPressed: () => _change(context, first),
          children: [EmdAvatar(initialsOf(first.name), pic: pictureOf(first.name), size: 92)],
        ),
        const Gap(),
        Words.title(first.name, center: true),
        Words(w.emergencyCalledFirst(relation), tone: Tone.muted, center: true),
        Words(first.phone, tone: Tone.muted, center: true),
        const Gap(),
        EmdButton.secondary(
          w.emergencyCallPerson(callName(first.name)),
          icon: EmdIcons.telephone,
          label: w.emergencySayCallPerson(first.name, first.phone),
          onPressed: () => ref.read(phoneToolsProvider).call(first.phone),
        ),
        if (all.length > 1) ...[
          EmdSection(w.emergencyThen),
          EmdSlab(children: [for (final c in all.skip(1)) CallRow(c, onPressed: () => _change(context, c))]),
        ],
        const Gap(),
        Words.small(w.emergencyGoesWithSos, center: true),
        if (usesMock) Words.small(w.emergencyDemo, center: true),
      ],
    );
  }

  static void _change(BuildContext context, Contact c) => context.open('addContact', {'id': c.id});
}
