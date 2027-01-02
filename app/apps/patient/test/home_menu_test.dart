import 'package:emd_data/emd_data.dart';
import 'package:emd_frame/emd_frame.dart';
import 'package:emd_patient/app/app.dart';
import 'package:emd_patient/shared/features.dart';
import 'package:emd_patient/shared/uses.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  List<String> menu(WidgetTester tester) =>
      tester.widget<EmdKeys>(find.byType(EmdKeys).last).items.map((item) => item.label).toList();

  Future<void> press(Phone phone, String name) async {
    await phone.tester.ensureVisible(find.text(name).last);
    await phone.tester.pump();
    await phone.press(name);
  }

  testWidgets('Home lists every part of the app, and each opens its page', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    expect(menu(tester), hasLength(Feature.values.length));
    expect(menu(tester).take(4), ['Medicines', 'Doctors', 'Your health', 'Your visits']);
    for (final f in Feature.values) {
      tester.element(find.byType(EmdPage).last).start('home');
      await phone.wait();
      tester.element(find.byType(EmdPage).last).openFeature(f);
      await phone.wait();
      expect(phone.page, f.page);
    }
  });

  testWidgets('the most used comes first, and nothing moves while Home is open', (tester) async {
    final phone = await openPhone(tester, const PatientApp()), before = menu(tester);
    for (final name in ['Insurance', 'Pharmacy', 'Pharmacy']) {
      await press(phone, name);
      await phone.press('Back');
      expect(menu(tester), before, reason: 'the key is where it was');
    }
    await phone.press('Records');
    await phone.press('Home');
    expect(menu(tester).take(3), [
      'Pharmacy',
      'Records',
      'Insurance',
    ], reason: 'one visit each: then the usual order decides, and the tab counts too');
    expect(menu(tester).skip(3), before.where((n) => !{'Pharmacy', 'Insurance', 'Records'}.contains(n)));
    await phone.press('Search');
    expect(menu(tester).take(2), ['Pharmacy', 'Records'], reason: 'the search offers the same ones');
  });

  testWidgets('the next steps stand over the menu, the visit first', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final names = ['Next steps', 'Dr. Amita Rao', '3 medicines run low', 'Foot check', 'Everything in the app'];
    final tops = [for (final name in names) tester.getTopLeft(find.text(name)).dy];
    expect(tops, [...tops]..sort());
    await tester.ensureVisible(find.text('Foot check'));
    await tester.pump();
    await phone.press(RegExp('^Foot check'));
    expect(phone.page, 'todo');
  });

  testWidgets('a child is not offered what is for adults', (tester) async {
    final phone = await openPhone(tester, const PatientApp());
    final child = PersonRequest(name: 'Aarav Patel', phone: '+910000000010', birthDate: Day(2014, 3, 14));
    await phone.answer(phone.memory.read(personRepository).save(child));
    await phone.wait();
    expect(menu(tester), isNot(contains('Research')));
    expect(menu(tester), contains('Medicines'));
  });

  group('the counts', () {
    setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

    Future<ProviderContainer> start() async {
      final app = ProviderContainer(overrides: [keptProvider.overrideWithValue(await openKept())]);
      addTearDown(app.dispose);
      app.read(sessionProvider.notifier).open('one');
      return app;
    }

    test('are still there after the app was closed', () async {
      (await start()).read(usesProvider.notifier)
        ..opened('insurance')
        ..opened('insurance')
        ..opened('labDetail');
      final uses = (await start()).read(usesProvider);
      expect(uses, {Feature.insurance: 2}, reason: 'only parts of the menu are counted');
      expect(mostUsed(uses).first, Feature.insurance);
    });

    test('go when the person signs out', () async {
      final app = await start();
      app.read(usesProvider.notifier).opened('insurance');
      app.read(sessionProvider.notifier).close();
      await Future<void>.delayed(Duration.zero);
      expect(app.read(usesProvider), isEmpty);
      expect((await start()).read(usesProvider), isEmpty);
    });

    test('a phone that keeps nothing still starts', () async {
      SharedPreferencesAsyncPlatform.instance = null;
      final said = FlutterError.onError, faults = <Object>[];
      FlutterError.onError = (fault) => faults.add(fault.exception);
      addTearDown(() => FlutterError.onError = said);
      final app = await start();
      app.read(usesProvider.notifier).opened('rx');
      expect(app.read(usesProvider), {Feature.medicines: 1});
      expect(faults, hasLength(1));
    });
  });
}
