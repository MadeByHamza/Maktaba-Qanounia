/// The words the ministry's page prints broken: how the extract's marks are
/// read, how they reach the page, and what the tap says in each of the three
/// states the Bulletin can be in.
library;

import 'package:dostor/app_state.dart';
import 'package:dostor/arabic.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/reading_sheet.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> pumpArticle(WidgetTester tester, LibraryDocument doc) async {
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
          home: ArticleScreen(doc: doc, index: 0),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
  }

  test('the mark is read from the extract', () {
    final LibraryDocument doc = docWithPrintForm();
    final Article a = doc.articles.first;
    expect(a.printForms.length, 1);
    final PrintForm f = a.printForms.first;
    expect(f.printed, 'فعال');
    expect(f.corrected, 'فعلا');
    expect(f.page, 70);
    expect(a.text.substring(f.start, f.end), 'فعلا');
  });

  test('a mark that does not point at the corrected word is dropped', () {
    final LibraryDocument doc = Library.parseDocument(<String, dynamic>{
      'document': <String, dynamic>{'id': 'x', 'title': 'نص'},
      'articles': <Map<String, dynamic>>[
        <String, dynamic>{
          'number': '1',
          'text': 'نص قصير هنا.',
          'chapter_path': <String>[],
          'print_forms': <Map<String, dynamic>>[
            <String, dynamic>{'start': 0, 'length': 3, 'printed': 'ا', 'corrected': 'خطأ'},
          ],
        },
      ],
      'chapters': <dynamic>[],
    });
    expect(doc.articles.first.printForms, isEmpty);
  });

  test('an article without the array is the normal case', () {
    final LibraryDocument doc = docWithPreamble();
    expect(doc.articles.first.printForms, isEmpty);
  });

  test('the paragraph pieces keep the offsets the marks point at', () {
    const String text = 'مقدمة: - 1 أولاً. - 2 ثانياً فعلا.';
    final List<ParagraphPiece> pieces = paragraphPieces(text);
    expect(pieces.length, 3);
    for (final ParagraphPiece p in pieces) {
      expect(text.substring(p.start, p.end).trim(), text.substring(p.start, p.end));
    }
    final int at = text.indexOf('فعلا');
    final ParagraphPiece last = pieces.last;
    expect(at >= last.bodyStart && at + 4 <= last.end, isTrue);
  });

  testWidgets('a tap on the word opens the note without moving the text', (
    WidgetTester tester,
  ) async {
    usePhoneSize(tester);
    await pumpArticle(tester, docWithPrintForm());
    final Finder note = find.byKey(const ValueKey<String>('print-form-note'));
    expect(note, findsNothing);
    final double before = tester.getTopLeft(find.byType(Text).first).dy;
    await tester.tapOnText(find.textRange.ofSubstring('فعلا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(note, findsOneWidget);
    expect(find.text('فعال'), findsOneWidget);
    expect(find.text('لم تُقابل بعد بالجريدة الرسمية'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(Text).first).dy, before,
        reason: 'the note must not shift the page');
    // Tapping away closes it.
    await tester.tapAt(const Offset(195, 820));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(note, findsNothing);
  });

  testWidgets('the confirmed state names the Bulletin', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpArticle(
      tester,
      docWithPrintForm(
        bulletin: 'confirmed',
        bulletinRef: 'عدد 7328 بتاريخ 17 صفر 1446 (22 أغسطس 2024)',
      ),
    );
    await tester.tapOnText(find.textRange.ofSubstring('فعلا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(find.textContaining('عدد 7328'), findsOneWidget);
    expect(find.text('لم تُقابل بعد بالجريدة الرسمية'), findsNothing);
  });

  testWidgets('the unconfirmed state says the Bulletin did not settle it', (
    WidgetTester tester,
  ) async {
    usePhoneSize(tester);
    await pumpArticle(tester, docWithPrintForm(bulletin: 'unconfirmed'));
    await tester.tapOnText(find.textRange.ofSubstring('فعلا'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(find.text('قوبلت في الجريدة الرسمية ولم تُحسم'), findsOneWidget);
    expect(find.text('لم تُقابل بعد بالجريدة الرسمية'), findsNothing);
  });

  testWidgets('the reading sheet carries the not-official note', (
    WidgetTester tester,
  ) async {
    usePhoneSize(tester);
    await pumpArticle(tester, docWithPrintForm());
    await tester.tap(find.text('أ'));
    await tester.pumpAndSettle();
    expect(find.text(kNotOfficialNote), findsOneWidget);
  });
}
