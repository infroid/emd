import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/care_page.dart';
import '../../shared/notices.dart';
import '../../shared/role.dart';

/// Which notices this person wants. A call and a dangerous result cannot be switched off.
class StNoticesSetScreen extends ConsumerStatefulWidget {
  const StNoticesSetScreen({super.key});

  @override
  ConsumerState<StNoticesSetScreen> createState() => _StNoticesSetScreenState();
}

class _StNoticesSetScreenState extends ConsumerState<StNoticesSetScreen> with Busy {
  @override
  Widget build(BuildContext context) {
    final w = context.words, role = RoleScope.of(context), all = ref.watch(noticesProvider(role)).value ?? const [];
    final kinds = {for (final n in all) n.kind}, keep = ref.read(noticeBoxProvider.notifier);
    return CarePage(
      w.noticesWhich,
      value: ref.watch(noticeBoxProvider),
      retry: () => ref.invalidate(noticeBoxProvider),
      panes: (context, box) => [
        Pane([
          EmdSlab(
            children: [
              for (final k in kinds)
                EmdRow(
                  w.noticesKind(k.name),
                  obj: k.obj,
                  sub: k.cannotWait ? w.noticesAlways : null,
                  end: k.cannotWait
                      ? null
                      : EmdSwitch(
                          label: w.noticesKind(k.name),
                          on: !box.off.contains(k),
                          onChanged: (on) => attempt(() => keep.want(k, on: on)),
                        ),
                ),
            ],
          ),
          const Gap.slab(),
          EmdSlab(
            children: [
              EmdRow(
                w.noticesQuiet,
                obj: Obj.clock,
                sub: w.noticesQuietWhat,
                end: EmdSwitch(
                  label: w.noticesQuiet,
                  on: box.quiet,
                  onChanged: (on) => attempt(() => keep.setQuiet(on: on)),
                ),
              ),
            ],
          ),
        ]),
      ],
    );
  }
}
