import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../../app/words.dart';
import 'widgets/sign_in_sheet.dart';

/// What the app is for, and the two ways in: a new account, or the one the person has.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  Future<void> _signIn(BuildContext context, {required bool known}) async {
    final next = await context.sheet<NextPage>((_) => SignInSheet(known: known));
    if (context.mounted && next != null) context.open(next.name, next.params);
  }

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return EmdPage(
      head: const SizedBox(),
      foot: EmdFoot(
        children: [
          EmdButton(w.startCreate, onPressed: () => _signIn(context, known: false)),
          EmdButton.quiet(w.startHaveOne, onPressed: () => _signIn(context, known: true)),
        ],
      ),
      children: [
        EmdMoment(w.startApp, obj: Obj.care, words: w.startWhat),
        const Gap.group(),
        const Gap.group(),
        EmdSigns([
          SignItem(w.startRecords, obj: Obj.records),
          SignItem(w.startDoctors, obj: Obj.stethoscope),
          SignItem(w.startMedicines, obj: Obj.pillbottle),
          SignItem(w.startSos, obj: Obj.sos),
        ]),
      ],
    );
  }
}
