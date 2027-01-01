import 'package:emd_body3d/emd_body3d.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// A page with nothing but the body, to take the still pictures from: `?figure=f&view=organs&page=ffffff`. With `&part=Heart` one part alone,
/// with `&detail=Left main chamber` too a piece of it that is lit, and with `&near=1` one step nearer, as with the key.
/// How: `design-system/art/body3d/README.md`.
void main() {
  final view = WidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first;
  final asked = Uri.base.queryParameters, page = Color(0xFF000000 | int.parse(asked['page'] ?? 'ffffff', radix: 16));
  final layer = BodyLayer.values.byName(asked['view'] ?? 'organs'), motion = BodyMotion(first: layer);
  if (asked['part'] case final part?) motion.ask(BodyPlace(layer, part, '', asked['detail'] ?? ''));
  void closer() {
    for (var i = int.parse(asked['near'] ?? '0'); i > 0; i--) {
      motion.closer(nearer: true);
    }
  }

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
              onReady: (_) {
                closer();
                // ignore: avoid_print
                print('ready');
              },
              fallback: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    ),
  );
}
