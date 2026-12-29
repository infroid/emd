import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/role.dart';

/// Where does this person work today: on their own, in a small clinic, in a hospital, at home? The app then holds what belongs there. The
/// records of two places never mix. Here every place can be tried; the real app lists the seats that a clinic or hospital has given, and
/// "on my own".
class StWhichScreen extends ConsumerWidget {
  const StWhichScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words, now = RoleScope.of(context), app = RoleScope.appOf(context);
    void go(StaffRole role) => ref.read(roleProvider.notifier).go(role);
    if (app == null) {
      return EmdPage(
        head: EmdHead(w.entryWhichApp, leading: const BackKey()),
        children: [
          EmdSlab(
            children: [
              for (final a in StaffApp.values)
                EmdRow(w.appName(a.name), obj: a.obj, sub: w.appFor(a.name), onPressed: () => go(a.places.first)),
            ],
          ),
          const Gap.slab(),
          _shared(context, samples: true),
        ],
      );
    }
    Widget choice(StaffRole role, Obj obj) => EmdRow(
      w.placeOfWork(role.name),
      obj: obj,
      sub: w.placeHolds(role.name),
      picked: role == now,
      onPressed: () => go(role),
    );
    return EmdPage(
      head: EmdHead(w.entryWhich, leading: const BackKey()),
      children: [
        EmdSlab(choice: true, label: w.entryWhich, children: [for (final r in app.places) choice(r, r.place)]),
        EmdSection(w.entryOtherJobs),
        EmdSlab(choice: true, label: w.entryOtherJobs, children: [for (final r in app.jobs) choice(r, r.obj)]),
        if (RoleScope.sharesScreen(context)) ...[
          const Gap.slab(),
          _shared(context, samples: RoleScope.buildOf(context) == null),
        ],
      ],
    );
  }

  Widget _shared(BuildContext context, {required bool samples}) {
    final w = context.words;
    return EmdSlab(
      children: [
        EmdRow(w.entryShared, obj: Obj.lock, sub: w.entrySharedWhat, onPressed: () => context.open('stPin')),
        if (samples) EmdRow(w.entrySamples, obj: Obj.people, onPressed: () => context.open('stApps')),
      ],
    );
  }
}
