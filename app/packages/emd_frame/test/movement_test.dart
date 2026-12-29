import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _since(String? at) => 'No internet since $at';

const _words = FrameWords(
  back: 'Back',
  close: 'Close',
  loading: 'Loading…',
  slow: 'Slow connection',
  cancel: 'Cancel',
  tryAgain: 'Try again',
  offlineTitle: 'You are offline',
  offlineBody: 'Connect and try again.',
  noInternet: _since,
  mayBeOld: _since,
  refresh: 'Reload',
  needsInternet: 'This page needs the internet',
  needsInternetToo: 'Needs the internet too',
  faultTitle: 'That did not work',
  loadFault: 'This did not load',
  faultBody: 'Please try again.',
  notLoaded: 'Not loaded',
  today: 'Today',
  tomorrow: 'Tomorrow',
  yesterday: 'Yesterday',
  sessionEnded: 'You are signed out.',
  set: 'Set',
  hour: 'Hour',
  minute: 'Minute',
  halfOfDay: 'Morning or afternoon',
  day: 'Day',
  month: 'Month',
  year: 'Year',
);

final _screens = [
  EmdScreen('home', '/', (_) => const _Page('home', tab: true), tab: 0),
  EmdScreen('list', '/list', (_) => const _Page('list', tab: true), tab: 1),
  EmdScreen('thing', '/things/:id', (p) => _Page('thing ${p.id} ${p['from'] ?? ''}'), sample: const {'id': 'a'}),
  EmdScreen('sheet', '/sheet', (_) => const _WithSheet()),
  EmdScreen('medicines', '/medicines', (_) => const _Medicines()),
  EmdScreen('two', '/two', (_) => const _TwoParts()),
  EmdScreen('either', '/either', (_) => const _InEither()),
  EmdScreen('welcome', '/welcome', (_) => const _Page('welcome'), open: true),
];

Widget _app([String? first]) => EmdApp(
  title: 'Test',
  screens: _screens,
  signIn: 'welcome',
  first: first,
  words: (_) => _words,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  locales: const [Locale('en')],
  tabs: (_) => const [TabItem('Home', icon: EmdIcons.house), TabItem('List', icon: EmdIcons.folder2)],
);

class _Page extends StatelessWidget {
  const _Page(this.name, {this.tab = false});
  final String name;
  final bool tab;

  @override
  Widget build(BuildContext context) => EmdPage(
    head: EmdHead(name, leading: tab ? null : const BackKey()),
    children: [
      EmdSlab(
        children: [
          EmdRow('Open', onPressed: () => context.open('thing', {'id': '7', 'from': name})),
          EmdRow('Swap', onPressed: () => context.swap('thing', {'id': '8'})),
          EmdRow('Deeper', onPressed: () => context.open('sheet')),
          EmdRow('Back to list', onPressed: () => context.backTo('list')),
          EmdRow('Start again', onPressed: () => context.start('home')),
        ],
      ),
    ],
  );
}

class _InEither extends StatelessWidget {
  const _InEither();

  @override
  Widget build(BuildContext context) => ReadInEither(
    (context, key) => EmdPage(
      head: EmdHead('Consent', leading: const BackKey(), trailing: [key]),
      children: [EmdRow('Until', onPressed: () => context.sheet<void>((c) => EmdSheet(title: c.say.month(6))))],
    ),
  );
}

class _WithSheet extends StatelessWidget {
  const _WithSheet();

  @override
  Widget build(BuildContext context) => EmdPage(
    head: const EmdHead('Sheet', leading: BackKey()),
    children: [
      EmdButton(
        'Ask',
        onPressed: () async {
          final answer = await context.sheet<String>(
            (context) => EmdSheet(
              title: 'Which one?',
              children: [EmdRow('This one', acts: true, onPressed: () => context.closeSheet('this'))],
            ),
          );
          if (context.mounted && answer != null) context.toast('You chose $answer');
        },
      ),
    ],
  );
}

class _Medicines extends ConsumerWidget {
  const _Medicines();

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdPage(
    head: const EmdHead('Medicines', leading: BackKey()),
    children: [
      AsyncView(
        ref.watch(medicinesProvider),
        onRetry: () => ref.invalidate(medicinesProvider),
        builder: (context, all) => Words('${all.length} medicines'),
      ),
    ],
  );
}

/// Two parts that load by themselves.
class _TwoParts extends ConsumerWidget {
  const _TwoParts();

  @override
  Widget build(BuildContext context, WidgetRef ref) => EmdPage(
    head: const EmdHead('Two', leading: BackKey()),
    children: [
      AsyncView(
        ref.watch(consentsProvider),
        onRetry: () => ref.invalidate(consentsProvider),
        builder: (_, _) => const Words('consents'),
      ),
      AsyncView(
        ref.watch(consentRequestsProvider),
        onRetry: () => ref.invalidate(consentRequestsProvider),
        builder: (_, _) => const Words('requests'),
      ),
    ],
  );
}

void main() {
  setUpAll(loadLetters);

  bool barIsUp(WidgetTester tester) => !tester.widget<EmdTabBar>(find.byType(EmdTabBar)).sunk;

  testWidgets('a page opens on top, goes back, and the bar sinks and rises', (tester) async {
    final phone = await openPhone(tester, _app(), still: false);
    double room() => TabBarRoom.of(tester.element(find.byType(EmdPage).last));
    expect((phone.page, barIsUp(tester), room()), ('home', true, 88));
    await phone.press('Open');
    expect((phone.page, barIsUp(tester), room()), ('thing', false, 0));
    expect(find.text('thing 7 home'), findsOneWidget);
    await phone.press('Back');
    expect((phone.page, barIsUp(tester)), ('home', true));
  });

  testWidgets('a tab starts anew, and Back on another tab goes home first', (tester) async {
    final phone = await openPhone(tester, _app());
    await phone.press('List');
    expect(phone.page, 'list');
    expect(await tester.binding.handlePopRoute(), isTrue);
    await phone.wait();
    expect(phone.page, 'home');
  });

  testWidgets('swap takes the place of a page, backTo goes down to one that is open', (tester) async {
    final phone = await openPhone(tester, _app());
    await phone.press('List');
    await phone.press('Open');
    await phone.press('Swap');
    expect(find.text('thing 8 '), findsOneWidget);
    await phone.press('Open');
    await phone.press('Back to list');
    expect((phone.page, barIsUp(tester)), ('list', true));
  });

  testWidgets('a page from a link goes back to home', (tester) async {
    final phone = await openPhone(tester, _app('/things/9?from=link'));
    expect(find.text('thing 9 link'), findsOneWidget);
    await phone.press('Back');
    expect(phone.page, 'home');
  });

  testWidgets('a sheet gives an answer, closes with Back, and a toast says it', (tester) async {
    final phone = await openPhone(tester, _app('/sheet'), still: false);
    await phone.press('Ask');
    expect(find.text('Which one?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await phone.wait();
    expect(find.text('Which one?'), findsNothing);
    await phone.press('Ask');
    await phone.press('This one');
    expect(find.text('You chose this'), findsOneWidget);
    await phone.wait(const Duration(seconds: 8));
    expect(find.text('You chose this'), findsNothing);
  });

  testWidgets('a sheet speaks the language of its page', (tester) async {
    final phone = await openPhone(tester, _app('/either'));
    await phone.press('हिन्दी में देखें');
    await phone.press('Until');
    expect(find.text('जून'), findsOneWidget);
  });

  testWidgets('without a session only open pages show, and signing in goes on', (tester) async {
    final phone = await openPhone(tester, _app(), signedIn: false);
    expect(phone.page, 'welcome');
    phone.memory.read(sessionProvider.notifier).open('test');
    await phone.press('Start again');
    expect(phone.page, 'home');
    phone.memory.read(sessionProvider.notifier).close();
    await phone.wait();
    expect(phone.page, 'welcome');
  });

  testWidgets('loading says when it is offline, and a retry brings the data', (tester) async {
    final phone = await openPhone(
      tester,
      _app('/medicines'),
      change: (s) => s
        ..offline = true
        ..usedBefore = false,
    );
    expect(find.text('No internet since null'), findsOneWidget);
    expect(find.text('This page needs the internet'), findsOneWidget);
    expect(find.text('Reload'), findsNothing, reason: 'one button on a page');
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect(find.textContaining('No internet'), findsNothing);
    expect(find.textContaining('medicines'), findsOneWidget);
    // data that is there stays while the next load fails
    phone.server.switches.offline = true;
    phone.memory.invalidate(medicinesProvider);
    await phone.wait();
    expect(find.text('No internet since 1:05 PM'), findsOneWidget);
    expect(find.textContaining(' medicines'), findsOneWidget);
  });

  testWidgets('a page says once that it could not load, and one press tries all of it again', (tester) async {
    final phone = await openPhone(tester, _app('/two'), change: (s) => s.failing = true);
    expect(find.text('This did not load'), findsOneWidget);
    expect(find.text('Not loaded'), findsOneWidget);
    phone.server.switches
      ..failing = false
      ..offline = true;
    await phone.press('Try again');
    expect(find.text('This page needs the internet'), findsOneWidget);
    expect(find.text('Needs the internet too'), findsOneWidget);
    phone.server.switches.offline = false;
    await phone.press('Try again');
    expect((find.text('consents').evaluate().length, find.text('requests').evaluate().length), (1, 1));
  });

  testWidgets('when a session ends nothing of the last person is left', (tester) async {
    await tester.pumpWidget(AppMemory(server: pretendServer(), child: _app()));
    ProviderContainer memory() => ProviderScope.containerOf(tester.element(find.byType(EmdPage).last), listen: false);
    Future<void> wait() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await wait();
    final first = memory();
    first.read(sessionProvider.notifier).open('one');
    first.read(phoneSettingsProvider.notifier)
      ..setLook(LookChoice.dark)
      ..setBackup(true);
    final kept = first.listen(medicinesProvider, (_, _) {});
    await wait();
    expect(kept.read().value, isNotEmpty);
    first.read(farewellProvider.notifier).set(const Farewell('Bye'));
    first.read(sessionProvider.notifier).close();
    await wait();
    expect(memory(), isNot(first));
    expect(memory().read(medicinesProvider).value, isNull);
    expect(memory().read(phoneSettingsProvider).look, LookChoice.dark);
    expect(memory().read(phoneSettingsProvider).backup, isFalse);
    expect(find.text('Bye'), findsOneWidget);
    expect(find.text('welcome'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
  });
}
