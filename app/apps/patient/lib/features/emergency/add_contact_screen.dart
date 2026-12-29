import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/contact_form.dart';

/// A new contact, or one that is saved, to change or remove.
class AddContactScreen extends ConsumerWidget {
  const AddContactScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contacts = ref.watch(contactsProvider), old = contacts.value?.where((c) => c.id == id).firstOrNull;
    if (id == null || old != null) return ContactForm(old: old);
    return EmdPage(
      head: EmdHead(context.words.emergencyChangeContact, leading: const BackKey()),
      children: [
        AsyncView(
          contacts,
          onRetry: () => ref.invalidate(contactsProvider),
          builder: (context, _) => EmdEmpty(context.words.emergencyGone, obj: Obj.people),
        ),
      ],
    );
  }
}
