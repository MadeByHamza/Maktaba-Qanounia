import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders the three appearances on the screens the UI pass touches, at the
/// phone size the mock-ups were drawn at, so the three looks can be compared
/// side by side. Run with:
///   flutter test test/appearance_test.dart --update-goldens
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  Future<void> shoot(WidgetTester tester, String name) async {
    debugDisableShadows = false;
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/appearance/$name.png'),
    );
    debugDisableShadows = true;
  }

  for (final ReadingAppearance appearance in ReadingAppearance.values) {
    testWidgets('home, article, search and settings in ${appearance.name}',
        (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(
        tester,
        seed: <String, String>{'appearance': appearance.name},
      );
      expect(state.appearance, appearance);

      // home
      await pumpApp(tester, state);
      await tester.pumpAndSettle();
      await shoot(tester, '${appearance.name}-home');

      // article, opened from the current text
      final LibraryDocument doc = state.currentDoc;
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            home: ArticleScreen(doc: doc, index: 1),
            debugShowCheckedModeBanner: false,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      await shoot(tester, '${appearance.name}-article');

      // search
      await pumpApp(tester, state, tab: 1);
      await tester.pumpAndSettle();
      await shoot(tester, '${appearance.name}-search');

      // settings
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            home: const SettingsScreen(),
            debugShowCheckedModeBanner: false,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      await shoot(tester, '${appearance.name}-settings');
    });
  }
}
