import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import 'setup_controller.dart';

/// Brings the patients of an old list. It shows what it found before it takes anything, and never puts two people together by itself.
class SuImportScreen extends ConsumerStatefulWidget {
  const SuImportScreen({super.key});

  @override
  ConsumerState<SuImportScreen> createState() => _SuImportScreenState();
}

class _SuImportScreenState extends ConsumerState<SuImportScreen> with Busy {
  bool _read = false, _mayAsk = false;

  Future<void> _bring() async {
    final keeper = ref.read(setupProvider.notifier);
    if (!await attempt(() => keeper.finish(SetupStep.patients, (now) => now)) || !mounted) return;
    context.toast(context.words.setupBrought(397));
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, loaded = ref.watch(setupProvider);
    return EmdPage(
      head: EmdHead(w.setupStep('patients'), leading: const BackKey()),
      foot: EmdFoot(
        children: [
          if (_read)
            EmdButton(w.setupBring(397), onPressed: busy || !_mayAsk ? null : _bring)
          else ...[
            EmdButton(
              w.setupPickFile,
              icon: EmdIcons.fileEarmarkArrowUp,
              onPressed: () => setState(() => _read = true),
            ),
            EmdButton.quiet(w.setupOneByOne, onPressed: () => context.open('suPatient')),
          ],
        ],
      ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setupProvider),
          builder: (context, _) => _read ? _found(context) : _ask(context),
        ),
      ],
    );
  }

  Widget _ask(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(w.setupImportTitle, obj: Obj.records, words: w.setupImportWhat),
        const Gap.group(),
        EmdSigns([
          const SignItem('Excel, CSV', obj: Obj.report),
          SignItem(w.setupOldSoftware, obj: Obj.upload),
          SignItem(w.setupPhonebook, obj: Obj.phone),
        ]),
      ],
    );
  }

  Widget _found(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdBig('412', unit: w.setupRowsFound, over: 'patients.xlsx', center: true),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(w.setupGood, value: '397', icon: EmdIcons.personCheck),
            EmdRow(w.setupNoPhone, value: '6', icon: EmdIcons.telephoneX, valueTone: Tone.warn),
            EmdRow(w.setupTwice, value: '9', icon: EmdIcons.people, valueTone: Tone.warn, sub: w.setupTwiceWhat),
          ],
        ),
        const Gap(),
        // For a lawyer to confirm: how people on an old list are told, and by when.
        EmdCheck(
          w.setupMayTell,
          on: _mayAsk,
          note: w.setupMayTellWhat,
          onChanged: (on) => setState(() => _mayAsk = on),
        ),
      ],
    );
  }
}
