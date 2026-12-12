import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders one article on its own, the same screen a reader sees.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('labour article 542', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = state.library.byId('labour');
    final int index = doc.articles.indexWhere((Article a) => a.number == '542');
    debugDisableShadows = false;
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          builder: (BuildContext context, Widget? child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: ArticleScreen(doc: doc, index: index),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));

    // The panel: the term and the number are centred as one unit.
    final double termX = tester.getCenter(find.text('المادة')).dx;
    final double numberX = tester.getCenter(find.text('542')).dx;
    expect((termX - numberX).abs(), lessThan(1.0),
        reason: 'the article term and number must share a centre line');

    // The pipeline and the renderer agree: a repaired word reaches the screen.
    expect(doc.articles[index].text.contains('وبالسلامة'), isTrue,
        reason: 'the stored text should carry the repaired word');
    expect(doc.articles[index].text.contains('وبالسالمة'), isFalse);
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is Text && (w.data ?? '').contains('وبالسلامة'),
      ),
      findsWidgets,
      reason: 'the repaired word must be on screen, not only in the file',
    );

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09_labour_article_542.png'),
    );
    debugDisableShadows = true;
  });
}
