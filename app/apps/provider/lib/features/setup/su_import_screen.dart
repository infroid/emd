import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import '../../shared/busy.dart';
import '../../shared/file_box.dart';
import '../../shared/money_book.dart';
import '../../shared/role.dart';
import 'setup_controller.dart';

/// Brings the patients of an old list. It shows what it found before it takes anything, and never puts two people together by itself.
class SuImportScreen extends ConsumerStatefulWidget {
  const SuImportScreen({super.key});

  @override
  ConsumerState<SuImportScreen> createState() => _SuImportScreenState();
}

class _SuImportScreenState extends ConsumerState<SuImportScreen> with Busy {
  final _box = GlobalKey<FileBoxState>();
  DeskFile? _list;
  bool _mayAsk = false;

  Future<void> _bring() async {
    final role = RoleScope.of(context), keeper = ref.read(setupProvider(role.firm).notifier);
    final isNew = role == StaffRole.door;
    if (!await attempt(() => keeper.finish(SetupStep.patients, (now) => now, isNew: isNew)) || !mounted) return;
    context.toast(context.words.setupBrought(397));
    context.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, setup = setupProvider(RoleScope.of(context).firm), loaded = ref.watch(setup);
    return EmdPage(
      head: EmdHead(w.setupStep('patients'), leading: const BackKey()),
      foot: EmdFoot(
        children: [
          if (_list != null)
            EmdButton(w.setupBring(397), onPressed: busy || !_mayAsk ? null : _bring)
          else ...[
            if (!FileBox.drops(context, ref))
              EmdButton(
                w.setupPickFile,
                icon: EmdIcons.fileEarmarkArrowUp,
                onPressed: () => _box.currentState?.choose(),
              ),
            EmdButton.quiet(w.setupOneByOne, onPressed: () => context.open('suPatient')),
          ],
        ],
      ),
      children: [
        AsyncView(
          loaded,
          onRetry: () => ref.invalidate(setup),
          builder: (context, _) => _list == null ? _ask(context) : _found(context, _list!),
        ),
      ],
    );
  }

  Widget _ask(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdMoment(w.setupImportTitle, obj: Obj.records),
        const Gap.group(),
        EmdSigns([
          const SignItem('Excel, CSV', obj: Obj.report),
          SignItem(w.setupOldSoftware, obj: Obj.upload),
          SignItem(w.setupPhonebook, obj: Obj.phone),
        ]),
        const Gap.slab(),
        FileBox(
          w.setupDropList,
          key: _box,
          kinds: FileKinds.list,
          onSent: (file) async => setState(() => _list = file),
        ),
      ],
    );
  }

  /// What is in it is a sample, whichever file it was: only the server can read one.
  Widget _found(BuildContext context, DeskFile list) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmdBig('412', unit: w.setupRowsFound, over: list.name, center: true),
        const Gap(),
        EmdSlab(
          children: [
            EmdRow(w.setupGood, value: '397', icon: EmdIcons.personCheck),
            EmdRow(w.setupNoPhone, value: '6', icon: EmdIcons.telephoneX, valueTone: Tone.warn),
            EmdRow(w.setupTwice, value: '9', icon: EmdIcons.people, valueTone: Tone.warn),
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
