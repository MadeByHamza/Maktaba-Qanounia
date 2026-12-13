import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/preamble_screen.dart';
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
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    debugDisableShadows = true;
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    for (int i = 0; i < 14 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -180));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 60));
    if (finder.evaluate().isNotEmpty) {
      await tester.ensureVisible(finder.first);
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  /// Home -> the constitution's chapter list -> its second chapter.
  Future<void> openSecondChapter(WidgetTester tester) async {
    await reveal(
      tester,
      find.byKey(const ValueKey<String>('book-constitution')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    final Finder chapter = find.textContaining('الحريات والحقوق الأساسية');
    await reveal(tester, chapter);
    await tester.tap(chapter.first);
    await tester.pumpAndSettle();
  }

  Future<void> openArticle19(WidgetTester tester) async {
    await openSecondChapter(tester);
    await reveal(tester, find.byKey(const ValueKey<String>('article-19')));
    await tester.tap(find.byKey(const ValueKey<String>('article-19')));
    await tester.pumpAndSettle();
  }

  /// Renders one article on its own, with a simulated 24px status bar so the
  /// render shows the header clearing it the way it must on a device.
  Future<void> articleGolden(
    WidgetTester tester,
    String docId,
    String number,
    String name, {
    Size size = const Size(390, 844),
    double textScale = 1.0,
    ReadingAppearance appearance = ReadingAppearance.light,
    double scroll = 0,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppState state = await bootStateIn(tester);
    if (appearance != ReadingAppearance.light) state.setAppearance(appearance);
    final LibraryDocument doc = state.library.byId(docId);
    final int index = doc.articles.indexWhere(
      (Article a) => a.number == number,
    );
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          padding: const EdgeInsets.only(top: 24),
          size: size,
        ),
        child: AppScope(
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
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    if (scroll > 0) {
      await tester.drag(find.byType(SingleChildScrollView), Offset(0, -scroll));
      await tester.pumpAndSettle();
    }
    await shoot(tester, name);
  }

  /// The preamble page, on the constitution as the app loads it.
  Future<void> preambleGolden(
    WidgetTester tester,
    String name, {
    Size size = const Size(390, 844),
    double textScale = 1.0,
    ReadingAppearance appearance = ReadingAppearance.light,
    Widget? screen,
    double scroll = 0,
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = state.library.byId('constitution');
    if (appearance != ReadingAppearance.light) state.setAppearance(appearance);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          padding: const EdgeInsets.only(top: 24),
          size: size,
        ),
        child: AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            builder: (BuildContext context, Widget? child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: screen ?? PreambleScreen(doc: doc),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    if (scroll > 0) {
      await tester.drag(find.byType(SingleChildScrollView), Offset(0, -scroll));
      await tester.pumpAndSettle();
    }
    await shoot(tester, name);
  }

  testWidgets('01 library home', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      await bootStateIn(
        tester,
        seed: <String, String>{'progress.constitution': '19'},
      ),
    );
    await tester.pumpAndSettle();
    await shoot(tester, '01_home');
  });

  testWidgets('02 chapter', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await openSecondChapter(tester);
    await shoot(tester, '02_chapter');
  });

  testWidgets('03 article', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await openArticle19(tester);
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
      await bootStateIn(
        tester,
        seed: <String, String>{
          'saved': 'constitution:20|constitution:27|constitution:35',
        },
      ),
      tab: 2,
    );
    await tester.pumpAndSettle();
    await shoot(tester, '05_saved');
  });

  testWidgets('06 chapter list scrolled', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await reveal(
      tester,
      find.byKey(const ValueKey<String>('book-constitution')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    await shoot(tester, '06_chapter_scrolled');
  });

  testWidgets('07 saved empty state', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester), tab: 2);
    await tester.pumpAndSettle();
    await shoot(tester, '07_saved_empty');
  });

  testWidgets('08 family article 2', (WidgetTester tester) async {
    await articleGolden(tester, 'family', '2', '08_family_article_2');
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

  testWidgets('11 article 18 with its list', (WidgetTester tester) async {
    await articleGolden(tester, 'criminal', '18', '11_article_18');
  });

  testWidgets('12 article 17 numbered list', (WidgetTester tester) async {
    await articleGolden(tester, 'criminal', '17', '12_article_17');
  });

  testWidgets('13 article 22 repealed', (WidgetTester tester) async {
    await articleGolden(tester, 'criminal', '22', '13_article_22');
  });

  testWidgets('14 reading sheet', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await openArticle19(tester);
    await tester.tap(find.text('أ'));
    await tester.pumpAndSettle();
    await shoot(tester, '14_reading_sheet');
  });

  testWidgets('15 article 22 dark appearance', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final AppState state = await bootStateIn(tester);
    state.setAppearance(ReadingAppearance.dark);
    state.setTextStep(3);
    final LibraryDocument doc = state.library.byId('criminal');
    final int index = doc.articles.indexWhere((Article a) => a.number == '18');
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
    await shoot(tester, '15_article_dark');
  });

  testWidgets('16 small screen, largest text', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(640, 1136);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.45;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final AppState state = await bootStateIn(
      tester,
      seed: <String, String>{'progress.constitution': '19', 'textStep': '4'},
    );
    await pumpApp(tester, state);
    await tester.pumpAndSettle();
    await shoot(tester, '16_small_large_text_home');
  });

  // The end of the body area: the fade, in each appearance, on an article long
  // enough to run past the frame.
  testWidgets('18 body fade, light', (WidgetTester tester) async {
    await articleGolden(tester, 'labour', '542', '18_fade_light', scroll: 0);
  });

  testWidgets('19 body fade, sepia', (WidgetTester tester) async {
    await articleGolden(
      tester,
      'labour',
      '542',
      '19_fade_sepia',
      appearance: ReadingAppearance.sepia,
      scroll: 0,
    );
  });

  testWidgets('20 body fade, dark', (WidgetTester tester) async {
    await articleGolden(
      tester,
      'labour',
      '542',
      '20_fade_dark',
      appearance: ReadingAppearance.dark,
      scroll: 0,
    );
  });

  testWidgets('21 preamble, light', (WidgetTester tester) async {
    await preambleGolden(tester, '21_preamble_light');
  });

  testWidgets('22 preamble, dark', (WidgetTester tester) async {
    await preambleGolden(
      tester,
      '22_preamble_dark',
      appearance: ReadingAppearance.dark,
    );
  });

  testWidgets('23 preamble, small screen at the largest text', (
    WidgetTester tester,
  ) async {
    await preambleGolden(
      tester,
      '23_preamble_small_large_text',
      size: const Size(320, 568),
      textScale: 1.45,
    );
  });

  testWidgets('24 contents with the preamble row', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = state.library.byId('constitution');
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
          home: ChapterScreen(doc: doc, node: doc.contentsRoot),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await shoot(tester, '24_contents_with_preamble');
  });

  testWidgets('17 small screen article, largest text', (
    WidgetTester tester,
  ) async {
    await articleGolden(
      tester,
      'constitution',
      '19',
      '17_small_large_text_article',
      size: const Size(320, 568),
      textScale: 1.45,
    );
  });

  testWidgets('25 preamble, the foot of the page', (WidgetTester tester) async {
    await preambleGolden(tester, '25_preamble_end', scroll: 6000);
  });

  // The ministry prints its amendment notes under the article, and a long note
  // runs past the frame, so the note is rendered at the end of the scroll.
  testWidgets('26 criminal 26 with its amendment note', (
    WidgetTester tester,
  ) async {
    await articleGolden(
      tester,
      'criminal',
      '26',
      '26_article_26_note',
      scroll: 2000,
    );
  });

  // The corrected set adds three-part and المكرر-derived numbers, and three
  // articles that grew a list and a second paragraph.
  testWidgets('27 criminal 218-1-1, a new three-part number', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'criminal', '218-1-1', '27_article_218_1_1');
  });

  testWidgets('28 criminal 607-1, a number derived from المكرر', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'criminal', '607-1', '28_article_607_1');
  });

  testWidgets('29 criminal 218-4 with its list and second paragraph', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'criminal', '218-4', '29_article_218_4');
  });

  testWidgets('30 criminal 447-1 with its second paragraph', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'criminal', '447-1', '30_article_447_1');
  });

  testWidgets('31 criminal 608 with its list', (WidgetTester tester) async {
    await articleGolden(tester, 'criminal', '608', '31_article_608');
  });

  testWidgets('32 criminal 218-4, its bulleted clauses', (
    WidgetTester tester,
  ) async {
    await articleGolden(
      tester,
      'criminal',
      '218-4',
      '32_article_218_4_bullets',
      scroll: 600,
    );
  });

  testWidgets('33 criminal 218-1, its ten items one per line', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'criminal', '218-1', '33_article_218_1');
  });

  // The word the lam-alef pass broke, and the ministry's own run-together
  // sentence on the same page: "الفساد.وتعتبر".
  testWidgets('34 labour 40, الجنسي and the run-together sentence', (
    WidgetTester tester,
  ) async {
    await articleGolden(tester, 'labour', '40', '34_article_labour_40', scroll: 320);
  });

  // The tap target: a word the page prints broken, opened.
  testWidgets('35 a printed word opened', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = docWithPrintForm();
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 24), size: Size(390, 844)),
        child: AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            builder: (BuildContext context, Widget? child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: ArticleScreen(doc: doc, index: 0),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await tester.tapOnText(find.textRange.ofSubstring('فعلا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await shoot(tester, '35_print_form_opened');
  });
}
