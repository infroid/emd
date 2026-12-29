import 'package:emd_ui/src/layout/balanced.dart';
import 'package:emd_ui/src/layout/whole_words.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<double> height(WidgetTester tester, String words, double width) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: width,
            child: WholeWords(child: Text(words, style: const TextStyle(fontSize: 10, height: 1))),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(WholeWords)).width, width);
    return tester.getSize(find.byType(WholeWords)).height;
  }

  // In the letters of a test each one is as wide as it is high.
  testWidgets('a word that is too long gets smaller and stays on one line', (tester) async {
    expect(await height(tester, 'Medicines', 90), 10);
    expect(await height(tester, 'Medicines', 45), 5);
  });

  testWidgets('words that fit keep their size and break between words', (tester) async {
    expect(await height(tester, 'Knee surgery', 80), 20);
  });

  testWidgets('lines of the same length never cost a word its last letters', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 160,
            child: Balanced(child: Text('Share with MyFoodCraving?', style: TextStyle(fontSize: 10, height: 1))),
          ),
        ),
      ),
    );
    final size = tester.getSize(find.byType(Text));
    expect((size.width >= 140, size.height), (true, 20));
  });

  testWidgets('a title of at most two lines uses all its width before it is cut', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 180,
            child: Balanced(
              child: WholeWords(
                child: Text(
                  'Ask someone to look after you',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, height: 1),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.renderObject<RenderParagraph>(find.byType(RichText)).didExceedMaxLines, isFalse);
  });
}
