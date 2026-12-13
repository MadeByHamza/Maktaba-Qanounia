import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../shell_scope.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'chapter_screen.dart';
import 'provenance_screen.dart';

/// The library: search, the four texts, continue reading, table of contents.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _tocKey = GlobalKey();

  void _select(LibraryDocument d) {
    AppScope.read(context).setCurrentDoc(d.id);
    final BuildContext? target = _tocKey.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
        alignment: 0.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final LibraryDocument doc = state.currentDoc;
    final Article? resume = state.continueReading(doc);

    // SafeArea, bottom false: the list clears the status bar and stops drawing
    // under it, while the nav bar already handles the bottom inset.
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 130),
        children: <Widget>[
          const PageBar(title: 'المكتبة'),
          const SizedBox(height: 22),
          SearchPill(
            hint: 'ابحث في المكتبة',
            onTap: () => ShellScope.of(context).selectTab(1),
          ),
          const SizedBox(height: 26),
          const SectionHeader(label: 'النصوص القانونية'),
          const SizedBox(height: 12),
          for (final LibraryDocument d in state.library.documents) ...<Widget>[
            _DocumentCard(
              doc: d,
              selected: d.id == doc.id,
              onTap: () => _select(d),
            ),
            const SizedBox(height: 12),
          ],
          _ProvenanceRow(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (BuildContext _) =>
                    ProvenanceScreen(documents: state.library.documents),
              ),
            ),
          ),
          if (resume != null) ...<Widget>[
            const SizedBox(height: 14),
            const SectionHeader(label: 'تابع القراءة'),
            const SizedBox(height: 12),
            _ContinueCard(doc: doc, article: resume),
          ],
          const SizedBox(height: 14),
          SectionHeader(
            key: _tocKey,
            label: 'فهرس ${doc.title}',
            trailing: _chapterCountLabel(doc),
          ),
          const SizedBox(height: 12),
          _TocCard(doc: doc),
        ],
      ),
    );
  }

  String _chapterCountLabel(LibraryDocument doc) {
    final List<ChapterNode> tops = doc.topChapters;
    if (tops.isEmpty) return '';
    const Map<String, String> units = <String, String>{
      'الكتاب': 'كتاباً',
      'الباب': 'باباً',
      'الجزء': 'جزءاً',
      'القسم': 'قسماً',
      'الفرع': 'فرعاً',
    };
    // A section that sits before the first book (مبادئ عامة in the criminal
    // code) is its own row but not a book, so count by the dominant keyword.
    final Map<String, int> tally = <String, int>{};
    for (final ChapterNode n in tops) {
      tally[n.keyword] = (tally[n.keyword] ?? 0) + 1;
    }
    String best = tops.first.keyword;
    for (final MapEntry<String, int> e in tally.entries) {
      if (e.value > (tally[best] ?? 0)) best = e.key;
    }
    return '${tally[best] ?? tops.length} ${units[best] ?? 'باباً'}';
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({
    required this.doc,
    required this.selected,
    required this.onTap,
  });

  final LibraryDocument doc;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: CardBox(
        padding: const EdgeInsets.all(9),
        child: TintBox(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 12, 14),
          color: Tokens.tint,
          child: Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Tokens.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  size: 23,
                  color: Tokens.accent,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      doc.title,
                      style: tDocTitle,
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doc.metaLine,
                      style: tMeta,
                      textAlign: TextAlign.start,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, size: 18, color: Tokens.ink3),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.doc, required this.article});

  final LibraryDocument doc;
  final Article article;

  @override
  Widget build(BuildContext context) {
    final int position = article.index + 1;
    final double fraction = position / doc.articles.length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openArticle(context, doc, article.index),
      child: CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: <Widget>[
            NumberBadge(number: article.number, size: 48, fontSize: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${doc.articleTerm} ${article.number}',
                    style: tCardTitle,
                    textAlign: TextAlign.start,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doc.labelFor(article),
                    style: tMeta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 66,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '$position / ${doc.articles.length}',
                    style: tMeta,
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(height: 7),
                  _Progress(fraction: fraction),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 18, color: Tokens.ink3),
          ],
        ),
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        const double knob = 8;
        final double width = constraints.maxWidth;
        final double x = (width - knob) * fraction.clamp(0.0, 1.0);
        return SizedBox(
          height: knob,
          width: width,
          child: Stack(
            children: <Widget>[
              Align(
                alignment: Alignment.center,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: Tokens.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Positioned(
                left: x,
                top: 0,
                child: Container(
                  width: knob,
                  height: knob,
                  decoration: const BoxDecoration(
                    color: Tokens.accent,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TocCard extends StatelessWidget {
  const _TocCard({required this.doc});

  final LibraryDocument doc;

  @override
  Widget build(BuildContext context) {
    final List<ChapterNode> rows = doc.chapters;
    return CardBox(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: <Widget>[
          for (int i = 0; i < rows.length; i++) ...<Widget>[
            if (i > 0)
              const Divider(height: 1, thickness: 1, color: Tokens.divider),
            _TocRow(
              key: ValueKey<String>('toc-${rows[i].path.join('/')}'),
              doc: doc,
              node: rows[i],
            ),
          ],
        ],
      ),
    );
  }
}

class _TocRow extends StatelessWidget {
  const _TocRow({super.key, required this.doc, required this.node});

  final LibraryDocument doc;
  final ChapterNode node;

  @override
  Widget build(BuildContext context) {
    final String subtitle = node.hasName
        ? node.name
        : rangeLabel(doc, node.firstIndex, node.lastIndex);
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
                    subtitle,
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

/// The way in to the provenance screen: one discreet row under the four texts.
class _ProvenanceRow extends StatelessWidget {
  const _ProvenanceRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Tokens.cardRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              children: <Widget>[
                const Icon(Icons.info_outline, size: 18, color: Tokens.ink3),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'بيانات النشر والمصادر',
                    style: tMeta,
                    textAlign: TextAlign.start,
                  ),
                ),
                const Icon(Icons.chevron_left, size: 20, color: Tokens.ink3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
