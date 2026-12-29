/// Loads the JSON texts that ship inside the app and builds the navigation
/// tree and the search index.
library;

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'arabic.dart';
import 'models.dart';

const List<String> kAssetPaths = <String>[
  'assets/data/constitution.json',
  'assets/data/procedure_civile.json',
  'assets/data/criminal.json',
  'assets/data/labour.json',
  'assets/data/family.json',
  'assets/data/obligations.json',
  'assets/data/immatriculation.json',
  'assets/data/arbitration.json',
  'assets/data/cybersecurity.json',
  'assets/data/eco_assessment.json',
  'assets/data/motivation.json',
  'assets/data/droits_reels.json',
  'assets/data/judicial_commissioners.json',
  'assets/data/consumer.json',
  'assets/data/data_protection.json',
  'assets/data/press.json',
  'assets/data/commerce.json',
  'assets/data/procedure_penale.json',
  'assets/data/societes.json',
  'assets/data/organisation_judiciaire.json',
];

/// The cover facts each text's provenance screen shows: the law, the dahir,
/// the edition and where the file came from. They belong to the app rather than
/// to the extraction, because a rebuilt extract replaces the text and would
/// otherwise drop the only place a reader can find out which edition he holds.
/// A text whose own JSON carries a `provenance` block keeps that block; this
/// file is the copy the app falls back on.
const String kProvenancePath = 'assets/data/provenance.json';

/// Order the texts appear in the library.
const List<String> kDocOrder = <String>[
  'constitution',
  'procedure_civile',
  'criminal',
  'labour',
  'family',
  'obligations',
  'immatriculation',
  'arbitration',
  'cybersecurity',
  'eco_assessment',
  'motivation',
  'droits_reels',
  'judicial_commissioners',
  'consumer',
  'data_protection',
  'press',
  'commerce',
  'procedure_penale',
  'societes',
  'organisation_judiciaire',
];

/// Short labels for the library rows, the continue card and the search chips.
/// The printed title stays where the text itself is headed and on the
/// publishing page; a row only has room for the name a reader uses.
const Map<String, String> kDocLabels = <String, String>{
  'constitution': 'الدستور',
  'procedure_civile': 'المسطرة المدنية',
  'criminal': 'القانون الجنائي',
  'labour': 'مدونة الشغل',
  'family': 'مدونة الأسرة',
  'obligations': 'الالتزامات والعقود',
  'immatriculation': 'التحفيظ العقاري',
  'arbitration': 'التحكيم والوساطة',
  'cybersecurity': 'الأمن السيبراني',
  'eco_assessment': 'التقييم البيئي',
  'motivation': 'تعليل القرارات',
  'droits_reels': 'الحقوق العينية',
  'judicial_commissioners': 'المفوضون القضائيون',
  'consumer': 'حماية المستهلك',
  'data_protection': 'حماية المعطيات الشخصية',
  'press': 'الصحافة والنشر',
  'commerce': 'مدونة التجارة',
  'procedure_penale': 'المسطرة الجنائية',
  'societes': 'الشركات',
  'organisation_judiciaire': 'التنظيم القضائي',
};

class Library {
  Library(this.documents);

  final List<LibraryDocument> documents;

  LibraryDocument byId(String id) =>
      documents.firstWhere((LibraryDocument d) => d.id == id, orElse: () => documents.first);

  static Future<Library> load() async {
    final Map<String, dynamic> covers = await _loadCovers();
    final List<LibraryDocument> docs = <LibraryDocument>[];
    for (final String path in kAssetPaths) {
      final Map<String, dynamic> json = jsonDecode(await rootBundle.loadString(path)) as Map<String, dynamic>;
      final String id = ((json['document'] as Map<String, dynamic>?)?['id'] ?? '').toString();
      docs.add(parseDocument(json, cover: covers[id]));
    }
    docs.sort((LibraryDocument a, LibraryDocument b) =>
        kDocOrder.indexOf(a.id).compareTo(kDocOrder.indexOf(b.id)));
    return Library(docs);
  }

  static Future<Map<String, dynamic>> _loadCovers() async {
    try {
      final String raw = await rootBundle.loadString(kProvenancePath);
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      // A build without the cover file still reads the four texts; the
      // provenance screen then shows only what the JSON itself carries.
    }
    return <String, dynamic>{};
  }

  static LibraryDocument parseDocument(Map<String, dynamic> json, {Object? cover}) {
    final Map<String, dynamic> meta = json['document'] as Map<String, dynamic>;
    final String id = meta['id'] as String;
    // A text repealed as a whole carries `status: repealed` on every article.
    // That is the document's state, not each article's, so it must not turn
    // every page into a repealed-article notice.
    final String docStatus = (meta['status'] ?? '').toString();
    final List<dynamic> rawArticles = json['articles'] as List<dynamic>;

    final List<Article> articles = <Article>[];
    for (int i = 0; i < rawArticles.length; i++) {
      final Map<String, dynamic> a = rawArticles[i] as Map<String, dynamic>;
      articles.add(Article(
        index: i,
        docId: id,
        number: (a['number'] ?? '').toString(),
        text: (a['text'] ?? '').toString(),
        chapterPath: <String>[
          for (final Object? p in (a['chapter_path'] as List<dynamic>? ?? const <dynamic>[]))
            p.toString(),
        ],
        amendmentNote: a['amendment_note'] as String?,
        page: (a['page'] as num?)?.toInt(),
        // Two shapes in the same library: the criminal volume marks a repealed
        // article with status, the land registry with a boolean. A range the
        // source prints as repealed with no text of its own is `kind`.
        repealed: a['kind'] == 'repealed' ||
            (a['status'] == 'repealed' && docStatus != 'repealed') ||
            a['repealed'] == true,
        printForms: _parsePrintForms(a['print_forms'], (a['text'] ?? '').toString()),
      ));
    }

    final List<ChapterNode> roots = _parseChapters(
      json['chapters'] as List<dynamic>? ?? const <dynamic>[],
      const <String>[],
    );

    // File every article under the node its chapter path names.
    final Map<String, ChapterNode> byPath = <String, ChapterNode>{};
    void index(ChapterNode n) {
      byPath[n.pathKey] = n;
      for (final ChapterNode c in n.children) {
        index(c);
      }
    }

    for (final ChapterNode n in roots) {
      index(n);
    }

    final Map<int, ChapterNode> articleNode = <int, ChapterNode>{};
    final List<int> unfiled = <int>[];
    for (final Article a in articles) {
      if (a.chapterPath.isEmpty) {
        unfiled.add(a.index);
        continue;
      }
      ChapterNode? node = byPath[a.chapterPath.join('\u0001')];
      // Fall back to the deepest ancestor that does exist.
      for (int depth = a.chapterPath.length - 1; node == null && depth > 0; depth--) {
        node = byPath[a.chapterPath.sublist(0, depth).join('\u0001')];
      }
      if (node == null) {
        unfiled.add(a.index);
        continue;
      }
      node.articles.add(a.index);
      articleNode[a.index] = node;
    }

    // Ranges cover the whole subtree, then empty branches are dropped.
    void resolve(ChapterNode n) {
      for (final ChapterNode c in n.children) {
        resolve(c);
      }
      for (final int i in n.articles) {
        if (i < n.firstIndex) n.firstIndex = i;
        if (i > n.lastIndex) n.lastIndex = i;
      }
      for (final ChapterNode c in n.children) {
        if (c.articleCount == 0) continue;
        if (c.firstIndex < n.firstIndex) n.firstIndex = c.firstIndex;
        if (c.lastIndex > n.lastIndex) n.lastIndex = c.lastIndex;
      }
    }

    for (final ChapterNode n in roots) {
      resolve(n);
    }

    final List<ChapterNode> chapters = <ChapterNode>[
      if (unfiled.isNotEmpty)
        ChapterNode(
          level: 0,
          keyword: '',
          label: meta['title'] as String,
          name: '',
          title: meta['title'] as String,
          hasTitle: false,
          path: const <String>[],
        )..articles.addAll(unfiled)
          ..firstIndex = unfiled.first
          ..lastIndex = unfiled.last,
      ...roots,
    ];

    return LibraryDocument(
      id: id,
      title: meta['title'] as String,
      shortTitle: kDocLabels[id] ?? (meta['short_title'] ?? meta['title']).toString(),
      articleTerm: (meta['article_term'] ?? meta['word'] ?? 'الفصل').toString(),
      instrument: (meta['instrument'] ?? '').toString(),
      consolidationDate: (meta['consolidation_date'] ?? '').toString(),
      sourceUrl: (meta['source_url'] ?? '').toString(),
      sourceNote: (meta['source_note'] ?? '').toString(),
      provenance: _provenanceOf(meta, cover),
      inForceFrom: (meta['in_force_from'] ?? '').toString(),
      inForceTo: (meta['in_force_to'] ?? '').toString(),
      status: docStatus,
      inForceBasis: (meta['in_force_basis'] ?? '').toString(),
      inForceNote: (meta['in_force_note'] ?? '').toString(),
      articlesBase: ((json['diagnostics'] as Map<String, dynamic>?)?['articles_base'] as num?)?.toInt() ?? 0,
      preambleTitle: _parsePreambleTitle(json['preamble']),
      preamble: _parsePreamble(json['preamble']),
      articles: articles,
      chapters: chapters,
      articleNode: articleNode,
      unfiled: unfiled,
      normalizedText: <Normalized>[for (final Article a in articles) normalize(a.text)],
      normalizedNumber: <String>[for (final Article a in articles) normalizeQuery(a.number)],
    );
  }

  /// The words the page prints broken, as the extract marks them. An entry is
  /// kept only when it points at the corrected word inside the article's own
  /// text, so a bad offset can never underline the wrong word: the reader would
  /// open a note about a word he did not tap.
  static List<PrintForm> _parsePrintForms(Object? raw, String text) {
    if (raw is! List<dynamic>) return const <PrintForm>[];
    final List<int> points = text.runes.toList();
    final List<PrintForm> out = <PrintForm>[];
    for (final Object? item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final int? start = (item['start'] as num?)?.toInt();
      final int? length = (item['length'] as num?)?.toInt();
      final String printed = (item['printed'] ?? '').toString();
      final String corrected = (item['corrected'] ?? '').toString();
      if (start == null || length == null || length <= 0) continue;
      if (printed.isEmpty || corrected.isEmpty) continue;
      if (start < 0 || start + length > points.length) continue;
      final String at = String.fromCharCodes(points.sublist(start, start + length));
      if (at != corrected) continue;
      out.add(PrintForm(
        start: start,
        length: length,
        printed: printed,
        corrected: corrected,
        page: (item['page'] as num?)?.toInt(),
        bulletin: (item['bulletin'] ?? '').toString(),
        bulletinRef: (item['bulletin_ref'] ?? '').toString(),
      ));
    }
    return out;
  }

  /// The text's own block wins when it has one; the app's cover file is the
  /// fallback, so a regenerated extract cannot blank the provenance screen.
  static Provenance _provenanceOf(Map<String, dynamic> meta, Object? cover) {
    final Provenance own = Provenance.fromJson(meta['provenance']);
    if (own.isEmpty) return Provenance.fromJson(cover);
    // The cover fills what the text's own block does not state, field by field.
    // The repealed 1974 code states the facts of its repeal in its own block and
    // keeps its law, dahir and address in the document header; without this the
    // reader would see a cover with no law and no address on it.
    final Provenance c = Provenance.fromJson(cover);
    if (c.isEmpty) return own;
    return Provenance(
      law: own.law.trim().isNotEmpty ? own.law : c.law,
      dahir: own.dahir.trim().isNotEmpty ? own.dahir : c.dahir,
      consolidation: own.consolidation.trim().isNotEmpty ? own.consolidation : c.consolidation,
      bulletin: own.bulletin.trim().isNotEmpty ? own.bulletin : c.bulletin,
      sourceName: own.sourceName.trim().isNotEmpty ? own.sourceName : c.sourceName,
      sourceUrl: own.sourceUrl.trim().isNotEmpty ? own.sourceUrl : c.sourceUrl,
      sourceCopy: own.sourceCopy.trim().isNotEmpty ? own.sourceCopy : c.sourceCopy,
    );
  }

  /// The preamble arrives as an object, `{title, paragraphs}`. A plain list of
  /// paragraphs is also read, so an older extract still loads. Anything else is
  /// ignored rather than crashing the load.
  static String _parsePreambleTitle(Object? raw) {
    if (raw is Map<String, dynamic>) {
      for (final String key in <String>['title', 'heading', 'label']) {
        final Object? v = raw[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
      }
    }
    return '';
  }

  static List<String> _parsePreamble(Object? raw) {
    final List<String> out = <String>[];
    void add(Object? item) {
      if (item is String) {
        final String t = item.trim();
        if (t.isNotEmpty) out.add(t);
      } else if (item is Map<String, dynamic>) {
        for (final String key in <String>['text', 'paragraph', 'body']) {
          final Object? v = item[key];
          if (v is String && v.trim().isNotEmpty) {
            out.add(v.trim());
            return;
          }
        }
      }
    }

    if (raw is Map<String, dynamic>) {
      final Object? paragraphs = raw['paragraphs'] ?? raw['items'];
      if (paragraphs is List<dynamic>) {
        for (final Object? item in paragraphs) {
          add(item);
        }
      } else {
        add(raw);
      }
    } else if (raw is List<dynamic>) {
      for (final Object? item in raw) {
        add(item);
      }
    } else {
      add(raw);
    }
    return out;
  }

  static List<ChapterNode> _parseChapters(List<dynamic> raw, List<String> parentPath) {
    final List<ChapterNode> out = <ChapterNode>[];
    for (final Object? item in raw) {
      final Map<String, dynamic> n = item as Map<String, dynamic>;
      final String title = (n['title'] ?? n['label'] ?? '').toString();
      final List<String> path = <String>[...parentPath, title];
      final ChapterNode node = ChapterNode(
        level: (n['level'] as num?)?.toInt() ?? path.length,
        keyword: (n['keyword'] ?? '').toString(),
        label: (n['label'] ?? title).toString(),
        name: (n['name'] ?? '').toString(),
        title: title,
        hasTitle: n['has_title'] == true,
        path: path,
      );
      node.children.addAll(_parseChapters(
        n['children'] as List<dynamic>? ?? const <dynamic>[],
        path,
      ));
      out.add(node);
    }
    return out;
  }
}

/// How a hit was found, so the reader can be told instead of guessing.
enum HitKind {
  /// The stored number is what was typed.
  exact,

  /// The same reference written the other way round or without its hyphens:
  /// a suggestion, never the answer.
  sameReference,

  /// The query appears in the body.
  text,
}

/// One search hit: an article plus how the query reached it.
class SearchHit {
  SearchHit(this.doc, this.articleIndex, [this.kind = HitKind.text]);
  final LibraryDocument doc;
  final int articleIndex;
  final HitKind kind;

  Article get article => doc.articles[articleIndex];
}

class SearchOutcome {
  SearchOutcome(this.query, this.hits, this.capped);
  final String query;
  final List<SearchHit> hits;

  /// True when the result list was cut at [kMaxHits].
  final bool capped;
}

const int kMaxHits = 200;

/// A numbered reference as its parts, when every part is plain digits.
///
/// `78-3` gives `['78', '3']`; `179 مكرر` gives null, because a part with a word
/// in it is not a number and must not be read as one.
List<String>? _numberParts(String folded) {
  if (folded.isEmpty) return null;
  final List<String> parts = folded.split('-');
  for (final String p in parts) {
    if (p.isEmpty || !RegExp(r'^[0-9]+$').hasMatch(p)) return null;
  }
  return parts;
}

/// The forms a numbered reference can be written in, so that the two ways the
/// official pages print a sub-article both reach it: the parts in either order
/// (`78-3`, `3-78`) and the digits run together (`784` for `78-4`).
///
/// This is deliberately the whole rule: no prefixes, no single digits, nothing
/// fuzzy. Two references match only when their parts are the same multiset, or
/// when one is exactly the other's digits with the hyphens dropped.
Set<String> _numberKeys(String folded) {
  final List<String>? parts = _numberParts(folded);
  if (parts == null) return const <String>{};
  final List<String> sorted = List<String>.of(parts)..sort();
  return <String>{sorted.join('-'), parts.join()};
}

/// Scans the whole library for [query]. Article numbers that match come first,
/// then body matches in document order.
///
/// Three tiers, in this order and never one instead of another:
///  1. the stored number is exactly what was typed;
///  2. the same reference written the other way round or without its hyphens;
///  3. the query appears in the body.
/// Tier 2 exists because a reader types `3-78` or `784` for what the page
/// prints `78-3` and `78-4`. It never overrides tier 1: when both a real
/// article `784` and an article `78-4` exist, the real one comes first and the
/// other follows it.
SearchOutcome searchLibrary(Library library, String query, {String? docFilter}) {
  final String q = normalizeQuery(query);
  if (q.isEmpty) return SearchOutcome(query, const <SearchHit>[], false);

  // A reader may type the reference on its own, or inside a sentence
  // («المادة ٧٨-٣»). Every numbered reference found in the query is tried, so
  // the digits do not have to stand alone to be understood.
  final List<String> refs = _referencesIn(q);
  final Set<String> qKeys = <String>{for (final String r in refs) ..._numberKeys(r)};
  final List<SearchHit> exactHits = <SearchHit>[];
  final List<SearchHit> canonicalHits = <SearchHit>[];
  final List<SearchHit> textHits = <SearchHit>[];
  var capped = false;

  for (final LibraryDocument doc in library.documents) {
    if (docFilter != null && doc.id != docFilter) continue;
    for (final Article a in doc.articles) {
      if (exactHits.length + canonicalHits.length + textHits.length >= kMaxHits) {
        capped = true;
        break;
      }
      final String stored = doc.normalizedNumber[a.index];
      if (stored == q || refs.contains(stored)) {
        exactHits.add(SearchHit(doc, a.index, HitKind.exact));
        continue;
      }
      if (qKeys.isNotEmpty && _numberKeys(stored).any(qKeys.contains)) {
        canonicalHits.add(SearchHit(doc, a.index, HitKind.sameReference));
        continue;
      }
      if (doc.normalizedText[a.index].text.contains(q)) {
        textHits.add(SearchHit(doc, a.index, HitKind.text));
      }
    }
  }
  return SearchOutcome(
    query,
    <SearchHit>[...exactHits, ...canonicalHits, ...textHits],
    capped,
  );
}

/// Every numbered reference in [folded]: the whole string when it is one, and
/// otherwise each run of digits joined by hyphens. Bounded to three, so a
/// sentence full of numbers cannot turn the search into a sweep.
List<String> _referencesIn(String folded) {
  if (_numberParts(folded) != null) return <String>[folded];
  final List<String> found = <String>[
    for (final RegExpMatch m in RegExp(r'[0-9]+(?:-[0-9]+)*').allMatches(folded)) m.group(0)!,
  ];
  return found.length > 3 ? found.sublist(0, 3) : found;
}








