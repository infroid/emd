import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// A page with nothing but the body, to take the still pictures from: `?figure=f&view=organs&page=ffffff`, and `&part=Heart` for one part alone.
/// How: `design-system/art/body3d/README.md`.
void main() {
  final view = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
  final asked = Uri.base.queryParameters, page = Color(0xFF000000 | int.parse(asked['page'] ?? 'ffffff', radix: 16));
  final layer = BodyLayer.values.byName(asked['view'] ?? 'organs'), motion = BodyMotion(first: layer);
  if (asked['part'] case final part?) motion.ask(BodyPlace(layer, part));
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
              motion: motion,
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
