import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/obj.dart';
import '../layout/whole_words.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/fill.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'avatar.dart';
import 'object.dart';
import 'ring.dart';

/// One side of a [EmdWay]: a person or a place, and one word. [sub] is a second line, such as "Not checked".
@immutable
class WayEnd {
  const WayEnd(this.word, {this.pic, this.icon, this.initials = '', this.sub, this.tone = Tone.muted});
  final String word, initials;
  final String? sub;
  final Tone tone;
  final Obj? pic;
  final EmdIcon? icon;
}

/// Something on its way from one side to the other: records to a doctor, medicines to your door, a request to a service.
/// [ride] is the object on the line, [at] how far it is: 0 not gone yet, 1 there.
class EmdWay extends StatelessWidget {
  const EmdWay({
    super.key,
    required this.from,
    required this.to,
    required this.label,
    this.ride,
    this.at = .5,
    this.tone = RingPart.done,
  });
  final WayEnd from, to;
  final Obj? ride;
  final double at;
  final RingPart tone;

  /// The whole picture in one spoken sentence.
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _end(context, from),
          Expanded(child: _road(context)),
          _end(context, to),
        ],
      ),
    ),
  );

  Widget _end(BuildContext context, WayEnd e) => SizedBox(
    width: 104,
    child: Column(
      spacing: 10,
      children: [
        EmdAvatar(e.initials, pic: e.pic, icon: e.icon, size: 92),
        WholeWords(
          child: Text(
            e.word,
            textAlign: TextAlign.center,
            style: EmdType.text.semi.copyWith(height: 1.25, color: context.c.fg).inTongue(context),
          ),
        ),
        if (e.sub != null)
          Transform.translate(
            offset: const Offset(0, -8),
            child: WholeWords(
              child: Text(
                e.sub!,
                textAlign: TextAlign.center,
                style: EmdType.small.copyWith(height: 1.25, color: e.tone.of(context.c)),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _road(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 39),
      child: SizedBox(
        height: 14,
        child: LayoutBuilder(
          builder: (context, box) => TweenAnimationBuilder<double>(
            tween: Tween(begin: context.still ? at : 0, end: at),
            duration: context.still ? Duration.zero : const Duration(milliseconds: 900),
            curve: EmdMotion.settle,
            builder: (context, at, object) {
              final wide = box.maxWidth + 20;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -10,
                    right: -10,
                    top: 0,
                    bottom: 0,
                    child: Relief(dent: true, deep: 2.5, shape: const ReliefShape.round(0), fill: EmdFill.flat(c.well)),
                  ),
                  Positioned(left: -10, top: 4, bottom: 4, width: math.max(0, wide * at), child: _fill(c)),
                  if (object != null) Positioned(left: -10 + 20 + at * (wide - 40) - 30, top: -27, child: object),
                ],
              );
            },
            child: ride == null
                ? null
                // it drives to the right
                : Transform.flip(flipX: ride == Obj.scooter, child: EmdObject(ride!, size: 60)),
          ),
        ),
      ),
    );
  }

  Widget _fill(EmdColors c) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(9)),
      color: tone == RingPart.done ? null : tone.of(c),
      gradient: tone == RingPart.done ? LinearGradient(colors: [c.actionHi, c.action]) : null,
    ),
  );
}

/// One of [EmdSigns].
@immutable
class SignItem {
  const SignItem(this.words, {this.icon, this.obj, this.tone = Tone.plain});

  /// Three words at most.
  final String words;
  final EmdIcon? icon;
  final Obj? obj;
  final Tone tone;
}

/// Two to four signs side by side, each a picture and a few words. For what holds, not for what you press: that is `EmdKeys`.
class EmdSigns extends StatelessWidget {
  const EmdSigns(this.items, {super.key});
  final List<SignItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final item in items)
          Expanded(
            child: MergeSemantics(
              child: Column(
                spacing: 10,
                children: [
                  Relief(
                    dent: true,
                    deep: 3,
                    shape: const ReliefShape.pill(),
                    fill: EmdFill.flat(c.well),
                    child: SizedBox.square(
                      dimension: 56,
                      child: Center(
                        child: item.obj != null
                            ? EmdObject(item.obj!)
                            : Ic(item.icon!, size: 22, color: item.tone == Tone.plain ? c.muted : item.tone.of(c)),
                      ),
                    ),
                  ),
                  WholeWords(
                    child: Text(
                      item.words,
                      textAlign: TextAlign.center,
                      style: EmdType.small.semi.copyWith(height: 1.3, color: item.tone.of(c)),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
