import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every collision in the library, generated from the data rather than listed
/// by hand: an article whose number, with its hyphens removed, is the number of
/// another article. `351` and `35-1` are the first such pair.
///
/// For each pair, in both directions: the literal article must come back first,
/// and the other one must come back after it, labelled as a suggestion. A
/// matcher that returned the wrong one first would silently answer a question
/// the reader did not ask, which is the one failure this whole gate exists for.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every dashed and dashless collision returns the literal article first', () async {
    final Library library = await Library.load();

    // article number -> the documents that hold it
    final Map<String, List<String>> where = <String, List<String>>{};
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        where.putIfAbsent(a.number, () => <String>[]).add(doc.id);
      }
    }

    final List<List<String>> pairs = <List<String>>[];
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        if (!a.number.contains('-')) continue;
        final String flat = a.number.replaceAll('-', '');
        if (flat == a.number) continue;
        // The collision only bites inside one text: a search narrowed to a
        // document must find that document's own articles, not another's.
        if ((where[flat] ?? const <String>[]).contains(doc.id)) {
          pairs.add(<String>[doc.id, a.number, flat]);
        }
      }
    }
    // ignore: avoid_print
    print('PAIRS|collisions in the library: ${pairs.length}');

    final List<String> failures = <String>[];
    for (final List<String> p in pairs) {
      final String doc = p[0];
      final String dashed = p[1];
      final String flat = p[2];
      for (final List<String> dir in <List<String>>[
        <String>[flat, flat, dashed], // typed the dashless one
        <String>[dashed, dashed, flat], // typed the dashed one
      ]) {
        final String q = dir[0];
        final String wantFirst = dir[1];
        final String wantSuggestion = dir[2];
        final SearchOutcome out = searchLibrary(library, q, docFilter: doc);
        final SearchHit? first = out.hits.isEmpty ? null : out.hits.first;
        if (first == null || first.article.number != wantFirst || first.kind != HitKind.exact) {
          failures.add('«$q» in $doc: first was '
              '${first == null ? "nothing" : "«${first.article.number}» ${first.kind.name}"}, '
              'wanted «$wantFirst» exact');
          continue;
        }
        final bool suggested = out.hits.any((SearchHit h) =>
            h.article.number == wantSuggestion && h.kind == HitKind.sameReference);
        if (!suggested) {
          failures.add('«$q» in $doc: «$wantSuggestion» was not offered as a suggestion');
        }
      }
    }
    expect(failures, isEmpty, reason: failures.take(6).join('; '));
  });
}
