import 'package:emd_data/emd_data.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../abha_controller.dart';
import 'abha_step.dart';
import 'abha_way_step.dart';

/// The number that proves who the person is, and the consent. Nothing is sent before both are there.
///
/// For a lawyer to confirm: the words of the consent to the National Health Authority.
class AbhaNumberStep extends ConsumerStatefulWidget {
  const AbhaNumberStep(this.arrival, {super.key, required this.languageKey});
  final AbhaArrival arrival;
  final Widget languageKey;

  @override
  ConsumerState<AbhaNumberStep> createState() => _AbhaNumberStepState();
}

class _AbhaNumberStepState extends ConsumerState<AbhaNumberStep> {
  var _tried = false, _busy = false;

  AbhaFormNotifier get _form => ref.read(abhaForm(widget.arrival.linksOnly).notifier);

  Future<void> _send(AbhaForm form) async {
    if (!form.fits || !form.agreed) return setState(() => _tried = true);
    setState(() => _busy = true);
    try {
      return await _form.send();
    } on Failure catch (e) {
      if (!mounted) return;
      if (e case Refused(code: 'id_invalid')) _tried = true;
      sayStepFailure(context, e);
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, form = ref.watch(abhaForm(widget.arrival.linksOnly)), way = form.way.name;
    final unticked = _tried && !form.agreed;
    return AbhaStepPage(
      widget.arrival,
      languageKey: widget.languageKey,
      foot: EmdFoot(
        children: [
          if (unticked) EmdNote(w.abhaTickFirst, tone: Tone.bad, alert: true),
          if (_busy) EmdWait(w.abhaSending) else EmdButton(w.abhaSendCode, onPressed: () => _send(form)),
        ],
      ),
      children: [
        EmdMoment(w.abhaAsk(way), obj: wayObjects[form.way] ?? Obj.abha, words: w.abhaAskWhy(way), small: true),
        const Gap(),
        if (form.linking) ...[_numberOrAddress(w, form), const Gap()],
        EmdField(
          w.abhaFieldName(way),
          key: ValueKey(form.way),
          nameHidden: true,
          start: form.written,
          hint: _hints[form.way],
          error: _tried && !form.fits ? w.abhaIdWrong(way) : null,
          keyboard: _isDigits(form.way) ? TextInputType.phone : TextInputType.text,
          capitals: _isCapitals(form.way) ? TextCapitalization.characters : TextCapitalization.none,
          onChanged: _form.write,
          onDone: (_) => _send(form),
        ),
        const Gap(),
        EmdCheck(
          w.abhaAgree,
          note: w.abhaAgreeNote(form.linking ? 'link' : 'create'),
          on: form.agreed,
          wrong: unticked,
          onChanged: (on) => _form.agree(on: on),
        ),
      ],
    );
  }

  Widget _numberOrAddress(AppWords w, AbhaForm form) => EmdSeg<AbhaCheckMethod>(
    label: w.abhaLinkBy,
    options: [(AbhaCheckMethod.abhaNumber, w.abhaNumber), (AbhaCheckMethod.abhaAddress, w.abhaAddress)],
    chosen: form.way,
    onChanged: _form.linkBy,
  );
}

/// What it looks like, in both languages.
const _hints = {
  AbhaCheckMethod.aadhaar: 'XXXX XXXX XXXX',
  AbhaCheckMethod.mobile: '98765 43210',
  AbhaCheckMethod.drivingLicence: 'KA01 20XX XXXXXXX',
  AbhaCheckMethod.pan: 'ABCDE1234F',
  AbhaCheckMethod.abhaNumber: 'XX-XXXX-XXXX-XXXX',
  AbhaCheckMethod.abhaAddress: 'name@abdm',
};

bool _isDigits(AbhaCheckMethod way) =>
    way == AbhaCheckMethod.aadhaar || way == AbhaCheckMethod.mobile || way == AbhaCheckMethod.abhaNumber;
bool _isCapitals(AbhaCheckMethod way) => way == AbhaCheckMethod.drivingLicence || way == AbhaCheckMethod.pan;
