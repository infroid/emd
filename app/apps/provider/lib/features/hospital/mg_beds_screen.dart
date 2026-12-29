import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';

/// Which bed for the next person? A free bed is one press away from whoever waits for it.
class MgBedsScreen extends ConsumerStatefulWidget {
  const MgBedsScreen({super.key});

  @override
  ConsumerState<MgBedsScreen> createState() => _MgBedsScreenState();
}

class _MgBedsScreenState extends ConsumerState<MgBedsScreen> with Busy {
  String _ward = WardBed.three;
  String? _bed;

  /// Gives a free bed to whoever waits first. Somebody who lies in another bed moves, and that bed is cleaned.
  Future<void> _give(WardBed b, BedAsk ask) async {
    final ward = ref.read(wardProvider.notifier), from = ask.fromBed;
    final ok = await attempt(() async {
      if (from == null) {
        await ward.give(b.no, name: ask.name, age: ask.age, why: ask.why, from: ask.by);
      } else {
        await ward.move(from, b.no);
      }
      await ref.read(bedAsksProvider.notifier).done(ask.id);
    });
    if (ok && mounted) context.toast(context.words.hospitalBedGiven(ask.name, b.no));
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

  /// The urgent ones first, then who waits longest.
  List<BedAsk> get _asks =>
      [...?ref.read(bedAsksProvider).value]
        ..sort((a, b) => a.urgent == b.urgent ? a.at.compareTo(b.at) : (a.urgent ? -1 : 1));

  List<Widget> _about(BuildContext context, WardBed b, {bool close = false}) {
    final w = context.words;
    if (_noNames) {
      return [EmdRow(w.bedState(b.state.name), lead: EmdAvatar(b.no), sub: b.day == null ? null : w.dayNumber(b.day!))];
    }
    void then(Future<void> Function() act) {
      if (close) context.closeSheet<void>();
      act();
    }

    final ask = _asks.firstOrNull;

    return [
      EmdRow(
        b.name ?? w.bedState(b.state.name),
        lead: EmdAvatar(b.no),
        sub: [?b.news, if (b.day != null) w.dayNumber(b.day!)].join(', '),
      ),
      const Gap(),
      if (b.state == PlaceState.free && ask != null)
        EmdButton(
          w.hospitalGiveBed(ask.name.split(' ').first),
          wide: true,
          onPressed: busy ? null : () => then(() => _give(b, ask)),
        )
      else if (b.state == PlaceState.cleaning)
        EmdButton(w.hospitalItIsClean, wide: true, onPressed: busy ? null : () => then(() => _clean(b)))
      else if (b.state == PlaceState.leaving)
        EmdButton.secondary(w.hospitalLeaving, wide: true, onPressed: () => this.context.open('mgLeaving')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(bedAsksProvider);
    final asks = _asks;
    return CarePage(
      w.hospitalBeds,
      root: true,
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      panes: (context, house) {
        final all = [
          for (final b in house)
            if (b.ward == _ward) b,
        ];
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
            EmdPills<String>(
              label: w.hospitalWard,
              options: [
                for (final name in {for (final b in house) b.ward})
                  (
                    name,
                    w.hospitalWardFree(name, house.where((b) => b.ward == name && b.state == PlaceState.free).length),
                  ),
              ],
              chosen: {_ward},
              slide: true,
              onChanged: (name) => setState(() {
                _ward = name;
                _bed = null;
              }),
            ),
            const Gap(),
            if (asks.isNotEmpty && !_noNames) ...[
              EmdSlab(
                children: [
                  for (final a in asks)
                    EmdRow(
                      '${a.name}, ${a.age}',
                      obj: a.fromBed == null ? Obj.ambulance : Obj.bed,
                      sub: [a.why, if (a.oxygen) w.hospitalOxygen].join(', '),
                      subTone: a.urgent ? Tone.warn : Tone.muted,
                      when: context.ago(a.at),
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
