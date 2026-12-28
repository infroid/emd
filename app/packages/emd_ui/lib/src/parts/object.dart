import 'package:flutter/widgets.dart';

import '../icons/obj.dart';

/// One of our own 3D objects. At most one a screen, apart from medicine types. Hidden from screen readers.
class EmdObject extends StatelessWidget {
  const EmdObject(this.obj, {super.key, this.size = 40});
  final Obj obj;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/obj/${obj.file}',
    package: 'emd_ui',
    width: size,
    height: size,
    cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    gaplessPlayback: true,
  );
}
