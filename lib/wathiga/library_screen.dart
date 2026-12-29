/// المكتبة: every text the app ships, counted.
library;

import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../counts.dart';
import '../library.dart';
import '../models.dart';
import 'tokens.dart';
import 'widgets.dart';

class WLibraryScreen extends StatelessWidget {
  const WLibraryScreen({super.key, required this.state, this.onOpenDoc, this.onOpenSearch});

  final AppState state;
  final ValueChanged<LibraryDocument>? onOpenDoc;
  final VoidCallback? onOpenSearch;

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(state.appearance);
    final List<LibraryDocument> docs = state.library.documents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(t: t, title: 'المكتبة', meta: documentsCount(docs.length)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                WSearchField(t: t, hint: 'بحث في النصوص والمواد', onTap: onOpenSearch),
                const SizedBox(height: 10),
                for (final LibraryDocument d in docs)
                  GestureDetector(
                    onTap: onOpenDoc == null ? null : () => onOpenDoc!(d),
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.5),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              kDocLabels[d.id] ?? d.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: wlaw(18, color: t.ink, height: 1.5),
                            ),
                          ),
                          const SizedBox(width: 12),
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
