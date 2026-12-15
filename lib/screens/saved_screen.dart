import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../app_state.dart';
import '../models.dart';
import '../counts.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';

/// Saved articles, newest first, on the ivory ground under the emerald chrome.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final List<Article> saved = state.savedArticles;

    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          children: <Widget>[
            Text('المحفوظات', textAlign: TextAlign.start, style: aPageTitle),
            const SizedBox(height: 6),
            Text(
              saved.isEmpty
                  ? 'ارجع إلى الفصول التي حفظتها.'
                  : savedCount(saved.length),
              textAlign: TextAlign.start,
              style: tGoldOnDark.copyWith(color: Tokens.mutedOnDark),
            ),
            const SizedBox(height: 18),
            if (saved.isEmpty)
              const _EmptyState()
            else
              IvoryCard(
                child: Column(
                  children: <Widget>[
                    for (int i = 0; i < saved.length; i++) ...<Widget>[
                      if (i > 0)
                        Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                      _SavedRow(article: saved[i], doc: state.docOf(saved[i])),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SavedRow extends StatelessWidget {
  const _SavedRow({required this.article, required this.doc});

  final Article article;
  final LibraryDocument doc;

  @override
  Widget build(BuildContext context) {
    final int index = doc.articles.indexWhere((Article a) => a.key == article.key);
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
                  // The paper a card is made of, not the text colour: ivory is
                  // the ink in the light appearance, so a badge filled with it
                  // put dark gold on dark green at 2.5:1, and on near-white with
                  // pale gold in the dark appearance at 1.5:1.
                  color: Tokens.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Tokens.hairOnIvory),
                ),
                child: Text(displayNumber(article.number),
                    style: ui(UiStep.label, weight: FontWeight.w600, color: Tokens.goldOnIvory)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(doc.shortTitle, textAlign: TextAlign.start, style: ui(UiStep.meta, color: Tokens.goldOnIvory)),
                    const SizedBox(height: 2),
                    Text(
                      displayText(article.text),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: amiri(17, color: Tokens.ink, height: 1.6),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: Tokens.goldOnIvory),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: <Widget>[
          StarOrnament(size: 44, color: Tokens.gold, strokeWidth: 1.2),
          const SizedBox(height: 18),
          Text('لا محفوظات بعد', textAlign: TextAlign.center, style: amiri(22, color: Tokens.ivory)),
          const SizedBox(height: 6),
          Text(
            'اضغط حفظ في أي فصل ليبقى هنا.',
            textAlign: TextAlign.center,
            style: ui(UiStep.label, color: Tokens.mutedOnDark, height: 1.6),
          ),
        ],
      ),
    );
  }
}
