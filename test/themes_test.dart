import 'package:dostor/app_state.dart';
import 'package:dostor/chrome.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/preamble_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/screens/settings_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Every screen, in all three themes, at one size, for the before/after pairs.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  const Map<String, AppChrome> chromes = <String, AppChrome>{
    'light': AppChrome.light,
    'sepia': AppChrome.sepiaTheme,
    'dark': AppChrome.dark,
  };
  const Map<String, ReadingAppearance> appearances = <String, ReadingAppearance>{
    'light': ReadingAppearance.light,
    'sepia': ReadingAppearance.sepia,
    'dark': ReadingAppearance.dark,
  };

  Future<void> shoot(WidgetTester tester, String name) async {
    debugDisableShadows = false;
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/themes_$name.png'));
    debugDisableShadows = true;
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    for (int i = 0; i < 14 && finder.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -180));
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 60));
  }

  Future<void> openArticle19(WidgetTester tester) async {
    await reveal(tester, find.byKey(const ValueKey<String>('book-constitution')));
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    final Finder chapter = find.textContaining('الحريات والحقوق الأساسية');
    await reveal(tester, chapter);
    await tester.tap(chapter.first);
    await tester.pumpAndSettle();
    final Finder art = find.byKey(const ValueKey<String>('article-19'));
    await reveal(tester, art);
    await tester.tap(art);
    await tester.pumpAndSettle();
  }

  Widget wrap(AppState state, Widget home) {
    return AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (BuildContext c, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    );
  }

  for (final String theme in chromes.keys) {
    testWidgets('home $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{
        'appearance': theme,
        'progress.constitution': '19',
      });
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await shoot(tester, 'home_$theme');
    });

    testWidgets('chapter $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const ValueKey<String>('book-constitution')));
      await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
      await tester.pumpAndSettle();
      await shoot(tester, 'chapter_$theme');
    });

    testWidgets('search $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'المساواة');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await shoot(tester, 'search_$theme');
    });

    testWidgets('saved $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{
        'appearance': theme,
        'saved': 'constitution:20|constitution:27|constitution:35',
      });
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state, tab: 2);
      await tester.pumpAndSettle();
      await shoot(tester, 'saved_$theme');
    });

    testWidgets('settings $theme', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 2400);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await tester.pumpWidget(wrap(state, const SettingsScreen()));
      await tester.pumpAndSettle();
      // The owner line sits under the about card; bring it into the frame.
      await tester.scrollUntilVisible(
        find.textContaining('ملك'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await shoot(tester, 'settings_$theme');
    });

    testWidgets('preamble $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      state.setAppearance(appearances[theme]!);
      await tester.pumpWidget(wrap(state, PreambleScreen(doc: state.library.byId('constitution'))));
      await tester.pumpAndSettle();
      await shoot(tester, 'preamble_$theme');
    });

    testWidgets('chapter inner $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await reveal(tester, find.byKey(const ValueKey<String>('book-constitution')));
      await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
      await tester.pumpAndSettle();
      final Finder chapter = find.textContaining('الحريات والحقوق الأساسية');
      await reveal(tester, chapter);
      await tester.tap(chapter.first);
      await tester.pumpAndSettle();
      await shoot(tester, 'chapterinner_$theme');
    });

    // The reading sheet is an overlay, so it is photographed over the article
    // it belongs to, at the default text size.
    testWidgets('sheet $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await openArticle19(tester);
      await tester.tap(find.text('أ'));
      await tester.pumpAndSettle();
      await shoot(tester, 'sheet_$theme');
    });
  }

  // The preamble's title, in the state that broke it: the chrome dark, the
  // reading appearance still light.
  testWidgets('preamble dark chrome light paper', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': 'light'});
    state.setAppearance(ReadingAppearance.light);
    AppChrome.current = AppChrome.dark;
    await tester.pumpWidget(wrap(state, PreambleScreen(doc: state.library.byId('constitution'))));
    await tester.pumpAndSettle();
    await shoot(tester, 'preamble_darkchrome_light');
  });

  // The slider read from the wrong edge: the same touch, a quarter of the way
  // in from the left, picks a small size before and a large one after.
  testWidgets('slider tap', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    AppChrome.current = AppChrome.light;
    await pumpApp(tester, state);
    await tester.pumpAndSettle();
    await openArticle19(tester);
    await tester.tap(find.text('أ'));
    await tester.pumpAndSettle();
    final Rect minus = tester.getRect(find.text('أ−'));
    final Rect plus = tester.getRect(find.text('أ+'));
    final double y = (minus.center.dy + plus.center.dy) / 2;
    final double x = plus.center.dx + (minus.center.dx - plus.center.dx) * 0.25;
    await tester.tapAt(Offset(x, y));
    await tester.pumpAndSettle();
    await shoot(tester, 'slidertap_sheet');
    await tester.tap(find.text('تم'));
    await tester.pumpAndSettle();
    await shoot(tester, 'slidertap_article');
  });

  // The rest of the app: the reader, the opening screen, and بيانات النشر.
  for (final String theme in chromes.keys) {
    testWidgets('article $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await openArticle19(tester);
      await shoot(tester, 'article_$theme');
    });

    testWidgets('welcome $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await pumpApp(tester, state, welcome: true);
      await tester.pumpAndSettle();
      await shoot(tester, 'welcome_$theme');
    });

    testWidgets('publication data $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await tester.pumpWidget(wrap(state, ProvenanceScreen(documents: state.library.documents)));
      await tester.pumpAndSettle();
      await shoot(tester, 'pubdata_$theme');
    });
  }

  // The edition notice on the text that is behind, where a reader meets it.
  for (final String theme in chromes.keys) {
    testWidgets('notice article $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      final doc = state.library.byId('obligations');
      await tester.pumpWidget(wrap(state, ArticleScreen(doc: doc, index: 0)));
      await tester.pumpAndSettle();
      await shoot(tester, 'notice_article_$theme');
    });

    testWidgets('notice contents $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      final doc = state.library.byId('obligations');
      await tester.pumpWidget(wrap(state, ChapterScreen(doc: doc, node: doc.contentsRoot)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      await shoot(tester, 'notice_contents_$theme');
    });
  }

  // The foot of the screen, where the note about the reference printing sits:
  // scrolled to, at the phone size, rather than a tall viewport that only the
  // test can see.
  for (final String theme in chromes.keys) {
    testWidgets('publication data foot $theme', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester, seed: <String, String>{'appearance': theme});
      AppChrome.current = chromes[theme]!;
      await tester.pumpWidget(wrap(state, ProvenanceScreen(documents: state.library.documents)));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('نسخة للقراءة'),
        400,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await shoot(tester, 'pubdata_foot_$theme');

    });
  }
}
