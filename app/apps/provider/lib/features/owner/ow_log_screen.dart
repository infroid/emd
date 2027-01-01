import 'package:emd_core/emd_core.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/log.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'staff_controller.dart';

/// Who did what, and when. Nobody can change a line, not even the owner.
class OwLogScreen extends ConsumerStatefulWidget {
  const OwLogScreen({super.key});

  @override
  ConsumerState<OwLogScreen> createState() => _OwLogScreenState();
}

class _OwLogScreenState extends ConsumerState<OwLogScreen> {
  LogKind? _kind;
  String? _who;
  Day? _day;

  Future<void> _pickWho(List<LogLine> all) async {
    final w = context.words;
    final to = await context.askOne<String>(
      w.ownerWho,
      [
        '',
        ...{for (final l in all) l.who},
      ],
      say: (n) => n.isEmpty ? w.ownerEveryone : n,
      chosen: _who ?? '',
    );
    if (to != null) setState(() => _who = to.isEmpty ? null : to);
  }

  Future<void> _pickDay() async {
    if (_day != null) return setState(() => _day = null);
    final today = context.say.now.indiaDay;
    final to = await context.askDay(context.words.day, start: today, first: today.add(-90), last: today);
    if (to != null) setState(() => _day = to);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, firm = RoleScope.of(context).firm, news = ref.watch(loggedProvider(firm));
    return CarePage(
      w.ownerLog,
      value: ref.watch(logProvider(firm)).whenData((before) => [...news, ...before]),
      retry: () => ref.invalidate(logProvider(firm)),
      acts: [Act(w.ownerFile, EmdIcons.download, () => context.toast(w.ownerFileMade))],
      panes: (context, all) {
        final shown = [
          for (final l in all)
            if ((_kind == null || l.kind == _kind) &&
                (_who == null || l.who == _who) &&
                (_day == null || l.at.indiaDay == _day))
              l,
        ];
        final kinds = [
          (null, w.ownerAll),
          for (final k in LogKind.values)
            if (k != LogKind.house || firm == Firm.hospital) (k, w.ownerLogKind(k.name)),
        ];
        return [
          Pane([
            // five names do not fit beside each other on a phone
            if (kinds.length > 4)
              EmdPills<LogKind?>(
                label: w.ownerShow,
                slide: true,
                options: kinds,
                chosen: {_kind},
                onChanged: (k) => setState(() => _kind = k),
              )
            else
              EmdSeg<LogKind?>(
                label: w.ownerShow,
                options: kinds,
                chosen: _kind,
                onChanged: (k) => setState(() => _kind = k),
              ),
            const Gap(),
            Row(
              children: [
                EmdPill(
                  _who ?? w.ownerEveryone,
                  icon: EmdIcons.person,
                  on: _who != null,
                  onPressed: () => _pickWho(all),
                ),
                const SizedBox(width: 8),
                EmdPill(
                  _day == null ? w.ownerAnyDay : context.say.onDay(_day!),
                  icon: EmdIcons.calendar4,
                  on: _day != null,
                  onPressed: _pickDay,
                ),
              ],
            ),
            const Gap(),
            if (shown.isEmpty)
              EmdEmpty(w.nothingHere, obj: Obj.records)
            else
              EmdTable<LogLine>(
                rows: shown,
                onOpen: _open,
                columns: [
                  EmdCol(w.ownerWhen, (l) => EmdCell(context.say.dayTime(l.at)), flex: 3, by: (l) => l.at),
                  EmdCol(w.ownerWho, (l) => EmdCell(l.who, strong: true), flex: 3, by: (l) => l.who),
                  EmdCol(w.ownerWhat, (l) => EmdCell(l.what, tone: l.watch ? Tone.warn : Tone.plain), flex: 5),
                ],
                row: (l) => EmdRow(
                  l.what,
                  lead: EmdAvatar(initialsOf(l.who), pic: pictureOf(l.who)),
                  sub: l.watch ? w.ownerLook : context.say.dayTime(l.at),
                  subTone: l.watch ? Tone.warn : Tone.muted,
                  onPressed: () => _open(l),
                ),
              ),
          ]),
        ];
      },
    );
  }

  void _open(LogLine l) => context.sheet<void>((_) => _LineSheet(l, RoleScope.of(context).firm));
}

/// A line of the log in full: who, when, where, and what it was made of. Whoever did something odd can be kept out until it is clear.
class _LineSheet extends ConsumerStatefulWidget {
  const _LineSheet(this.line, this.firm);
  final LogLine line;
  final Firm firm;

  @override
  ConsumerState<_LineSheet> createState() => _LineSheetState();
}

class _LineSheetState extends ConsumerState<_LineSheet> with Busy {
  Future<void> _hold() async {
    final w = context.words, name = widget.line.who;
    final ok = await attempt(
      () => ref.read(staffProvider(widget.firm).notifier).hold(name, on: true),
      log: (LogKind.access, w.logHeld(name)),
    );
    if (!ok || !mounted) return;
    context
      ..toast(w.ownerHeldNow(name))
      ..closeSheet<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, l = widget.line;
    final them = ref.watch(staffProvider(widget.firm)).value?.where((m) => m.name == l.who).firstOrNull;
    return EmdSheet(
      title: l.what,
      sub: context.say.dayTime(l.at),
      foot: [
        if (l.watch && them != null && !them.held && them.name != seatOf(RoleScope.of(context)).person)
          EmdButton.secondary(w.ownerStopSignIn, icon: EmdIcons.lock, onPressed: busy ? null : _hold),
      ],
      children: [
        EmdSlab(
          children: [
            EmdRow(
              l.who,
              lead: EmdAvatar(initialsOf(l.who), pic: pictureOf(l.who)),
              sub: them?.phone,
            ),
            if (l.where.isNotEmpty) EmdRow(w.ownerWhere, obj: Obj.mobile, sub: l.where),
            for (final m in l.more) EmdRow(m, obj: Obj.records),
          ],
        ),
        if (l.watch) ...[const Gap(), Words.small(w.ownerWatchWhy)],
      ],
    );
  }
}
