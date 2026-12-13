/// Guards the three defects Hamza found on his phone on 2026-12-12.
///
/// 1. the header was drawn under the status bar;
/// 2. a numbered clause printed `1 الحبس` instead of `1 - الحبس`;
/// 3. article 18 of the criminal code ended on a colon because its list was
///    lost on the page break. The list is back, and these tests keep it there.
library;

import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/theme.dart';
import 'package:dostor/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;
  setUpAll(() async {
    await loadAppFonts();
    state = await bootState();
  });

  test('criminal article 18 carries the two penalties the PDF prints', () async {
    final LibraryDocument doc = state.library.byId('criminal');
    final Article a = doc.articles.firstWhere((Article a) => a.number == '18');
    expect(a.text.contains('الاعتقال لمدة تقل عن شهر'), isTrue,
        reason: 'the first ضبطية penalty belongs to article 18');
    expect(a.text.contains('الغرامة من 30 درهم إلى 1200 درهم'), isTrue,
        reason: 'the second ضبطية penalty belongs to article 18');
    // And it no longer hangs on a colon.
    expect(a.text.trimRight().endsWith(':'), isFalse);
  });

  test('the repealed articles say what repealed them', () async {
    final LibraryDocument doc = state.library.byId('criminal');
    for (final String n in <String>['19', '20', '21', '22', '23']) {
      final Article a = doc.articles.firstWhere((Article a) => a.number == n);
      expect(a.repealed, isTrue, reason: '$n is repealed in the consolidated text');
      // The extract prints the repeal itself for this run ("الفصول 19 – 23
      // نسخت."); the law that repealed them is named in the note of a later
      // article, so the reader is told the article is gone but not yet by
      // which law. Asserted below on an article whose note does name it.
      expect((a.amendmentNote ?? '').contains('نسخ'), isTrue,
          reason: '$n should say it was repealed');
    }
  });

  test('a repealed article names the law where the source names it', () async {
    final LibraryDocument doc = state.library.byId('criminal');
    for (final String n in <String>['289', '496']) {
      final Article a = doc.articles.firstWhere((Article a) => a.number == n);
      expect(a.repealed, isTrue, reason: '$n is repealed in the consolidated text');
      expect(RegExp(r'[0-9]+\.[0-9]+').hasMatch(a.amendmentNote ?? ''), isTrue,
          reason: '$n should name the law number that repealed it');
    }
  });

  testWidgets('the header clears the status bar', (WidgetTester tester) async {
    usePhoneSize(tester);
    // A status bar of 24 logical pixels, like a device with a cutout.
    const double inset = 24;
    final LibraryDocument doc = state.library.byId('criminal');
    final int index = doc.articles.indexWhere((Article a) => a.number == '18');
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: inset), size: Size(390, 844)),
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

    final double top = tester.getTopLeft(find.byType(PageBar)).dy;
    expect(top, greaterThanOrEqualTo(inset),
        reason: 'the header must start below the status bar, starts at $top');
  });

  testWidgets('the provenance screen also clears the status bar', (WidgetTester tester) async {
    usePhoneSize(tester);
    const double inset = 24;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: inset), size: Size(390, 844)),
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
    await tester.pumpAndSettle();
    final double top = tester.getTopLeft(find.byType(PageBar)).dy;
    expect(top, greaterThanOrEqualTo(inset),
        reason: 'the title must start below the status bar, starts at $top');
  });

  testWidgets('article 18 renders its list with separators', (WidgetTester tester) async {
    usePhoneSize(tester);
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
    // The renderer wraps digit runs in bidi isolates, so strip them before
    // comparing: what a reader sees is the clause, not the control characters.
    String visible(String s) => s.replaceAll(RegExp(r'[\u2066-\u2069]'), '');
    for (final String clause in <String>['1 - الاعتقال لمدة تقل عن شهر؛', '2 - الغرامة من 30 درهم إلى 1200 درهم.']) {
      expect(
        find.byWidgetPredicate((Widget w) => w is Text && visible(w.data ?? '').contains(clause)),
        findsWidgets,
        reason: 'the rendered clause should read "$clause"',
      );
    }
  });
}
