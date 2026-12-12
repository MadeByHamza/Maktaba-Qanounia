import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders each screen of the real widget tree at phone size (390x844 @2x)
/// and writes it to test/goldens/. Run with:
///   flutter test test/golden_test.dart --update-goldens
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });



  Future<void> shoot(WidgetTester tester, String name) async {
    // Real shadows in the render, then put the flag back inside the test body:
    // the framework asserts it is unset once the body finishes.
    debugDisableShadows = false;
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
    debugDisableShadows = true;
  }

  testWidgets('01 library home', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(tester, seed: <String, String>{'progress.constitution': '19'}),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '01_home');
  });

  testWidgets('02 chapter', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(tester, seed: <String, String>{'progress.constitution': '19'}),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('toc-الباب الثاني: الحريات والحقوق الأساسية')));
    await tester.pumpAndSettle();
    await shoot(tester, '02_chapter');
  });

  testWidgets('03 article', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(tester, seed: <String, String>{'progress.constitution': '19'}),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('toc-الباب الثاني: الحريات والحقوق الأساسية')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('article-19')));
    await tester.pumpAndSettle();
    await shoot(tester, '03_article');
  });

  testWidgets('04 search', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'المساواة');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await shoot(tester, '04_search');
  });

  testWidgets('05 saved', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(tester, seed: <String, String>{
        'saved': 'constitution:20|constitution:27|constitution:35',
      }),
      tab: 2,
    );
    await tester.pumpAndSettle();
    await shoot(tester, '05_saved');
  });

  testWidgets('06 home scrolled to continue reading and contents', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(tester, seed: <String, String>{'progress.constitution': '19'}),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    await shoot(tester, '06_home_contents');
  });

  testWidgets('07 saved empty state', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester), tab: 2);
    await tester.pumpAndSettle();
    await shoot(tester, '07_saved_empty');
  });

  testWidgets('10 provenance', (WidgetTester tester) async {
    // Tall view so all four cards are laid out in the render.
    tester.view.physicalSize = const Size(780, 4200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final AppState state = await bootStateIn(tester);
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
          home: ProvenanceScreen(documents: state.library.documents),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await shoot(tester, '10_provenance');
  });

  testWidgets('08 family article 2', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = state.library.byId('family');
    final int index = doc.articles.indexWhere((Article a) => a.number == '2');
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
    await shoot(tester, '08_family_article_2');
  });
}
