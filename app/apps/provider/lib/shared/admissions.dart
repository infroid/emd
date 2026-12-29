import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'bills.dart';
import 'busy.dart';
import 'role.dart';
import 'sample_desk.dart';
import 'ward.dart';

/// A doctor wants a bed for somebody: from the visit, from the emergency room, or from another ward.
@immutable
class BedAsk {
  const BedAsk(
    this.id,
    this.name,
    this.age,
    this.why,
    this.ward, {
    required this.by,
    required this.at,
    this.urgent = false,
    this.oxygen = false,
    this.fromBed,
    this.bed,
  });
  final String id, name, why, ward, by;
  final int age;
  final DateTime at;
  final bool urgent, oxygen;

  /// They lie in this bed now and move. Null: they come from outside of the wards.
  final String? fromBed;

  /// The bed that is kept for them. What is still missing then are the papers.
  final String? bed;

  BedAsk withBed(String bed) =>
      BedAsk(id, name, age, why, ward, by: by, at: at, urgent: urgent, oxygen: oxygen, fromBed: fromBed, bed: bed);
}

extension WhoWaits on List<BedAsk> {
  /// The urgent ones first, then who waits longest. Whoever has a bed already is not in it.
  List<BedAsk> get waiting => [
    for (final a in this)
      if (a.bed == null) a,
  ]..sort((a, b) => a.urgent == b.urgent ? a.at.compareTo(b.at) : (a.urgent ? -1 : 1));
}

/// The kinds of ward that a doctor can ask for.
const wardKinds = ['General', 'Ward 3', 'Maternity', 'ICU'];

final bedAsksProvider = AsyncNotifierProvider<BedAsksKeeper, List<BedAsk>>(BedAsksKeeper.new);

class BedAsksKeeper extends SampleDesk<List<BedAsk>> {
  DateTime get _now => ref.read(clockProvider).now();

  @override
  List<BedAsk> filled() => [
    BedAsk(
      'suresh',
      'Suresh Yadav',
      54,
      'Short of breath',
      'Ward 3',
      by: 'Dr. Neha Sheikh',
      at: _now.subtract(const Duration(minutes: 18)),
      urgent: true,
      oxygen: true,
    ),
  ];
  @override
  List<BedAsk> empty() => const [];

  Future<void> add(
    String name,
    int age,
    String why,
    String ward, {
    required String by,
    bool urgent = false,
    bool oxygen = false,
    String? fromBed,
  }) => change(
    (all) => [
      BedAsk('$name $ward', name, age, why, ward, by: by, at: _now, urgent: urgent, oxygen: oxygen, fromBed: fromBed),
      for (final a in all)
        if (a.name != name) a,
    ],
  );

  /// Keeps [bed] for whoever [ask] is about. Somebody who lies in another bed moves, and that is all there is to do.
  Future<void> give(BedAsk ask, String bed) async {
    final ward = ref.read(wardProvider.notifier), from = ask.fromBed;
    if (from != null) {
      await ward.move(from, bed);
      await ref.read(staysProvider.future);
      await ref.read(staysProvider.notifier).move(from, bed);
      return done(ask.id);
    }
    await ward.give(bed, name: ask.name, age: ask.age, why: ask.why, from: ask.by);
    await change((all) => all.withOne((a) => a.id == ask.id, (a) => a.withBed(bed)));
  }

  /// The papers are complete, or nobody needs the bed any more.
  Future<void> done(String id) => change(
    (all) => [
      for (final a in all)
        if (a.id != id) a,
    ],
  );
}

/// The doctor asks for a bed. The desk and the nurse of the ward see it at once.
class BedAskSheet extends ConsumerStatefulWidget {
  const BedAskSheet(this.name, this.age, {super.key, this.fromBed, this.why = ''});
  final String name, why;
  final int age;
  final String? fromBed;

  @override
  ConsumerState<BedAskSheet> createState() => _BedAskSheetState();
}

class _BedAskSheetState extends ConsumerState<BedAskSheet> with Busy {
  late String _why = widget.why;
  String? _ward;
  bool _urgent = false, _oxygen = false;

  Future<void> _ask() async {
    final by = seatOf(RoleScope.of(context)).person, said = context.words.admitAsked;
    final ok = await attempt(
      () => ref
          .read(bedAsksProvider.notifier)
          .add(
            widget.name,
            widget.age,
            _why.trim(),
            _ward!,
            by: by,
            urgent: _urgent,
            oxygen: _oxygen,
            fromBed: widget.fromBed,
          ),
    );
    if (!ok || !mounted) return;
    context
      ..toast(said)
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(bedAsksProvider);
    return EmdSheet(
      title: widget.fromBed == null ? w.admitTitle : w.admitMove,
      sub: '${widget.name}, ${widget.age}',
      foot: [EmdButton(w.admitAsk, onPressed: busy || _ward == null || _why.trim().isEmpty ? null : _ask)],
      children: [
        EmdPills<String>(
          label: w.admitWard,
          options: [for (final k in wardKinds) (k, k)],
          chosen: {?_ward},
          onChanged: (k) => setState(() => _ward = k),
        ),
        const Gap(),
        EmdField(
          w.admitWhy,
          start: _why,
          hint: w.admitWhyHint,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _why = t),
        ),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(
              w.admitNow,
              end: EmdSwitch(label: w.admitNow, on: _urgent, onChanged: (on) => setState(() => _urgent = on)),
            ),
            EmdRow(
              w.admitOxygen,
              end: EmdSwitch(label: w.admitOxygen, on: _oxygen, onChanged: (on) => setState(() => _oxygen = on)),
            ),
          ],
        ),
      ],
    );
  }
}
