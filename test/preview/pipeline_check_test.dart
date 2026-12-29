import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle, FontLoader;
import 'package:flutter_test/flutter_test.dart';

Future<void> loadFonts() async {
  for (final MapEntry<String, String> f in <String, String>{
    'Kufi': 'assets/fonts/NotoKufiArabic.ttf',
    'Amiri': 'assets/fonts/Amiri-Regular.ttf',
  }.entries) {
    final FontLoader l = FontLoader(f.key)..addFont(rootBundle.load(f.value));
    await l.load();
  }
}

void main() {
  final bool on = Platform.environment['PREVIEW'] == '1';
  testWidgets('pipeline', skip: !on, (WidgetTester tester) async {
    await loadFonts();
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: Color(0xFFE9EDF2),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
            Text('المكتبة القانونية', style: TextStyle(fontFamily: 'Kufi', fontSize: 19, fontWeight: FontWeight.w700, color: Color(0xFF0F1E32))),
            Text('20 نصاً · 7129 مادة', style: TextStyle(fontFamily: 'Kufi', fontSize: 10.5, color: Color(0xFF5C6B80))),
            Text('نظام الحكم بالمغرب نظام ملكية دستورية، ديمقراطية برلمانية واجتماعية.', style: TextStyle(fontFamily: 'Amiri', fontSize: 19.5, height: 1.88, color: Color(0xFF0F1E32))),
          ]),
        ),
      ),
    ));
    await expectLater(find.byType(ColoredBox), matchesGoldenFile('goldens/pipeline.png'));
  });
}
