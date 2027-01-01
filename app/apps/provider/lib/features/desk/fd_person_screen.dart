import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/owner_asks.dart';
import '../../shared/people.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import 'week_controller.dart';
import 'widgets/book_sheet.dart';
import 'widgets/copy_row.dart';
import 'widgets/token_sheet.dart';

/// Who somebody is and when they came. The medical record is not here, and no setting brings it here.
class FdPersonScreen extends ConsumerStatefulWidget {
  const FdPersonScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<FdPersonScreen> createState() => _FdPersonScreenState();
}

class _FdPersonScreenState extends ConsumerState<FdPersonScreen> with Busy {
  /// The week says whom it is for, and the person can be taken away there.
  void _book(Person p) {
    ref.read(bookingForProvider.notifier).take(p);
    context.goTo('fdWeek');
  }

  Future<void> _changeNumber(Person p) async {
    final w = context.words;
    var typed = p.phone;
    final to = await context.sheet<String>(
      (context) => StatefulBuilder(
        builder: (context, set) => EmdSheet(
          title: w.deskNewNumber,
          foot: [
            EmdButton(
              w.save,
              onPressed: typed.replaceAll(RegExp(r'\D'), '').length < 10 || typed == p.phone
                  ? null
                  : () => context.closeSheet(typed.trim()),
            ),
          ],
          children: [
            EmdField(w.whoPhone, start: p.phone, keyboard: TextInputType.phone, onChanged: (t) => set(() => typed = t)),
          ],
        ),
      ),
    );
    if (to == null || !mounted) return;
    if (await attempt(() => ref.read(peopleProvider.notifier).newNumber(p.id, to)) && mounted) {
      context.toast(w.deskNumberChanged);
    }
  }

  /// For a lawyer to confirm: a copy of the record within 72 hours.
  Future<void> _askCopy(Person p) async {
    final w = context.words, role = RoleScope.of(context);
    final yes = await context.sheet<bool>(
      (context) => EmdSheet(
        title: w.deskCopy,
        sub: w.deskCopyWhat,
        foot: [EmdButton(w.deskCopyAsk, onPressed: () => context.closeSheet(true))],
        children: [
          EmdSigns([SignItem(w.deskCopyTime, obj: Obj.clock), SignItem(w.deskCopyOwner, obj: Obj.shop)]),
        ],
      ),
    );
    if (!(yes ?? false) || !mounted) return;
    final asks = ref.read(asksProvider(role.firm).notifier);
    final ok = await attempt(
      () => asks.add(AskKind.copy, seatOf(role).person, role, w.deskCopyFor(p.name), w.deskCopyAtDesk, about: p.name),
    );
    if (ok && mounted) context.toast(w.deskCopyAsked);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, tokens = ref.watch(deskProvider).value?.tokens ?? const <Token>[];
    return CarePage(
      w.deskPatient,
      value: ref.watch(peopleProvider),
      retry: () => ref.invalidate(peopleProvider),
      panes: (context, people) {
        final p = people.where((p) => p.id == widget.id).firstOrNull;
        if (p == null) {
          return [
            Pane([EmdEmpty(w.deskFoundNobody, obj: Obj.people)]),
          ];
        }
        final family = people.where((o) => o.phone == p.phone && o != p);
        final token = tokens.where((t) => t.person == p.id && t.state != TokenState.done).firstOrNull;
        final booked = ref.watch(weekProvider).value?.openFor(p.name, p.phone);
        return [
          Pane(
            [
              EmdWho(initials: initialsOf(p.name), name: '${p.name}, ${p.age}', sub: w.sex(p.sex), small: true),
              const Gap(),
              EmdKeys([
                KeyItem(
                  w.callVerb,
                  icon: EmdIcons.telephone,
                  onPressed: () => context.toast(w.deskCallPretend, kind: ToastKind.news),
                ),
                KeyItem(w.deskNewNumber, icon: EmdIcons.phone, onPressed: () => _changeNumber(p)),
                KeyItem(w.deskCopy, icon: EmdIcons.fileMedical, onPressed: () => _askCopy(p)),
              ]),
              const Gap.slab(),
              EmdSlab(
                children: [
                  if (token != null)
                    EmdRow(
                      w.deskInQueue(token.id),
                      obj: Obj.ticket,
                      onPressed: () => openToken(context, token.id, person: false),
                    ),
                  if (booked != null)
                    EmdRow(
                      '${context.say.onDay(context.say.now.indiaDay.add(booked.day))}, ${context.say.clock(booked.at)}',
                      obj: Obj.calendar,
                      sub: w.deskOpenBooking,
                      onPressed: () => context.sheet<void>((_) => MoveSheet(slot: booked)),
                    ),
                  EmdRow('+91 ${p.phone}', obj: Obj.phone, sub: w.deskFileNo(p.file)),
                  if (p.guardian.isNotEmpty) EmdRow(p.guardian, obj: Obj.people, sub: w.deskComesWith),
                  if (CopyRow.isFor(context, ref, p.name)) CopyRow(p.name),
                ],
              ),
              if (family.isNotEmpty) ...[
                EmdSection(w.deskSamePhone),
                EmdSlab(
                  children: [
                    for (final o in family)
                      EmdRow(
                        '${o.name}, ${o.age}',
                        lead: EmdAvatar(initialsOf(o.name)),
                        onPressed: () => context.swap('fdPerson', {'id': o.id}),
                      ),
                  ],
                ),
              ],
              if (p.visits.isNotEmpty) ...[
                EmdSection(w.deskVisits),
                EmdSlab(
                  children: [
                    for (final (day, doctor, fee) in p.visits)
                      EmdRow(day, sub: doctor, value: context.say.money(fee * 100)),
                  ],
                ),
              ],
            ],
            foot: [
              EmdButtons([
                if (token == null)
                  EmdButton.secondary(w.deskGiveToken, onPressed: () => context.open('fdWalkIn', {'who': p.id})),
                EmdButton(w.deskBookVisit, onPressed: () => _book(p)),
              ]),
            ],
          ),
        ];
      },
    );
  }
}
