/// Guards the provenance the app shows for each text.
///
/// The facts live in the data files, copied from the cover of the official
/// PDF, so a later rebuild that drops the block would silently remove the only
/// place a reader can find out which edition he is holding. These tests fail
/// when that block is missing or empty, and check that the screen renders it.
library;

import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/chapter_screen.dart';
import 'package:dostor/screens/provenance_screen.dart';
import 'package:dostor/theme.dart';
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

  test('a source address is shortened but keeps its host and its file', () {
    const String url =
        'https://adala.justice.gov.ma/api/uploads/2024/01/30/الدستور-1706626006826.pdf';
    final String short = shortUrl(url);
    expect(short.startsWith('adala.justice.gov.ma/'), isTrue, reason: short);
    expect(short.endsWith('.pdf'), isTrue, reason: short);
    expect(short.length, lessThan(url.length));
    expect(short.contains('uploads'), isFalse, reason: 'the folder chain is the noise: $short');
    // Something that is not an address is left alone rather than mangled.
    expect(shortUrl('لا رابط'), 'لا رابط');
  });

  testWidgets('the provenance screen lists all four texts', (WidgetTester tester) async {
    // Tall enough that all four cards are laid out: a ListView only builds what
    // is on screen, so a phone-height view would leave the last two unfound.
    tester.view.physicalSize = const Size(780, 6200);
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
    // The official link is on screen for each text, shortened to the host and
    // the end of the file name, with the whole address kept in the tooltip: a
    // reader still has to be able to read the address he is checking.
    for (final LibraryDocument doc in state.library.documents) {
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Tooltip && w.message == doc.provenance.sourceUrl,
        ),
        findsWidgets,
        reason: '${doc.id} source link, whole, in the tooltip',
      );
      expect(
        find.byWidgetPredicate(
          (Widget w) => w is Text && (w.data ?? '').startsWith(Uri.parse(doc.provenance.sourceUrl).host),
        ),
        findsWidgets,
        reason: '${doc.id} source link, shortened, on screen',
      );
    }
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
