import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('home lists the four texts', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    expect(find.text('المكتبة'), findsWidgets);
    expect(find.text('الدستور'), findsWidgets);
    expect(find.text('مجموعة القانون الجنائي'), findsOneWidget);
    expect(find.text('مدونة الشغل'), findsOneWidget);
    expect(find.text('مدونة الأسرة'), findsOneWidget);
  });

  testWidgets('choosing a document switches the table of contents', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    expect(find.text('فهرس الدستور'), findsOneWidget);
    await tester.tap(find.text('مدونة الشغل'));
    await tester.pumpAndSettle();
    expect(find.text('فهرس مدونة الشغل'), findsOneWidget);
  });

  testWidgets('a chapter opens with its articles', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('toc-الباب الثاني: الحريات والحقوق الأساسية')));
    await tester.pumpAndSettle();
    expect(find.text('الحريات والحقوق الأساسية'), findsOneWidget);
    expect(find.text('الباب الثاني'), findsWidgets);
    expect(find.text('22 فصلاً'), findsOneWidget);
  });

  testWidgets('the reader moves between articles and saves one', (WidgetTester tester) async {
    usePhoneSize(tester);
    final state = await bootStateIn(tester);
    await pumpApp(tester, state);

    final LibraryDocument doc = state.library.byId('constitution');
    state.setCurrentDoc('constitution');
    await tester.pump();

    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('toc-الباب الثاني: الحريات والحقوق الأساسية')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('article-19')));
    await tester.pumpAndSettle();

    expect(find.text('19'), findsWidgets);
    expect(find.text('1 / 180'), findsNothing);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(state.continueReading(doc)?.number, '20');

    await tester.tap(find.text('السابق'));
    await tester.pumpAndSettle();
    expect(state.continueReading(doc)?.number, '19');

    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pumpAndSettle();
    expect(state.isSaved(doc.articles.firstWhere((Article a) => a.number == '19')), isTrue);
  });

  testWidgets('search finds an article across the library', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'المساواة');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('نتائج البحث'), findsOneWidget);
    expect(find.textContaining('19'), findsWidgets);
  });

  testWidgets('saved shows an empty state, then the saved article', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester), tab: 2);
    expect(find.text('لا توجد فصول محفوظة بعد'), findsOneWidget);

    final state = await bootStateIn(tester, seed: <String, String>{
      'saved': 'constitution:20|constitution:27',
    });
    await pumpApp(tester, state, tab: 2);
    expect(find.text('الفصول المحفوظة'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(find.text('27'), findsOneWidget);
  });
}
