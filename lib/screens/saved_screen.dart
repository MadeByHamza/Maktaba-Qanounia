import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';

/// Saved articles, newest first, with an empty state.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final List<Article> saved = state.savedArticles;

    // SafeArea, bottom false: the list clears the status bar and stops drawing
    // under it, while the nav bar already handles the bottom inset.
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 18, 14, 130),
        children: <Widget>[
          const PageBar(title: 'المحفوظات'),
          const SizedBox(height: 26),
          Text('الفصول المحفوظة', style: tHeading, textAlign: TextAlign.start),
          const SizedBox(height: 6),
          Text(
            'ارجع إلى الفصول التي حفظتها.',
            style: tMetaDark,
            textAlign: TextAlign.start,
          ),
          const SizedBox(height: 18),
          if (saved.isEmpty)
            const _EmptyState()
          else
            for (final Article a in saved) ...<Widget>[
              _SavedCard(article: a, doc: state.docOf(a)),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Tokens.tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bookmark_border,
              size: 28,
              color: Tokens.accent,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد فصول محفوظة بعد',
            style: tCardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'اضغط أيقونة الحفظ أعلى أي فصل ليظهر هنا.',
            style: tMeta,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.article, required this.doc});

  final Article article;
  final LibraryDocument doc;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final String body = article.repealed
        ? 'نُسخ هذا ${doc.articleTerm}'
        : displayText(article.text);
    final String chapter = doc.labelFor(article);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openArticle(context, doc, article.index),
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Tokens.tint,
                    borderRadius: BorderRadius.circular(Tokens.badgeRadius),
                  ),
                  child: Column(
                    children: <Widget>[
                      Text(
                        doc.articleTerm,
                        style: tLabel.copyWith(
                          color: Tokens.accentSoft,
                          fontSize: 10.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        article.number,
                        style: tNumberBadge.copyWith(
                          fontSize: 19,
                          color: Tokens.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => state.toggleSaved(article),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: const BoxDecoration(
                      color: Tokens.tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.bookmark,
                      size: 17,
                      color: Tokens.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${doc.title} · $chapter',
              style: tMeta,
              textAlign: TextAlign.start,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: naskh(16.5, height: 1.7),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ),
    );
  }
}
