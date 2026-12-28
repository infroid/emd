import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/medical_id.dart';
import '../../../shared/show_field.dart';
import '../../../shared/visit_words.dart';
import '../contact_draft.dart';

/// Who they are, how to reach them, and what they get in an SOS.
class ContactForm extends ConsumerStatefulWidget {
  const ContactForm({super.key, this.old});
  final Contact? old;

  @override
  ConsumerState<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends ConsumerState<ContactForm> {
  late var _draft = widget.old == null ? const ContactDraft() : ContactDraft.of(widget.old!);

  /// One key for this form, so that a second press adds them once.
  final _key = newKey();
  final _fieldsAt = GlobalKey();
  var _tried = false, _busy = false;

  /// What the server found wrong with what was sent.
  var _refused = const <String, String>{};

  void _change(ContactDraft draft) => setState(() {
    _draft = draft;
    _refused = const {};
  });

  Future<void> _save() async {
    if (!_draft.nameFine || _draft.phoneFault != null) {
      _fieldsAt.show();
      return setState(() => _tried = true);
    }
    final w = context.words, name = callName(_draft.name.trim());
    final repository = ref.read(personRepository), old = widget.old;
    await _run(() async {
      await (old == null
          ? repository.addContact(_draft.request, key: _key)
          : repository.changeContact(old.id, _draft.request));
      return old == null ? w.emergencyContactAdded(name) : w.emergencyContactSaved(name);
    });
  }

  Future<void> _remove(Contact old) async {
    final w = context.words;
    if (!await context.sure(w.emergencyRemoveTitle(old.name), sub: w.emergencyRemoveSub, action: w.emergencyRemove)) {
      return;
    }
    await _run(() async {
      await ref.read(personRepository).removeContact(old.id);
      return w.emergencyContactRemoved(callName(old.name));
    });
  }

  /// Does it, says what was done and goes back. If it did not work, what was typed stays.
  Future<void> _run(Future<String> Function() act) async {
    setState(() => _busy = true);
    try {
      final done = await act();
      if (!mounted) return;
      context
        ..toast(done)
        ..back<void>();
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _refused = e is Refused ? e.fields : const {});
      if (_refused.isEmpty) {
        context.toastFailure(e, refused: (code) => code == 'last_contact' ? context.words.emergencyLastContact : null);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, old = widget.old, name = _draft.name.trim();
    final demo = usesMock ? w.emergencyDemo : '';
    final others = (ref.watch(contactsProvider).value ?? const <Contact>[]).where((c) => c.id != old?.id).toList();
    return EmdPage(
      head: EmdHead(old == null ? w.emergencyAddContact : w.emergencyChangeContact, leading: const BackKey()),
      foot: EmdFoot(
        note: old == null ? w.emergencyByText(demo).trim() : (usesMock ? demo : null),
        children: [
          EmdButton(_busy ? w.emergencySaving : w.emergencySaveContact, onPressed: _busy ? null : _save),
          if (old != null && others.isNotEmpty)
            EmdButton.quiet(w.emergencyRemove, red: true, onPressed: _busy ? null : () => _remove(old)),
        ],
      ),
      children: [
        if (old != null) ...[Center(child: EmdAvatar(initialsOf(name), pic: pictureOf(name), size: 92)), const Gap()],
        _fields(w),
        EmdSection(w.emergencyTheyAre),
        _relations(context),
        _first(w, others),
        EmdSection(w.emergencyTheyGet), // for a lawyer to confirm, together with the wording of the message
        EmdSigns([
          SignItem(w.emergencyGetPlace, obj: Obj.pin),
          SignItem(w.emergencyGetSms, obj: Obj.mobile),
          SignItem(w.emergencyGetUntil, obj: Obj.sos),
        ]),
      ],
    );
  }

  Widget _fields(AppWords w) => Column(
    key: _fieldsAt,
    children: [
      EmdField(
        w.emergencyName,
        start: _draft.name,
        hint: w.emergencyNameHint,
        capitals: TextCapitalization.words,
        error: (_tried && !_draft.nameFine) || _refused.containsKey('name') ? w.emergencyNameWrong : null,
        onChanged: (v) => _change(_draft.but(name: v)),
      ),
      const Gap(),
      EmdField(
        w.emergencyPhone,
        start: _draft.phone,
        hint: '+91 00000 00000',
        keyboard: TextInputType.phone,
        error: switch (_draft.phoneFault) {
          PhoneFault.digits when _tried => w.emergencyPhoneDigits,
          PhoneFault.short when _tried => w.emergencyPhoneShort,
          _ => _refused.containsKey('phone') ? w.emergencyPhoneShort : null,
        },
        onChanged: (v) => _change(_draft.but(phone: v)),
      ),
    ],
  );

  /// The one that was saved stands in view.
  Widget _relations(BuildContext context) {
    final saved = widget.old?.relation;
    return EmdPills(
      slide: true,
      label: context.words.emergencyTheyAre,
      options: [
        for (final r in {?saved, ...ContactRelation.values}) (r, context.relationOf(r)),
      ],
      chosen: {_draft.relation},
      onChanged: (r) => _change(_draft.but(relation: r)),
    );
  }

  Widget _first(AppWords w, List<Contact> others) {
    final before = others.where((c) => c.callFirst).firstOrNull;
    return EmdSlab(
      children: [
        EmdRow(
          w.emergencyCallFirst,
          sub: _draft.callFirst && before != null ? w.emergencyInsteadOf(before.name) : null,
          end: EmdSwitch(
            on: _draft.callFirst,
            label: w.emergencyCallFirst,
            onChanged: (on) => _change(_draft.but(callFirst: on)),
          ),
        ),
      ],
    );
  }
}
