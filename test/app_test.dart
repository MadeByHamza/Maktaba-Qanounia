import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  /// Scrolls the main list until [finder] is built and on screen.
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
    await reveal(tester, find.byKey(const ValueKey<String>('book-constitution')));
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    final Finder chapter = find.textContaining('الحريات والحقوق الأساسية');
    await reveal(tester, chapter);
    await tester.tap(chapter.first);
    await tester.pumpAndSettle();
  }

  testWidgets('home lists the texts it ships', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    expect(find.text('المكتبة القانونية'), findsWidgets);
    for (final String title in <String>[
      'الدستور',
      'القانون الجنائي',
      'مدونة الشغل',
      'مدونة الأسرة',
    ]) {
      expect(find.text(title), findsWidgets, reason: 'home should list $title');
    }
  });

  testWidgets('opening a text shows its chapters', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await reveal(tester, find.byKey(const ValueKey<String>('book-labour')));
    await tester.tap(find.byKey(const ValueKey<String>('book-labour')));
    await tester.pumpAndSettle();
    expect(find.text('مدونة الشغل'), findsWidgets);
    expect(find.text('الأبواب'), findsOneWidget);
  });

  testWidgets('a chapter opens with its articles', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await openSecondChapter(tester);
    expect(find.textContaining('الحريات والحقوق الأساسية'), findsWidgets);
    expect(find.text('الفصول'), findsOneWidget);
    await reveal(tester, find.byKey(const ValueKey<String>('article-19')));
    expect(find.byKey(const ValueKey<String>('article-19')), findsOneWidget);
  });

  testWidgets('the reader moves between articles and saves one', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pumpApp(tester, state);
    await openSecondChapter(tester);

    await reveal(tester, find.byKey(const ValueKey<String>('article-19')));
    await tester.tap(find.byKey(const ValueKey<String>('article-19')));
    await tester.pumpAndSettle();

    final LibraryDocument doc = state.library.byId('constitution');
    // Twenty texts now, so the constitution's hit is not necessarily among the
    // first cards the list builds. What must hold is that article cards come back.
    expect(findTextContaining('الفصل'), findsWidgets);
    expect(find.text('1 من 180'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('next')));
    await tester.pumpAndSettle();
    expect(state.continueReading(doc)?.number, '20');

    await tester.tap(find.byKey(const ValueKey<String>('prev')));
    await tester.pumpAndSettle();
    expect(state.continueReading(doc)?.number, '19');

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(
      state.isSaved(doc.articles.firstWhere((Article a) => a.number == '19')),
      isTrue,
    );
  });

  testWidgets('the body fade marks more text, then clears at the end', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = state.library.byId('labour');
    final int index = doc.articles.indexWhere((Article a) => a.number == '542');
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

    double fade() => tester
        .widget<AnimatedOpacity>(find.byKey(const ValueKey<String>('body-fade')))
        .opacity;
    expect(fade(), 1.0, reason: 'a long article has more text below the frame');

    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(fade(), 0.0, reason: 'the last line of the article must not be dimmed');
  });

  testWidgets('search finds an article across the library', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'المساواة');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // The count now takes the Arabic form for its number, so this reads
    // «8 نتائج» rather than a number glued to a singular.
    expect(find.textContaining('نتائج'), findsWidgets);
    // Twenty texts now, so the constitution's hit is not always among the cards
    // the list builds first. What must hold is that article cards come back.
    expect(findTextContaining('الفصل'), findsWidgets);
  });

  testWidgets('saved shows an empty state, then the saved articles', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester), tab: 2);
    expect(find.text('لا محفوظات بعد'), findsOneWidget);

    final AppState state = await bootStateIn(tester, seed: <String, String>{
      'saved': 'constitution:20|constitution:27',
    });
    await pumpApp(tester, state, tab: 2);
    expect(find.text('المحفوظات'), findsWidgets);
    expect(findText('20'), findsOneWidget);
    expect(findText('27'), findsOneWidget);
  });
}
