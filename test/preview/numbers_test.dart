/// Hyphenated article numbers must not be reordered by the paragraph's bidi.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dostor/arabic.dart';

Future<void> load(String family, String path) async {
  final bytes = await File(path).readAsBytes();
  final loader = FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

void main() {
  test('every hyphenated or slashed number is one left-to-right run', () {
    const List<String> tokens = <String>['618-9', '618-19', '218-4-1', '12/3', '85 مكرر', '270'];
    // Three numbers the page prints as words, not as a hyphen: they must stay
    // in the order the page prints them.
    for (final MapEntry<String, String> e in <String, String>{
      '303-1': '303 المكرر',
      '607-1': '607 المكرر',
      '607-2': '607 المكرر مرتين',
    }.entries) {
      expect(displayNumber(e.key).replaceAll('\u2066', '').replaceAll('\u2069', ''), e.value);
    }
    for (final String t in tokens) {
      final String painted = displayNumber(t);
      if (t.contains('-') || t.contains('/')) {
        expect(painted.startsWith('\u2066') && painted.endsWith('\u2069'), isTrue,
            reason: '«$t» must be isolated, painted «$painted»');
      }
      // The digits keep their order inside whatever is painted.
      final String core = painted.replaceAll('\u2066', '').replaceAll('\u2069', '');
      expect(core, startsWith(t.split(RegExp('[-/]')).first),
          reason: '«$t» painted «$painted»');
    }
  });

  testWidgets('numbers golden', (WidgetTester tester) async {
    await tester.runAsync(() async {
      await load('PlexSans', '/workspace/readme/assets/fonts/IBMPlexSansArabic-Regular.ttf');
    });
    // Built the way the screens build them: the number goes through
    // displayNumber, never pasted in raw.
    final List<String> labels = <String>[
      for (final List<String> row in <List<String>>[
        <String>['المسطرة المدنية', 'المادة', '270'],
        <String>['الالتزامات والعقود', 'الفصل', '618-9'],
        <String>['الالتزامات والعقود', 'الفصل', '618-19'],
        <String>['القانون الجنائي', 'الفصل', '218-4-1'],
        <String>['التحفيظ العقاري', 'الفصل', '110-24'],
      ])
        '${row[0]} · ${row[1]} ${displayNumber(row[2])}',
    ];
    await tester.pumpWidget(MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: const Color(0xFFE9EDF2),
          child: RepaintBoundary(
            key: const ValueKey<String>('shot'),
            child: Container(
              width: 360,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final String s in labels)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(s,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                              fontFamily: 'PlexSans', fontSize: 10.5, color: Color(0xFF5C6B80))),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await expectLater(find.byKey(const ValueKey<String>('shot')), matchesGoldenFile('goldens/numbers.png'));
  });
}
