import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/people.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';
import 'widgets/visitor_sheet.dart';

/// Finds somebody by name, phone number or token, and in a hospital also who lies where. Every search is written into the log.
class FdFindScreen extends ConsumerStatefulWidget {
  const FdFindScreen({super.key});

  @override
  ConsumerState<FdFindScreen> createState() => _FdFindScreenState();
}

class _FdFindScreenState extends ConsumerState<FdFindScreen> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words, inHospital = RoleScope.of(context) == StaffRole.hospitalDesk;
    final tokens = ref.watch(deskProvider).value?.tokens ?? const <Token>[];
    final beds = inHospital ? ref.watch(wardProvider).value ?? const <WardBed>[] : const <WardBed>[];
    final asked = _typed.trim().toLowerCase();
    return CarePage(
      w.deskFind,
      value: ref.watch(peopleProvider),
      retry: () => ref.invalidate(peopleProvider),
      panes: (context, people) {
        Token? tokenOf(Person p) => tokens.where((t) => t.person == p.id && t.state != TokenState.done).firstOrNull;
        final byToken = tokens.where((t) => t.id.toLowerCase() == asked && !t.private).firstOrNull;
        final found = {...people.where((p) => p.id == byToken?.person), ...people.matching(_typed)};
        final lying = asked.length < 2
            ? const <WardBed>[]
            : [
                for (final b in beds)
                  if (b.isUsed && b.name!.toLowerCase().contains(asked)) b,
              ];
        final shown = asked.length < 2
            ? [
                for (final p in people)
                  if (!(tokenOf(p)?.private ?? true)) p,
              ].take(4)
            : found;
        return [
          Pane(
            [
              if (asked.isEmpty) ...[const Center(child: EmdObject(Obj.people, size: 92)), const Gap()],
              EmdSearch(w.deskFindHint, autofocus: true, onChanged: (t) => setState(() => _typed = t)),
              if (asked.length >= 2 && found.isEmpty && lying.isEmpty)
                EmdEmpty(w.deskFoundNobody, obj: Obj.people)
              else ...[
                if (shown.isNotEmpty) ...[
                  EmdSection(asked.length < 2 ? w.deskHereNow : w.deskFound(found.length)),
                  EmdSlab(
                    children: [
                      for (final p in shown)
                        EmdRow(
                          '${p.name}, ${p.age}',
                          lead: EmdAvatar(initialsOf(p.name)),
                          sub: tokenOf(p) != null
                              ? w.deskInQueue(tokenOf(p)!.id)
                              : p.last == null
                              ? w.whoNeverHere
                              : w.whoLastHere(p.last!),
                          onPressed: () => context.open('fdPerson', {'id': p.id}),
                        ),
                    ],
                  ),
                ],
                if (lying.isNotEmpty) ...[
                  EmdSection(w.deskOnWard),
                  EmdSlab(
                    children: [
                      for (final b in lying)
                        EmdRow(
                          '${b.name}, ${b.age}',
                          obj: Obj.bed,
                          sub: w.deskWardBed(b.ward, b.no),
                          onPressed: () => context.sheet<void>((_) => VisitorSheet(b)),
                        ),
                    ],
                  ),
                ],
              ],
            ],
            foot: [
              EmdButton.secondary(
                w.deskAddWalkIn,
                icon: EmdIcons.personPlus,
                onPressed: () => context.swap('fdWalkIn'),
              ),
            ],
          ),
        ];
      },
    );
  }
}
