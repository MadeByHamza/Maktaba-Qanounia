/// Guards the provenance the app shows for each text.
///
/// The facts live in the data files, copied from the cover of the official
/// PDF, so a later rebuild that drops the block would silently remove the only
/// place a reader can find out which edition he is holding. These tests fail
/// when that block is missing or empty, and check that the screen renders it.
library;

import 'package:dostor/app_state.dart';
import 'package:dostor/arabic.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;
  setUpAll(() async {
    await loadAppFonts();
    state = await bootState();
  });

  test('every text carries its edition, its dahir and its source', () async {
    final Library library = await Library.load();
    for (final LibraryDocument doc in library.documents) {
      final Provenance p = doc.provenance;
      expect(p.isEmpty, isFalse, reason: '${doc.id} has no provenance block');
      expect(p.law.trim().isNotEmpty, isTrue, reason: '${doc.id}: law');
      expect(p.dahir.trim().isNotEmpty, isTrue, reason: '${doc.id}: dahir');
      expect(p.sourceUrl.trim().isNotEmpty, isTrue, reason: '${doc.id}: source url');
      expect(p.sourceUrl.startsWith('https://'), isTrue,
          reason: '${doc.id}: the source link must be the official URL');
      // The cover states a consolidation date for three of the four texts and
      // a Bulletin Officiel issue for the constitution. At least one of the two
      // must be there, or the reader cannot tell which version he has.
      expect(p.consolidation.isNotEmpty || p.bulletin.isNotEmpty, isTrue,
          reason: '${doc.id}: neither a consolidation date nor a bulletin issue');

      // A count in the provenance line is what we do not print: the numbering
      // includes inserted articles, so totals differ by how they are counted.
      expect(RegExp(r'[0-9٠-٩]').hasMatch(p.editionLine.replaceAll(RegExp(r'[0-9٠-٩.]+'), '')), isFalse,
          reason: '${doc.id}: the edition line should carry no count');
      expect(p.editionLine.contains('مادة'), isFalse, reason: '${doc.id}: no count in the edition line');
      expect(p.editionLine.contains('فصل'), isFalse, reason: '${doc.id}: no count in the edition line');
    }
  });

  test('the home card carries the edition year and no count', () async {
    final Library library = await Library.load();
    for (final LibraryDocument doc in library.documents) {
      final String line = doc.metaLine;
      expect(RegExp(r'مادة|فصلاً').hasMatch(line), isFalse,
          reason: '${doc.id}: the card line must carry no article count, has "$line"');
      // The year on the card is the year of the edition the app ships, taken
      // from the same provenance block, so the two can never disagree.
      final String edition = doc.provenance.consolidation.isNotEmpty
          ? doc.provenance.consolidation
          : doc.provenance.bulletin;
      final RegExpMatch? y = RegExp(r'(19|20)[0-9]{2}').firstMatch(edition);
      expect(y, isNotNull, reason: '${doc.id}: the edition states no year');
      expect(line.contains(y!.group(0)!), isTrue,
          reason: '${doc.id}: card says "$line" but the edition is "$edition"');
    }
  });

  test('the provenance of each text names its own instrument', () async {
    final Library library = await Library.load();
    const Map<String, String> dahir = <String, String>{
      'constitution': '1.11.91',
      'criminal': '1.59.413',
      'labour': '1.03.194',
      'family': '1.04.22',
    };
    for (final MapEntry<String, String> entry in dahir.entries) {
      final Provenance p = library.byId(entry.key).provenance;
      expect(p.dahir.contains(entry.value), isTrue,
          reason: '${entry.key} should carry dahir ${entry.value}, has "${p.dahir}"');
    }
  });

  test('a library row may carry a short name, and only where one is set', () async {
    final Library library = await Library.load();
    final LibraryDocument civil = library.byId('procedure_civile');
    expect(civil.shortTitle, 'المسطرة المدنية');
    expect(civil.title, contains('58.25'),
        reason: 'the printed name stays whole for the header and the cover');
    // Two rows are shortened: the current civil procedure code, and the
    // repealed 1974 code, which has to be told apart from it in one line.
    final LibraryDocument repealed = library.byId('civil_procedure_1974');
    expect(repealed.shortTitle, 'المسطرة المدنية (الملغى)');
    for (final LibraryDocument doc in library.documents) {
      if (doc.id == 'procedure_civile' || doc.id == 'civil_procedure_1974') continue;
      expect(doc.shortTitle, doc.title, reason: '${doc.id}: no card is shortened');
    }
  });

  testWidgets('the enforcement row appears only where the record states a date', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(780, 4000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    for (final LibraryDocument doc in state.library.documents) {
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          builder: (BuildContext context, Widget? child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: ProvenanceScreen(documents: <LibraryDocument>[doc]),
        ),
      );
      await tester.pumpAndSettle();
      if (doc.inForceFrom.isEmpty) {
        expect(find.text('البدء بالتنفيذ'), findsNothing,
            reason: '${doc.id} states no enforcement date, so it shows no row');
      } else {
        expect(find.text('البدء بالتنفيذ'), findsOneWidget, reason: '${doc.id} row');
        expect(find.text(arabicDate(doc.inForceFrom)), findsOneWidget,
            reason: '${doc.id} date in the page form');
        if (doc.inForceBasis.isNotEmpty) {
          expect(find.text(doc.inForceBasis), findsOneWidget,
              reason: '${doc.id} basis under the date');
        }
      }
    }
  });

  testWidgets('the provenance screen lists every text', (WidgetTester tester) async {
    // Tall enough that every card is laid out: a ListView only builds what is on
    // screen, so a phone-height view would leave the last ones unfound.
    tester.view.physicalSize = const Size(780, 14000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: ProvenanceScreen(documents: state.library.documents),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بيانات النشر'), findsOneWidget);
    for (final LibraryDocument doc in state.library.documents) {
      expect(find.text(doc.title), findsWidgets, reason: '${doc.id} title');
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Text && (w.data ?? '').contains(doc.provenance.dahir),
        ),
        findsWidgets,
        reason: '${doc.id} dahir must be on screen',
      );
    }
    // The official address is printed for each text, in the readable form, with
    // a copy button beside it: what the reader needs is an address he can check,
    // and what the clipboard gets is the stored address that resolves.
    for (final LibraryDocument doc in state.library.documents) {
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Text && (w.data ?? '') == decodedSourceUrl(doc.provenance.sourceUrl),
        ),
        findsWidgets,
        reason: '${doc.id} source address, readable, on screen',
      );
    }
    expect(find.text('رابط المصدر'), findsNWidgets(state.library.documents.length));
    expect(find.text('نسخ الرابط'), findsNWidgets(state.library.documents.length));
  });

  testWidgets('the source address reads decoded and copies whole', (WidgetTester tester) async {
    // الالتزامات والعقود is the text whose file name the ministry percent-encodes.
    final LibraryDocument doc = state.library.byId('obligations');
    expect(doc.provenance.sourceUrl.contains('%'), isTrue,
        reason: 'this test is about a stored address that carries an encoded name');

    final List<String> copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map<Object?, Object?>)['text']! as String);
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    tester.view.physicalSize = const Size(780, 4000);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: ProvenanceScreen(documents: <LibraryDocument>[doc]),
      ),
    );
    await tester.pumpAndSettle();

    // What is on screen is the address a reader can read, not the %D8%A7 wall.
    expect(find.textContaining('%D8'), findsNothing, reason: 'no encoded wall on screen');
    final Finder shown = find.byWidgetPredicate(
      (Widget w) => w is Text && (w.data ?? '').startsWith('https://adala.justice.gov.ma'),
    );
    expect(shown, findsOneWidget);
    expect(((tester.widget<Text>(shown)).data ?? '').contains('قانون'), isTrue,
        reason: 'the Arabic file name is readable in the shown address');

    // Tapping it copies the stored address exactly, the one that resolves.
    await tester.tap(shown);
    await tester.pump();
    expect(copied, <String>[doc.provenance.sourceUrl]);
  });

  testWidgets('a text header carries its edition', (WidgetTester tester) async {
    usePhoneSize(tester);
    final LibraryDocument doc = state.library.byId('family');
    final ChapterNode node = doc.topChapters.first;
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          builder: (BuildContext context, Widget? child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: ChapterScreen(doc: doc, node: node),
        ),
      ),
    );
    // Two pumps rather than pumpAndSettle: the chapter screen starts a
    // scroll-into-view animation that does not quiesce under the test clock.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    expect(
      find.byWidgetPredicate(
        (Widget w) => w is Text && (w.data ?? '').contains(doc.provenance.editionLine),
      ),
      findsWidgets,
      reason: 'the chapter header must show the edition line',
    );
  });
}
