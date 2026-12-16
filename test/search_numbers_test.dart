import 'dart:io';

import 'package:dostor/arabic.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// The numbered-reference gate: does a typed reference reach the article the
/// printed page prints, through the same code the search screen runs?
///
/// The path exercised is the shipped one and nothing else:
///   Library.load()  ->  every article's number stored through normalizeQuery()
///   searchLibrary() ->  normalizeQuery(query) compared with doc.normalizedNumber
/// which is exactly what lib/screens/search_screen.dart calls (line 65/74).
///
/// It runs against whatever document the environment names, so a new text can
/// be gated before it ships without touching this file:
///
///   SEARCH_DOC=commerce \
///   SEARCH_QUERIES='78-3,3-78,٧٨-٣,78-4,784' \
///   SEARCH_EXPECT='78-3,78-3,78-3,78-4,784' \
///   flutter test test/search_numbers_test.dart
///
/// With no SEARCH_DOC the test skips, so the suite stays green on a library
/// that has no such text yet.
/// The same rule the matcher uses, restated here so the gate checks the
/// behaviour rather than trusting the implementation it is testing.
Set<String> _keys(String folded) {
  // A reference inside a sentence is still a reference: take each run of digits
  // joined by hyphens, the way the matcher does.
  if (!RegExp(r'^[0-9]+(?:-[0-9]+)*$').hasMatch(folded)) {
    return <String>{
      for (final RegExpMatch m in RegExp(r'[0-9]+(?:-[0-9]+)*').allMatches(folded))
        ..._keys(m.group(0)!),
    };
  }
  final List<String> parts = folded.split('-');
  for (final String p in parts) {
    if (p.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(p)) return const <String>{};
  }
  final List<String> sorted = List<String>.of(parts)..sort();
  return <String>{sorted.join('-'), parts.join()};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final String doc = (Platform.environment['SEARCH_DOC'] ?? '').trim();
  final String queries = (Platform.environment['SEARCH_QUERIES'] ?? '').trim();
  final String expects = (Platform.environment['SEARCH_EXPECT'] ?? '').trim();
  final bool armed = doc.isNotEmpty && queries.isNotEmpty;

  test('numbered references reach the printed article', () async {
    final Library library = await Library.load();
    final LibraryDocument target = library.byId(doc);
    expect(target.id, doc, reason: 'no document with id $doc in the library');

    final List<String> qs = queries.split(',');
    final List<String> want = expects.isEmpty ? const <String>[] : expects.split(',');
    final List<String> failures = <String>[];

    for (int i = 0; i < qs.length; i++) {
      final String q = qs[i].trim();
      final SearchOutcome out = searchLibrary(library, q);
      // A numbered hit is either the stored number itself, or the same
      // reference written the other way round or without its hyphens.
      final String folded = normalizeQuery(q);
      final Set<String> qKeys = _keys(folded);
      final Set<String> refs = RegExp(r'^[0-9]+(?:-[0-9]+)*$').hasMatch(folded)
          ? <String>{folded}
          : <String>{
              for (final RegExpMatch m in RegExp(r'[0-9]+(?:-[0-9]+)*').allMatches(folded))
                m.group(0)!,
            };
      String kind(SearchHit h) {
        final String stored = h.doc.normalizedNumber[h.articleIndex];
        if (stored == folded || refs.contains(stored)) return 'exact';
        return _keys(stored).any(qKeys.contains) ? 'canonical' : 'text';
      }

      final List<SearchHit> numbered = <SearchHit>[
        for (final SearchHit h in out.hits)
          if (h.doc.id == doc && kind(h) != 'text') h,
      ];
      final String shown = out.hits.isEmpty
          ? 'nothing'
          : out.hits
              .take(3)
              .map((SearchHit h) => '${h.doc.id}/${h.article.number} ${kind(h)}')
              .join(', ');
      final String chapter = numbered.isEmpty
          ? '-'
          : (numbered.first.article.chapterPath.isEmpty
              ? '-'
              : numbered.first.article.chapterPath.last);
      // ignore: avoid_print
      print('GATE|$q|hits=${out.hits.length}|$shown|chapter=$chapter');

      if (i < want.length && want[i].isNotEmpty) {
        final String expected = want[i].trim();
        final bool ok = numbered.any((SearchHit h) => h.article.number == expected);
        if (!ok) failures.add('«$q» did not reach $doc article «$expected» (returned: $shown)');
      }
    }
    expect(failures, isEmpty, reason: failures.join('; '));
  }, skip: armed ? false : 'set SEARCH_DOC and SEARCH_QUERIES to arm this gate');
}
