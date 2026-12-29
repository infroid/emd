import 'package:flutter/widgets.dart';

import '../icons/emd_icon.dart';
import '../icons/emd_icons.dart';
import '../icons/obj.dart';
import '../material/relief.dart';
import '../theme/emd_theme.dart';
import '../tokens/colors.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'avatar.dart';
import 'button.dart';
import 'charts.dart';
import 'keys.dart';
import 'object.dart';
import 'words.dart';

/// A place on a computer to let go of a file, with a button for whoever does not drag. A phone has no use for it: there it is a button.
class EmdDrop extends StatelessWidget {
  const EmdDrop(
    this.words, {
    super.key,
    this.sub,
    required this.action,
    required this.onPressed,
    this.over = false,
    this.obj = Obj.upload,
  });

  /// "Drop the patient list here"
  final String words;

  /// Which kinds, and how large: "Excel or CSV, up to 10 MB".
  final String? sub;

  /// The words on the button: "Choose a file".
  final String action;
  final VoidCallback? onPressed;

  /// A file hangs above the window now.
  final bool over;
  final Obj obj;

  @override
  Widget build(BuildContext context) {
    final c = context.c, able = onPressed != null;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: over ? Color.alphaBlend(c.action.withValues(alpha: .08), c.bg) : null,
          borderRadius: BorderRadius.circular(26),
        ),
        child: CustomPaint(
          foregroundPainter: _Dashes(over ? c.actionText : c.edge, whole: over),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: EmdSpace.gap),
            child: Row(
              spacing: EmdSpace.gap,
              children: [
                Opacity(opacity: able ? 1 : .5, child: EmdObject(obj, size: 52)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(words, style: EmdType.text.semi.copyWith(color: able ? c.fg : c.muted)),
                      if (sub != null) Words.small(sub!),
                    ],
                  ),
                ),
                EmdButton.secondary(action, small: true, onPressed: onPressed),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The edge of [EmdDrop]: the only part with dashes, so it can be known by them.
class _Dashes extends CustomPainter {
  const _Dashes(this.color, {required this.whole});
  final Color color;

  /// One line without gaps, while a file hangs above it.
  final bool whole;

  @override
  void paint(Canvas canvas, Size size) {
    final width = whole ? 2.5 : 1.5,
        pen = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = color;
    final edge = const ReliefShape.round(26).of((Offset.zero & size).deflate(width / 2));
    if (whole) return canvas.drawRRect(edge, pen);
    for (final line in (Path()..addRRect(edge)).computeMetrics()) {
      // whole dashes only, so that the end meets the start
      final count = (line.length / 10).round(), step = line.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(line.extractPath(i * step, i * step + step * .6), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color || old.whole != whole;
}

enum UploadState { going, done, failed }

/// One file: on its way, there, or not. Lies in an `EmdSlab`.
class EmdUpload extends StatelessWidget {
  const EmdUpload(
    this.name, {
    super.key,
    required this.words,
    this.state = UploadState.going,
    this.share = 0,
    this.obj = Obj.pdf,
    this.retry,
    this.onRetry,
    required this.stop,
    required this.onStop,
  });
  final String name;

  /// What to say about it, always: "62% sent", "Added", "Not sent. No internet."
  final String words;
  final UploadState state;

  /// How much is out, 0 to 1.
  final double share;
  final Obj obj;

  /// Only when trying again can help.
  final String? retry;
  final VoidCallback? onRetry;

  /// The name of the key that takes it out again.
  final String stop;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.c, failed = state == UploadState.failed;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: EmdSpace.s),
      child: Row(
        spacing: 14,
        children: [
          EmdAvatar('', pic: obj),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EmdType.text.semi.copyWith(color: c.fg, height: 1.35)),
                const SizedBox(height: 4),
                // each change is read out, not each percent
                Semantics(
                  liveRegion: state != UploadState.going,
                  child: Row(
                    spacing: 7,
                    children: [
                      if (state == UploadState.done) Ic(EmdIcons.checkLg, size: 13, color: c.actionText),
                      Expanded(
                        child: Words.small(words, tone: failed ? Tone.bad : Tone.muted, strong: failed, digits: true),
                      ),
                    ],
                  ),
                ),
                if (state == UploadState.going) ...[
                  const SizedBox(height: 6),
                  ExcludeSemantics(child: EmdTrack(share, label: words)),
                ],
                if (failed && retry != null) WordLink(retry!, onPressed: onRetry),
              ],
            ),
          ),
          EmdKey(EmdIcons.xLg, kind: KeyKind.flat, size: EmdSpace.target, label: stop, onPressed: onStop),
        ],
      ),
    );
  }
}
