import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'patient_words.dart';
import 'theatre.dart';
import 'ward.dart';

/// Plans an operation, or moves one: who, what, when, in which room. A time that another operation needs cannot be taken.
class OperationSheet extends ConsumerStatefulWidget {
  const OperationSheet({super.key, this.now, this.by});

  /// Null: a new one.
  final Operation? now;

  /// The surgeon of a new one. Null: it is asked, because somebody else plans it.
  final String? by;

  @override
  ConsumerState<OperationSheet> createState() => _OperationSheetState();
}

class _OperationSheetState extends ConsumerState<OperationSheet> with Busy {
  late String? _bed = widget.now?.bed;
  late String _what = widget.now?.what ?? '';
  late int? _at = widget.now?.at;
  late int _room = widget.now?.room ?? 1;
  late int _minutes = widget.now?.minutes ?? 60;
  late String? _by = widget.by;

  Future<void> _pickTime() async {
    final at = await context.askTime(context.words.operationWhen, start: _at ?? 15 * 60, step: 15);
    if (at != null && mounted) setState(() => _at = at);
  }

  Future<void> _pickWho(List<WardBed> beds) async {
    final b = await context.askOne(
      context.words.operationWho,
      beds,
      say: (b) => '${b.name}, ${b.age}',
      sub: (b) => context.words.orderBed(b.no),
    );
    if (b != null && mounted) setState(() => _bed = b.no);
  }

  Future<void> _save(WardBed who) async {
    final keep = ref.read(theatreProvider.notifier);
    final ok = await attempt(
      () => widget.now == null
          ? keep.add(
              Operation(who.no, who.name!, _what.trim(), _at!, _room, TheatreStage.ward, by: _by!, minutes: _minutes),
            )
          : keep.plan(who.no, at: _at!, room: _room),
    );
    if (ok && mounted) context.closeSheet<void>();
  }

  Future<void> _pickSurgeon() async {
    final by = await context.askOne(context.words.operationBy, Operation.surgeons, say: (s) => s, chosen: _by);
    if (by != null && mounted) setState(() => _by = by);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, all = ref.watch(theatreProvider).value ?? const <Operation>[];
    final beds = [
      for (final b in ref.watch(myWardProvider).value ?? const <WardBed>[])
        if (b.isUsed && (b.no == _bed || !all.any((o) => o.bed == b.no))) b,
    ];
    final who = beds.where((b) => b.no == _bed).firstOrNull, now = context.say.now.minuteOfDay;
    final past = _at != null && _at! < now;
    final other = _at == null ? null : inTheWay(all, at: _at!, minutes: _minutes, room: _room, but: _bed);
    return EmdSheet(
      title: widget.now == null ? w.operationNew : w.operationMove,
      sub: widget.now?.name,
      foot: [
        EmdButton(
          w.save,
          onPressed:
              busy ||
                  who == null ||
                  (widget.now == null && _by == null) ||
                  _what.trim().isEmpty ||
                  _at == null ||
                  past ||
                  other != null
              ? null
              : () => _save(who),
        ),
      ],
      children: [
        if (widget.now == null) ...[
          EmdPicker(w.operationWho, value: who?.name, hint: w.operationWhoHint, onPressed: () => _pickWho(beds)),
          const Gap(),
          if (widget.by == null) ...[
            EmdPicker(w.operationBy, value: _by, hint: w.operationWhoHint, onPressed: _pickSurgeon),
            const Gap(),
          ],
          EmdField(
            w.operationWhat,
            hint: w.operationWhatHint,
            capitals: TextCapitalization.sentences,
            onChanged: (t) => setState(() => _what = t),
          ),
          const Gap(),
          EmdPills<int>(
            label: w.operationLong,
            options: [
              for (final m in const [30, 60, 90, 120, 180]) (m, context.span(m)),
            ],
            chosen: {_minutes},
            onChanged: (m) => setState(() => _minutes = m),
          ),
          const Gap(),
        ],
        EmdPicker(
          w.operationWhen,
          value: _at == null ? null : context.say.clock(_at!),
          hint: w.operationWhenHint,
          onPressed: _pickTime,
        ),
        if (past) Words.small(w.operationPast, tone: Tone.bad),
        if (other != null) Words.small(w.operationTaken(other.what, context.say.clock(other.at)), tone: Tone.bad),
        const Gap(),
        EmdSeg(
          label: w.operationRoomAsk,
          options: [
            for (final r in const [1, 2]) (r, w.operationRoom(r)),
          ],
          chosen: _room,
          onChanged: (r) => setState(() => _room = r),
        ),
      ],
    );
  }
}
