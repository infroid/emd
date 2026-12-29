import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../layout/balanced.dart';
import '../material/pressable.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/motion.dart';
import '../tokens/type.dart';
import 'avatar.dart';
import 'object.dart';
import 'words.dart';

/// A state in one or two words. Fine needs no colour. Amber and red come with a dot, so colour is never the only sign.
class EmdStatus extends StatelessWidget {
  const EmdStatus(this.words, {super.key, this.tone = Tone.muted, this.news = false});
  final String words;
  final Tone tone;

  /// Something new: a dot in front, in violet.
  final bool news;

  @override
  Widget build(BuildContext context) {
    final ink = (news ? Tone.act : tone).of(context.c), dot = news || tone == Tone.warn || tone == Tone.bad;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 7,
      children: [
        if (dot)
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
          ),
        Flexible(
          child: Text(words, style: EmdType.small.semi.copyWith(color: ink)),
        ),
      ],
    );
  }
}

/// A sentence with a sign in front. Never a box. With [Tone.warn] or [Tone.bad] it brings its own sign.
class EmdNote extends StatelessWidget {
  const EmdNote(
    this.words, {
    super.key,
    this.title,
    this.tone = Tone.muted,
    this.icon,
    this.action,
    this.onAction,
    this.alert = false,
  });

  /// What happened or what to know, in one sentence.
  final String? words;
  final String? title;
  final Tone tone;
  final EmdIcon? icon;
  final String? action;
  final VoidCallback? onAction;

  /// Read out by a screen reader as soon as it shows.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final c = context.c, small = EmdType.small.copyWith(height: 1.5, color: c.muted);
    final sign =
        icon ??
        switch (tone) {
          Tone.warn => EmdIcons.exclamationTriangle,
          Tone.bad => EmdIcons.exclamationOctagon,
          _ => null,
        };
    return Semantics(
      container: true,
      liveRegion: alert,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          if (sign != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Ic(sign, size: 18, color: tone.of(c)),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!, style: EmdType.text.semi.copyWith(color: tone == Tone.bad ? c.redText : c.fg)),
                if (words != null) Text(words!, style: small),
                if (action != null) WordLink(action!, onPressed: onAction),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A short list with an icon for each line. Three or four lines, a few words each.
class EmdPoints extends StatelessWidget {
  const EmdPoints(this.items, {super.key});
  final List<(EmdIcon, String)> items;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 14,
    children: [
      for (final (icon, words) in items)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Ic(icon, size: 19, color: context.c.muted),
            ),
            Expanded(
              child: Text(words, style: EmdType.text.copyWith(color: context.c.fg)),
            ),
          ],
        ),
    ],
  );
}

/// The person or the place a screen is about.
class EmdWho extends StatelessWidget {
  const EmdWho({
    super.key,
    required this.initials,
    required this.name,
    this.pic,
    this.sub,
    this.children = const [],
    this.small = false,
  });
  final String initials, name;
  final Obj? pic;
  final String? sub;
  final List<Widget> children;

  /// Above many things to press, such as on the page about yourself.
  final bool small;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 4),
    child: Column(
      spacing: 4,
      children: [
        small ? EmdAvatar(initials, pic: pic, size: 92) : EmdAvatar.large(initials, pic: pic),
        const SizedBox(height: 4),
        Words.title(name, center: true),
        if (sub != null)
          Balanced(
            child: Text(
              sub!,
              textAlign: TextAlign.center,
              style: EmdType.text.copyWith(color: context.c.muted),
            ),
          ),
        ...children,
      ],
    ),
  );
}

/// Folded away until someone asks: raw id numbers, small print, long explanations.
class EmdMore extends StatefulWidget {
  const EmdMore(
    this.title, {
    super.key,
    required this.children,
    this.icon,
    this.obj,
    this.open = false,
    this.quiet = false,
  });
  final String title;
  final List<Widget> children;
  final EmdIcon? icon;

  /// Among the rows of a slab that have an object in front.
  final Obj? obj;
  final bool open;

  /// Small and in the middle: the controls that only a demo has.
  final bool quiet;

  @override
  State<EmdMore> createState() => _EmdMoreState();
}

class _EmdMoreState extends State<EmdMore> {
  late bool _open = widget.open;

  @override
  Widget build(BuildContext context) {
    final c = context.c, quiet = widget.quiet;
    final style = quiet ? EmdType.small.copyWith(color: c.muted) : EmdType.text.semi.copyWith(color: c.fg);
    final body = _open
        ? Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
          )
        : const SizedBox(width: double.infinity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Pressable(
          onPressed: () => setState(() => _open = !_open),
          expanded: _open,
          shape: const ReliefShape.round(20),
          builder: (context, down) => ConstrainedBox(
            constraints: BoxConstraints(minHeight: widget.obj == null ? 60 : 68),
            child: Row(
              mainAxisAlignment: quiet ? MainAxisAlignment.center : MainAxisAlignment.start,
              spacing: widget.obj == null ? 16 : 14,
              children: [
                if (widget.obj != null) EmdObject(widget.obj!, size: 46),
                if (widget.icon != null) Ic(widget.icon!, color: c.muted),
                quiet
                    ? Flexible(child: Text(widget.title, style: style))
                    : Expanded(child: Text(widget.title, style: style)),
                AnimatedRotation(
                  turns: _open ? .5 : 0,
                  duration: context.still ? Duration.zero : EmdMotion.move,
                  curve: EmdMotion.settle,
                  child: Ic(EmdIcons.chevronDown, size: 14, color: c.faint),
                ),
              ],
            ),
          ),
        ),
        // without movement it opens at once: a size that is animated in no time is measured twice in one frame
        if (context.still)
          body
        else
          AnimatedSize(
            duration: EmdMotion.move,
            curve: EmdMotion.settle,
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            child: body,
          ),
      ],
    );
  }
}
