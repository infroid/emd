import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/words.dart';
import 'widgets/sign_in_sheet.dart';

/// What the app is for, in the language the person picks right here, and the two ways in: a new account, or the one they have.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  Future<void> _signIn(BuildContext context, WidgetRef ref, {required bool known}) async {
    // the pretend server can not know whether a Google account has been here before
    if (usesMock) ref.read(mockServerProvider).switches.hasAccount = known;
    final next = await context.sheet<NextPage>((_) => SignInSheet(known: known));
    if (context.mounted && next != null) context.open(next.name, next.params);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = context.words;
    return EmdPage(
      head: Padding(
        padding: EdgeInsets.fromLTRB(context.side, 12, context.side, 0),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: EmdSeg(
              label: w.startLanguage,
              options: const [('en', 'English'), ('hi', 'हिन्दी')],
              langs: const ['en', 'hi'],
              chosen: Localizations.localeOf(context).languageCode,
              onChanged: ref.read(languageProvider.notifier).set,
            ),
          ),
        ),
      ),
      foot: EmdFoot(
        children: [
          EmdButton(w.startCreate, onPressed: () => _signIn(context, ref, known: false)),
          EmdButton.quiet(w.startHaveOne, onPressed: () => _signIn(context, ref, known: true)),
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
