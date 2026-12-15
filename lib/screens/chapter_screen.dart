import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../edition_notice.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'preamble_screen.dart';

/// One chapter: its heading, its sub-sections and its articles.
///
/// Emerald chrome, the chapter's own heading on a card, and the articles in one
/// ivory list. A root node (level 0) lists the document's top-level chapters,
/// which is how a text opens from the library.
class ChapterScreen extends StatelessWidget {
  const ChapterScreen({super.key, required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  bool get _isRoot => node.level == 0;

  /// The heading over the child sections. The four older texts stop at four
  /// levels, so their child lists keep the words the artboards use. The
  /// obligations code goes deeper, and what sits at those depths is an inline
  /// heading inside the section above it, not a new «قسم», so the heading says
  /// so instead of miscounting it.
  String get _sectionsLabel {
    if (_isRoot) return 'الأبواب';
    for (final ChapterNode c in node.children) {
      if (c.level > 4) return 'العناوين';
    }
    return 'الأقسام';
  }

  @override
  Widget build(BuildContext context) {
    // A branch whose whole subtree holds no article is dropped rather than
    // listed as «لا فصول»: the 1974 code nests deeply and prints headings that
    // carry nothing at this level, and a reader should not walk into them.
    final List<ChapterNode> sections = <ChapterNode>[
      for (final ChapterNode c in node.children)
        if (c.articleCount > 0) c,
    ];
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          children: <Widget>[
            PageBar(
              title: doc.title,
              start: RoundButton(
                icon: Icons.chevron_left,
                tooltip: 'رجوع',
                color: Tokens.hairOnDark,
                foreground: Tokens.ivory,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 16),
            // On the contents of the text itself, before any chapter is opened.
            if (_isRoot && editionNoticeFor(doc.id) != null) ...<Widget>[
              EditionNotice(
                text: editionNoticeFor(doc.id)!,
                ink: Tokens.ivory,
                background: Tokens.card,
                border: Tokens.gold,
              ),
              const SizedBox(height: 14),
            ],
            if (!_isRoot) ...<Widget>[
              _ChapterHeading(doc: doc, node: node),
              const SizedBox(height: 18),
            ],
            if (_isRoot && doc.hasPreamble) ...<Widget>[
              // The preamble comes before the first book, so it opens the table
              // of contents, in its own card so it does not read as a chapter.
              IvoryCard(child: _PreambleRow(doc: doc)),
              const SizedBox(height: 18),
            ],
            if (sections.isNotEmpty) ...<Widget>[
              SectionHeading(
                label: _sectionsLabel,
                trailing: Text('${sections.length}', style: tGoldOnDark),
              ),
              const SizedBox(height: 10),
              IvoryCard(
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < sections.length; i++) ...<Widget>[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: Tokens.dividerIvory,
                        ),
                      _SectionRow(
                        // The path alone can repeat: the 1974 code prints a
                        // «الفرع الأول» under two different أبواب, and two empty
                        // branches share the sentinel first index. The row's
                        // place in the list is unique by construction.
                        key: ValueKey<String>('section-$i-${sections[i].pathKey}'),
                        doc: doc,
                        node: sections[i],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
            ],
            if (node.articles.isNotEmpty) ...<Widget>[
              SectionHeading(
                label: doc.articleTerm == 'المادة' ? 'المواد' : 'الفصول',
                trailing: Text(
                  countLabelFor(doc, node.articles.length),
                  style: tGoldOnDark,
                ),
              ),
              const SizedBox(height: 10),
              IvoryCard(
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < node.articles.length; i++) ...<Widget>[
                      if (i > 0)
                        Divider(
                          height: 1,
                          thickness: 1,
                          color: Tokens.dividerIvory,
                        ),
                      _ArticleRow(
                        key: ValueKey<String>(
                          'article-${doc.articles[node.articles[i]].number}',
                        ),
                        doc: doc,
                        index: node.articles[i],
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (node.articles.isEmpty && sections.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: IvoryCard(
                  padding: const EdgeInsets.all(18),
                  child: Text(
                    'لا فصول تحت هذا العنوان.',
                    textAlign: TextAlign.start,
                    style: ui(UiStep.body, color: Tokens.ink2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChapterHeading extends StatelessWidget {
  const _ChapterHeading({required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(Tokens.cardRadius),
        border: Border.all(color: Tokens.gold),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (node.label.trim().isNotEmpty &&
              node.label.trim() != node.display.trim())
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Tokens.accent,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Tokens.controlBorder),
              ),
              // On the emerald chip the gold that reads is the accent's light
              // gold, not the dark gold meant for a light ground: the dark one
              // was 1.6:1 on this chip, which is not readable.
              child: Text(node.label,
                  style: tGoldOnDark.copyWith(color: Tokens.onAccent)),
            ),
          const SizedBox(height: 12),
          Text(
            node.display,
            textAlign: TextAlign.start,
            style: amiri(26, color: Tokens.ivory, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            rangeLabel(doc, node.firstIndex, node.lastIndex),
            textAlign: TextAlign.start,
            style: tGoldOnDark.copyWith(color: Tokens.mutedOnDark),
          ),
          if (doc.provenance.editionLine.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              doc.provenance.editionLine,
              textAlign: TextAlign.start,
              style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.6),
            ),
          ],
        ],
      ),
    );
  }
}

class _PreambleRow extends StatelessWidget {
  const _PreambleRow({required this.doc});

  final LibraryDocument doc;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const ValueKey<String>('preamble-row'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => PreambleScreen(doc: doc),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(doc.preambleHeading, style: tCardTitle),
                    const SizedBox(height: 2),
                    Text(
                      'قبل الفصل 1',
                      style: tMetaDark.copyWith(fontSize: UiStep.meta),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: Tokens.goldOnIvory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({super.key, required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ChapterScreen(doc: doc, node: node),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // A deep node carries its own inline heading as both its
                    // label and its title; printing it twice reads as a fault.
                    if (node.label.trim() != node.display.trim()) ...<Widget>[
                      Text(
                        node.label,
                        textAlign: TextAlign.start,
                        style: ui(UiStep.meta, color: Tokens.goldOnIvory),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      node.display,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: tRowTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                countLabelFor(doc, node.articleCount),
                style: tMetaDark.copyWith(fontSize: UiStep.meta),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: Tokens.goldOnIvory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArticleRow extends StatelessWidget {
  const _ArticleRow({super.key, required this.doc, required this.index});

  final LibraryDocument doc;
  final int index;

  @override
  Widget build(BuildContext context) {
    final Article article = doc.articles[index];
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (BuildContext _) => ArticleScreen(doc: doc, index: index),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: <Widget>[
              Container(
                constraints: const BoxConstraints(minWidth: 44),
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Tokens.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Tokens.hairOnIvory),
                ),
                child: Text(
                  displayNumber(article.number),
                  style: ui(
                    13,
                    weight: FontWeight.w600,
                    color: Tokens.goldOnIvory,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  article.repealed
                      ? 'ملغى — نُسخ هذا ${doc.articleTerm}'
                      : displayText(article.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: article.repealed
                      ? ui(UiStep.label, color: Tokens.ink2)
                      : amiri(17, color: Tokens.ink, height: 1.6),
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: Tokens.goldOnIvory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
