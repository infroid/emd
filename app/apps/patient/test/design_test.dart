@Tags(['pictures'])
library;

import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// The body page in its other views, and with the other figure. `ways` in `design-system/apps.mjs` knows them too.
final _ways = <String, Future<void> Function(Phone phone)>{
  for (final view in BodyLayer.values)
    if (view != BodyLayer.organs)
      view.name: (phone) {
        phone.tester.widget<EmdViews>(find.byType(EmdViews)).onChosen(view.index);
        return phone.wait();
      },
  'woman': (phone) => phone.press('Show the other figure'),
};

/// Every screen for Claude Design, see [writeForDesign].
void main() {
  final body = allScreens.firstWhere((s) => s.name == 'anatomy');
  writeForDesign(
    'patient',
    [...allScreens, for (final way in _ways.keys) EmdScreen('anatomy-$way', body.path, body.screen)],
    (first) => PatientApp(first: first),
    reached: {for (final MapEntry(key: way, value: show) in _ways.entries) 'anatomy-$way': (body.path, show)},
    more: _body,
  );
}

/// The living body as a still picture. A part that is out is a picture too, see `design-system/body/`.
DesignNode? _body(DesignReader reader, Element e) {
  final w = e.widget;
  if (w is! BodyStage) return null;
  final m = w.motion, size = e.size!, out = m.shown?.name ?? m.asked?.name;
  final marks = [
    for (final mark in w.marks)
      if (mark.watch && mark.place.layer == m.layer) mark,
  ];
  final dots = [
    for (final (_, dot) in stillSpots(w.figure, m.layer, marks, size).values)
      '${(dot.dx / size.width * 100).toStringAsFixed(1)} ${(dot.dy / size.height * 100).toStringAsFixed(1)}',
  ];
  return reader.nodeOf(e, 'BodyMap', {
    'picture': out?.toLowerCase() ?? '${w.figure.letter}-${m.layer.name}',
    'height': size.height.round(),
    if (out == null && dots.isNotEmpty) 'dots': dots.join(', '),
    'label': w.label,
  });
}
