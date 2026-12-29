import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart' show TextCapitalization;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/words.dart';
import '../../../shared/phone_number.dart';
import '../confirm_controller.dart';
import 'name_sheet.dart';
import 'sign_up_steps.dart';

/// The mobile number, and the name when nobody has told it yet. Nothing is sent from here.
class NumberStep extends ConsumerStatefulWidget {
  const NumberStep(this.signUp, {super.key});
  final SignUp signUp;

  @override
  ConsumerState<NumberStep> createState() => _NumberStepState();
}

class _NumberStepState extends ConsumerState<NumberStep> {
  final _name = FocusNode(), _phone = FocusNode();
  var _tried = false;

  SignUpNotifier get _form => ref.read(signUpForm(widget.signUp).notifier);

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _next() {
    final w = context.words, form = ref.read(signUpForm(widget.signUp));
    final name = _nameFault(w, form), phone = _phoneFault(w, form);
    if (name == null && phone == null) return _form.goTo(SignUpStep.consent);
    setState(() => _tried = true);
    (name != null ? _name : _phone).requestFocus();
  }

  Future<void> _pickCountry(DialCode chosen) async {
    final w = context.words;
    final country = await context.askOne(
      w.countryOf,
      DialCode.values,
      say: (c) => '${w.country(c.name)} ${c.code}',
      chosen: chosen,
    );
    if (mounted && country != null) _form.write(country: country);
  }

  Future<void> _editName(SignUpForm form) async {
    final name = await context.sheet<String>((_) => NameSheet(name: form.name, email: widget.signUp.email));
    if (mounted && name != null) _form.write(name: name);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words, form = ref.watch(signUpForm(widget.signUp)), email = widget.signUp.email;
    final asksName = (widget.signUp.name ?? '').isEmpty;
    return EmdPage(
      head: EmdHead(w.startConfirm, leading: const BackKey()),
      foot: EmdFoot(children: [EmdButton(w.startUseNumber, onPressed: _next)]),
      children: [
        StepsBar(widget.signUp),
        EmdMoment(asksName ? w.startNameNumber : w.startNumber, obj: Obj.mobile, words: w.startNumberWhy, small: true),
        const Gap.group(),
        if (asksName) ...[
          EmdField(
            w.startName,
            start: form.name,
            focusNode: _name,
            error: _tried ? _nameFault(w, form) : null,
            autofill: const [AutofillHints.name],
            capitals: TextCapitalization.words,
            onChanged: (name) => _form.write(name: name),
          ),
          const Gap(),
        ],
        EmdPicker(
          w.countryOf,
          value: '${w.country(form.country.name)} ${form.country.code}',
          onPressed: () => _pickCountry(form.country),
        ),
        const Gap(),
        EmdField(
          w.startPhone,
          start: form.typed,
          focusNode: _phone,
          hint: form.country == DialCode.india ? '98765 43210' : null,
          // nothing checks the number, so a slip of the finger is only found here
          help: _form.checked ? w.startPhoneChecked : w.startPhoneRead,
          error: _tried ? _phoneFault(w, form) : null,
          keyboard: TextInputType.phone,
          autofill: const [AutofillHints.telephoneNumberNational],
          onChanged: (typed) => _form.write(typed: typed),
          onDone: (_) => _next(),
        ),
        const Gap.group(),
        if (asksName)
          if (email != null) Words.small('$email. ${w.startEmailFixed}.', center: true) else const SizedBox()
        else
          EmdSlab(
            children: [
              EmdRow(
                form.name,
                sub: email,
                lead: EmdAvatar(initialsOf(form.name), pic: pictureOf(form.name)),
                onPressed: () => _editName(form),
              ),
            ],
          ),
      ],
    );
  }
}

String? _nameFault(AppWords w, SignUpForm form) => form.name.trim().isEmpty ? w.startNameMissing : null;

String? _phoneFault(AppWords w, SignUpForm form) {
  if (form.phone.isEmpty) return w.startPhoneMissing;
  if (isPhoneNumber(form.phone)) return null;
  return form.country == DialCode.india ? w.startPhoneTen : w.startPhoneWrong;
}
