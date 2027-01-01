import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/admissions.dart';
import '../../shared/bills.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';
import '../../shared/ward.dart';
import 'widgets/adds_wards.dart';

/// Which bed for the next person? A free bed is one press away from whoever waits for it.
class MgBedsScreen extends ConsumerStatefulWidget {
  const MgBedsScreen({super.key});

  @override
  ConsumerState<MgBedsScreen> createState() => _MgBedsScreenState();
}

class _MgBedsScreenState extends ConsumerState<MgBedsScreen> with Busy, AddsWards {
  String _ward = WardBed.three;
  String? _bed;

  /// Gives a free bed to whoever waits first. The desk still does the papers of somebody who is new.
  Future<void> _give(WardBed b, BedAsk ask) async {
    if (await attempt(() => ref.read(bedAsksProvider.notifier).give(ask, b.no)) && mounted) {
      context.toast(context.words.hospitalBedGiven(ask.name, b.no));
    }
  }

  Future<void> _clean(WardBed b) async {
    final done = await attempt(() => ref.read(wardProvider.notifier).set(b.no, PlaceState.free, ''));
    if (done && mounted) context.toast(context.words.hospitalIsClean(b.no));
  }

  /// To another free bed, on any ward. The bill goes along.
  Future<void> _move(WardBed b) async {
    final w = context.words;
    final to = await context.askOne(
      w.hospitalMoveTo(b.name!.split(' ').first),
      [
        for (final f in ref.read(wardProvider).value ?? const <WardBed>[])
          if (f.state == PlaceState.free) f,
      ],
      say: (f) => w.hospitalBed(f.no),
      sub: (f) => [f.ward, ?f.news].join(', '),
      obj: (_) => Obj.bed,
    );
    if (to == null || !mounted) return;
    final ok = await attempt(() async {
      await ref.read(wardProvider.notifier).move(b.no, to.no);
      await ref.read(staysProvider.notifier).move(b.no, to.no);
    });
    if (ok && mounted) context.toast(w.hospitalMoved(b.name!, to.no));
  }

  void _open(WardBed b) {
    if (context.wide) return setState(() => _bed = b.no);
    context.sheet<void>(
      (context) => EmdSheet(title: context.words.hospitalBed(b.no), children: _about(context, b, close: true)),
    );
  }

  /// The owner looks, the manager decides who lies where.
  bool get _noNames => RoleScope.of(context).seesNumbersOnly;

  List<BedAsk> get _asks => (ref.read(bedAsksProvider).value ?? const <BedAsk>[]).waiting;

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
        EmdButton.secondary(w.hospitalLeaving, wide: true, onPressed: () => this.context.open('mgLeaving'))
      else if (b.isUsed)
        EmdButton.secondary(
          w.hospitalMove,
          icon: EmdIcons.arrowRepeat,
          wide: true,
          onPressed: busy ? null : () => then(() => _move(b)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref
      ..watch(bedAsksProvider)
      ..watch(staysProvider);
    final asks = _asks;
    return CarePage(
      w.hospitalBeds,
      root: true,
      value: ref.watch(wardProvider),
      retry: () => ref.invalidate(wardProvider),
      acts: [
        if (ref.watch(wardProvider).value case final house? when house.isNotEmpty)
          Act(w.wardAdd, EmdIcons.plusLg, () => newWard(house)),
      ],
      panes: (context, house) {
        if (house.isEmpty) {
          return [
            Pane([
              EmdEmpty(
                w.hospitalNoWards,
                obj: Obj.bed,
                action: w.wardAdd,
                onAction: busy ? null : () => newWard(house),
              ),
            ]),
          ];
        }
        final ward = house.any((b) => b.ward == _ward) ? _ward : house.first.ward;
        final all = [
          for (final b in house)
            if (b.ward == ward) b,
        ];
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
              chosen: {ward},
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
