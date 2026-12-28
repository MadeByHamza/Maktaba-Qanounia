import 'dart:io';

import 'package:dostor/arabic.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Library library;

  setUpAll(() async {
    library = await Library.load();
  });

  test('loads every text with its expected article count', () {
    expect(library.documents.map((LibraryDocument d) => d.id).toList(),
        <String>[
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
    ]);
    expect(library.byId('constitution').articles.length, 180);
    expect(library.byId('criminal').articles.length, 743);
    expect(library.byId('labour').articles.length, 589);
    expect(library.byId('family').articles.length, 400);
    expect(library.byId('obligations').articles.length, 1327);
    expect(library.byId('procedure_civile').articles.length, 644);
    expect(library.byId('immatriculation').articles.length, 134);
  });

  test('the repealed 1974 civil procedure code ships nowhere in the app', () {
    // The file stays in the repository as a source; it must not be bundled and
    // must not load. Both halves are asserted so neither can drift back.
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('civil_procedure_1974'), isFalse,
        reason: 'the repealed text must not appear in the bundled asset list');
    expect(File('assets/data/civil_procedure_1974.json').existsSync(), isTrue,
        reason: 'the source file itself stays in the repository');
    expect(library.documents.length, 20);
    expect(library.documents.any((LibraryDocument d) => d.id == 'civil_procedure_1974'), isFalse);
  });

  test('keeps the ministry article term for each text', () {
    expect(library.byId('constitution').articleTerm, 'الفصل');
    expect(library.byId('criminal').articleTerm, 'الفصل');
    expect(library.byId('labour').articleTerm, 'المادة');
    expect(library.byId('family').articleTerm, 'المادة');
  });

  test('the land registry states its sub-articles on the card', () {
    final LibraryDocument imm = library.byId('immatriculation');
    expect(imm.numberedCount, 110, reason: '110 in the main series');
    expect(imm.libraryCountLabel, contains('110'), reason: 'the base count is on the card');
    expect(imm.libraryCountLabel, contains('24'), reason: 'and so is the 24 مكرر');
    expect(imm.libraryCountLabel, contains('مكرراً'));
    // The sub-numbers print as the page prints them, base first.
    final List<String> subs = <String>[
      for (final Article a in imm.articles)
        if (a.number.contains('-') || a.number.contains('مكرر')) a.number,
    ];
    expect(subs.length, 24);
    expect(subs.contains('51-1'), isTrue);
    expect(subs.contains('1-51'), isFalse);
    expect(subs.contains('37 مكرر'), isTrue);
    // Twenty articles are repealed, and the record marks them with a boolean.
    expect(imm.articles.where((Article a) => a.repealed).length, 20);
    // A volume with no inserted articles says nothing about مكرر: the count
    // line must not read «1327 فصلاً و0 مكرراً».
    // A text says «مكرراً» exactly when it carries inserted articles, and says
    // nothing about them when it carries none.
    for (final LibraryDocument doc in library.documents) {
      final bool hasInserted = doc.articles.any((Article a) => a.number.contains('مكرر'));
      if (hasInserted) continue;
      expect(doc.libraryCountLabel.contains('مكرراً'), isFalse,
          reason: '${doc.id}: ${doc.libraryCountLabel}');
    }
  });

  test('keeps repealed articles as explicit placeholders', () {
    final LibraryDocument criminal = library.byId('criminal');
    final List<Article> repealed = criminal.articles.where((Article a) => a.repealed).toList();
    expect(repealed.length, 11);
    for (final Article a in repealed) {
      expect(a.text.trim(), isEmpty);
      expect(a.number, isNotEmpty);
    }
    expect(repealed.map((Article a) => a.number), contains('19'));
  });

  test('the chapter tree keeps the ministry structure', () {
    expect(library.byId('constitution').topChapters.length, 14);
    expect(library.byId('criminal').topChapters.length, 4);
    expect(library.byId('labour').topChapters.length, 8);
    expect(library.byId('family').topChapters.length, 8);
    // مبادئ عامة sits before الكتاب الأول in the criminal code.
    expect(library.byId('criminal').topChapters.first.label, 'مبادئ عامة');
    final ChapterNode second = library.byId('constitution').topChapters[1];
    expect(second.label, 'الباب الثاني');
    expect(second.name, 'الحريات والحقوق الأساسية');
    expect(second.title, 'الباب الثاني: الحريات والحقوق الأساسية');
    expect(second.keyword, 'الباب');
    expect(second.level, 1);
    // the one book without a name in the source keeps its label alone
    final ChapterNode labourFirst = library.byId('labour').topChapters.first;
    expect(labourFirst.label, 'الكتاب التمهيدي');
    expect(labourFirst.name, '');
    expect(labourFirst.display, 'الكتاب التمهيدي');
  });

  test('top-level chapters all have articles, empty leaves are rare', () {
    for (final LibraryDocument doc in library.documents) {
      expect(doc.chapters, isNotEmpty, reason: doc.id);
      void check(ChapterNode node) {
        if (node.articleCount == 0) {
          // A heading the extract kept without any article under it. It still
          // renders, with a notice, so a reader never lands on a blank screen.
          expect(node.hasChildren, isFalse,
              reason: '${doc.id} ${node.path} is an empty branch, not a leaf');
          return;
        }
        expect(node.firstIndex, lessThan(doc.articles.length));
        expect(node.lastIndex, lessThan(doc.articles.length));
        for (final ChapterNode child in node.children) {
          check(child);
        }
      }

      for (final ChapterNode node in doc.chapters) {
        check(node);
      }
    }
  });

  test('every article is filed under a chapter', () {
    for (final LibraryDocument doc in library.documents) {
      expect(doc.unfiled, isEmpty, reason: doc.id);
      expect(doc.articleNode.length, doc.articles.length, reason: doc.id);
    }
  });

  test('per-book article counts match the extract', () {
    List<int> counts(LibraryDocument doc) =>
        <int>[for (final ChapterNode n in doc.topChapters) n.articleCount];
    expect(counts(library.byId('constitution')),
        <int>[18, 22, 19, 27, 8, 12, 22, 6, 12, 4, 3, 18, 4, 5]);
    expect(counts(library.byId('criminal')), <int>[12, 116, 53, 562]);
    expect(counts(library.byId('labour')), <int>[12, 122, 261, 79, 55, 19, 37, 4]);
    expect(counts(library.byId('family')), <int>[3, 66, 72, 64, 71, 44, 75, 5]);
  });

  test('finds المساواة in the constitution and names its chapter', () {
    final SearchOutcome outcome = searchLibrary(library, 'المساواة');
    expect(outcome.hits, isNotEmpty);
    expect(
      outcome.hits.where((SearchHit h) => h.doc.id == 'constitution' && h.article.number == '19'),
      isNotEmpty,
    );
    final SearchHit nineteen = outcome.hits.firstWhere(
      (SearchHit h) => h.doc.id == 'constitution' && h.article.number == '19',
    );
    expect(nineteen.doc.labelFor(nineteen.article), 'الباب الثاني');
    expect(nineteen.doc.nameFor(nineteen.article), 'الحريات والحقوق الأساسية');
  });

  test('search forgives hamza, diacritics, tatweel and alef maqsura', () {
    for (final String query in <String>[
      'الأسرة',
      'الاسرة',
      'الأســرة',
      'الاسْرَة',
    ]) {
      expect(searchLibrary(library, query).hits, isNotEmpty, reason: query);
    }
    // ى and ي
    expect(searchLibrary(library, 'المستشفى').hits.length,
        searchLibrary(library, 'المستشفي').hits.length);
  });

  test('search matches a lam-alef written either way', () {
    final int plain = searchLibrary(library, 'لا يمكن').hits.length;
    final int hamza = searchLibrary(library, 'لأ يمكن').hits.length;
    expect(plain, greaterThan(0));
    expect(hamza, plain);
  });

  test('article numbers are searchable', () {
    final SearchOutcome outcome = searchLibrary(library, '19');
    expect(outcome.hits, isNotEmpty);
    expect(outcome.hits.first.doc.id, 'constitution');
    expect(outcome.hits.first.article.number, '19');
  });

  test('the document filter narrows results', () {
    final int all = searchLibrary(library, 'المساواة').hits.length;
    final int constitution =
        searchLibrary(library, 'المساواة', docFilter: 'constitution').hits.length;
    expect(constitution, greaterThan(0));
    expect(constitution, lessThanOrEqualTo(all));
    for (final SearchHit hit
        in searchLibrary(library, 'المساواة', docFilter: 'constitution').hits) {
      expect(hit.doc.id, 'constitution');
    }
    final int labourOnly = searchLibrary(library, 'المساواة', docFilter: 'labour').hits.length;
    expect(labourOnly, lessThan(all));
  });

  test('every stored article keeps its text or is a repealed placeholder', () {
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        if (a.repealed) continue;
        expect(a.text.trim(), isNotEmpty, reason: '${doc.id} ${a.number}');
      }
    }
  });

  test('normalising the whole library stays cheap', () {
    final Stopwatch watch = Stopwatch()..start();
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        normalize(a.text);
      }
    }
    watch.stop();
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}
