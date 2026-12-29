import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/care_page.dart';
import '../../shared/signed_rx.dart';
import 'widgets/paper.dart';

enum _Size { a5, a4, roll }

/// The paper before it is printed. Many patients want it in their hand.
class DxPrintScreen extends ConsumerStatefulWidget {
  const DxPrintScreen({super.key, required this.id, this.version});
  final String id;

  /// Null: the newest one.
  final int? version;

  @override
  ConsumerState<DxPrintScreen> createState() => _DxPrintScreenState();
}

class _DxPrintScreenState extends ConsumerState<DxPrintScreen> {
  _Size _size = _Size.a5;
  bool _letterhead = true;
  late String _language = 'en';

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return CarePage(
      w.print,
      value: ref.watch(signedRxProvider),
      retry: () => ref.invalidate(signedRxProvider),
      acts: [Act(w.papersPaper, EmdIcons.sliders, _paper)],
      panes: (context, all) {
        final rx = all.where((r) => r.id == widget.id).firstOrNull;
        if (rx == null) {
          return [
            Pane([EmdEmpty(w.papersNotFound, obj: Obj.prescription)]),
          ];
        }
        final v = rx.versions.where((v) => v.number == widget.version).firstOrNull ?? rx.now;
        return [
          Pane(
            [
              // for a patient who reads the other language: the doses are said in it, names of medicines stay
              InThatLanguage(Locale(_language), builder: (_) => RxPaper(rx, v, letterhead: _letterhead)),
            ],
            foot: [
              EmdButton(
                w.print,
                icon: EmdIcons.printer,
                onPressed: () => context
                  ..toast(w.printing)
                  ..back<void>(),
              ),
            ],
          ),
        ];
      },
    );
  }

  /// Size, language and letterhead. The paper behind the sheet changes at once.
  void _paper() => context.sheet<void>(
    (_) => StatefulBuilder(
      builder: (context, again) {
        final w = context.words;
        void set(VoidCallback change) {
          setState(change);
          again(() {});
        }

        return EmdSheet(
          title: w.papersPaper,
          foot: [EmdButton(w.done, onPressed: context.closeSheet<void>)],
          children: [
            EmdSeg(
              label: w.papersPaper,
              options: [(_Size.a5, 'A5'), (_Size.a4, 'A4'), (_Size.roll, w.papersRoll)],
              chosen: _size,
              onChanged: (s) => set(() => _size = s),
            ),
            const Gap(),
            EmdSeg(
              label: w.papersLanguage,
              options: const [('en', 'English'), ('hi', 'हिन्दी')],
              langs: const ['en', 'hi'],
              chosen: _language,
              onChanged: (l) => set(() => _language = l),
            ),
            const Gap(),
            EmdRow(
              w.papersLetterhead,
              sub: w.papersLetterheadWhat,
              end: EmdSwitch(
                label: w.papersLetterhead,
                on: _letterhead,
                onChanged: (on) => set(() => _letterhead = on),
              ),
            ),
          ],
        );
      },
    ),
  );
}
