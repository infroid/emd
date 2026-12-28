import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

import 'screens.dart';
import 'words.dart';

class ProviderApp extends StatelessWidget {
  const ProviderApp({super.key, this.first});

  /// The address to begin with. Left out: today.
  final String? first;

  @override
  Widget build(BuildContext context) => EmdApp(
    title: 'EMD Clinic',
    screens: allScreens,
    first: first,
    words: frameWords,
    delegates: AppWords.localizationsDelegates,
    locales: AppWords.supportedLocales,
    tabs: (context) => [
      TabItem(context.words.tabToday, icon: EmdIcons.calendar3),
      TabItem(context.words.tabInbox, icon: EmdIcons.chatDots),
    ],
  );
}
