/// المحفوظات: a provisional list, drawn in the same row idiom as البحث while
/// the screen's own design is still being drawn.
library;

import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../counts.dart';
import '../library.dart';
import '../models.dart';
import 'home_screen.dart' show firstSentence;
import 'tokens.dart';
import 'widgets.dart';

class WSavedScreen extends StatelessWidget {
  const WSavedScreen({super.key, required this.state, this.onOpenHit});

  final AppState state;
  final void Function(LibraryDocument doc, Article article)? onOpenHit;

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(state.appearance);
    final List<Article> saved = state.savedArticles;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(t: t, title: 'المحفوظات', meta: savedCount(saved.length)),
        Expanded(
          child: saved.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 0),
                  child: Text(
                    'لا محفوظات بعد. «حفظ» في صفحة المادة يضعها هنا.',
                    textAlign: TextAlign.right,
                    style: wlaw(15, color: t.muted, height: 1.9),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  itemCount: saved.length,
                  itemBuilder: (BuildContext context, int i) {
                    final Article a = saved[i];
                    final LibraryDocument doc = state.docOf(a);
                    final String label = kDocLabels[doc.id] ?? doc.title;
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onOpenHit == null ? null : () => onOpenHit!(doc, a),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              '$label · ${doc.articleTerm} ${displayNumber(a.number)}',
                              textAlign: TextAlign.right,
                              style: wui(9.5, color: t.muted, height: 1.4),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              firstSentence(a.text),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: wlaw(16, color: t.ink, height: 1.95),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
