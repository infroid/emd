import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// A page with nothing but the body, to take the still pictures from: `?figure=f&view=organs&page=ffffff`. How: `design-system/art/body3d/README.md`.
void main() {
  final view = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
  final asked = Uri.base.queryParameters, page = Color(0xFF000000 | int.parse(asked['page'] ?? 'ffffff', radix: 16));
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery.fromView(
        view: view,
        child: EmdTheme(
          brightness: Brightness.light,
          child: ColoredBox(
            color: page,
            child: BodyView(
              motion: BodyMotion(first: BodyLayer.values.byName(asked['view'] ?? 'organs')),
              figure: BodyFigure.values.firstWhere((f) => f.letter == (asked['figure'] ?? 'f')),
              // ignore: avoid_print
              onReady: (_) => print('ready'),
              fallback: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
}
