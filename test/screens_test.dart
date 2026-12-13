/// Every screen has to clear the status bar, whatever the artboards show.
///
/// The Stage 2 export draws all four artboards 390 × 844 with content starting
/// at 24 to 40px and no status bar at all, so the design cannot be the guard
/// for this: four of the app's screens were drawing under the system bar before
/// a device showed it. These tests hold the inset on every screen, and hold the
/// bundled Amiri face that the design needs and the app must ship offline.
library;

import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/home_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/screens/saved_screen.dart';
import 'package:dostor/screens/search_screen.dart';
import 'package:dostor/shell_scope.dart';
import 'package:dostor/theme.dart';
import 'package:dostor/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

const double _inset = 24;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;
  setUpAll(() async {
    await loadAppFonts();
    state = await bootState();
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          padding: EdgeInsets.only(top: _inset),
          size: Size(390, 844),
        ),
        child: AppScope(
          state: state,
          child: ShellScope(
            selectTab: (int _) {},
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
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
  }

  final Map<String, Widget Function()> screens = <String, Widget Function()>{
    'home': () => const HomeScreen(),
    'chapter': () => ChapterScreen(
          doc: state.library.byId('constitution'),
          node: state.library.byId('constitution').topChapters.first,
        ),
    'article': () => ArticleScreen(
          doc: state.library.byId('criminal'),
          index: state.library.byId('criminal').articles.indexWhere((Article a) => a.number == '18'),
        ),
    'search': () => const SearchScreen(),
    'saved': () => const SavedScreen(),
    'provenance': () => ProvenanceScreen(documents: state.library.documents),
  };

  for (final MapEntry<String, Widget Function()> screen in screens.entries) {
    testWidgets('${screen.key} clears the status bar', (WidgetTester tester) async {
      usePhoneSize(tester);
      await pumpScreen(tester, screen.value());
      expect(find.byType(SafeArea), findsWidgets,
          reason: '${screen.key} must sit inside a SafeArea');
      // Every screen either opens with the shared page bar or, on the two
      // screens whose header is drawn inline, with its scrolling body.
      final Finder bar = find.byType(PageBar);
      final Finder anchor =
          bar.evaluate().isNotEmpty ? bar.first : find.byType(Scrollable).first;
      final double top = tester.getTopLeft(anchor).dy;
      expect(top, greaterThanOrEqualTo(_inset),
          reason: '${screen.key} starts at $top, under the $_inset status bar');
    });
  }

  test('Amiri ships with the app, because the design needs it and the app is offline', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('family: Amiri'), isTrue,
        reason: 'the Amiri family must be declared');
    for (final String file in <String>['Amiri-Regular.ttf', 'Amiri-Bold.ttf']) {
      final File f = File('assets/fonts/$file');
      expect(f.existsSync(), isTrue, reason: '$file must be bundled');
      expect(f.lengthSync(), greaterThan(100000), reason: '$file looks truncated');
    }
    // The licence has to travel with the font.
    expect(File('assets/fonts/Amiri-OFL.txt').existsSync(), isTrue);
  });

  test('the design reference is in the repo and not in the bundle', () {
    expect(File('docs/design-reference.md').existsSync(), isTrue);
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('docs/'), isFalse,
        reason: 'the design reference must not ship inside the app');
  });
}
