import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/preamble_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// The constitution's preamble: read from the extract, reachable from the table
/// of contents, and never treated as a numbered article.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> pump(WidgetTester tester, AppState state, Widget screen) async {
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
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
  }

  test('the heading is the word the ministry PDF prints', () {
    expect(PreambleScreen.heading, 'تصدير');
  });

  test('the preamble is read from the extract', () {
    final LibraryDocument doc = docWithPreamble();
    expect(doc.hasPreamble, isTrue);
    expect(doc.preamble.length, 5);
    expect(doc.preamble.first.startsWith('إن المملكة المغربية'), isTrue);
  });

  test('objects are read as well as plain strings', () {
    final LibraryDocument doc = docWithPreamble(paragraphs: const <String>[]);
    expect(doc.hasPreamble, isFalse);
    final LibraryDocument fromObjects = Library.parseDocument(<String, dynamic>{
      'document': <String, dynamic>{'id': 'x', 'title': 'نص'},
      'preamble': <Map<String, dynamic>>[
        <String, dynamic>{'text': 'أ'},
        <String, dynamic>{'paragraph': 'ب'},
      ],
      'articles': <dynamic>[],
      'chapters': <dynamic>[],
    });
    expect(fromObjects.preamble, <String>['أ', 'ب']);
  });

  test('the extract carries the heading, and the app reads it', () {
    final LibraryDocument doc = docWithPreamble();
    expect(doc.preambleTitle, 'تصدير');
    expect(doc.preambleHeading, 'تصدير');
    final LibraryDocument other = docWithPreamble(title: 'تمهيد');
    expect(other.preambleHeading, 'تمهيد');
  });

  test('a file with no title falls back to the printed word', () {
    final LibraryDocument doc = Library.parseDocument(<String, dynamic>{
      'document': <String, dynamic>{'id': 'x', 'title': 'نص'},
      'preamble': <String, dynamic>{
        'paragraphs': <String>['أ'],
      },
      'articles': <dynamic>[],
      'chapters': <dynamic>[],
    });
    expect(doc.preambleTitle, '');
    expect(doc.preambleHeading, 'تصدير');
    expect(doc.preamble, <String>['أ']);
  });

  test('a plain list of paragraphs still loads', () {
    final LibraryDocument doc = Library.parseDocument(<String, dynamic>{
      'document': <String, dynamic>{'id': 'x', 'title': 'نص'},
      'preamble': <String>['أ', 'ب'],
      'articles': <dynamic>[],
      'chapters': <dynamic>[],
    });
    expect(doc.preamble, <String>['أ', 'ب']);
    expect(doc.preambleHeading, 'تصدير');
  });

  testWidgets('the page sets the heading the file carries', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pump(tester, state, PreambleScreen(doc: docWithPreamble(title: 'تمهيد')));
    expect(find.text('تمهيد'), findsWidgets);
    expect(find.text('تصدير'), findsNothing);
  });

  testWidgets('the table of contents opens with the preamble', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = docWithPreamble();
    await pump(tester, state, ChapterScreen(doc: doc, node: doc.contentsRoot));

    expect(find.byKey(const ValueKey<String>('preamble-row')), findsOneWidget);
    expect(find.text('قبل الفصل 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('preamble-row')));
    await tester.pumpAndSettle();
    expect(find.byType(PreambleScreen), findsOneWidget);
  });

  testWidgets('a chapter inside the text has no preamble row', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = docWithPreamble();
    await pump(tester, state, ChapterScreen(doc: doc, node: doc.topChapters.first));
    expect(find.byKey(const ValueKey<String>('preamble-row')), findsNothing);
  });

  testWidgets('the preamble page sets the printed heading and the paragraphs', (
    WidgetTester tester,
  ) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pump(tester, state, PreambleScreen(doc: docWithPreamble()));

    expect(find.text('تصدير'), findsWidgets);
    expect(find.textContaining('وفاء لاختيارها'), findsOneWidget);
    expect(find.textContaining('جزءا لا يتجزأ'), findsOneWidget);
    // Not an article: no counter and no step chain.
    expect(find.textContaining(RegExp(r'\d+ من \d+')), findsNothing);
    expect(find.byKey(const ValueKey<String>('prev')), findsNothing);
    expect(find.byKey(const ValueKey<String>('next')), findsNothing);
  });

  testWidgets('a leading heading line is not printed twice', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pump(
      tester,
      state,
      PreambleScreen(doc: docWithPreamble(paragraphs: const <String>['تصدير', 'إن المملكة المغربية دولة.'])),
    );
    // The heading and the page bar's subtitle: the paragraph that repeated the
    // heading was dropped, so it is not printed a third time.
    expect(find.text('تصدير'), findsNWidgets(2));
  });

  testWidgets('the foot button opens الفصل 1', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pump(tester, state, PreambleScreen(doc: docWithPreamble()));

    await tester.tap(find.byKey(const ValueKey<String>('preamble-first-article')));
    await tester.pumpAndSettle();
    expect(find.byType(ArticleScreen), findsOneWidget);
    expect(find.textContaining('الفصل 1'), findsWidgets);
  });

  testWidgets('reading the preamble does not move تابع القراءة', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    final LibraryDocument doc = docWithPreamble();
    await pump(tester, state, PreambleScreen(doc: doc));
    expect(state.continueReading(doc), isNull);
  });
}
