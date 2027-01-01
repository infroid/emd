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
import 'week_controller.dart';
import 'widgets/doctor_choice.dart';

/// Phone, reason, doctor, token: under 20 seconds for somebody who was here before.
class FdWalkInScreen extends ConsumerStatefulWidget {
  const FdWalkInScreen({super.key});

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
    if (ref.read(bookingForProvider) case final p?) {
      _who
        ..phone = p.phone
        ..known = p;
    }
  }

  Future<void> _give(DoctorLine d) async {
    if (_who.gaps.isNotEmpty) return setState(() => _tried = true);
    var token = '';
    final today = context.say.now.indiaDay;
    final why = context.words.deskWhy(_why!), prices = ref.read(pricesProvider(RoleScope.of(context).firm)).value;
    final done = await attempt(() async {
      final p = await _who.save(ref.read(peopleProvider.notifier));
      token = await ref
          .read(deskProvider.notifier)
          .add(
            d,
            p.name,
            why,
            fee: (prices ?? const []).firstVisit(today, ofChild: d.childrenOnly),
            phone: p.phone,
            age: p.age,
            sex: p.sex,
          );
    });
    if (!done || !mounted) return;
    ref.read(bookingForProvider.notifier).take(null);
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
        return [
          Pane([
            WhoIsIt(
              _who,
              gaps: _tried ? _who.gaps : const {},
              onChanged: () => setState(() {
                if (d != null && d.childrenOnly && !_who.isChild) _line = null;
              }),
            ),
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
