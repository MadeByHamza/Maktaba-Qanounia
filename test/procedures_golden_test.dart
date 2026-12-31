import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Renders the procedures section from the real widget tree at phone size
/// (390x844 @2x) and writes it to test/goldens/. Run with:
///   flutter test test/procedures_golden_test.dart --update-goldens
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  /// The procedures file is read from the bundle when the tab opens. Inside a
  /// widget test that future only completes in real async, so the list stays on
  /// the loading spinner until runAsync gives it the time. pumpAndSettle cannot
  /// be used there: the spinner animates forever and the call times out.
  Future<void> settleProcedures(WidgetTester tester) async {
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
  }

  /// Opens the section picker and chooses المساطر.
  Future<void> openProcedures(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey<String>('library-section')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('library-tab-1')));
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

    // The library screen with the procedures tab open.
    await openProcedures(tester);
    await shoot(tester, '20_procedures_list');

    // One procedure: the birth certificate, which has no numbered steps.
    await tester.tap(find.byKey(const ValueKey<String>('procedure-acte-naissance')));
    await tester.pumpAndSettle();
    await shoot(tester, '21_procedure_top');

    // The same screen further down: the fee, the legal texts and the sources.
    await tester.drag(find.byType(ListView).last, const Offset(0, -520));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await shoot(tester, '22_procedure_bottom');
  });

  testWidgets('casier frame carries the numbered steps', (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));
    await openProcedures(tester);
    // السجل العدلي sits below the first screenful of the list, so it has to be
    // dragged into view before it exists in the tree. The list itself is the
    // drag target: the search field carries a scrollable of its own, so asking
    // for the first Scrollable would drag the wrong one.
    await tester.dragUntilVisible(
      find.byKey(const ValueKey<String>('procedure-casier')),
      find.byType(ListView).first,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('procedure-casier')));
    await tester.pumpAndSettle();
    await shoot(tester, '23_procedure_steps');
  });
}
