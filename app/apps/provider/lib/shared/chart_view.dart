import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'busy.dart';
import 'chart.dart';
import 'check_row.dart';
import 'doses.dart';
import 'patient_words.dart';
import 'result_range.dart';
import 'role.dart';

enum ChartPart { results, medicines, fluids, notes }

/// Everything that is written down about one bed, the same for the doctor and the nurse: results, what was given, fluids, notes.
class ChartView extends ConsumerStatefulWidget {
  const ChartView(this.bed, {super.key, this.start = ChartPart.results});
  final String bed;
  final ChartPart start;

  @override
  ConsumerState<ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends ConsumerState<ChartView> {
  late ChartPart _part = widget.start;

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSeg(
          label: w.chart,
          options: [for (final p in ChartPart.values) (p, w.chartPart(p.name))],
          chosen: _part,
          onChanged: (p) => setState(() => _part = p),
        ),
        const Gap.slab(),
        switch (_part) {
          ChartPart.results => _Results(widget.bed),
          ChartPart.medicines => _Given(widget.bed),
          ChartPart.fluids => FluidsView(widget.bed),
          ChartPart.notes => _Notes(widget.bed),
        },
      ],
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results(this.bed);
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(bedReportsProvider).value?[bed] ?? const <BedReport>[];
    if (all.isEmpty) return EmdEmpty(w.chartNoResults, obj: Obj.lab);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdSection('${all.first.name}, ${context.say.dayTime(all.first.at)}', first: true),
        _report(all.first),
        for (final r in all.skip(1)) ...[
          const Gap(),
          EmdMore('${r.name}, ${context.say.dayTime(r.at)}', children: [_report(r)]),
        ],
      ],
    );
  }

  Widget _report(BedReport r) => EmdSlab.pad(
    children: [
      if (r.words != null) Words(r.words!),
      for (final (n, v) in r.results.indexed) ...[if (n > 0) const Gap(), ResultRange(v)],
    ],
  );
}

class _Given extends ConsumerWidget {
  const _Given(this.bed);
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    final all = [...?ref.watch(dueProvider).value?.where((d) => d.bed == bed)]
      ..sort((a, b) => b.time.compareTo(a.time));
    if (all.isEmpty) return EmdEmpty(w.chartNoDoses, obj: Obj.pillbottle);
    return EmdSlab(
      children: [
        for (final d in all)
          EmdRow(
            '${d.name} ${d.strength}',
            obj: d.obj,
            sub: [w.chartDose(d.end.name), if (d.by != null) d.by!, if (d.why.isNotEmpty) d.why].join(', '),
            subTone: switch (d.end) {
              DoseEnd.held || DoseEnd.refused => Tone.warn,
              DoseEnd.open => Tone.act,
              DoseEnd.given => Tone.muted,
            },
            when: context.say.clock(d.time),
          ),
      ],
    );
  }
}

/// What went in and came out today, with the sum.
class FluidsView extends ConsumerWidget {
  const FluidsView(this.bed, {super.key});
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, writes = !RoleScope.of(context).isDoctor;
    final all = [...?ref.watch(fluidsProvider).value?.where((f) => f.bed == bed)]..sort((a, b) => b.at.compareTo(a.at));
    final most = [all.taken, all.lost, 1].reduce((a, b) => a > b ? a : b), sum = all.taken - all.lost;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdBig('${sum > 0 ? '+' : ''}$sum', unit: 'ml', over: w.fluidsToday, center: true),
        const Gap(),
        for (final (name, ml) in [(w.fluidsIn, all.taken), (w.fluidsOut, all.lost)]) ...[
          SideBySide(start: Words.small(name), end: Words('$ml ml', strong: true)),
          const Gap.s(),
          EmdTrack(ml / most, label: '$name $ml ml'),
          const Gap(),
        ],
        if (writes) ...[
          EmdButton(w.fluidsAdd, icon: EmdIcons.plus, onPressed: () => context.sheet<void>((_) => FluidSheet(bed))),
          const Gap(),
        ],
        if (all.isNotEmpty)
          EmdSlab(
            children: [
              for (final f in all) EmdRow(w.fluidKind(f.kind.name), value: '${f.ml} ml', sub: context.say.time(f.at)),
            ],
          ),
      ],
    );
  }
}

/// One more line of the fluid chart.
class FluidSheet extends ConsumerStatefulWidget {
  const FluidSheet(this.bed, {super.key});
  final String bed;

  @override
  ConsumerState<FluidSheet> createState() => _FluidSheetState();
}

class _FluidSheetState extends ConsumerState<FluidSheet> with Busy {
  FluidKind? _kind;
  int _ml = 0;

  /// More than a person takes or loses at once: a slip of the finger.
  bool get _slip => _ml > 3000;

  Future<void> _save() async {
    if (!await attempt(() => ref.read(fluidsProvider.notifier).add(widget.bed, _kind!, _ml)) || !mounted) return;
    context.closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(fluidsProvider);
    return EmdSheet(
      title: w.fluidsAdd,
      foot: [EmdButton(w.save, onPressed: busy || _kind == null || _ml < 1 || _slip ? null : _save)],
      children: [
        EmdPills<FluidKind>(
          label: w.fluidsAdd,
          options: [for (final k in FluidKind.values) (k, w.fluidKind(k.name))],
          chosen: {?_kind},
          onChanged: (k) => setState(() => _kind = k),
        ),
        const Gap(),
        EmdField(
          'ml',
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          error: _slip ? w.vitalSlip : null,
          onChanged: (t) => setState(() => _ml = int.tryParse(t) ?? 0),
        ),
      ],
    );
  }
}

class _Notes extends ConsumerWidget {
  const _Notes(this.bed);
  final String bed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, all = ref.watch(wardNotesProvider).value?.where((n) => n.bed == bed) ?? const <WardNote>[];
    final check = ref.watch(assessmentsProvider).value?[bed];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (check != null) ...[
          EmdSlab(children: [CheckRow(check)]),
          const Gap(),
        ],
        if (all.isEmpty)
          EmdEmpty(w.chartNoNotes, obj: Obj.report)
        else
          EmdSlab(
            children: [for (final n in all) EmdRow(n.text, sub: '${shortName(n.by)}, ${context.say.dayTime(n.at)}')],
          ),
        const Gap(),
        EmdButton.secondary(
          w.chartAddNote,
          icon: EmdIcons.pencil,
          onPressed: () => context.sheet<bool>((_) => WardNoteSheet(bed)),
        ),
      ],
    );
  }
}

/// One line about somebody in a bed. It closes with true once it is saved.
class WardNoteSheet extends ConsumerStatefulWidget {
  const WardNoteSheet(this.bed, {super.key, this.title, this.without});
  final String bed;
  final String? title;

  /// The words of a second button that goes on without a note.
  final String? without;

  @override
  ConsumerState<WardNoteSheet> createState() => _WardNoteSheetState();
}

class _WardNoteSheetState extends ConsumerState<WardNoteSheet> with Busy {
  String _text = '';

  Future<void> _save() async {
    final by = seatOf(RoleScope.of(context)).person;
    if (!await attempt(() => ref.read(wardNotesProvider.notifier).add(widget.bed, _text.trim(), by: by)) || !mounted) {
      return;
    }
    context.closeSheet(true);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    ref.watch(wardNotesProvider);
    return EmdSheet(
      title: widget.title ?? w.chartAddNote,
      sub: w.orderBed(widget.bed),
      foot: [
        EmdButton(w.save, onPressed: busy || _text.trim().isEmpty ? null : _save),
        if (widget.without case final words?)
          EmdButton.quiet(words, onPressed: busy ? null : () => context.closeSheet(true)),
      ],
      children: [
        EmdField(
          w.chartNote,
          nameHidden: true,
          hint: w.chartNoteHint,
          lines: 3,
          capitals: TextCapitalization.sentences,
          onChanged: (t) => setState(() => _text = t),
        ),
      ],
    );
  }
}
