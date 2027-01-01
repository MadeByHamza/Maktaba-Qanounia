/// The app itself, drawn through its own entry point, so a screenshot is the
/// screen a reader gets rather than a widget placed in a test tree.
library;

import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/main.dart';
import 'package:dostor/models.dart';
import 'package:dostor/ui.dart';
import 'package:flutter/rendering.dart' show debugPaintBaselinesEnabled, debugPaintSizeEnabled;
import 'package:flutter_test/flutter_test.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dostor/screens/home_screen.dart';
import 'package:dostor/screens/settings_screen.dart';
import 'package:dostor/screens/lessons_screen.dart';
import 'package:dostor/theme.dart';

import '../helpers.dart';

void main() {
  final bool on = Platform.environment['PREVIEW'] == '1';
  late AppState state;

  setUpAll(() async {
    await loadAppFonts();
    state = await bootState();
  });

  testWidgets('الدروس في التطبيق', skip: !on, (WidgetTester tester) async {
    debugPaintBaselinesEnabled = false;
    debugPaintSizeEnabled = false;
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      if (state.showWelcome) state.dismissWelcome();
    });
    state.setAppearance(ReadingAppearance.light);

    Future<void> shot(String name) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 64));
      await expectLater(find.byType(DostorApp), matchesGoldenFile('goldens/$name.png'));
    }

    await tester.pumpWidget(DostorApp(state: state));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-home');

    // The name at the size it actually appears, and the small about line.
    final BuildContext homeCtx = tester.element(find.byType(HomeScreen));
    unawaited(Navigator.of(homeCtx).push(
      MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsScreen()),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    for (int i = 0; i < 3; i++) {
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -1400));
      await tester.pumpAndSettle(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-settings-name');
    Navigator.of(homeCtx).pop();
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    // The law badges: the six laws that used to show an empty dot now carry a
    // letter. Scrolled to them so the whole set is in one frame.
    await tester.scrollUntilVisible(
      find.text('الحقوق العينية').first,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 120));
    await shot('p-badges');

    // The lessons body as the الدروس tab will hold it: the app's own ground and
    // chrome, no page bar and no switch, because the tab bar owns those.
    final BuildContext ctx = tester.element(find.byType(HomeScreen));
    unawaited(Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => Scaffold(
          backgroundColor: Tokens.emerald,
          body: SafeArea(bottom: false, child: LessonsTabBody()),
        ),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-lessons-tab');

    await tester.tap(find.text('الأسدس الثاني').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-semester-s2');
    await tester.tap(find.byIcon(Icons.chevron_left).first);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    await tester.tap(find.text('الأسدس الأول').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-semester-s1');

    await tester.tap(find.text('المدخل لدراسة القانون').first);
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await shot('p-module');
  });
}
