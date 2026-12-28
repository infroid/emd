import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';

/// What a button calls somebody: the first name, and a doctor by the last one.
String callName(String name) => name.startsWith('Dr. ') ? 'Dr. ${name.split(' ').last}' : name.split(' ').first;

/// A contact, with a key beside the name that opens the dialler.
class CallRow extends ConsumerWidget {
  const CallRow(this.contact, {super.key, this.onPressed});
  final Contact contact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = contact;
    return Row(
      children: [
        Expanded(
          child: EmdRow(
            c.name,
            sub: context.relationOf(c.relation),
            lead: EmdAvatar(initialsOf(c.name), pic: pictureOf(c.name)),
            // the key stands where the arrow would be
            end: const SizedBox(),
            onPressed: onPressed,
          ),
        ),
        EmdKey(
          EmdIcons.telephone,
          label: context.words.emergencySayCallPerson(c.name, c.phone),
          onPressed: () => ref.read(phoneToolsProvider).call(c.phone),
        ),
      ],
    );
  }
}
