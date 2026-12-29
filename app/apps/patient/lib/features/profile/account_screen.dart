import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'account_controller.dart';
import 'widgets/account_fields.dart';

/// The details of the person. A new number or email is saved as typed: nobody checks it, and the page says so.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  var _busy = false;

  Future<void> _save() async {
    final w = context.words, form = ref.read(accountFormProvider);
    setState(() => _busy = true);
    try {
      final saved = await ref.read(accountFormProvider.notifier).save();
      if (!mounted) return;
      if (saved) {
        context.toast(switch ((form.newPhone, form.newEmail)) {
          (false, false) => w.profileSaved,
          (true, false) => w.profileSavedPhone,
          (false, true) => w.profileSavedEmail,
          (true, true) => w.profileSavedBoth,
        });
        return context.back<void>();
      }
    } on Failure catch (e) {
      if (mounted) context.toastFailure(e);
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _leave() async {
    final w = context.words;
    final go =
        !ref.read(accountFormProvider).changed ||
        await context.sure(w.profileLeaveAsk, action: w.profileLeave, stay: w.profileKeepEditing);
    if (go && mounted) context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, person = ref.watch(personProvider), ready = person.hasValue;
    final changed = ready && ref.watch(accountFormProvider.select((f) => f.changed));
    return PopScope(
      canPop: !changed || _busy,
      onPopInvokedWithResult: (popped, _) => popped ? null : _leave(),
      child: EmdPage(
        head: EmdHead(w.profileDetails, leading: BackKey(onPressed: ready ? _leave : null)),
        foot: ready ? EmdFoot(children: [EmdButton(w.profileSave, onPressed: _busy ? null : _save)]) : null,
        children: [
          AsyncView(person, onRetry: () => ref.invalidate(personProvider), builder: (_, _) => const AccountFields()),
        ],
      ),
    );
  }
}
