import 'dart:async';

import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'call_controller.dart';
import 'check_controller.dart';
import 'widgets/call_hold.dart';
import 'widgets/call_picture.dart';
import 'widgets/check_sheet.dart';

/// A video visit. It never starts by itself: whoever comes by a link goes through the check first.
class VideoScreen extends ConsumerWidget {
  const VideoScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdNight(
    child: Builder(
      builder: (context) => switch (ref.watch(visitProvider(id))) {
        AsyncValue(:final value?) => _Video(value),
        final loading => EmdPage(
          head: EmdHead(context.words.visitsVideo, leading: const BackKey(close: true)),
          children: [
            AsyncView(loading, onRetry: () => ref.invalidate(visitProvider(id)), builder: (_, _) => const Gap()),
          ],
        ),
      },
    ),
  );
}

class _Video extends ConsumerStatefulWidget {
  const _Video(this.visit);
  final Visit visit;

  @override
  ConsumerState<_Video> createState() => _VideoState();
}

class _VideoState extends ConsumerState<_Video> {
  late final _call = videoCallProvider(widget.visit.id);

  @override
  void initState() {
    super.initState();
    ref.listenManual(_call, (before, now) {
      if (before?.stage != CallStage.over && now.stage == CallStage.over) _leave(context.words.visitsCallEnded);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_start()));
  }

  Future<void> _start() async {
    if (!mounted) return;
    final checked =
        ref.read(checkedProvider).take(widget.visit.id) ??
        await context.sheet<Checked>((_) => EmdNight(child: CheckSheet(widget.visit)));
    if (!mounted) return;
    if (checked == null) return context.back<void>();
    await ref.read(_call.notifier).start(checked);
  }

  void _leave(String? say) {
    context.back<void>();
    if (say != null) context.toast(say, kind: ToastKind.news, icon: EmdIcons.telephoneX);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, call = ref.watch(_call), visit = widget.visit;
    final away = call.stage == CallStage.held || call.stage == CallStage.failed;
    final talked = call.stage == CallStage.on;
    return EmdPage(
      head: EmdHead(w.visitsVideo),
      foot: away ? null : CallKeys(visit, onEnd: () => _leave(talked ? w.visitsCallEnded : w.visitsLeftBefore)),
      children: [
        if (away) CallHold(visit, onLeave: _leave, onAgain: () => unawaited(_start())) else CallPicture(visit),
      ],
    );
  }
}
