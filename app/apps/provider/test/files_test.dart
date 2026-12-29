import 'package:emd_data/emd_data.dart' show DeskFile, FileDrag;
import 'package:emd_provider/app/app.dart';
import 'package:emd_provider/features/hospital/licences_controller.dart';
import 'package:emd_provider/l10n/gen/app_words_en.dart';
import 'package:emd_provider/shared/claims.dart';
import 'package:emd_provider/shared/role.dart';
import 'package:emd_test/emd_test.dart';
import 'package:emd_ui/emd_ui.dart';
import 'package:flutter/widgets.dart';

/// Files that somebody at work adds: let go on a computer, chosen on a phone, and all that can be wrong with one.
void main() {
  setUpAll(loadLetters);
  final w = AppWordsEn();
  const computer = Size(1280, 800), import = ProviderApp(role: StaffRole.doctor, first: '/set-up/patients');
  const claim = ProviderApp(role: StaffRole.billing, first: '/billing/claims/c3');

  testWidgets('a list that is let go on the page is sent, and shows what is in it', (tester) async {
    final phone = await openPhone(tester, import, size: computer);
    expect(find.text(w.setupPickFile), findsNothing, reason: 'the place to let go has the button');
    phone.files.move(const FileDrag.over());
    await phone.wait();
    expect(tester.widget<EmdDrop>(find.byType(EmdDrop)).over, isTrue);
    phone.files.move(const FileDrag.gone());
    await phone.wait();
    expect(tester.widget<EmdDrop>(find.byType(EmdDrop)).over, isFalse);
    phone.files.move(const FileDrag.dropped([DeskFile('old-clinic.csv', 900)]));
    await phone.wait();
    expect(find.text('old-clinic.csv'), findsOne);
    expect(find.text(w.setupGood), findsOne);
  });

  testWidgets('a phone has a button instead', (tester) async {
    final phone = await openPhone(tester, import);
    expect(find.byType(EmdDrop), findsNothing);
    phone.files.next = null;
    await phone.press(w.setupPickFile);
    expect(find.text(w.setupPickFile), findsOne, reason: 'they changed their mind');
    phone.files.next = const DeskFile('patients.xlsx', 24000);
    await phone.press(w.setupPickFile);
    expect(find.text(w.setupGood), findsOne);
  });

  testWidgets('a wrong kind, a file too large and two at once are told apart', (tester) async {
    final phone = await openPhone(tester, import, size: computer);
    Future<void> drop(List<DeskFile> files) async {
      phone.files.move(FileDrag.dropped(files));
      await phone.wait();
    }

    await drop(const [DeskFile('scan.pdf', 900)]);
    expect(find.text(w.fileWrongKind('Excel, CSV')), findsOne);
    expect(find.text(w.tryAgain), findsNothing, reason: 'the same file fails again');
    await phone.press(w.fileTakeOut('scan.pdf'));
    expect(find.byType(EmdDrop), findsOne);
    await drop(const [DeskFile('all.xlsx', 11 * 1024 * 1024)]);
    expect(find.text(w.fileTooLarge(10)), findsOne);
    await phone.press(w.fileTakeOut('all.xlsx'));
    await drop(const [DeskFile('a.csv', 1), DeskFile('b.csv', 1)]);
    expect(find.text(w.fileOneOnly), findsOne);
    expect(find.byType(EmdUpload), findsNothing);
  });

  testWidgets('without internet the file waits, and goes when somebody tries again', (tester) async {
    final phone = await openPhone(tester, claim, size: computer);
    phone.server.switches.offline = true;
    phone.files.move(const FileDrag.dropped([DeskFile('sticker.jpg', 900)]));
    await phone.wait();
    expect(find.text(w.fileOffline), findsOne);
    Claim c() => phone.memory.read(claimsProvider).requireValue.firstWhere((c) => c.id == 'c3');
    expect(c().missing, isNotNull);
    phone.server.switches.offline = false;
    await phone.press(w.tryAgain);
    expect(c().missing, isNull);
    await phone.press(w.billingSendClaim);
    expect(c().stage, ClaimStage.sent);
  });

  testWidgets('a scan stays with its licence, until it is taken out', (tester) async {
    final phone = await openPhone(
      tester,
      const ProviderApp(role: StaffRole.hospital, first: '/hospital/licences'),
      size: computer,
    );
    await phone.press(w.hospitalAddPaper);
    phone.files.move(const FileDrag.dropped([DeskFile('lift.pdf', 900)]));
    await phone.wait();
    expect(find.text(w.fileAdded), findsOne);
    await phone.press(w.fileTakeOut('lift.pdf'));
    phone.files.next = const DeskFile('fire.png', 900);
    await phone.press(w.fileChoose);
    expect(find.text('fire.png'), findsOne);
    await tester.enterText(find.byType(EditableText).first, 'Fire door');
    await phone.press(RegExp(w.hospitalChooseDay));
    await phone.press(w.set);
    await phone.press(w.save);
    final all = phone.memory.read(licencesProvider).requireValue;
    expect(all.firstWhere((l) => l.name == 'Fire door').paper, 'fire.png');
  });
}
