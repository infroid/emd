import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';

/// The code on its own: capital letters and digits. A scanned one is the last part of an address.
String codeIn(String said) => said.split('/').last.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// "I have a code from my clinic": scan it or type it.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key});

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  static const _length = 6;
  var _code = '';

  void _open(String code) => context.open('codeFound', {'code': code});

  Future<void> _scan() async {
    final phone = ref.read(phoneToolsProvider), w = context.words;
    if (!await phone.allow(PhonePermission.camera)) {
      return mounted ? context.toast(w.clinicNoCamera, kind: ToastKind.news) : null;
    }
    final said = await phone.scanCode();
    if (!mounted || said == null) return;
    final code = codeIn(said);
    if (code.length != _length) return context.toast(w.clinicOtherCode, kind: ToastKind.news);
    _open(code);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, whole = _code.length == _length;
    return EmdPage(
      head: EmdHead(w.clinicCodeTitle, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.clinicGoOn, onPressed: whole ? () => _open(_code) : null)]),
      children: [
        EmdMoment(w.clinicFromClinic, obj: Obj.prescription, words: w.clinicWhere),
        const Gap.group(),
        EmdButton.secondary(w.clinicScan, icon: EmdIcons.camera, onPressed: _scan),
        const Gap.group(),
        EmdField(
          w.clinicTypeIt,
          hint: 'K7Q2 48',
          capitals: TextCapitalization.characters,
          onChanged: (text) => setState(() => _code = codeIn(text)),
          onDone: whole ? (_) => _open(_code) : null,
        ),
      ],
    );
  }
}
