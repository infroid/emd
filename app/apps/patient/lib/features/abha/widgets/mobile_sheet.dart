import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/code_sheet.dart';
import '../../../shared/phone_number.dart';
import '../abha_controller.dart';
import 'abha_code_step.dart';
import 'abha_step.dart';

/// Another mobile for the ABHA: the number and the consent, then the code that went to it. Nothing changes before the code was right.
Future<void> changeAbhaMobile(BuildContext context, WidgetRef ref) async {
  final check = await context.sheet<AbhaCheck>((_) => const _MobileSheet()), abha = ref.read(abhaRepository);
  if (check == null || !context.mounted) return;
  final done = await askCode(
    context,
    sentCode(check),
    check: (code) => abha.verifyCode(check.id, code),
    again: () async => sentCode(await abha.resendCode(check.id)),
    onChange: () => changeAbhaMobile(context, ref),
  );
  if (done && context.mounted) context.toast(context.words.abhaMobileChanged);
}

class _MobileSheet extends ConsumerStatefulWidget {
  const _MobileSheet();

  @override
  ConsumerState<_MobileSheet> createState() => _MobileSheetState();
}

class _MobileSheetState extends ConsumerState<_MobileSheet> {
  var _typed = '';
  var _agreed = false, _tried = false, _busy = false;

  bool get _fits => idFits(AbhaCheckMethod.mobile, _typed);

  Future<void> _send() async {
    if (!_fits || !_agreed) return setState(() => _tried = true);
    setState(() => _busy = true);
    try {
      final check = await ref
          .read(abhaRepository)
          .startCheck(
            AbhaCheckGoal.changeMobile,
            AbhaCheckMethod.mobile,
            fullNumber(DialCode.india, _typed),
            consented: _agreed,
          );
      if (mounted) context.closeSheet(check);
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      sayStepFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, way = AbhaCheckMethod.mobile.name;
    return EmdSheet(
      title: w.abhaChangeMobile,
      sub: w.abhaChangeMobileWhy,
      foot: [if (_busy) EmdWait(w.abhaSending) else EmdButton(w.abhaSendCode, onPressed: _send)],
      children: [
        EmdField(
          w.abhaNewMobile,
          hint: '98765 43210',
          keyboard: TextInputType.phone,
          error: _tried && !_fits ? w.abhaIdWrong(way) : null,
          onChanged: (typed) => setState(() => _typed = typed),
        ),
        const Gap(),
        EmdCheck(
          w.abhaAgree,
          note: w.abhaAgreeNote('mobile'),
          on: _agreed,
          wrong: _tried && !_agreed,
          onChanged: (on) => setState(() => _agreed = on),
        ),
      ],
    );
  }
}
