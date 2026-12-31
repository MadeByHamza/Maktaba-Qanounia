import 'package:dostor/procedures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  test('the procedures file parses and carries its sources', () async {
    final ProcedureBook book = await ProcedureBook.load();
    expect(book.procedures, isNotEmpty);
    expect(book.readDate, isNotEmpty);
    for (final Procedure p in book.procedures) {
      expect(p.id, isNotEmpty);
      expect(p.title, isNotEmpty);
      expect(p.fullTitle, isNotEmpty);
      expect(p.documents, isNotEmpty, reason: '${p.id} needs its documents');
      expect(p.sources, isNotEmpty, reason: '${p.id} needs a source');
      for (final ProcedureSource s in p.sources) {
        expect(s.url, startsWith('http'), reason: '${p.id} source url');
        expect(s.name, isNotEmpty);
      }
      // A procedure never carries an empty fee or duration: the file says
      // «غير مذكور» where the source says nothing.
      expect(p.fee, isNotEmpty, reason: '${p.id} fee');
      expect(p.duration, isNotEmpty, reason: '${p.id} duration');
      for (final String legal in p.legal) {
        expect(legal, isNotEmpty);
      }
    }
  });

  test('every pending procedure carries the reason it is not there', () async {
    final ProcedureBook book = await ProcedureBook.load();
    for (final PendingProcedure p in book.pending) {
      expect(p.title, isNotEmpty);
      expect(p.reason, isNotEmpty, reason: '${p.title} needs its reason');
    }
  });

  testWidgets('المكتبة switches sections in place and البحث carries the dropdown',
      (WidgetTester tester) async {
    usePhoneSize(tester);
    await pumpApp(tester, await bootStateIn(tester));

    // المكتبة: the three sections next to each other, no dropdown.
    expect(find.byKey(const ValueKey<String>('library-tab-0')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('library-tab-1')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('library-tab-2')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('section-picker')), findsNothing);

    // المساطر opens in place, in the library.
    await tester.tap(find.byKey(const ValueKey<String>('library-tab-1')));
    // The procedures file is read from the bundle when the section opens. That
    // future only completes in real async, so pumpAndSettle would sit on the
    // loading spinner until it timed out; runAsync lets the read finish.
    for (int i = 0; i < 40; i++) {
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump(const Duration(milliseconds: 20));
      if (find.text('عقد الميلاد').evaluate().isNotEmpty) break;
    }

    expect(find.text('عقد الميلاد'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey<String>('procedure-acte-naissance')));
    await tester.pumpAndSettle();

    expect(find.text('الوثائق المطلوبة'), findsOneWidget);
    expect(find.text('الثمن'), findsOneWidget);

    // The legal block is the last thing on the procedure screen. It is dragged
    // into view rather than scrolled to by finder: several rows carry that same
    // text, and a finder that matches more than one cannot be a scroll target.
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await tester.pumpAndSettle();
    expect(find.textContaining('غير متوفر في المكتبة'), findsWidgets);

    // البحث carries the same three as a dropdown under the field.
    await tester.tap(find.byKey(const ValueKey<String>('procedure-back')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('nav-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('section-picker')), findsOneWidget);
  });
}
