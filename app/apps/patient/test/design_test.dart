@Tags(['pictures'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:emd_body3d/emd_body3d.dart' hide BodyPart;
import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/app/screens.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

BodyStage _stage(Phone phone) => phone.tester.widget<BodyStage>(find.byType(BodyStage));

/// The body page in its other views, with the other figure, from near, with a piece of the heart, and before anybody said whose body it is. `ways`
/// in `design-system/apps.mjs` knows them too.
final _ways = <String, Future<void> Function(Phone phone)>{
  for (final view in BodyLayer.values)
    if (view != BodyLayer.organs)
      view.name: (phone) {
        phone.tester.widget<EmdViews>(find.byType(EmdViews)).onChosen(view.index);
        return phone.wait();
      },
  'woman': (phone) => phone.press('Show the other figure'),
  'near': (phone) {
    _stage(phone).motion.closer(nearer: true);
    return phone.wait();
  },
  'chamber': (phone) async {
    await _read(phone);
    await phone.press('Left main chamber');
  },
  'which': (phone) {
    phone.server.live<Map<String, dynamic>>('getPerson').remove('sex');
    phone.memory.invalidate(personProvider);
    return phone.wait();
  },
};

/// On a phone the parts come with the 3D body, which no test draws. Here they are read from the same files, so that the page of a part has the
/// names of its pieces and of what lies beside it.
Future<void> _read(Phone phone) {
  final stage = _stage(phone), m = stage.motion;
  final net = BodyNet.read(
    BodyNetKind.organs,
    ByteData.sublistView(File('../../packages/emd_body3d/assets/${stage.figure.letter}_organs.body').readAsBytesSync()),
  );
  m
    ..partsOf = ((_) => net.parts)
    ..around = net.around
    ..ask(m.asked!);
  return phone.wait();
}

/// Every screen for Claude Design, see [writeForDesign].
void main() {
  EmdScreen screen(String name) => allScreens.firstWhere((s) => s.name == name);
  final body = screen('anatomy'), organ = addressOf(screen('organ'));
  writeForDesign(
    'patient',
    [...allScreens, for (final way in _ways.keys) EmdScreen('anatomy-$way', body.path, body.screen)],
    (first) => PatientApp(first: first),
    reached: {
      'organ': (organ, _read),
      for (final MapEntry(key: way, value: show) in _ways.entries)
        'anatomy-$way': (way == 'chamber' ? organ : body.path, show),
    },
    more: _body,
  );
}

/// The living body as a still picture. A part that is out is a picture too, see `design-system/body/`.
DesignNode? _body(DesignReader reader, Element e) {
  final w = e.widget;
  if (w is BodyChoice) {
    return reader.nodeOf(
      e,
      'Figures',
      {'height': e.size!.height.round()},
      [
        for (final MapEntry(key: figure, value: name) in w.names.entries)
          {
            'c': 'Figure',
            'p': {'picture': '${figure.letter}-${BodyLayer.skin.name}', 'label': name},
          },
      ],
    );
  }
  if (w is! BodyStage) return null;
  final m = w.motion, part = (m.shown?.name ?? m.asked?.name)?.toLowerCase(), near = m.near.target;
  final size = Size(e.size!.width + 2 * w.margin, e.size!.height), middle = size.center(Offset.zero);
  final marks = [
    for (final mark in w.marks)
      if (mark.watch && mark.place.layer == m.layer) mark,
  ];
  final dots = [
    for (final (_, still) in stillSpots(w.figure, m.layer, marks, size).values)
      if (middle + (still - middle) * near case final dot when size.contains(dot))
        '${(dot.dx / size.width * 100).toStringAsFixed(1)} ${(dot.dy / size.height * 100).toStringAsFixed(1)}',
  ];
  return reader.nodeOf(e, 'BodyMap', {
    'picture': part == null
        ? '${w.figure.letter}-${m.layer.name}${m.isNear ? '-near' : ''}'
        : '$part${m.detail == null ? '' : '-chamber'}',
    'height': size.height.round(),
    if (part == null && dots.isNotEmpty) 'dots': dots.join(', '),
    'label': w.label,
    'closer': w.closer,
    if (m.isNear) 'further': w.further,
  });
}
