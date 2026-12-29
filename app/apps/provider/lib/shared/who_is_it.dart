import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'people.dart';
import 'person_fields.dart';

/// Who stands at the desk, while it is found out: somebody from the list, or a new person.
class AtDesk {
  String phone = '';
  Person? known;
  NewPerson? fresh;

  bool get isChild => known?.isChild ?? fresh?.isChild ?? false;

  /// What is missing of a new person.
  Set<String> get gaps => fresh?.gaps ?? (known == null ? {'name'} : const {});

  /// The person as the list keeps them. New ones are added first.
  Future<Person> save(PeopleKeeper list) async {
    if (known case final p?) return p;
    final n = fresh!;
    return list.add(n.name.trim(), n.years!, n.sex!, n.phone.trim(), guardian: n.guardian.trim());
  }
}

/// Finds a person by the phone number. A close match is shown and never put together by itself.
class WhoIsIt extends ConsumerWidget {
  const WhoIsIt(this.who, {super.key, required this.gaps, required this.onChanged});
  final AtDesk who;

  /// Shown as missing. Empty until somebody tried to go on.
  final Set<String> gaps;
  final VoidCallback onChanged;

  void _set(VoidCallback change) {
    change();
    onChanged();
  }

  void _new() => _set(
    () => who
      ..known = null
      ..fresh = (NewPerson()..phone = who.phone),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, people = ref.watch(peopleProvider).value ?? const <Person>[];
    final found = people.onNumber(who.phone), typed = who.phone.replaceAll(RegExp(r'\D'), '').length >= 4;
    final fresh = who.fresh, twin = _twin(people);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (who.known == null && who.fresh == null) ...[
          const Center(child: EmdObject(Obj.phone, size: 92)),
          const Gap(),
        ],
        EmdField(
          w.whoPhone,
          start: who.phone,
          hint: '90000 04417',
          keyboard: TextInputType.phone,
          error: gaps.contains('phone') ? w.personPhoneNeeded : null,
          onChanged: (t) => _set(() {
            who
              ..phone = t
              ..known = null;
            who.fresh?.phone = t;
          }),
        ),
        const Gap(),
        if (typed || fresh != null)
          EmdSlab(
            choice: true,
            label: w.whoIsIt,
            children: [
              for (final p in found)
                EmdRow(
                  '${p.name}, ${p.age}',
                  lead: EmdAvatar(initialsOf(p.name)),
                  sub: p.last == null ? w.whoNeverHere : w.whoLastHere(p.last!),
                  picked: p == who.known,
                  onPressed: () => _set(
                    () => who
                      ..known = p
                      ..fresh = null,
                  ),
                ),
              EmdRow(
                w.whoNew,
                lead: const EmdAvatar('', icon: EmdIcons.personPlus),
                picked: fresh != null,
                onPressed: _new,
              ),
            ],
          )
        else
          EmdKeys([
            // For a lawyer to confirm: what the desk may keep of a card it was shown.
            KeyItem(
              w.whoScanAbha,
              icon: EmdIcons.qrCodeScan,
              onPressed: () => _set(
                () => who
                  ..phone = '90000 04417'
                  ..known = people.named('Sushma Kadam'),
              ),
            ),
            KeyItem(w.whoNew, icon: EmdIcons.personPlus, onPressed: _new),
          ], columns: 2),
        if (fresh != null) ...[const Gap(), PersonFields(fresh, gaps: gaps, askPhone: false, onChanged: onChanged)],
        if (twin != null) ...[
          const Gap(),
          EmdNote(
            w.whoTwiceWhat(twin.name),
            title: w.whoTwice,
            tone: Tone.warn,
            action: w.whoCompare,
            onAction: () => context.sheet<void>((_) => _Compare(who.known!, twin)),
          ),
        ],
      ],
    );
  }

  /// Somebody else with the same age and nearly the same name.
  Person? _twin(List<Person> people) {
    final p = who.known;
    if (p == null) return null;
    final last = p.name.split(' ').last;
    return people
        .where((o) => o.id != p.id && o.age == p.age && o.sex == p.sex && o.name.split(' ').last == last)
        .firstOrNull;
  }
}

/// Two files that may be one person. A person decides, and it can be undone.
class _Compare extends StatelessWidget {
  const _Compare(this.a, this.b);
  final Person a, b;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdSheet(
      title: w.whoSame,
      foot: [
        EmdButton(
          w.whoAskMerge,
          onPressed: () {
            context
              ..toast(w.whoMergeAsked)
              ..closeSheet<void>();
          },
        ),
        EmdButton.quiet(w.whoTwoPeople, onPressed: () => context.closeSheet<void>()),
      ],
      children: [
        EmdSlab.pad(
          children: [
            EmdFactLines([
              FactLine(w.whoName, '${a.name}\n${b.name}'),
              FactLine(w.whoPhone, '${a.phone}\n${b.phone}', Tone.warn),
              FactLine(w.whoAge, '${a.age}\n${b.age}'),
              FactLine(w.whoFile, '${a.file}\n${b.file}'),
            ]),
          ],
        ),
      ],
    );
  }
}
