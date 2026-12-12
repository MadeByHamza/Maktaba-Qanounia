import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';

/// The reader: one article, previous/next, bookmark.
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.doc, required this.index});

  final LibraryDocument doc;
  final int index;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  late int _index = widget.index;

  LibraryDocument get doc => widget.doc;
  Article get article => doc.articles[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _remember());
  }

  void _remember() {
    if (!mounted) return;
    AppScope.read(context).markRead(doc, article);
  }

  void _go(int delta) {
    final int next = _index + delta;
    if (next < 0 || next >= doc.articles.length) return;
    setState(() => _index = next);
    _remember();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final bool saved = state.isSaved(article);
    final (String head, String? tail) = _chapterParts();

    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: PageBar(
                title: doc.title,
                start: CircleButton(
                  icon: Icons.chevron_left,
                  tooltip: 'رجوع',
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                end: CircleButton(
                  icon: saved ? Icons.bookmark : Icons.bookmark_border,
                  iconColor: saved ? Tokens.accent : Tokens.ink,
                  tooltip: saved ? 'إزالة من المحفوظات' : 'حفظ',
                  onTap: () => state.toggleSaved(article),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                children: <Widget>[
                  _Chips(chapter: head, parent: tail),
                  const SizedBox(height: 12),
                  _ArticleCard(
                    doc: doc,
                    article: article,
                    chapterLabel: head,
                    onToggleSaved: () => state.toggleSaved(article),
                    saved: saved,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
              child: _ReaderBar(
                position: _index + 1,
                total: doc.articles.length,
                onPrevious: _index > 0 ? () => _go(-1) : null,
                onNext: _index < doc.articles.length - 1 ? () => _go(1) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The chapter name and its label, e.g. (الحريات والحقوق الأساسية, الباب الثاني).
  (String, String?) _chapterParts() {
    final ChapterNode? node = doc.nodeOf(article);
    if (node == null) return (doc.title, null);
    if (node.hasName) return (node.name, node.label);
    return (node.label, null);
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.chapter, this.parent});

  final String chapter;
  final String? parent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(
          child: ChipLabel(
            text: chapter,
            bg: Tokens.tint,
            fg: Tokens.accent,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          ),
        ),
        if (parent != null) ...<Widget>[
          const SizedBox(width: 8),
          Flexible(
            child: ChipLabel(
              text: parent!,
              bg: Tokens.card,
              fg: Tokens.ink2,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            ),
          ),
        ],
      ],
    );
  }
}

class _ArticleCard extends StatelessWidget {
  const _ArticleCard({
    required this.doc,
    required this.article,
    required this.chapterLabel,
    required this.saved,
    required this.onToggleSaved,
  });

  final LibraryDocument doc;
  final Article article;
  final String chapterLabel;
  final bool saved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TintBox(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        doc.articleTerm,
                        style: tLabel.copyWith(color: Tokens.accentSoft),
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.visible,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        article.number,
                        style: tBigNumber.copyWith(color: Tokens.accent),
                        textAlign: TextAlign.start,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      chapterLabel,
                      style: tMetaDark,
                      textAlign: TextAlign.start,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 20, 18, 22),
            child: _ArticleBody(doc: doc, article: article),
          ),
        ],
      ),
    );
  }
}

class _ArticleBody extends StatelessWidget {
  const _ArticleBody({required this.doc, required this.article});

  final LibraryDocument doc;
  final Article article;

  @override
  Widget build(BuildContext context) {
    final String? note = article.amendmentNote;
    if (article.repealed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TintBox(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'نُسخ هذا ${doc.articleTerm}',
                  style: ui(15, weight: FontWeight.w600, color: Tokens.accent),
                  textAlign: TextAlign.start,
                ),
                if (note != null && note.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    displayText(note),
                    style: naskh(15, height: 1.7, color: Tokens.ink2),
                    textAlign: TextAlign.start,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'النص ساقط من النسخة الموحدة، ورقمه محفوظ هنا لأن معرفة النسخ معلومة في ذاتها.',
            style: tMeta,
            textAlign: TextAlign.start,
          ),
        ],
      );
    }

    final List<String> paragraphs = <String>[
      for (final String part in splitParagraphs(article.text)) displayText(part),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (int i = 0; i < paragraphs.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: 14),
          Text(
            paragraphs[i],
            style: naskh(19.5, height: 1.8),
            textAlign: TextAlign.start,
          ),
        ],
        if (note != null && note.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: 18),
          Container(height: 1, color: Tokens.divider),
          const SizedBox(height: 14),
          Text('تعديل', style: tLabel.copyWith(color: Tokens.accentSoft), textAlign: TextAlign.start),
          const SizedBox(height: 6),
          Text(
            displayText(note),
            style: naskh(15, height: 1.75, color: Tokens.ink2),
            textAlign: TextAlign.start,
          ),
        ],
      ],
    );
  }
}

class _ReaderBar extends StatelessWidget {
  const _ReaderBar({
    required this.position,
    required this.total,
    this.onPrevious,
    this.onNext,
  });

  final int position;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(29),
        boxShadow: Tokens.navShadow,
      ),
      child: Row(
        children: <Widget>[
          // RTL: the eye enters at the right, so "next" belongs on the left.
          // The mock drew it the other way round; corrected deliberately.
          _BarAction(label: 'السابق', onTap: onPrevious),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F1F4),
              borderRadius: BorderRadius.circular(Tokens.chipRadius),
            ),
            child: Text('$position / $total', style: tMetaDark, textDirection: TextDirection.ltr),
          ),
          const Spacer(),
          _BarAction(label: 'التالي', onTap: onNext),
        ],
      ),
    );
  }
}

class _BarAction extends StatelessWidget {
  const _BarAction({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Text(
            label,
            style: ui(
              14.5,
              weight: FontWeight.w600,
              color: onTap == null ? Tokens.ink3 : Tokens.ink,
            ),
          ),
        ),
      ),
    );
  }
}

void openArticle(BuildContext context, LibraryDocument doc, int index) {
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (BuildContext _) => ArticleScreen(doc: doc, index: index)),
  );
}
