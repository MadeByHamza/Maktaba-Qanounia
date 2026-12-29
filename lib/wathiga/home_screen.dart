/// الرئيسية: what you were reading, then the texts you opened last.
library;

import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../counts.dart';
import '../library.dart';
import '../models.dart';
import 'tokens.dart';
import 'widgets.dart';

/// The first sentence of an article, which is what the continue-reading block
/// shows: enough to recognise where you stopped, short of the whole page.
String firstSentence(String text) {
  final String tidy = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  final int dot = tidy.indexOf('.');
  if (dot > 0 && dot < 160) return tidy.substring(0, dot + 1);
  return tidy;
}

class WHomeScreen extends StatelessWidget {
  const WHomeScreen({
    super.key,
    required this.state,
    this.onOpenSearch,
    this.onOpenDoc,
    this.onOpenReading,
  });

  final AppState state;
  final VoidCallback? onOpenSearch;
  final ValueChanged<LibraryDocument>? onOpenDoc;
  final ValueChanged<Article>? onOpenReading;

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(state.appearance);
    final Library lib = state.library;
    final int texts = lib.documents.length;
    final int total = lib.documents.fold<int>(0, (int s, LibraryDocument d) => s + d.articles.length);
    final LibraryDocument doc = state.currentDoc;
    final Article article = state.continueReading(doc) ?? doc.articles.first;

    final List<LibraryDocument> opened = <LibraryDocument>[
      for (final String id in state.recentDocIds)
        if (id != doc.id && lib.documents.any((LibraryDocument d) => d.id == id)) lib.byId(id),
    ];
    final bool hasOpened = opened.isNotEmpty;
    final List<LibraryDocument> rows = hasOpened
        ? opened.take(6).toList()
        : lib.documents.where((LibraryDocument d) => d.id != doc.id).take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(
          t: t,
          title: 'المكتبة القانونية',
          titleSize: 19,
          meta: '${documentsCount(texts)} · ${articlesCount(total)}',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                WSearchField(t: t, hint: 'بحث في النصوص والمواد', onTap: onOpenSearch),
                Padding(
                  padding: const EdgeInsets.only(top: 26),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: WRedMark(t: t, label: 'تابع القراءة', width: 24),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: GestureDetector(
                    onTap: onOpenReading == null ? null : () => onOpenReading!(article),
                    behavior: HitTestBehavior.opaque,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Text(kDocLabels[doc.id] ?? doc.title, style: wlaw(19, color: t.ink, height: 1.4)),
                            const Spacer(),
                            Text(
                              '${doc.articleTerm} ${displayNumber(article.number)} من ${doc.numberedCount}',
                              style: wui(9.5, color: t.muted, height: 1.4),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 7),
                          child: Text(
                            firstSentence(article.text),
                            textAlign: TextAlign.right,
                            style: wlaw(14.5, color: t.muted, height: 1.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                WHair(t: t),
                Padding(
                  padding: const EdgeInsets.only(top: 34),
                  child: Text(
                    hasOpened ? 'آخر ما فتحت' : 'النصوص',
                    style: wui(9, color: t.muted, height: 1.2, letterSpacing: 1),
                  ),
                ),
                const SizedBox(height: 4),
                for (final LibraryDocument d in rows)
                  GestureDetector(
                    onTap: onOpenDoc == null ? null : () => onOpenDoc!(d),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(kDocLabels[d.id] ?? d.title, style: wlaw(17, color: t.ink, height: 1.5)),
                          const Spacer(),
                          Text(d.libraryCountLabel, textDirection: TextDirection.rtl, style: wui(9.5, color: t.muted, height: 1.4)),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 58 + 22),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
