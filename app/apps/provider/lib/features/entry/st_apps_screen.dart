import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Only in the preview: the four apps for staff and every place in them, to look at with made-up people.
class StAppsScreen extends ConsumerWidget {
  const StAppsScreen({super.key});

  /// No app of their own: a screen on the wall, EMD's own people, and what a patient opens from a link.
  static const _beside = [StaffRole.waitingRoom, StaffRole.console, StaffRole.patientPages];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    EmdKeys keys(List<StaffRole> roles, String Function(StaffRole role) name) => EmdKeys.big([
      for (final r in roles) KeyItem(name(r), obj: r.obj, onPressed: () => ref.read(roleProvider.notifier).go(r)),
    ]);
    return EmdPage(
      head: EmdHead(w.entrySamples, leading: const BackKey()),
      children: [
        for (final (i, app) in StaffApp.values.indexed) ...[
          EmdSection(w.appName(app.name), first: i == 0),
          keys(app.roles, (r) => w.placeOfWork(r.name)),
        ],
        EmdSection(w.entryBeside),
        keys(_beside, context.roleName),
      ],
    );
  }
}
