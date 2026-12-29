import 'package:flutter/widgets.dart';

import '../layout/balanced.dart';
import '../layout/side_by_side.dart';
import '../layout/whole_words.dart';
import '../theme/emd_theme.dart';
import '../tokens/space.dart';
import '../tokens/type.dart';
import 'avatar.dart';
import 'words.dart';

/// The top of a page: back on the left, the name of the page in the middle, at most two keys on the right.
class EmdHead extends StatelessWidget {
  const EmdHead(this.title, {super.key, this.face, this.sub, this.leading, this.trailing = const []});
  final String title;

  /// A small [EmdAvatar] before the title, on a page that is a talk with someone.
  final EmdAvatar? face;
  final String? sub;
  final Widget? leading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 64),
    child: Padding(
      padding: EdgeInsets.fromLTRB(context.side, 4, context.side, 8),
      child: Row(
        spacing: 8,
        children: [
          ConstrainedBox(constraints: const BoxConstraints(minWidth: 52), child: leading),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (face == null)
                  _title(context)
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12,
                    children: [
                      face!,
                      Flexible(child: _title(context)),
                    ],
                  ),
                if (sub != null) Words.small(sub!, center: true, lines: 2),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52),
            child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: trailing),
          ),
        ],
      ),
    ),
  );

  Widget _title(BuildContext context) => Semantics(
    header: true,
    child: Balanced(
      child: WholeWords(
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: EmdType.head.copyWith(height: 1.3, color: context.c.fg).inTongue(context),
        ),
      ),
    ),
  );
}

/// The top of a page that is the root of a tab: a large name, and one key or avatar.
class EmdBigHead extends StatelessWidget {
  const EmdBigHead(this.title, {super.key, this.over, this.trailing = const SizedBox()});
  final String title;

  /// A short line above it, such as "Good morning".
  final String? over;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 64),
    child: Padding(
      padding: EdgeInsets.fromLTRB(context.side, 4, context.side, 8),
      child: SideBySide(
        start: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (over != null) Words.small(over!),
            WholeWords(child: Words.page(title)),
          ],
        ),
        end: trailing,
      ),
    ),
  );
}

/// The name of a group on the page, with an optional word to tap: "All 6". Brings its own space above and below.
class EmdSection extends StatelessWidget {
  const EmdSection(this.title, {super.key, this.action, this.onAction, this.say, this.first = false});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  /// The spoken name of the action, such as "All 6 medicines".
  final String? say;

  /// It is the first thing on the page or in a sheet, so it needs no space above it.
  final bool first;

  @override
  Widget build(BuildContext context) => Padding(
    // the word to tap is 44 high, the heading 23: the space around it is that much smaller
    padding: EdgeInsets.only(
      top: first ? 0 : EmdSpace.group - (action == null ? 0 : 10),
      bottom: action == null ? 16 : 5,
    ),
    child: SideBySide(
      start: Words.head(title),
      end: action == null ? const SizedBox() : WordLink(action!, onPressed: onAction, label: say),
    ),
  );
}
