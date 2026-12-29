import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'src/trial_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const TrialApp());
}

/// A small app to feel the movements of the 3D body on a real phone. It keeps nothing and sends nothing.
class TrialApp extends StatelessWidget {
  const TrialApp({super.key});

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Body trial',
    color: EmdColors.day.bg,
    debugShowCheckedModeBanner: false,
    builder: (_, child) => EmdTheme(
      brightness: Brightness.light,
      child: EmdToasts(child: child!),
    ),
    pageRouteBuilder: <T>(settings, builder) =>
        PageRouteBuilder<T>(settings: settings, pageBuilder: (context, _, _) => builder(context)),
    home: const TrialPage(),
  );
}
