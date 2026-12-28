import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/open_replies.dart';
import '../../shared/patient_words.dart';
import 'day_controller.dart';
import 'widgets/done_list.dart';
import 'widgets/reply_card.dart';
import 'widgets/reply_words.dart';
import 'widgets/routine_list.dart';

enum _View { needsYou, routine, done }

/// Which reply needs the doctor first?
class DxInboxScreen extends ConsumerStatefulWidget {
  const DxInboxScreen({super.key});

  @override
  ConsumerState<DxInboxScreen> createState() => _DxInboxScreenState();
}

class _DxInboxScreenState extends ConsumerState<DxInboxScreen> {
  _View _view = _View.needsYou;

  void _show(_View view) => setState(() => _view = view);

  @override
  Widget build(BuildContext context) {
    ref.listen(followUpsProvider, (_, now) {
      if (now.hasValue) ref.read(openRepliesProvider.notifier).count(now.requireValue);
    });
    return EmdPage(
      head: EmdBigHead(context.words.dayFollowUps),
      children: [
        AsyncView(
          ref.watch(followUpsProvider),
          onRetry: () => ref.invalidate(followUpsProvider),
          builder: (context, all) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _views(context, all),
              const Gap(),
              switch (_view) {
                _View.needsYou => _NeedsYou(all.open, onRoutine: () => _show(_View.routine)),
                _View.routine => RoutineList(all),
                _View.done => DoneList(all, onPutBack: () => _show(_View.needsYou)),
              },
            ],
          ),
        ),
      ],
    );
  }

  Widget _views(BuildContext context, FollowUps all) {
    final w = context.words;
    String counted(String name, int n) => n == 0 ? name : '$name $n';
    return EmdSeg(
      label: w.dayShow,
      options: [
        (_View.needsYou, counted(w.dayNeedsYou, all.open.length)),
        (_View.routine, counted(w.dayRoutine, all.onTrackNow + all.openRefills.length)),
        (_View.done, w.done),
      ],
      chosen: _view,
      onChanged: _show,
    );
  }
}

/// The first reply whole, the others as a list. The server puts possible red flags first.
class _NeedsYou extends StatelessWidget {
  const _NeedsYou(this.open, {required this.onRoutine});
  final List<PatientReply> open;
  final VoidCallback onRoutine;

  @override
  Widget build(BuildContext context) {
    final w = context.words, top = open.firstOrNull;
    if (top == null) {
      return EmdEmpty(w.dayNoReply, obj: Obj.chat, words: w.dayAiCanMiss, action: w.daySeeRoutine, onAction: onRoutine);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdRow(
          [top.name, if (top.age != null) '${top.age}'].join(', '),
          lead: PatientFace(top.name),
          sub: '${top.isRed ? w.dayRedFlag : w.dayPleaseReview}, ${w.dayNumber(top.day).toLowerCase()}',
          subTone: top.isRed ? Tone.bad : Tone.warn,
        ),
        const Gap(),
        ReplyCard(top, key: ValueKey(top.id), onWrite: () => _write(context, top), onDone: () {}),
        if (open.length > 1) ...[
          EmdSection(w.dayThen),
          EmdSlab(
            children: [
              for (final r in open.skip(1))
                EmdRow(
                  r.name,
                  lead: PatientFace(r.name),
                  sub: r.isRed ? w.dayRedFlag : context.symptomsOf(r.symptoms) ?? w.dayPleaseReview,
                  subTone: r.isRed ? Tone.bad : Tone.warn,
                  onPressed: () => context.sheet<void>((_) => _ReplySheet(r.id, onWrite: () => _write(context, r))),
                ),
            ],
          ),
        ],
        const Gap(),
        Words.small(w.dayAiSorts),
      ],
    );
  }

  void _write(BuildContext context, PatientReply r) => context.open('waFollow', {'id': r.id});
}

/// Another reply, before its turn.
class _ReplySheet extends ConsumerWidget {
  const _ReplySheet(this.id, {required this.onWrite});
  final String id;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reply = ref.watch(followUpsProvider).value?.replies.where((r) => r.id == id).firstOrNull;
    if (reply == null) return const SizedBox();
    return EmdSheet(
      title: reply.name,
      sub: [if (reply.age != null) '${reply.age}', context.words.dayNumber(reply.day).toLowerCase()].join(', '),
      children: [
        ReplyCard(
          reply,
          onWrite: () {
            context.closeSheet<void>();
            onWrite();
          },
          onDone: context.closeSheet<void>,
        ),
      ],
    );
  }
}
