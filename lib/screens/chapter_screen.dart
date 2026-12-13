import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';

/// One chapter: its header card, its sub-sections and its articles.
class ChapterScreen extends StatelessWidget {
  const ChapterScreen({super.key, required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  @override
  Widget build(BuildContext context) {
    final String title = node.display;
    final String? chip = node.level > 0 ? node.label : null;

    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 130),
          children: <Widget>[
            PageBar(
              title: doc.title,
              start: CircleButton(
                icon: Icons.chevron_left,
                tooltip: 'رجوع',
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 18),
            CardBox(
              padding: const EdgeInsets.all(9),
              child: TintBox(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (chip != null) ...<Widget>[
                      ChipLabel(text: chip, bg: Tokens.card, fg: Tokens.ink2),
                      const SizedBox(height: 14),
                    ],
                    Text(
                      title,
                      style: tDocTitle.copyWith(fontSize: 24),
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rangeLabel(doc, node.firstIndex, node.lastIndex),
                      style: tMeta,
                      textAlign: TextAlign.start,
                    ),
                    // The edition, from the cover of the official file. No count
                    // here on purpose: the numbering includes inserted articles,
                    // so a total would invite an argument this line cannot settle.
                    if (doc.provenance.editionLine.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        doc.provenance.editionLine,
                        style: tMeta.copyWith(
                          fontSize: 11.5,
                          color: Tokens.ink3,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (node.children.isNotEmpty) ...<Widget>[
              const SizedBox(height: 24),
              SectionHeader(
                label: 'الأقسام',
                trailing: '${node.children.length}',
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < node.children.length; i++) ...<Widget>[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Tokens.divider,
                        ),
                      _SectionRow(doc: doc, node: node.children[i]),
                    ],
                  ],
                ),
              ),
            ],
            if (node.articles.isEmpty && node.children.isEmpty) ...<Widget>[
              const SizedBox(height: 18),
              CardBox(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                child: Text(
                  'لا توجد فصول تحت هذا العنوان في النص المستخرج.',
                  style: tMetaDark,
                  textAlign: TextAlign.start,
                ),
              ),
            ],
            if (node.articles.isNotEmpty) ...<Widget>[
              const SizedBox(height: 24),
              SectionHeader(
                label: doc.articleTerm == 'المادة' ? 'المواد' : 'الفصول',
                trailing: countLabelFor(doc, node.articles.length),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < node.articles.length; i++) ...<Widget>[
                      if (i > 0)
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Tokens.divider,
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
          ],
        ),
      ),
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openChapter(context, doc, node),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    node.label,
                    style: tRowTitle,
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    node.hasName
                        ? node.name
                        : rangeLabel(doc, node.firstIndex, node.lastIndex),
                    style: tMeta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, size: 18, color: Tokens.ink3),
          ],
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
    final String preview = article.repealed
        ? 'نُسخ هذا ${doc.articleTerm}'
        : (article.isEmpty ? '—' : displayText(article.text));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openArticle(context, doc, index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: <Widget>[
            NumberBadge(number: article.number),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                preview,
                style: article.repealed
                    ? naskh(15.5, height: 1.5, color: Tokens.ink3)
                    : naskh(16, height: 1.5, color: Tokens.ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.start,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18, color: Tokens.ink3),
          ],
        ),
      ),
    );
  }
}

void openChapter(BuildContext context, LibraryDocument doc, ChapterNode node) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext _) => ChapterScreen(doc: doc, node: node),
    ),
  );
}
