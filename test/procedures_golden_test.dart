import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders the procedures screens from the real widget tree at phone size
/// (390x844 @2x) and writes them to test/goldens/. Run with:
///   flutter test test/procedures_golden_test.dart --update-goldens
///
/// The navigation it records is the one he settled: المكتبة carries the three
/// sections side by side, and البحث carries the same three as a dropdown under
/// the search field.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  /// The procedures file is read from the bundle when the section opens. Inside
  /// a widget test that future only completes in real async, so the section
  /// stays on the loading spinner until runAsync gives it the time.
  /// pumpAndSettle cannot be used there: the spinner animates forever.
  Future<void> settleProcedures(WidgetTester tester) async {
    for (int i = 0; i < 40; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 20));
      if (find
          .byKey(const ValueKey<String>('procedure-acte-naissance'))
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    debugDisableShadows = false;
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    debugDisableShadows = true;
  }

  testWidgets('procedures frames', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));

    // المكتبة, النصوص: the three sections side by side under the search field.
    await shoot(tester, '20_library_texts');

    // The same screen after choosing المساطر: the list opens in place.
    await tester.tap(find.byKey(const ValueKey<String>('library-tab-1')));
    await settleProcedures(tester);
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await shoot(tester, '21_library_procedures');

    // البحث: the same three, as the dropdown under the field.
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await shoot(tester, '22_search_dropdown');

    // Back to المكتبة, into one procedure: the birth certificate, which has no
    // numbered steps.
    await tester.tap(find.byKey(const ValueKey<String>('nav-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('procedure-acte-naissance')));
    await tester.pumpAndSettle();
    await shoot(tester, '23_procedure_top');

    // The same screen further down: the fee, the legal texts and the sources.
    await tester.drag(find.byType(ListView).last, const Offset(0, -520));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await shoot(tester, '24_procedure_bottom');

    // Back to the list and into السجل العدلي, the one procedure with numbered
    // steps.
    await tester.tap(find.byKey(const ValueKey<String>('procedure-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('procedure-casier')));
    await tester.pumpAndSettle();
    await shoot(tester, '25_procedure_steps');
  });
}
