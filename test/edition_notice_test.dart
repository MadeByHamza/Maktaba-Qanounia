import 'package:dostor/app_state.dart';
import 'package:dostor/edition_notice.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/theme.dart';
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

  Widget wrap(Widget home) {
    return AppScope(
      state: state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: home,
      ),
    );
  }

  test('only the text that is behind carries the notice, and it carries both dates', () {
    final String? notice = editionNoticeFor('obligations');
    expect(notice, isNotNull);
    expect(notice, contains('22 غشت 2024'));
    expect(notice, contains('16 يوليوز 2026'));
    for (final LibraryDocument doc in state.library.documents) {
      if (doc.id == 'obligations') continue;
      expect(editionNoticeFor(doc.id), isNull, reason: doc.id);
    }
  });

  testWidgets('the notice sits above the article of that text', (WidgetTester tester) async {
    usePhoneSize(tester);
    final LibraryDocument doc = state.library.byId('obligations');
    await tester.pumpWidget(wrap(ArticleScreen(doc: doc, index: 0)));
    await tester.pumpAndSettle();
    expect(find.text(kObligationsEditionNotice), findsOneWidget);
  });

  testWidgets('and no other text shows it', (WidgetTester tester) async {
    usePhoneSize(tester);
    for (final LibraryDocument doc in state.library.documents) {
      if (doc.id == 'obligations') continue;
      await tester.pumpWidget(wrap(ArticleScreen(doc: doc, index: 0)));
      await tester.pumpAndSettle();
      expect(find.text(kObligationsEditionNotice), findsNothing, reason: doc.id);
    }
  });

  testWidgets('the contents of that text carries it too', (WidgetTester tester) async {
    usePhoneSize(tester);
    final LibraryDocument doc = state.library.byId('obligations');
    await tester.pumpWidget(wrap(ChapterScreen(doc: doc, node: doc.contentsRoot)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(find.text(kObligationsEditionNotice), findsOneWidget);
  });
}
