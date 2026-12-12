/// Data model for the four texts, as delivered in the JSON extracts.
library;

import 'arabic.dart';

class Article {
  Article({
    required this.index,
    required this.docId,
    required this.number,
    required this.text,
    required this.chapterPath,
    this.amendmentNote,
    this.repealed = false,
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
  final bool repealed;

  bool get isEmpty => text.trim().isEmpty;

  /// Stable key used for bookmarks and reading progress.
  String get key => '$docId:$number';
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
  int get articleCount => lastIndex >= firstIndex ? lastIndex - firstIndex + 1 : 0;

  /// The heading to show when there is no name to show beside it.
  String get display => hasName ? name : label;
}

class LibraryDocument {
  LibraryDocument({
    required this.id,
    required this.title,
    required this.articleTerm,
    required this.instrument,
    required this.consolidationDate,
    required this.sourceUrl,
    required this.sourceNote,
    required this.articles,
    required this.chapters,
    required this.articleNode,
    required this.unfiled,
    required this.normalizedText,
    required this.normalizedNumber,
  });

  final String id;
  final String title;

  /// الفصل for the constitution and the criminal code, المادة for the codes.
  final String articleTerm;
  final String instrument;
  final String consolidationDate;
  final String sourceUrl;
  final String sourceNote;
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

  int get year {
    if (consolidationDate.length >= 4) {
      return int.tryParse(consolidationDate.substring(0, 4)) ?? 0;
    }
    return 0;
  }

  /// `180 فصلاً` / `589 مادة`
  String get countLabel =>
      '${articles.length} ${articleTerm == 'المادة' ? 'مادة' : 'فصلاً'}';

  /// `المملكة المغربية · 2011 · 180 فصلاً`
  String get metaLine => 'المملكة المغربية · $year · $countLabel';

  ChapterNode? nodeOf(Article a) => articleNode[a.index];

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
    final ChapterNode? parent = node.path.length > 1 ? _nodeByPath(node.path.sublist(0, node.path.length - 1)) : null;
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
