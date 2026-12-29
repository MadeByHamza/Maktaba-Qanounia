/// Data model for the four texts, as delivered in the JSON extracts.
library;

import 'arabic.dart';
import 'counts.dart';

/// A word the ministry's PDF prints in a broken form, with the form the law
/// means. The stored text already carries the corrected word; this records
/// where it sits, what the page prints, and where the page says it.
class PrintForm {
  const PrintForm({
    required this.start,
    required this.length,
    required this.printed,
    required this.corrected,
    this.page,
    this.bulletin = '',
    this.bulletinRef = '',
  });

  /// Character offset into the article's own text, in code points, where the
  /// corrected word begins.
  final int start;
  final int length;

  /// What the ministry's page prints, and what the text says instead.
  final String printed;
  final String corrected;

  /// The page of the source PDF, when the extract knows it.
  final int? page;

  /// `confirmed`, `unconfirmed` or `not_checked`, as the extract records it.
  final String bulletin;
  final String bulletinRef;

  bool get hasBulletin => bulletinRef.trim().isNotEmpty;
  bool get confirmed => bulletin == 'confirmed';
  bool get checked => bulletin != 'not_checked' && bulletin.isNotEmpty;

  int get end => start + length;
}

class Article {
  Article({
    required this.index,
    required this.docId,
    required this.number,
    required this.text,
    required this.chapterPath,
    this.amendmentNote,
    this.page,
    this.repealed = false,
    this.printForms = const <PrintForm>[],
  });

  /// Position of the article inside its document (0-based).
  final int index;
  final String docId;
  final String number;
  final String text;

  /// Chapter titles from the top of the document down, e.g.
  /// `['الكتاب الأول: الزواج', 'القسم الثاني: الأهلية والوالية والصداق']`.
  final List<String> chapterPath;
  final String? amendmentNote;

  /// The page of the source PDF this article is printed on, when the extract
  /// knows it. Null for a text extracted without page marks, and the page line
  /// on المادة is then not drawn rather than made up.
  final int? page;
  final bool repealed;

  /// Words the page prints broken and the text carries whole. Empty for most
  /// articles, which is the normal case.
  final List<PrintForm> printForms;

  bool get isEmpty => text.trim().isEmpty;

  /// The key older builds stored a bookmark under. Still read, so a saved
  /// article from an earlier install is not lost, but never written again.
  String get key => '$docId:$number';

  /// The key a bookmark is stored under now: the text it belongs to, the place
  /// it held when it was saved, a fingerprint of its own words, and the number
  /// it carried then.
  ///
  /// No part of it is the article number alone, because the number is the one
  /// thing that changes: a corrected extract can renumber a row, and a bookmark
  /// keyed on the number would then point at nothing or, worse, at a different
  /// article. The place survives a renumbering, the fingerprint survives an
  /// article inserted above it, and the number survives a corrected body.
  String get stableKey => '$docId#$index@${textFingerprint(text)}#$number';
}

/// A node of the chapter tree. The extract gives each node a keyword
/// (الكتاب / الجزء / القسم / الباب / الفرع), a label (`الباب الثاني`), a name
/// (`الحريات والحقوق الأساسية`) and a title combining the two.
class ChapterNode {
  ChapterNode({
    required this.level,
    required this.keyword,
    required this.label,
    required this.name,
    required this.title,
    required this.hasTitle,
    required this.path,
  });

  final int level;
  final String keyword;
  final String label;
  final String name;
  final String title;
  final bool hasTitle;

  /// Titles from the root down to and including this node.
  final List<String> path;
  final List<ChapterNode> children = <ChapterNode>[];

  /// Article indexes filed exactly at this node.
  final List<int> articles = <int>[];

  int firstIndex = 1 << 30;
  int lastIndex = -1;

  String get pathKey => path.join('\u0001');
  bool get hasName => name.trim().isNotEmpty;
  bool get hasChildren => children.isNotEmpty;
  int get articleCount =>
      lastIndex >= firstIndex ? lastIndex - firstIndex + 1 : 0;

  /// The heading to show when there is no name to show beside it.
  String get display => hasName ? name : label;
}

/// Where a text comes from, as its own cover page states it. Every field is
/// copied from the cover of the official file the text was extracted from, in
/// the words that cover uses. A field the cover does not state stays empty and
/// is not shown, rather than being filled from another source.
class Provenance {
  const Provenance({
    this.law = '',
    this.dahir = '',
    this.consolidation = '',
    this.bulletin = '',
    this.sourceName = '',
    this.sourceUrl = '',
    this.sourceCopy = '',
  });

  /// The law or code itself, e.g. `القانون رقم 65.99 المتعلق بمدونة الشغل`.
  final String law;

  /// The dahir that enacted it, with its date.
  final String dahir;

  /// `صيغة محينة بتاريخ 22 غشت 2024`, when the cover states one.
  final String consolidation;

  /// The Bulletin Officiel issue, when the cover states one.
  final String bulletin;
  final String sourceName;
  final String sourceUrl;

  /// How the shipped copy was obtained, when it is not the file the official
  /// source serves today.
  final String sourceCopy;

  bool get isEmpty =>
      law.isEmpty &&
      dahir.isEmpty &&
      consolidation.isEmpty &&
      bulletin.isEmpty &&
      sourceUrl.isEmpty;

  /// The discreet line under a text's own header: the edition, never a count.
  String get editionLine => <String>[
    dahir,
    consolidation,
    bulletin,
  ].where((String s) => s.isNotEmpty).join(' · ');

  static Provenance fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return const Provenance();
    String s(String k) => (raw[k] ?? '').toString().trim();
    return Provenance(
      law: s('law'),
      dahir: s('dahir'),
      consolidation: s('consolidation'),
      bulletin: s('bulletin'),
      sourceName: s('source_name'),
      sourceUrl: s('source_url'),
      sourceCopy: s('source_copy'),
    );
  }
}

class LibraryDocument {
  LibraryDocument({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.articleTerm,
    required this.instrument,
    required this.consolidationDate,
    required this.sourceUrl,
    required this.sourceNote,
    required this.provenance,
    this.inForceFrom = '',
    this.inForceBasis = '',
    this.inForceNote = '',
    this.inForceTo = '',
    this.status = '',
    this.articlesBase = 0,
    this.preambleTitle = '',
    this.preamble = const <String>[],
    required this.articles,
    required this.chapters,
    required this.articleNode,
    required this.unfiled,
    required this.normalizedText,
    required this.normalizedNumber,
  });

  final String id;

  /// The law's printed name, exactly as the page prints it.
  final String title;

  /// The name a library row paints. The printed name when the law has a short
  /// one, and the one law whose printed name is too long for a row carries its
  /// own: «المسطرة المدنية» on the card, «قانون رقم 58.25 يتعلق بالمسطرة
  /// المدنية» everywhere the text itself is headed.
  final String shortTitle;

  /// الفصل for the constitution and the criminal code, المادة for the codes.
  final String articleTerm;
  final String instrument;
  final String consolidationDate;
  final String sourceUrl;
  final String sourceNote;
  final Provenance provenance;

  /// The day the law took effect, as `yyyy-mm-dd`, when the record states one.
  /// Empty for a law whose record says nothing, so the page shows no row rather
  /// than a guessed date.
  final String inForceFrom;

  /// What the date rests on, e.g. `المادة 643`. Shown beneath the date.
  final String inForceBasis;

  /// What else changed on that day, e.g. the repeal of the code it replaced.
  final String inForceNote;

  /// The last day the text was in force, as `yyyy-mm-dd`, when it has been
  /// repealed. Empty for a text that is still in force.
  final String inForceTo;

  /// `repealed` for a text that has been repealed as a whole. Empty otherwise.
  /// A whole repealed text keeps its bodies: the reader opens it to look things
  /// up beside the text that replaced it, so the pages must still read.
  final String status;

  bool get repealed => status == 'repealed';

  /// The number of articles the ministry's own numbering runs to, without the
  /// inserted sub-articles (`articles_base` in the extract's diagnostics). The
  /// criminal code is 612 by that numbering and 722 as stored entries, because
  /// the extra 110 are sub-articles such as الفصل 218-4-1.
  final int articlesBase;

  /// The heading the extract gives the preamble (`title` in the file). The
  /// ministry PDF prints تصدير for the constitution; the file carries the word,
  /// so the app reads it rather than hardcoding it, and only falls back to the
  /// printed word when the extract leaves the title out.
  final String preambleTitle;

  /// The word the ministry PDF prints above the preamble, used when the extract
  /// carries no title.
  static const String defaultPreambleHeading = 'تصدير';

  /// The text's preamble: the paragraphs that run before the first numbered
  /// article. Empty for a text that has none.
  final List<String> preamble;

  String get preambleHeading =>
      preambleTitle.trim().isNotEmpty ? preambleTitle.trim() : defaultPreambleHeading;
  final List<Article> articles;

  /// Top-level chapter nodes.
  final List<ChapterNode> chapters;

  /// Chapter node of each article, by article index; null when the extract
  /// left the article before the first heading.
  final Map<int, ChapterNode> articleNode;

  /// Articles that sit before the first book heading.
  final List<int> unfiled;

  final List<Normalized> normalizedText;
  final List<String> normalizedNumber;

  bool get hasPreamble => preamble.isNotEmpty;

  int get year {
    if (consolidationDate.length >= 4) {
      return int.tryParse(consolidationDate.substring(0, 4)) ?? 0;
    }
    // A text published as printed, never consolidated, states no consolidation
    // date. Its year is then the one its own Bulletin issue carries, so the
    // card and the edition line still agree.
    final String edition =
        provenance.bulletin.isNotEmpty ? provenance.bulletin : provenance.consolidation;
    final RegExpMatch? m = RegExp(r'(19|20)[0-9]{2}').firstMatch(edition);
    return m == null ? 0 : int.parse(m.group(0)!);
  }

  /// The count the ministry's numbering gives, which is the one the design's
  /// home rows show: `612 فصلاً وفروعها`, not the 722 stored entries.
  int get numberedCount => articlesBase > 0 ? articlesBase : articles.length;

  /// `180 فصلاً` / `589 مادة`, in the form Arabic wants for that number.
  String get countLabel => articleTerm == 'المادة'
      ? articlesCount(numberedCount)
      : chaptersCount(numberedCount);

  /// The home row's second line: the count, with the sub-articles called out
  /// when the stored entries outnumber the numbering.
  String get libraryCountLabel {
    final String label = countLabel;
    // A volume whose inserted articles are printed as مكرر says so on the card,
    // so a reader can see they are in: «110 فصلاً و24 مكرراً». The criminal
    // volume numbers its inserts with a hyphen and keeps «وفروعها».
    final int repeated = articles.where((Article a) => a.number.contains('مكرر')).length;
    final int inserted = articles.length - numberedCount;
    if (repeated > 0 && inserted > 0 && numberedCount > 0) {
      // The whole count is written out rather than pluralised: the inserted
      // articles are what the reader is being told about, and «110 فصلاً» is the
      // form the page uses, which the plural rule gets wrong at 110.
      final String term = articleTerm == 'المادة' ? 'مادة' : 'فصلاً';
      return '$numberedCount $term و$inserted مكرراً';
    }
    if (articles.length > numberedCount) return '$label وفروعها';
    return label;
  }

  /// `المملكة المغربية · 2011`: the year of the edition this app carries, with
  /// no article count. A count here would invite a comparison between texts
  /// whose numbering includes inserted articles, and the card does not need it.
  String get metaLine =>
      year > 0 ? 'المملكة المغربية · $year' : 'المملكة المغربية';

  ChapterNode? nodeOf(Article a) => articleNode[a.index];

  /// The document's own contents node: a synthetic root that holds the
  /// top-level chapters, so one screen serves both the library row and a
  /// chapter.
  ChapterNode get contentsRoot => ChapterNode(
    level: 0,
    keyword: '',
    label: title,
    name: '',
    title: title,
    hasTitle: false,
    path: const <String>[],
  )..children.addAll(topChapters);

  /// Chapter nodes proper, without the group that holds the articles which
  /// sit before the first heading.
  List<ChapterNode> get topChapters =>
      chapters.where((ChapterNode n) => n.level > 0).toList(growable: false);

  /// `الباب الثاني`, or the document title for an article with no heading.
  String labelFor(Article a) => nodeOf(a)?.label ?? title;

  /// `الحريات والحقوق الأساسية`, empty when the heading has no name.
  String nameFor(Article a) => nodeOf(a)?.name ?? '';

  /// The small line under a result card: `الحريات والحقوق الأساسية · الدستور`
  String breadcrumbFor(Article a) {
    final ChapterNode? node = nodeOf(a);
    if (node == null) return title;
    if (node.hasName) return '${node.name} · $title';
    final ChapterNode? parent = node.path.length > 1
        ? _nodeByPath(node.path.sublist(0, node.path.length - 1))
        : null;
    if (parent != null && parent.hasName) return '${parent.name} · $title';
    return title;
  }

  ChapterNode? _nodeByPath(List<String> path) {
    final String key = path.join('\u0001');
    ChapterNode? found;
    void walk(ChapterNode n) {
      if (found != null) return;
      if (n.pathKey == key) {
        found = n;
        return;
      }
      for (final ChapterNode c in n.children) {
        walk(c);
      }
    }

    for (final ChapterNode n in chapters) {
      walk(n);
    }
    return found;
  }
}


/// A short fingerprint of an article's own words: FNV-1a over the text with
/// whitespace collapsed. Used to recognise an article after its row has moved,
/// so it is deliberately cheap and does not need to be cryptographic.
String textFingerprint(String text) {
  int hash = 0x811c9dc5;
  int lastWasSpace = 0;
  for (final int c in text.runes) {
    if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D) {
      if (lastWasSpace == 1) continue;
      lastWasSpace = 1;
    } else {
      lastWasSpace = 0;
    }
    hash ^= c;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
