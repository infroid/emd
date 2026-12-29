import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/obj.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import 'object.dart';

/// A person or a place in a round dish: a face, one of our objects, an icon, or the first letters of the name.
class EmdAvatar extends StatelessWidget {
  const EmdAvatar(this.initials, {super.key, this.pic, this.icon, this.size = 46});

  /// For the one person a screen is about.
  const EmdAvatar.large(this.initials, {super.key, this.pic, this.icon}) : size = pic == null ? 92 : 116;

  /// Shown when there is no picture.
  final String initials;
  final Obj? pic;
  final EmdIcon? icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.c, small = context.side < 24, at = pic != null && size == 116 && small ? 84.0 : size;
    return ExcludeSemantics(
      child: Relief(
        dent: true,
        deep: at > 60 ? 5 : 3,
        shape: const ReliefShape.pill(),
        fill: EmdFill.flat(c.well),
        child: SizedBox.square(
          dimension: at,
          child: Center(child: _inside(c, at)),
        ),
      ),
    );
  }

  Widget _inside(EmdColors c, double at) {
    if (pic != null) {
      return pic!.isFace ? ClipOval(child: EmdObject(pic!, size: at)) : EmdObject(pic!, size: at * .7);
    }
    if (icon != null) return Ic(icon!, size: at > 60 ? 30 : 18, color: c.actionText);
    return Text(
      initials,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
      style: TextStyle(
        fontSize: at > 60 ? 28 : 14,
        height: 1,
        fontWeight: FontWeight.w700,
        letterSpacing: at > 60 ? -.56 : 0,
        color: c.actionText,
      ),
    );
  }
}

/// A few faces that overlap: "3 saved", "shared with 2".
class EmdFaces extends StatelessWidget {
  const EmdFaces(this.people, {super.key, required this.label});
  final List<({String initials, Obj? pic})> people;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    image: true,
    excludeSemantics: true,
    child: SizedBox(
      width: 38.0 + 26 * (people.length - 1),
      height: 38,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, p) in people.indexed)
            Positioned(
              left: 26.0 * i,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: context.c.bg, width: 3, strokeAlign: BorderSide.strokeAlignOutside),
                ),
                child: EmdAvatar(p.initials, pic: p.pic, size: 38),
              ),
            ),
        ],
      ),
    ),
  );
}
