/// البحث: the field, then the results with the reference in the meta line.
///
/// The article number is plain text here. The box belongs to المادة, where it
/// marks one document; a box repeated down a list would be a decoration doing
/// the row's job.
library;

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../counts.dart';
import '../library.dart';
import '../models.dart';
import 'tokens.dart';
import 'widgets.dart';

class WSearchScreen extends StatefulWidget {
  const WSearchScreen({super.key, required this.state, this.initialQuery, this.onOpenHit});

  final AppState state;
  final String? initialQuery;
  final void Function(LibraryDocument doc, Article article)? onOpenHit;

  @override
  State<WSearchScreen> createState() => _WSearchScreenState();
}

class _WSearchScreenState extends State<WSearchScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery ?? '');
  late final FocusNode _focus = FocusNode();
  late SearchOutcome _outcome = searchLibrary(widget.state.library, widget.initialQuery ?? '');

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _run(String q) {
    setState(() => _outcome = searchLibrary(widget.state.library, q));
  }

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(widget.state.appearance);
    final String q = _controller.text.trim();
    final bool empty = q.isEmpty;
    final List<SearchHit> hits = _outcome.hits;
    final String meta = empty
        ? ''
        : hits.isEmpty
        ? 'لا نتائج'
        : resultsCount(hits.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(t: t, title: 'البحث', meta: meta.isEmpty ? null : meta),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                WSearchField(
                  t: t,
                  clear: empty ? null : () {
                    _controller.clear();
                    _run('');
                  },
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focus,
                      autofocus: false,
                      onChanged: _run,
                      textAlign: TextAlign.right,
                      cursorWidth: 1.2,
                      cursorColor: t.ink,
                      style: wlaw(16, color: t.ink, height: 1.6),
                      decoration: const InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                ),
                if (empty)
                  Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: Text(
                      'اكتب كلمة أو رقم مادة.',
                      textAlign: TextAlign.right,
                      style: wlaw(15, color: t.muted, height: 1.9),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: hits.length,
                      itemBuilder: (BuildContext context, int i) {
                        final SearchHit hit = hits[i];
                        final Article a = hit.article;
                        final String label = kDocLabels[hit.doc.id] ?? hit.doc.title;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: widget.onOpenHit == null ? null : () => widget.onOpenHit!(hit.doc, a),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  '$label · ${hit.doc.articleTerm} ${displayNumber(a.number)}',
                                  textAlign: TextAlign.right,
                                  style: wui(9.5, color: t.muted, height: 1.4),
                                ),
                                const SizedBox(height: 6),
                                Text.rich(
                                  TextSpan(
                                    children: highlight(a.text, q, t),
                                  ),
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
            ),
          ),
        ),
      ],
    );
  }
}

/// The query, marked with the neutral step rather than a colour.
List<TextSpan> highlight(String text, String query, WTokens t) {
  final String tidy = text.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (query.isEmpty) return <TextSpan>[TextSpan(text: tidy)];
  final String q = query.trim();
  final List<TextSpan> out = <TextSpan>[];
  int from = 0;
  while (true) {
    final int at = tidy.indexOf(q, from);
    if (at < 0) break;
    if (at > from) out.add(TextSpan(text: tidy.substring(from, at)));
    out.add(TextSpan(text: tidy.substring(at, at + q.length), style: TextStyle(backgroundColor: t.step)));
    from = at + q.length;
  }
  if (from < tidy.length) out.add(TextSpan(text: tidy.substring(from)));
  return out;
}
