import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../app_state.dart';
import '../library.dart';
import '../models.dart';
import '../shell_scope.dart';
import '../counts.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';

/// Library-wide search over the folded Arabic text.
///
/// Emerald header block with the field and the filter chips, results on the
/// ivory ground below it, the matched words sitting on the gold highlight.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);
  final FocusNode _focus = FocusNode();
  String _query = '';
  String? _docFilter;
  SearchOutcome? _outcome;


  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run(widget.initialQuery));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _run(String value) {
    final AppState state = AppScope.read(context);
    setState(() {
      _query = value;
      _outcome = value.trim().isEmpty
          ? null
          : searchLibrary(state.library, value, docFilter: _docFilter);
    });
  }

  void _setFilter(String? docId) {
    setState(() {
      _docFilter = docId;
      _outcome = _query.trim().isEmpty
          ? null
          : searchLibrary(AppScope.read(context).library, _query, docFilter: _docFilter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final SearchOutcome? outcome = _outcome;

    return Scaffold(
      backgroundColor: Tokens.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: Tokens.emerald,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: Tokens.minTouch,
                          height: 52,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => ShellScope.of(context).selectTab(0),
                              borderRadius: BorderRadius.circular(12),
                              child: Center(
                                child: Semantics(
                                  button: true,
                                  label: 'رجوع',
                                  child: Icon(Icons.chevron_left, size: 20, color: Tokens.ivory),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: _Field(
                          controller: _controller,
                          focus: _focus,
                          onChanged: _run,
                          onClear: () {
                            _controller.clear();
                            _run('');
                          },
                        )),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        FilterChipBox(
                          label: 'الكل',
                          selected: _docFilter == null,
                          onTap: () => _setFilter(null),
                        ),
                        for (final LibraryDocument doc in state.library.documents)
                          FilterChipBox(
                            label: kDocLabels[doc.id] ?? doc.title,
                            selected: _docFilter == doc.id,
                            onTap: () => _setFilter(doc.id),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: outcome == null || outcome.hits.isEmpty
                // The chips above can take most of a short screen, and the
                // empty state has a floor of its own height. Given only what
                // is left it would paint below its box, and the bar, painted
                // after it, would cut the last line in half. Scrollable, and
                // never shorter than the space it was given: it looks the
                // same when there is room, and gives way when there is not.
                ? LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints box) =>
                        SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: _Empty(
                          query: _query,
                          filtered: _docFilter != null,
                          count: state.library.documents.length,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                    itemCount: outcome.hits.length + 1,
                    separatorBuilder: (BuildContext _, int i) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int i) {
                      if (i == 0) {
                        return Text(
                          outcome.capped
                              ? 'أول ${resultsCount(outcome.hits.length)}'
                              : resultsCount(outcome.hits.length),
                          textAlign: TextAlign.start,
                          style: ui(UiStep.label, color: Tokens.ink2),
                        );
                      }
                      final SearchHit hit = outcome.hits[i - 1];
                      return _ResultCard(
                        hit: hit,
                        query: outcome.query,
                        onTap: () {
                          state.setCurrentDoc(hit.doc.id);
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (BuildContext _) =>
                                  ArticleScreen(doc: hit.doc, index: hit.articleIndex),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.focus,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Container(
        decoration: BoxDecoration(
          color: Tokens.card,
          borderRadius: BorderRadius.circular(Tokens.pillRadius),
          border: Border.all(color: Tokens.gold),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focus,
                onChanged: onChanged,
                textAlign: TextAlign.start,
                textDirection: TextDirection.rtl,
                style: ui(UiStep.title, color: Tokens.ivory),
                cursorColor: Tokens.gold,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'بحث',
                  hintStyle: ui(UiStep.body, color: Tokens.mutedOnDark),
                ),
              ),
            ),
            if (controller.text.isNotEmpty)
              SizedBox(
                width: Tokens.minTouch,
                height: Tokens.minTouch,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClear,
                    borderRadius: BorderRadius.circular(Tokens.minTouch),
                    child: Center(
                      child: Icon(Icons.close, size: 18, color: Tokens.mutedOnDark),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.hit, required this.query, required this.onTap});

  final SearchHit hit;
  final String query;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Article article = hit.article;
    final Snippet snippet = Snippet.around(article.text, query);
    return Material(
      color: Tokens.ivorySheet,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Tokens.hairOnIvorySofter),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${hit.doc.articleTerm} ${displayNumber(article.number)}',
                textAlign: TextAlign.start,
                style: aResultNumber,
              ),
              const SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: <InlineSpan>[
                    // A no-break space keeps the ellipsis on the word it
                    // belongs to instead of letting it wrap to its own line.
                    if (snippet.leading) TextSpan(text: '…\u00A0', style: aSnippet),
                    ...highlightSpans(snippet.text, query, aSnippet),
                    if (snippet.trailing) TextSpan(text: '\u00A0…', style: aSnippet),
                  ],
                ),
                textAlign: TextAlign.start,
                textDirection: TextDirection.rtl,
              ),
              const SizedBox(height: 6),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      hit.doc.shortTitle,
                      textAlign: TextAlign.start,
                      style: ui(UiStep.meta, color: Tokens.ink2),
                    ),
                  ),
                  // A suggestion, said out loud: this article carries the same
                  // reference written another way, and it is not the article
                  // whose number was typed.
                  if (hit.kind == HitKind.sameReference)
                    Text(
                      'مرجع آخر',
                      textAlign: TextAlign.start,
                      style: ui(UiStep.meta, weight: FontWeight.w600, color: Tokens.goldOnIvory),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({
    required this.query,
    required this.filtered,
    required this.count,
  });

  final String query;
  final bool filtered;
  final int count;

  @override
  Widget build(BuildContext context) {
    final bool typed = query.trim().isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StarOrnament(size: 40, color: Tokens.gold, strokeWidth: 1.2),
            const SizedBox(height: 16),
            Text(
              typed
                  ? 'لا نتائج لهذه الكلمة'
                  : 'ابحث في ${documentsCount(count)}',
              textAlign: TextAlign.center,
              style: amiri(20, color: Tokens.ink, height: 1.6),
            ),
            const SizedBox(height: 6),
            Text(
              typed
                  ? 'جرّب كلمة أقصر أو رقم فصل.'
                  : 'بالكلمة أو برقم الفصل، مع أو بدون التشكيل.',
              textAlign: TextAlign.center,
              style: ui(UiStep.label, color: Tokens.ink2, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

