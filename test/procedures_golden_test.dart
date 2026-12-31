import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders the procedures screens from the real widget tree at phone size
/// (390x844 @2x) and writes them to test/goldens/. Run with:
///   flutter test test/procedures_golden_test.dart --update-goldens
///
/// The navigation it records is the one he asked for: المكتبة is a plain list
/// with no switcher, and المساطر is entered from البحث, through the pill that
/// sits under the search field.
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

  /// Opens البحث, which is where the section switcher lives, and chooses
  /// المساطر from the pill under the field.
  Future<void> openProcedures(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('section-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('section-tab-1')));
    await settleProcedures(tester);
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

    // المكتبة: the plain list of texts, no switcher anywhere on it.
    await shoot(tester, '20_library_plain');

    // البحث: the field, and the switcher pill under it, on النصوص.
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    await shoot(tester, '21_search_switcher');

    // The same screen after choosing المساطر: the list under the field.
    await tester.tap(find.byKey(const ValueKey<String>('section-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('section-tab-1')));
    await settleProcedures(tester);
    await shoot(tester, '22_search_procedures');

    // One procedure: the birth certificate, which has no numbered steps.
    await tester.tap(find.byKey(const ValueKey<String>('procedure-acte-naissance')));
    await tester.pumpAndSettle();
    await shoot(tester, '23_procedure_top');

    // The same screen further down: the fee, the legal texts and the sources.
    await tester.drag(find.byType(ListView).last, const Offset(0, -520));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await shoot(tester, '24_procedure_bottom');

    // Back to the list and into السجل العدلي, the one procedure with numbered
    // steps. It is the same loaded list, so no second app is needed.
    await tester.tap(find.byKey(const ValueKey<String>('procedure-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('procedure-casier')));
    await tester.pumpAndSettle();
    await shoot(tester, '25_procedure_steps');
  });
}
