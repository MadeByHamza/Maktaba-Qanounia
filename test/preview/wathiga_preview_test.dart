/// The preview harness for الوثيقة: every implemented screen, in each of the
/// three appearances, drawn at 360×780 with a 3× device pixel ratio.
///
/// It is a golden test so the pixels come from the real widgets, and it is
/// skipped unless PREVIEW=1, so the ordinary suite never depends on it:
///
///   PREVIEW=1 flutter test --update-goldens test/preview/wathiga_preview_test.dart
///
/// The status bar and the bar at the foot are part of the frame, not of a
/// screen: the app itself gets both from the platform.
library;

import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/store.dart';
import 'package:dostor/wathiga/article_screen.dart';
import 'package:dostor/wathiga/home_screen.dart';
import 'package:dostor/wathiga/library_screen.dart';
import 'package:dostor/wathiga/search_screen.dart';
import 'package:dostor/wathiga/settings_screen.dart';
import 'package:dostor/wathiga/tokens.dart';
import 'package:dostor/wathiga/widgets.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadFonts() async {
  final FontLoader k = FontLoader('PlexSans')
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf'));
  await k.load();
  final FontLoader a = FontLoader('Amiri')..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  await a.load();
}

/// The status bar the platform would draw, so the frame is the frame the
/// approved render was drawn in.
class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.t});
  final WTokens t;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 24,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: <Widget>[
          Text('9:41', style: wui(9, color: t.muted, height: 1.2, letterSpacing: 0.3)),
          const Spacer(),
          Row(
            children: <Widget>[
              for (int i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(color: t.muted.withValues(alpha: 0.6), shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget frame(WTokens t, Widget child, {bool nav = true, int active = 0}) => SizedBox(
  width: 360,
  height: 780,
  child: Material(
    color: t.ground,
    child: Column(
      children: <Widget>[
        _StatusBar(t: t),
        Expanded(child: child),
        if (nav) WNavBar(t: t, active: active, onSelect: (int _) {}),
      ],
    ),
  ),
);

void main() {
  final bool on = Platform.environment['PREVIEW'] == '1';

  for (final ReadingAppearance look in ReadingAppearance.values) {
    testWidgets('الوثيقة ${look.name}', skip: !on, (WidgetTester tester) async {
      await loadFonts();
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final AppState state = AppState(MemoryStore());
      // rootBundle reads real assets: inside a widget test they only complete
      // on the real event loop, so the load runs outside the fake async zone.
      await tester.runAsync(state.load);
      state.setAppearance(look);

      Future<void> shot(String name, Widget screen) async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Directionality(textDirection: TextDirection.rtl, child: screen),
          ),
        );
        await tester.pump(const Duration(milliseconds: 60));
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
      }

      final WTokens t = WTokens.of(look);
      final LibraryDocument doc = state.library.byId('constitution');
      final Article article = doc.articles.first;

      await shot('w-home-${look.name}', frame(t, WHomeScreen(state: state)));
      await shot('w-library-${look.name}', frame(t, WLibraryScreen(state: state)));
      await shot('w-search-${look.name}', frame(t, WSearchScreen(state: state, initialQuery: 'التحفيظ'), active: 1));
      await shot('w-article-${look.name}', frame(t, WArticleScreen(state: state, doc: doc, article: article), nav: false));
      await shot('w-settings-${look.name}', frame(t, WSettingsScreen(state: state), active: 3));
    });
  }
}
