import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../../app/words.dart';
import '../../../shared/ward_tasks.dart';
import '../handover_news.dart';

/// Each patient with the first thing to know. All the rest opens with a tap.
class HandoverRows extends StatelessWidget {
  const HandoverRows(this.news, {super.key, this.read, this.onRead});
  final List<BedNews> news;

  /// Which beds the next nurse has read. Null: this is the page of the one who leaves.
  final Set<String>? read;
  final ValueChanged<String>? onRead;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final n in news)
        EmdRow(
          n.bed.name!,
          lead: EmdAvatar(n.bed.no),
          sub: n.says.firstOrNull?.$1 ?? context.words.nurseNothingNew,
          subTone: n.watch ? Tone.bad : Tone.muted,
          end: read?.contains(n.bed.no) ?? false
              ? const EmdTick(on: true)
              : n.says.isEmpty
              ? null
              : EmdObject(n.says.first.$2, size: 34),
          opens: true,
          onPressed: () => openHandover(context, news, n, read: read, onRead: onRead),
        ),
    ],
  );
}

/// Everything to know about one patient. The nurse who comes goes on from here to the next one that is not read yet.
Future<void> openHandover(
  BuildContext context,
  List<BedNews> news,
  BedNews first, {
  Set<String>? read,
  ValueChanged<String>? onRead,
}) => context.sheet<void>((_) => _ReadSheet(news, first, read, onRead));

class _ReadSheet extends StatefulWidget {
  const _ReadSheet(this.news, this.first, this.read, this.onRead);
  final List<BedNews> news;
  final BedNews first;
  final Set<String>? read;
  final ValueChanged<String>? onRead;

  @override
  State<_ReadSheet> createState() => _ReadSheetState();
}

class _ReadSheetState extends State<_ReadSheet> {
  late BedNews _now = widget.first;

  void _done(BedNews? next) {
    widget.onRead!(_now.bed.no);
    next == null ? context.closeSheet<void>() : setState(() => _now = next);
  }

  void _openBed() {
    final open = context.open, no = _now.bed.no;
    context.closeSheet<void>();
    open('nuBed', {'id': no});
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, bed = _now.bed, says = _now.says;
    final next = widget.news.where((n) => n.bed.no != bed.no && !(widget.read?.contains(n.bed.no) ?? true)).firstOrNull;
    return EmdSheet(
      title: '${bed.name}, ${bed.age}',
      sub: [w.nurseBed(bed.no), ?bed.why].join(', '),
      foot: [
        widget.onRead == null
            ? EmdButton.secondary(w.nurseBed(bed.no), onPressed: _openBed)
            : EmdButton(next == null ? w.nurseAllRead : w.nurseReadNext(next.bed.name!), onPressed: () => _done(next)),
      ],
      children: [
        if (says.isEmpty)
          EmdEmpty(w.nurseNothingNew, obj: Obj.clipboard)
        else
          EmdSlab(children: [for (final (words, obj) in says) EmdRow(words, obj: obj)]),
      ],
    );
  }
}

/// What is still to do, by time.
class LeftTasks extends StatelessWidget {
  const LeftTasks(this.tasks, {super.key});
  final List<WardTask> tasks;

  @override
  Widget build(BuildContext context) => EmdSlab(
    children: [
      for (final t in [...tasks.where((t) => !t.done)]..sort((a, b) => a.at.compareTo(b.at)))
        EmdRow(
          t.what,
          lead: EmdAvatar(t.bed),
          value: context.say.clock(t.at),
          valueTone: t.late ? Tone.warn : Tone.plain,
        ),
    ],
  );
}
