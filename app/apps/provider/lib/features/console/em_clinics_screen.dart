import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'console_controller.dart';
import 'widgets/clinic_view.dart';

/// Which clinic needs a hand? No patient stands on this page.
class EmClinicsScreen extends ConsumerStatefulWidget {
  const EmClinicsScreen({super.key});

  @override
  ConsumerState<EmClinicsScreen> createState() => _EmClinicsScreenState();
}

class _EmClinicsScreenState extends ConsumerState<EmClinicsScreen> with Picks {
  String _find = '';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.consoleClinics,
      root: true,
      value: ref.watch(clinicsProvider),
      retry: () => ref.invalidate(clinicsProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.consoleNoClinics, obj: Obj.shop)]),
          ];
        }
        final find = _find.toLowerCase();
        final shown = [
          for (final c in all)
            if ('${c.name} ${c.ticket?.no}'.toLowerCase().contains(find)) c,
        ];
        final now = all.where((c) => c.id == picked).firstOrNull ?? shown.firstOrNull ?? all.first;
        return [
          Pane([
            EmdSearch(w.consoleFind, onChanged: (t) => setState(() => _find = t.trim())),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.nothingHere, obj: Obj.shop)
            else
              EmdTable<Clinic>(
                rows: shown,
                isOpen: context.wide ? (c) => c == now : null,
                onOpen: (c) => pick(c.id, 'emClinic'),
                columns: [
                  EmdCol(w.consoleClinic, (c) => EmdCell(c.name, strong: true), flex: 3, by: (c) => c.name),
                  EmdCol(w.consoleCity, (c) => EmdCell(c.city), from: 560, by: (c) => c.city),
                  EmdCol(w.consoleDoctors, (c) => EmdCell('${c.doctors}', end: true), end: true, by: (c) => c.doctors),
                  EmdCol(
                    w.consoleStateHead,
                    (c) => EmdCell(clinicState(context, c), tone: clinicTone(c)),
                    by: (c) => c.state.index,
                  ),
                  EmdCol(
                    w.consoleTicket,
                    (c) => EmdCell(c.ticket?.words ?? ''),
                    flex: 3,
                    by: (c) => c.ticket?.no ?? '',
                  ),
                ],
                row: (c) => EmdRow(
                  c.name,
                  obj: c.doctors > 1 ? Obj.hospital : Obj.stethoscope,
                  sub: c.ticket?.words ?? clinicState(context, c),
                  subTone: c.ticket != null ? Tone.warn : Tone.muted,
                  opens: true,
                  onPressed: () => pick(c.id, 'emClinic'),
                ),
              ),
          ], flex: 3),
          Pane([ClinicView(now.id)], flex: 2, phone: false),
        ];
      },
    );
  }
}
