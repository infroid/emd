import 'package:emd_frame/emd_frame.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/words.dart';
import 'notices.dart';
import 'role.dart';
import 'without_internet.dart';

/// Something to do on a page of staff. On a computer it is a button with words in the bar, and a key or a menu from the fourth on. On a phone the first one is a key in the head
/// and the rest is a menu, but the [main] one of a page that is no tab is the button at the foot.
@immutable
class Act {
  const Act(this.words, this.icon, this.onPressed, {this.main = false, this.danger = false});
  final String words;
  final EmdIcon icon;
  final VoidCallback? onPressed;
  final bool main, danger;
}

/// One column of a page on a computer. On a phone the columns follow one another.
@immutable
class Pane {
  const Pane(this.children, {this.flex = 1, this.width, this.phone = true, this.foot = const [], this.stays = false});
  final List<Widget> children, foot;
  final int flex;
  final double? width;

  /// Left out on a phone: there it is a page of its own.
  final bool phone;

  /// A place of the menu on a phone: the [foot] stays above the menu instead of scrolling along. For what is pressed all day.
  final bool stays;
}

/// The page of someone at work: its name, the numbers of the day, what to do, and one to three panes. It loads, fails and is empty the
/// same way everywhere, and it lays itself out for the phone or the computer.
class CarePage<T> extends StatelessWidget {
  const CarePage(
    this.title, {
    super.key,
    this.sub,
    required this.value,
    required this.retry,
    required this.panes,
    this.numbers,
    this.acts = const [],
    this.root = false,
    this.note,
    this.refused,
  });
  final String title;
  final String? sub;
  final AsyncValue<T> value;
  final VoidCallback retry;
  final List<Pane> Function(BuildContext context, T data) panes;

  /// The number, then its word. Three at most.
  final List<(String, String)> Function(T data)? numbers;
  final List<Act> acts;

  /// It can be a place of the menu, and then there is no way back. An app that has it deeper shows the way back.
  final bool root;

  /// One short line under the button at the foot. On a computer it stands under the title.
  final String? note;

  /// What to show for a refusal that this page has an answer for.
  final Widget? Function(String code)? refused;

  @override
  Widget build(BuildContext context) => context.wide ? _computer(context) : _phone(context);

  /// Loading, not loaded, or nothing: then [panes] have the page.
  Widget _state() =>
      AsyncView<T>(value, onRetry: retry, rows: 5, refused: refused, builder: (_, _) => const SizedBox());

  Widget _computer(BuildContext context) {
    final data = value.value, ready = value.hasValue, root = this.root && context.isPlace;
    return EmdPage.whole(
      head: EmdWideHead(
        title,
        sub: note == null ? sub : [?sub, note!].join('. '),
        leading: root ? null : const BackKey(),
        numbers: ready ? numbers?.call(data as T) ?? const [] : const [],
        trailing: [
          for (final a in acts.take(3))
            EmdButton(
              a.words,
              icon: a.icon,
              small: true,
              red: a.danger && !a.main,
              kind: a.main ? ButtonKind.primary : ButtonKind.secondary,
              onPressed: ready ? a.onPressed : null,
            ),
          if (ready) ..._keys(context, acts.skip(3).toList(), most: 1),
          if (root && context.isFirstPlace) const BellKey(),
        ],
      ),
      body: ready
          ? Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.side),
                  child: const NotSentLine(),
                ),
                _state(),
                Expanded(
                  child: EmdPanes([
                    for (final p in panes(context, data as T))
                      EmdPane(flex: p.flex, width: p.width, foot: p.foot, children: p.children),
                  ]),
                ),
              ],
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: WideScope.column),
                child: SingleChildScrollView(child: _state()),
              ),
            ),
    );
  }

  Widget _phone(BuildContext context) {
    final data = value.value, ready = value.hasValue, root = this.root && context.isPlace;
    final shown = ready ? panes(context, data as T).where((p) => p.phone).toList() : const <Pane>[];
    final main = root || !ready ? null : acts.where((a) => a.main).firstOrNull;
    final rest = [
      for (final a in acts)
        if (a != main) a,
    ];
    final foot = [
      for (final p in shown)
        if (!root || p.stays) ...p.foot,
      if (main != null) EmdButton(main.words, icon: main.icon, onPressed: main.onPressed),
    ];
    final bell = root && context.isFirstPlace;
    final keys = [if (ready) ..._keys(context, rest, most: bell ? 1 : 2), if (bell) const BellKey()],
        count = ready ? numbers?.call(data as T) : null;
    return EmdPage(
      head: root
          ? EmdBigHead(
              title,
              over: sub,
              trailing: keys.isEmpty
                  ? const SizedBox()
                  : Row(mainAxisSize: MainAxisSize.min, spacing: 12, children: keys),
            )
          : EmdHead(title, sub: sub, leading: const BackKey(), trailing: keys),
      foot: foot.isEmpty ? null : EmdFoot(note: note, children: foot),
      children: [
        const NotSentLine(),
        _state(),
        if (count != null && count.isNotEmpty) ...[EmdFacts(count), const Gap.slab()],
        for (final (i, p) in shown.indexed) ...[
          if (i > 0) const Gap.slab(),
          ...p.children,
          if (root && !p.stays && p.foot.isNotEmpty) ...[const Gap.slab(), ...p.foot],
        ],
      ],
    );
  }

  /// [most]: how many keys there is room for. With more to do than that, the last one is a menu.
  static List<Widget> _keys(BuildContext context, List<Act> acts, {required int most}) => [
    for (final a in acts.length > most ? acts.take(most - 1) : acts)
      EmdKey(a.icon, label: a.words, onPressed: a.onPressed),
    if (acts.length > most)
      Builder(
        builder: (context) => EmdKey(
          EmdIcons.threeDots,
          label: context.words.more,
          onPressed: () => showEmdMenu(
            context,
            close: context.words.close,
            items: [
              for (final a in acts.skip(most - 1))
                if (a.onPressed case final onPressed?)
                  MenuItem(a.words, icon: a.icon, onPressed: onPressed, danger: a.danger),
            ],
          ),
        ),
      ),
  ];
}

/// The bell of the first page: a dot says that something is new. An app without notices has none.
class BellKey extends ConsumerWidget {
  const BellKey({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!EmdRoutes.of(context).byName.containsKey('stNotices')) return const SizedBox();
    final w = context.words, n = ref.watch(newNoticesProvider(RoleScope.of(context)));
    return EmdKey(
      EmdIcons.bell,
      label: n == 0 ? w.notices : w.noticesNew(n),
      news: n > 0,
      onPressed: () => context.open('stNotices'),
    );
  }
}

extension PlaceInMenu on BuildContext {
  bool _inMenu(String? page) => EmdRoutes.of(this).byName[page]?.tab != null;

  /// Whether this page is the first place in the menu: it carries the bell.
  bool get isFirstPlace => EmdRoutes.of(this).byName[ModalRoute.of(this)?.settings.name]?.tab == 0;

  /// Whether this page is a place in the menu of the app that is open.
  bool get isPlace => _inMenu(ModalRoute.of(this)?.settings.name);

  /// To another page of the work: a place in the menu is switched to, anything else opens on top.
  void goTo(String page) => _inMenu(page) ? start(page) : open(page);
}

/// Which line of a list is open. On a computer it stands beside the list, on a phone it is a page of its own.
mixin Picks<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  String? picked;

  void pick(String id, String page) => context.wide ? setState(() => picked = id) : context.open(page, {'id': id});
}
