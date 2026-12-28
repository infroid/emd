import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

import '../material/relief.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';

/// A QR code on a light plaque, the same in light and dark so that every scanner reads it.
class EmdQr extends StatelessWidget {
  const EmdQr(this.data, {super.key, required this.label, this.size = 190, this.onSlab = false});

  /// What the code holds. Public things only: an address or a link that ends by itself, never health data.
  final String data;
  final String label;
  final double size;

  /// It lies on a slab: lower, with less rim.
  final bool onSlab;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: Center(
      heightFactor: 1,
      child: Relief(
        up: true,
        e: onSlab ? 4 : 6,
        light: onSlab ? const Color(0x00000000) : null,
        shape: ReliefShape.round(onSlab ? 18 : 26),
        fill: const EmdFill.flat(EmdColors.plaque),
        child: Padding(
          padding: EdgeInsets.all(onSlab ? 10 : 16),
          child: CustomPaint(size: Size.square(size), painter: _QrPainter(data)),
        ),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);
  final String data;
  late final _code = QrImage(QrCode(payload: QrPayload.fromString(data)));

  @override
  void paint(Canvas canvas, Size size) {
    final n = _code.moduleCount, w = size.width / n, ink = Paint()..color = EmdColors.ink;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        // a hair wider than a module, so no line shows between two dark ones
        if (_code.isDark(y, x)) canvas.drawRect(Rect.fromLTWH(x * w, y * w, w + .4, w + .4), ink);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
