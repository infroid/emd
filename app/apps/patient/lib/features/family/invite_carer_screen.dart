import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/show_field.dart';
import '../../shared/visit_words.dart';
import 'family_words.dart';
import 'widgets/item_keys.dart';
import 'widgets/new_person_fields.dart';

/// Who may see how the day goes, what of it, and for how long. It is a consent, so nothing is chosen beforehand, and what it covers
/// is said in one sentence above the button.
class InviteCarerScreen extends ConsumerStatefulWidget {
  const InviteCarerScreen({super.key});

  @override
  ConsumerState<InviteCarerScreen> createState() => _InviteCarerScreenState();
}

class _InviteCarerScreenState extends ConsumerState<InviteCarerScreen> {
  /// Null with [_other]: somebody who is no contact.
  Contact? _contact;
  var _other = false, _busy = false, _tried = false;
  var _new = const NewPerson();
  var _items = <CareItem>{};
  var _length = CareLength.sixMonths;
  final _fieldsAt = GlobalKey();

  /// The same for every try of the same choice, so that somebody is asked only once.
  var _key = newKey();

  void _choose(VoidCallback change) => setState(() {
    change();
    _key = newKey();
  });

  /// Null: somebody who is no contact.
  void _pick(Contact? contact) {
    _contact = contact;
    _other = contact == null;
  }

  String get _name => _contact?.name ?? _new.name.trim();

  Future<void> _ask() async {
    if (_contact == null && !_new.fine) {
      _fieldsAt.show();
      return setState(() => _tried = true);
    }
    final w = context.words, name = callName(_name);
    setState(() => _busy = true);
    try {
      final carer = await ref
          .read(familyRepository)
          .invite(
            InviteCarerRequest(
              name: _name,
              relation: _contact?.relation ?? _new.relation,
              phone: _contact?.phone ?? _new.fullPhone,
              items: _items.toList(),
              length: _length,
            ),
            key: _key,
          );
      if (mounted) context.swap('carer', {'id': carer.id});
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      context.toastFailure(
        e,
        refused: (code) => switch (code) {
          'already_carer' => w.familyAlready(name),
          'own_number' => w.familyOwnNumber,
          'invalid_fields' => w.familyPhoneWrong,
          _ => null,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, asked = (ref.watch(carersProvider).value ?? const []).map((c) => c.phone).toSet();
    final contacts = [
      for (final c in ref.watch(contactsProvider).value ?? const <Contact>[])
        if (c.relation != ContactRelation.doctor && !asked.contains(c.phone)) c,
    ];
    final other = _other || contacts.isEmpty, name = _name.isEmpty ? null : callName(_name);
    final ready = (other || _contact != null) && _items.isNotEmpty;
    return EmdPage(
      head: EmdHead(w.familyAskTitle, leading: const BackKey()),
      foot: EmdFoot(
        note: _covers(context, name),
        children: [
          EmdButton(
            _busy ? w.familyAsking : (name == null ? w.familyAskThem : w.familyAsk(name)),
            onPressed: ready && !_busy ? _ask : null,
          ),
        ],
      ),
      children: [
        if (contacts.isNotEmpty)
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: w.familyWho,
            child: EmdKeys.big([
              for (final c in contacts) _face(c),
              KeyItem(
                w.familySomeoneElse,
                icon: EmdIcons.personPlus,
                on: _other,
                onPressed: () => _choose(() => _pick(null)),
              ),
            ]),
          ),
        if (other) ...[
          const Gap(),
          NewPersonFields(_new, key: _fieldsAt, tried: _tried, onChanged: (person) => _choose(() => _new = person)),
        ],
        EmdSection(w.familyWhatSee),
        ItemKeys(_items, onChanged: (items) => _choose(() => _items = items)),
        const Gap.slab(),
        EmdSeg<CareLength>(
          label: w.familyHowLong,
          options: [for (final l in CareLength.values) (l, w.familyLength(l.name))],
          chosen: _length,
          onChanged: (l) => _choose(() => _length = l),
        ),
      ],
    );
  }

  KeyItem _face(Contact c) => KeyItem(
    callName(c.name),
    obj: pictureOf(c.name) ?? Obj.user,
    on: _contact?.id == c.id,
    say: '${c.name}, ${context.words.contactRelation(c.relation.name)}',
    onPressed: () => _choose(() => _pick(c)),
  );

  /// "Raj will see today's medicines, SOS, until 11 Dec 2026. Nothing is shown before they accept." Always in view, beside the button that
  /// gives the consent. For a lawyer to confirm: the words of the consent, in both languages.
  String _covers(BuildContext context, String? name) {
    final w = context.words;
    if (_items.isEmpty) return name == null ? w.familyPickThem : w.familyPickItems(name);
    final who = name ?? w.familySomeoneElse;
    return w.familyCovers(
      w.familyWillSee(who, context.itemsSaid(_items), context.say.date(context.endOf(_length), year: true)),
    );
  }
}
