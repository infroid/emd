import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/money_book.dart';
import '../../shared/people.dart';
import '../../shared/prices.dart';
import '../../shared/queue.dart';
import '../../shared/role.dart';
import '../../shared/who_is_it.dart';
import 'widgets/doctor_choice.dart';
import 'widgets/token_sheet.dart';

/// Phone, reason, doctor, token: under 20 seconds for somebody who was here before.
class FdWalkInScreen extends ConsumerStatefulWidget {
  const FdWalkInScreen({super.key, this.person});

  /// Whose page the desk comes from. It belongs to this page alone: the next walk-in begins with nobody.
  final String? person;

  @override
  ConsumerState<FdWalkInScreen> createState() => _FdWalkInScreenState();
}

class _FdWalkInScreenState extends ConsumerState<FdWalkInScreen> with Busy {
  final _who = AtDesk();
  String? _why, _line;
  bool _tried = false;

  @override
  void initState() {
    super.initState();
    final people = ref.read(peopleProvider).value ?? const <Person>[];
    if (people.where((p) => p.id == widget.person).firstOrNull case final p?) {
      _who
        ..phone = p.phone
        ..known = p;
    }
  }

  Future<void> _give(DoctorLine d) async {
    if (_who.gaps.isNotEmpty) return setState(() => _tried = true);
    var token = '';
    final private = _why == 'private', why = private ? '' : context.words.deskWhy(_why!);
    final prices = ref.read(pricesProvider(RoleScope.of(context).firm)).value;
    final today = context.say.now.indiaDay;
    final done = await attempt(() async {
      final p = await _who.save(ref.read(peopleProvider.notifier));
      token = await ref
          .read(deskProvider.notifier)
          .add(
            d,
            p.name,
            why,
            fee: (prices ?? const []).firstVisit(today, ofChild: d.childrenOnly),
            person: p.id,
            phone: p.phone,
            age: p.age,
            sex: p.sex,
            private: private,
          );
    });
    if (!done || !mounted) return;
    context.swap('fdToken', {'id': token});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = ref.watch(deskProvider);
    ref
      ..watch(peopleProvider)
      ..watch(pricesProvider(RoleScope.of(context).firm));
    return CarePage(
      w.deskAddWalkIn,
      value: day,
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final d = day.doctors.where((d) => d.id == _line).firstOrNull, child = _who.isChild;
        final open = day.openOf(_who.known?.id ?? ''), same = open.where((t) => t.line == _line).firstOrNull;
        return [
          Pane([
            WhoIsIt(
              _who,
              gaps: _tried ? _who.gaps : const {},
              onChanged: () => setState(() {
                if (d != null && d.childrenOnly && !_who.isChild) _line = null;
              }),
            ),
            if (open.isNotEmpty) ...[
              const Gap(),
              EmdSlab(
                children: [
                  for (final t in open)
                    EmdRow(w.deskInQueue(t.id), obj: Obj.ticket, onPressed: () => openToken(context, t.id)),
                ],
              ),
            ],
          ]),
          Pane(
            [
              EmdSection(w.deskWhyHere, first: true),
              EmdPills<String>(
                label: w.deskWhyHere,
                options: [
                  for (final r in const ['fever', 'sugar', 'report', 'followUp', 'private', 'other']) (r, w.deskWhy(r)),
                ],
                chosen: {?_why},
                onChanged: (r) => setState(() => _why = r),
              ),
              EmdSection(w.deskWhichDoctor),
              DoctorChoice(day, chosen: _line, child: child, onChanged: (id) => setState(() => _line = id)),
            ],
            foot: [
              if (same != null)
                EmdButton(w.deskOpenToken(same.id), onPressed: () => openToken(context, same.id))
              else
                EmdButton(
                  d == null ? w.deskGiveToken : w.deskGiveTokenWait(day.waitFor(d)),
                  onPressed: d == null || _why == null || busy || (_who.known == null && _who.fresh == null)
                      ? null
                      : () => _give(d),
                ),
            ],
          ),
        ];
      },
    );
  }
}
