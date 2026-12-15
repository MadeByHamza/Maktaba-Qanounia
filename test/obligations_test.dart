import 'package:dostor/arabic.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// The obligations code as the app receives it: the file ships as delivered,
/// so these tests read the shipped asset, not a fixture. They are the proof
/// that the app takes the file as it stands.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Library library;
  late LibraryDocument doc;

  setUpAll(() async {
    library = await Library.load();
    doc = library.byId('obligations');
  });

  test('registers as the fifth text, under its own title and term', () {
    expect(doc.id, 'obligations');
    expect(doc.title, 'قانون الالتزامات والعقود');
    expect(doc.articleTerm, 'الفصل');
    expect(library.documents.length, 8);
  });

  test('loads every entry: 1327, none lost to the chapter tree', () {
    // ignore: avoid_print
    print('OBLIGATIONS entries loaded: ${doc.articles.length}');
    expect(doc.articles.length, 1327);
    expect(doc.unfiled, isEmpty);
    // every article is filed under a node that exists
    for (final Article a in doc.articles) {
      expect(doc.articleNode.containsKey(a.index), isTrue,
          reason: 'article ${a.number} filed nowhere');
    }
  });

  test('keeps the chapter tree six levels deep', () {
    int maxDepth(ChapterNode n, int d) {
      int deepest = d;
      for (final ChapterNode c in n.children) {
        final int k = maxDepth(c, d + 1);
        if (k > deepest) deepest = k;
      }
      return deepest;
    }

    int deepest = 0;
    for (final ChapterNode n in doc.chapters) {
      final int d = maxDepth(n, n.level);
      if (d > deepest) deepest = d;
    }
    // ignore: avoid_print
    print('OBLIGATIONS chapter depth: $deepest');
    expect(deepest, 6);
  });

  test('keeps the line breaks inside an article body', () {
    final Article two = doc.articles.firstWhere((Article a) => a.number == '2');
    expect(two.text.contains('\n'), isTrue);
    final List<ParagraphPiece> pieces = paragraphPieces(two.text);
    expect(pieces.length, greaterThan(1));
  });

  test('carries the amendment notes and the repealed entries', () {
    final int notes = doc.articles
        .where((Article a) => (a.amendmentNote ?? '').trim().isNotEmpty)
        .length;
    final List<Article> repealed =
        doc.articles.where((Article a) => a.repealed).toList();
    // ignore: avoid_print
    print('OBLIGATIONS amendment notes: $notes, repealed: ${repealed.length}');
    expect(notes, 308);
    expect(repealed.length, 11);
    for (final Article a in repealed) {
      expect(a.text.trim(), isEmpty);
      expect(a.number, isNotEmpty);
    }
  });

  test('search finds articles in this law', () {
    const String query = 'التعبير عن الإرادة';
    final SearchOutcome outcome = searchLibrary(library, query);
    final List<SearchHit> inLaw = outcome.hits
        .where((SearchHit h) => h.doc.id == 'obligations')
        .toList();
    // ignore: avoid_print
    print('SEARCH "$query": ${outcome.hits.length} hits total, '
        '${inLaw.length} in the obligations code; first: '
        '${inLaw.take(5).map((SearchHit h) => 'الفصل ${h.article.number}').join(', ')}');
    expect(inLaw, isNotEmpty);
    for (final SearchHit h in inLaw.take(3)) {
      expect(normalizeQuery(query).isEmpty, isFalse);
      expect(h.doc.id, 'obligations');
    }
  });

  test('an article number search reaches the new law', () {
    final SearchOutcome outcome =
        searchLibrary(library, '325', docFilter: 'obligations');
    final List<SearchHit> numberHits = outcome.hits
        .where((SearchHit h) => h.article.number == '325')
        .toList();
    // ignore: avoid_print
    print('SEARCH "325" inside the obligations code: ${outcome.hits.length} hits, '
        'article 325 first: ${numberHits.isNotEmpty}, repealed: '
        '${numberHits.isNotEmpty ? numberHits.first.article.repealed : null}');
    expect(numberHits, isNotEmpty);
  });
}
