import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import '../shared/still_works.dart';
import 'screens.dart';
import 'words.dart';

class PatientApp extends StatelessWidget {
  const PatientApp({super.key, this.first});

  /// The address to begin with. Left out: home, or signing in.
  final String? first;

  @override
  Widget build(BuildContext context) => EmdApp(
    title: 'EaseMyDisease',
    screens: allScreens,
    signIn: 'splash',
    first: first,
    stillWorks: (_) => const StillWorks(),
    words: frameWords,
    delegates: AppWords.localizationsDelegates,
    locales: AppWords.supportedLocales,
    tabs: (context) => [
      TabItem(context.words.tabHome, icon: EmdIcons.house),
      TabItem(context.words.tabRecords, icon: EmdIcons.folder2),
      TabItem(context.words.tabSos, say: context.words.sayTabSos),
      TabItem(context.words.tabDoctors, icon: EmdIcons.stethoscope),
      TabItem(context.words.tabYou, icon: EmdIcons.person),
    ],
  );
}
