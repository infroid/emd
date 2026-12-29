import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/ward.dart';

/// What was used at a bed. One entry tells the store and the bill at once, so nothing is written down twice.
class NuUseScreen extends ConsumerStatefulWidget {
  const NuUseScreen({super.key, required this.id, this.name});

  /// A bed, a token, or a visit at home. Then [name] is the patient's.
  final String id;
  final String? name;

  @override
  ConsumerState<NuUseScreen> createState() => _NuUseScreenState();
}

class _NuUseScreenState extends ConsumerState<NuUseScreen> {
  static const _things = [
    ('IV line', Obj.iv, 18),
    ('Syringe 5 ml', Obj.injection, 40),
    ('Dressing', Obj.bandage, 22),
    ('Gloves, pair', Obj.gloves, 60),
  ];
  final _used = <String, int>{};

  int get _count => _used.values.fold(0, (a, b) => a + b);

  @override
  Widget build(BuildContext context) {
    final w = context.words, bed = ref.watch(wardProvider).value?.where((b) => b.no == widget.id).firstOrNull;
    return EmdPage(
      head: EmdHead(w.nurseUsed, sub: widget.name ?? bed?.name ?? widget.id, leading: const BackKey()),
      foot: EmdFoot(
        note: w.nurseUsedWhere,
        children: [
          EmdButton(
            w.save,
            onPressed: _count == 0
                ? null
                : () => context
                    ..toast(w.nurseUsedSaved(_count))
                    ..back<void>(),
          ),
        ],
      ),
      children: [
        EmdSlab(
          children: [
            for (final (name, obj, left) in _things)
              EmdRow(
                name,
                // the two keys need the room on a narrow phone
                obj: MediaQuery.sizeOf(context).width < 390 ? null : obj,
                sub: w.nurseLeftHere(left - (_used[name] ?? 0)),
                end: EmdStepper(
                  value: _used[name] ?? 0,
                  max: left,
                  less: w.nurseLess(name),
                  more: w.nurseMore(name),
                  onChanged: (n) => setState(() => _used[name] = n.toInt()),
                ),
              ),
          ],
        ),
        const Gap(),
        EmdButton.quiet(
          w.nurseScanOther,
          icon: EmdIcons.qrCodeScan,
          onPressed: () => context.toast(w.nurseScanPretend, kind: ToastKind.news),
        ),
      ],
    );
  }
}
