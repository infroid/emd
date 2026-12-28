import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import 'desk_controller.dart';

/// Brings somebody from the queue to a bed. The doctor has asked for it, the desk picks the bed and takes the paperwork.
class FdAdmitScreen extends ConsumerStatefulWidget {
  const FdAdmitScreen({super.key});

  @override
  ConsumerState<FdAdmitScreen> createState() => _FdAdmitScreenState();
}

class _FdAdmitScreenState extends ConsumerState<FdAdmitScreen> {
  /// The kinds of beds with what is free and what a day costs, in rupees.
  static const _beds = [('general', 6, 1200), ('shared', 2, 2500), ('single', 1, 4800), ('icu', 0, 9000)];
  String? _bed;
  bool _insured = true, _agreed = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.deskAdmit,
      sub: 'Anita Bhosale, 47',
      value: ref.watch(deskProvider),
      retry: () => ref.invalidate(deskProvider),
      panes: (context, _) => [
        if (_done)
          Pane([
            EmdMoment(
              w.deskAdmitted('B-14'),
              obj: Obj.bed,
              words: w.deskAdmittedWhat,
              children: [EmdButton(w.done, onPressed: () => context.back<void>())],
            ),
          ])
        else
          Pane(
            [
              EmdRow(w.deskAskedBy('Dr. Neha Sheikh'), obj: Obj.doctor, sub: w.deskAskedFor),
              EmdSection(w.deskBed),
              EmdSlab(
                choice: true,
                label: w.deskBed,
                children: [
                  for (final (kind, free, price) in _beds)
                    EmdRow(
                      w.deskBedKind(kind),
                      sub: free == 0 ? w.deskNoBed : w.deskBedsFree(free),
                      subTone: free == 0 ? Tone.warn : Tone.muted,
                      value: context.say.money(price * 100),
                      unit: w.deskADay,
                      picked: kind == _bed,
                      onPressed: free == 0 ? null : () => setState(() => _bed = kind),
                    ),
                ],
              ),
              EmdSection(w.deskWhoPays),
              EmdSeg(
                label: w.deskWhoPays,
                options: [(true, w.deskInsurance), (false, w.deskSelf)],
                chosen: _insured,
                onChanged: (on) => setState(() => _insured = on),
              ),
              const Gap.slab(),
              // For a lawyer to confirm: the wording of the consent to be admitted.
              EmdCheck(
                w.deskConsent,
                note: w.deskConsentWhat,
                on: _agreed,
                onChanged: (on) => setState(() => _agreed = on),
              ),
            ],
            foot: [
              EmdButton(
                w.deskAdmitNow,
                onPressed: _bed == null || !_agreed ? null : () => setState(() => _done = true),
              ),
            ],
          ),
      ],
    );
  }
}
