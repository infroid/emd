import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import 'desk_controller.dart';
import 'people.dart';
import 'widgets/doctor_choice.dart';
import 'widgets/who_is_it.dart';

/// Phone, reason, doctor, token: under 20 seconds for somebody who was here before.
class FdWalkInScreen extends ConsumerStatefulWidget {
  const FdWalkInScreen({super.key});

  @override
  ConsumerState<FdWalkInScreen> createState() => _FdWalkInScreenState();
}

class _FdWalkInScreenState extends ConsumerState<FdWalkInScreen> with Busy {
  String _phone = '', _newName = '';
  Person? _who;
  bool _isNew = false;
  String? _why, _line;

  String get _name => _isNew ? _newName.trim() : _who?.name ?? '';
  bool get _child => !_isNew && _who != null && _who!.age < 18;

  Future<void> _give(DoctorLine d) async {
    var token = '';
    final why = context.words.deskWhy(_why!);
    if (!await attempt(() async => token = await ref.read(deskProvider.notifier).add(d, _name, why)) || !mounted) {
      return;
    }
    context.swap('fdToken', {'id': token});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, day = ref.watch(deskProvider);
    return CarePage(
      w.deskAddWalkIn,
      value: day,
      retry: () => ref.invalidate(deskProvider),
      panes: (context, day) {
        final d = day.doctors.where((d) => d.id == _line).firstOrNull;
        return [
          Pane([
            WhoIsIt(
              phone: _phone,
              chosen: _who,
              isNew: _isNew,
              onPhone: (t) => setState(() {
                _phone = t;
                _who = null;
                _isNew = false;
              }),
              onChosen: (p) => setState(() {
                _who = p;
                _isNew = false;
              }),
              onNew: () => setState(() {
                _who = null;
                _isNew = true;
              }),
              onName: (t) => setState(() => _newName = t),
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
              DoctorChoice(day, chosen: _line, child: _child, onChanged: (id) => setState(() => _line = id)),
            ],
            foot: [
              EmdButton(
                d == null ? w.deskGiveToken : w.deskGiveTokenWait(day.waitFor(d)),
                onPressed: d == null || _name.isEmpty || _why == null || busy ? null : () => _give(d),
              ),
            ],
          ),
        ];
      },
    );
  }
}
