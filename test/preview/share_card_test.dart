import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:dostor/app_state.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/reading_sheet.dart';
import 'package:dostor/main.dart';
import 'package:dostor/lesson_text.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/screens/lesson_reader_screen.dart';
import 'package:dostor/screens/home_screen.dart';
import 'package:dostor/screens/share_card.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Renders the share picture with the app's own card widget and writes it out,
/// so the image can be looked at before it ships.
void main() {
  late AppState state;

  setUpAll(() async {
    await loadAppFonts();
    state = await bootState();
  });

  testWidgets('صورة المشاركة', (WidgetTester tester) async {
    final LibraryDocument doc = state.library.documents.first;
    final Article article = doc.articles.first;

    final GlobalKey key = GlobalKey();
    await tester.pumpWidget(
      // Deliberately left-to-right outside the card: the card must impose its
      // own direction, because in the app it is captured off-screen.
      Directionality(
        textDirection: TextDirection.ltr,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: RepaintBoundary(
                key: key,
                child: ArticleShareCard(
                  doc: doc,
                  article: article,
                  palette: ReadingPalette.of(ReadingAppearance.light),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    final RenderRepaintBoundary render =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await render.toImage(pixelRatio: 3);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    expect(data, isNotNull);
    File('/downloads/flutter/share-card.png')
        .writeAsBytesSync(data!.buffer.asUint8List());
  });

  testWidgets('درس مقروء في التطبيق', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    late LessonText lesson;
    await tester.runAsync(() async {
      lesson = await LessonText.load('nazariya-dusturiya-lecture-2');
    });

    await tester.runAsync(() async {
      if (state.showWelcome) state.dismissWelcome();
    });
    state.setAppearance(ReadingAppearance.light);
    await tester.pumpWidget(DostorApp(state: state));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    final BuildContext ctx = tester.element(find.byType(HomeScreen));
    unawaited(Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => LessonReaderScreen(lesson: lesson),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(DostorApp),
      matchesGoldenFile('goldens/l-lesson-top.png'),
    );

    await tester.drag(find.byType(Scrollable).last, const Offset(0, -1400));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(DostorApp),
      matchesGoldenFile('goldens/l-lesson-body.png'),
    );
  });

  testWidgets('القارئ مع الصورة خلفه', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      if (state.showWelcome) state.dismissWelcome();
    });
    state.setAppearance(ReadingAppearance.light);

    await tester.pumpWidget(DostorApp(state: state));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));

    final LibraryDocument doc = state.library.documents.first;
    final BuildContext ctx = tester.element(find.byType(HomeScreen));
    unawaited(Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ArticleScreen(doc: doc, index: 0),
      ),
    ));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    await expectLater(
      find.byType(DostorApp),
      matchesGoldenFile('goldens/p-article.png'),
    );
  });
}
