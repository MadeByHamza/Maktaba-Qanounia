import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../library.dart';
import '../models.dart';
import '../shell_scope.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';

/// Library-wide search over the folded Arabic text.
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
    _focus.addListener(() => setState(() {}));
    if (widget.initialQuery.isNotEmpty) _run(widget.initialQuery);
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

  Future<void> _pickFilter() async {
    final AppState state = AppScope.read(context);
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      backgroundColor: Tokens.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 14),
              Text('البحث في', style: tSection),
              const SizedBox(height: 6),
              for (final LibraryDocument doc in state.library.documents)
                ListTile(
                  title: Text(doc.title, style: tRowTitle),
                  trailing: _docFilter == doc.id
                      ? const Icon(Icons.check, size: 18, color: Tokens.accent)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(doc.id),
                ),
              ListTile(
                title: Text('كل النصوص', style: tRowTitle),
                trailing: _docFilter == null
                    ? const Icon(Icons.check, size: 18, color: Tokens.accent)
                    : null,
                onTap: () => Navigator.of(sheetContext).pop(''),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    _setFilter(picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final String filterLabel = _docFilter == null
        ? 'كل النصوص'
        : state.library.byId(_docFilter!).title;

    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
              child: PageBar(
                title: 'البحث',
                start: CircleButton(
                  icon: Icons.chevron_left,
                  tooltip: 'رجوع',
                  onTap: () => ShellScope.of(context).selectTab(0),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: _SearchField(
                controller: _controller,
                focusNode: _focus,
                onChanged: _run,
                onClear: () {
                  _controller.clear();
                  _run('');
                },
              ),
            ),
            const SizedBox(height: 18),
            Expanded(child: _body(state, filterLabel)),
          ],
        ),
      ),
    );
  }

  Widget _body(AppState state, String filterLabel) {
    final SearchOutcome? outcome = _outcome;
    if (outcome == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(30, 40, 30, 0),
        child: Column(
          children: <Widget>[
            const Icon(Icons.search, size: 34, color: Tokens.ink3),
            const SizedBox(height: 14),
            Text(
              'ابحث في النص أو برقم الفصل. يتجاهل البحث الهمزات والتشكيل، ويطابق الألف المقصورة بالياء.',
              style: tMetaDark,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'نتائج البحث',
                  style: tSection,
                  textAlign: TextAlign.start,
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _pickFilter,
                child: ChipLabel(text: filterLabel, bg: Tokens.card, fg: Tokens.ink2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: outcome.hits.isEmpty
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(30, 40, 30, 0),
                  child: Text(
                    'لا نتائج لـ «${outcome.query.trim()}»',
                    style: tMetaDark,
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 130),
                  itemCount: outcome.hits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int i) => _HitCard(
                    hit: outcome.hits[i],
                    query: outcome.query,
                  ),
                ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final bool active = focusNode.hasFocus || controller.text.isNotEmpty;
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: active ? Tokens.accent : Colors.transparent,
          width: 1.3,
        ),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search, size: 21, color: Tokens.accent),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.start,
              style: ui(15, color: Tokens.ink),
              cursorColor: Tokens.accent,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'ابحث في المكتبة',
                hintStyle: ui(15, color: Tokens.ink3),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 26,
                height: 26,
                decoration: const BoxDecoration(
                  color: Color(0xFFF1F1F4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 15, color: Tokens.ink2),
              ),
            ),
        ],
      ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.query});

  final SearchHit hit;
  final String query;

  @override
  Widget build(BuildContext context) {
    final LibraryDocument doc = hit.doc;
    final Article article = hit.article;
    final Snippet snippet = snippetAround(article.text, query);
    final String chapter = doc.labelFor(article);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => openArticle(context, doc, article.index),
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 15),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                    style: tLabel.copyWith(color: Tokens.accentSoft, fontSize: 10.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    article.number,
                    style: tNumberBadge.copyWith(fontSize: 19, color: Tokens.accent),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    chapter,
                    style: tRowTitle,
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    doc.breadcrumbFor(article),
                    style: tMeta,
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Text.rich(
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    TextSpan(
                      children: <InlineSpan>[
                        if (snippet.leading) TextSpan(text: '… ', style: naskh(16.5, height: 1.7)),
                        ...highlightSpans(snippet.text, query, naskh(16.5, height: 1.7)),
                        if (snippet.trailing) TextSpan(text: ' …', style: naskh(16.5, height: 1.7)),
                      ],
                    ),
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4F4F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_right, size: 16, color: Tokens.ink3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
