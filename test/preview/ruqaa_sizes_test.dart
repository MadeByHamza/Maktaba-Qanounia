import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dostor/theme.dart';

import '../helpers.dart';

/// The app name in Aref Ruqaa at the sizes it is actually used, on the app's
/// own ground, at phone density. One strip, so small sizes can be judged
/// honestly next to the app-bar size.
void main() {
  final bool on = Platform.environment['PREVIEW'] == '1';

  testWidgets('اسم التطبيق بأحجامه الحقيقية', skip: !on, (WidgetTester tester) async {
    await loadAppFonts();
    tester.view.physicalSize = const Size(1080, 900);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    Widget row(String label, double size, Color ink) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(label, style: TextStyle(fontSize: 11, color: Tokens.idleOnDark)),
              Text('المكتبة القانونية', style: ruqaa(size, color: ink, height: 1.5)),
            ],
          ),
        );

    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Tokens.emerald,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  row('app bar · 31', 31, Tokens.ivory),
                  row('website header · 23', 23, Tokens.ivory),
                  row('about line · 15', 15, Tokens.ivory),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/p-ruqaa-sizes.png'));
  });
}
