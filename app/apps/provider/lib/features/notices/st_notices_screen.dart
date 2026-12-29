import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/notices.dart';
import '../../shared/patient_words.dart';
import '../../shared/role.dart';

/// What came in today. What cannot wait stands on top, until somebody has answered it.
class StNoticesScreen extends ConsumerStatefulWidget {
  const StNoticesScreen({super.key});

  @override
  ConsumerState<StNoticesScreen> createState() => _StNoticesScreenState();
}

class _StNoticesScreenState extends ConsumerState<StNoticesScreen> {
  /// New when the page was opened. The dots stay while it is open.
  Set<String>? _new;

  void _seen(List<Notice> all, NoticeBox box) {
    if (_new != null) return;
    _new = {
      for (final n in all)
        if (!box.seen.contains(n.key)) n.key,
    };
    if (_new!.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // not seen on the server: the dots come back, nothing is lost
      if (mounted) await ref.read(noticeBoxProvider.notifier).see(all).onError((_, _) {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context), box = ref.watch(noticeBoxProvider).value;
    return CarePage(
      w.notices,
      value: ref.watch(noticesProvider(role)),
      retry: () => ref.invalidate(noticesProvider(role)),
      acts: [Act(w.noticesWhich, EmdIcons.gear, () => context.open('stNoticesSet'))],
      panes: (context, all) {
        if (box != null) _seen(all, box);
        final shown = [
              for (final n in all)
                if (n.kind.cannotWait || !(box?.off.contains(n.kind) ?? false)) n,
            ],
            now = shown.where((n) => n.kind.cannotWait),
            rest = shown.where((n) => !n.kind.cannotWait);
        return [
          Pane([
            if (shown.isEmpty) EmdEmpty(w.noticesNone, obj: Obj.bell),
            if (now.isNotEmpty) ...[
              EmdSection(w.noticesNow, first: true),
              EmdSlab(children: [for (final n in now) _row(context, n)]),
            ],
            if (rest.isNotEmpty) ...[
              EmdSection(w.today, first: now.isEmpty),
              EmdSlab(children: [for (final n in rest) _row(context, n)]),
            ],
          ]),
        ];
      },
    );
  }

  Widget _row(BuildContext context, Notice n) => EmdRow(
    context.words.noticesTitle(n.kind.name, n.name, n.n),
    obj: n.kind.obj,
    sub: n.what.isEmpty ? context.ago(n.at) : '${n.what}, ${context.ago(n.at)}',
    subTone: n.kind.cannotWait ? Tone.bad : Tone.muted,
    news: _new?.contains(n.key) ?? false,
    onPressed: () => n.id == null ? context.goTo(n.opens) : context.open(n.opens, {'id': n.id!, 'name': n.name}),
  );
}
