import 'package:dostor/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// The system back button, walked screen by screen. Each tab has its own
/// navigator, so the platform's own pop would leave the app from an article;
/// these tests hold the app to closing what is open first.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('at the library the first back press asks, it does not leave', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pumpApp(tester, state);
    expect(find.byKey(const ValueKey<String>('book-constitution')), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('هل تريد الخروج من المكتبة؟'), findsOneWidget,
        reason: 'the library root asks before closing the app');
    expect(find.text('خروج'), findsOneWidget);
    expect(find.text('إلغاء'), findsOneWidget);

    // Cancel is the safe way out of the question: the app stays where it was.
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('هل تريد الخروج من المكتبة؟'), findsNothing);
    expect(find.byKey(const ValueKey<String>('book-constitution')), findsOneWidget,
        reason: 'cancelling leaves the library on screen');
  });

  testWidgets('back from a law returns to the library', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('book-constitution')), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('book-constitution')), findsOneWidget,
        reason: 'back from a law lands on the library');
  });

  testWidgets('back from an article returns to its law', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    await pumpApp(tester, state);
    await tester.tap(find.byKey(const ValueKey<String>('book-constitution')));
    await tester.pumpAndSettle();
    final Finder chapter = find.textContaining('الحريات والحقوق الأساسية');
    await tester.ensureVisible(chapter.first);
    await tester.tap(chapter.first);
    await tester.pumpAndSettle();
    final Finder article = find.byKey(const ValueKey<String>('article-19'));
    expect(article, findsOneWidget, reason: 'the chapter lists its first article');
    await tester.ensureVisible(article);
    await tester.tap(article);
    await tester.pumpAndSettle();
    expect(find.textContaining('الفصل 19'), findsWidgets, reason: 'the article is open');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('article-19')), findsOneWidget,
        reason: 'back from an article lands on its law, not the library');
  });
}
