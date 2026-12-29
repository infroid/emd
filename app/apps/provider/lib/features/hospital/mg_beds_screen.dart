import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';

/// Which bed for the next person? A free bed is one press away from whoever waits for it.
class MgBedsScreen extends ConsumerStatefulWidget {
  const MgBedsScreen({super.key});

  @override
  ConsumerState<MgBedsScreen> createState() => _MgBedsScreenState();
}

class _MgBedsScreenState extends ConsumerState<MgBedsScreen> with Busy {
  /// Waits in the emergency room, and needs oxygen.
  static const _who = 'Suresh Yadav';
  String? _bed;
  bool _placed = false;

  Future<void> _give(WardBed b) async {
    if (!await attempt(() => ref.read(wardProvider.notifier).give(b.no, 'Suresh Y.')) || !mounted) return;
    setState(() => _placed = true);
    context.toast(context.words.hospitalBedGiven(_who, b.no));
  }

  Future<void> _clean(WardBed b) async {
    final done = await attempt(() => ref.read(wardProvider.notifier).set(b.no, PlaceState.free, ''));
    if (done && mounted) context.toast(context.words.hospitalIsClean(b.no));
  }

  void _open(WardBed b) {
    if (context.wide) return setState(() => _bed = b.no);
    context.sheet<void>(
      (context) => EmdSheet(title: context.words.hospitalBed(b.no), children: _about(context, b, close: true)),
    );
  }

  /// The owner looks, the manager decides who lies where.
  bool get _noNames => RoleScope.of(context).seesNumbersOnly;

  List<Widget> _about(BuildContext context, WardBed b, {bool close = false}) {
    final w = context.words;
    if (_noNames) {
      return [EmdRow(w.bedState(b.state.name), lead: EmdAvatar(b.no), sub: b.day == null ? null : w.dayNumber(b.day!))];
    }
    void then(Future<void> Function(WardBed b) act) {
      if (close) context.closeSheet<void>();
      act(b);
    }

    return [
      EmdRow(
        b.name ?? w.bedState(b.state.name),
        lead: EmdAvatar(b.no),
        sub: [?b.news, if (b.day != null) w.dayNumber(b.day!)].join(', '),
      ),
      const Gap(),
      if (b.state == PlaceState.free && !_placed)
        EmdButton(w.hospitalGiveBed('Suresh Y.'), wide: true, onPressed: busy ? null : () => then(_give))
      else if (b.state == PlaceState.cleaning)
        EmdButton(w.hospitalItIsClean, wide: true, onPressed: busy ? null : () => then(_clean))
      else if (b.state == PlaceState.leaving)
        EmdButton.secondary(w.hospitalLeaving, wide: true, onPressed: () => this.context.open('mgLeaving')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.hospitalBeds,
      root: true,
      sub: 'Ward 3',
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      panes: (context, all) {
        if (all.isEmpty) {
          return [
            Pane([EmdEmpty(w.hospitalNoWards, obj: Obj.bed)]),
          ];
        }
        final now =
            all.where((b) => b.no == _bed).firstOrNull ??
            all.firstWhere((b) => b.state == PlaceState.free, orElse: () => all.first);
        return [
          Pane([
            if (!_placed && !_noNames) ...[
              EmdSlab(
                children: [
                  EmdRow(
                    _who,
                    obj: Obj.ambulance,
                    sub: w.hospitalWantsBed,
                    subTone: Tone.warn,
                    when: w.hospitalMin(18),
                  ),
                ],
              ),
              const Gap(),
            ],
            WardBoard(all, onOpen: _open, open: context.wide ? now.no : null),
          ], flex: 7),
          Pane(_about(context, now), flex: 3, phone: false),
        ];
      },
    );
  }
}
