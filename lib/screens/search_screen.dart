import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../app_state.dart';
import '../library.dart';
import '../models.dart';
import '../procedures.dart';
import '../shell_scope.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'procedures_screen.dart';

/// The search screen: the field, the section switcher, and the results.
///
/// The switcher is the app's one navigation control between the three sections
/// (النصوص / المساطر / الدروس) and it sits under the field, because the field is
/// what all three share. المكتبة stays a plain list of texts with no switcher.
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

  /// Which section the results below the field belong to: 0 النصوص, 1 المساطر,
  /// 2 الدروس.
  int _section = 0;
  ProcedureBook? _book;

  /// The chips' short labels, which are not the document titles.
  static const Map<String, String> _chipLabels = <String, String>{
    'constitution': 'الدستور',
    'family': 'الأسرة',
    'labour': 'الشغل',
    'criminal': 'الجنائي',
    'obligations': 'الالتزامات',
  };

  @override
  void initState() {
    super.initState();
    _loadProcedures();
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

  Future<void> _loadProcedures() async {
    final ProcedureBook book = await ProcedureBook.load();
    if (!mounted) return;
    setState(() => _book = book);
  }

  void _openProcedure(AppState state, Procedure procedure) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ProcedureScreen(
          procedure: procedure,
          libraryDocs: state.library.documents,
          readDate: _book?.readDate ?? '',
        ),
      ),
    );
  }

  /// A procedure he asked for that no official page publishes yet: the row
  /// opens the reason, so the gap is visible rather than hidden.
  void _explainPending(PendingProcedure pending) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialog) => AlertDialog(
        backgroundColor: Tokens.surface,
        title: Text(pending.title, textAlign: TextAlign.start, style: tDocTitle),
        content: Text(
          pending.reason,
          textAlign: TextAlign.start,
          style: ui(13.5, color: Tokens.ink2, height: 1.7),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(
              'حسنا',
              style: ui(13, weight: FontWeight.w600, color: Tokens.accent),
            ),
          ),
        ],
      ),
    );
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
                                child: Icon(Icons.chevron_right, size: 20, color: Tokens.ivory),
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
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _SectionPicker(
                        index: _section,
                        onSelect: (int index) => setState(() => _section = index),
                      ),
                    ),
                    if (_section == 0) ...<Widget>[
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
                              label: _chipLabels[doc.id] ?? doc.title,
                              selected: _docFilter == doc.id,
                              onTap: () => _setFilter(doc.id),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _section == 1
                ? _proceduresBody(state)
                : _section == 2
                    ? const _ComingSoon()
                    : outcome == null || outcome.hits.isEmpty
                ? _Empty(query: _query, filtered: _docFilter != null)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
                    itemCount: outcome.hits.length + 1,
                    separatorBuilder: (BuildContext _, int i) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int i) {
                      if (i == 0) {
                        return Text(
                          outcome.capped
                              ? 'أول ${outcome.hits.length} نتيجة'
                              : '${outcome.hits.length} نتيجة',
                          textAlign: TextAlign.start,
                          style: ui(13, color: Tokens.ink2),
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

  /// The procedures section, filtered by the same field. An empty query shows
  /// the whole book; the search matches the procedure's names and its
  /// documents, on the folded Arabic.
  Widget _proceduresBody(AppState state) {
    final ProcedureBook? book = _book;
    if (book == null) {
      return const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final String query = normalizeQuery(_query);
    ProcedureBook shown = book;
    if (query.isNotEmpty) {
      shown = ProcedureBook(
        readDate: book.readDate,
        procedures: book.procedures
            .where((Procedure p) => normalize(
                  '${p.title} ${p.fullTitle} ${p.documents.join(' ')}',
                ).text.contains(query))
            .toList(),
        pending: book.pending
            .where((PendingProcedure p) => normalize(p.title).text.contains(query))
            .toList(),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
      children: <Widget>[
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              '${shown.procedures.length} مسطرة',
              textAlign: TextAlign.start,
              style: ui(13, color: Tokens.ink2),
            ),
          ),
        ProceduresSection(
          book: shown,
          onOpen: (Procedure procedure) => _openProcedure(state, procedure),
          onExplainPending: _explainPending,
        ),
      ],
    );
  }
}

/// The app's one section switcher, under the search field: a compact pill that
/// shows the section open and opens the three when tapped.
class _SectionPicker extends StatelessWidget {
  const _SectionPicker({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final String current =
        kLibraryTabs.firstWhere(((int, String) t) => t.$1 == index).$2;
    return PopupMenuButton<int>(
      key: const ValueKey<String>('section-picker'),
      initialValue: index,
      onSelected: onSelect,
      position: PopupMenuPosition.under,
      color: Tokens.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
        for (final (int i, String label) in kLibraryTabs)
          PopupMenuItem<int>(
            key: ValueKey<String>('section-tab-$i'),
            value: i,
            child: Text(
              label,
              style: ui(
                14,
                weight: i == index ? FontWeight.w600 : FontWeight.w400,
                color: i == index ? Tokens.accent : Tokens.ink,
              ),
            ),
          ),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Tokens.card,
          borderRadius: BorderRadius.circular(Tokens.pillRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              current,
              style: ui(13.5, weight: FontWeight.w600, color: Tokens.accent),
            ),
            const SizedBox(width: 6),
            Icon(Icons.keyboard_arrow_down, size: 18, color: Tokens.accent),
          ],
        ),
      ),
    );
  }
}

/// The slot of a section that is not built yet.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 64),
      child: Column(
        children: <Widget>[
          Icon(Icons.school_outlined, size: 34, color: Tokens.idleOnDark),
          const SizedBox(height: 12),
          Text(
            'قيد الإعداد',
            textAlign: TextAlign.center,
            style: ui(14, color: Tokens.mutedOnDark),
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
                style: ui(16, color: Tokens.ivory),
                cursorColor: Tokens.gold,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  hintText: 'ابحث بكلمة أو برقم الفصل',
                  hintStyle: ui(14, color: Tokens.mutedOnDark),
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
              Text(
                hit.doc.title,
                textAlign: TextAlign.start,
                style: ui(11.5, color: Tokens.ink2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.query, required this.filtered});

  final String query;
  final bool filtered;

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
                  : 'ابحث في النصوص الخمسة',
              textAlign: TextAlign.center,
              style: amiri(20, color: Tokens.ink, height: 1.6),
            ),
            const SizedBox(height: 6),
            Text(
              typed
                  ? 'جرّب كلمة أقصر أو رقم فصل.'
                  : 'بالكلمة أو برقم الفصل، مع أو بدون التشكيل.',
              textAlign: TextAlign.center,
              style: ui(13, color: Tokens.ink2, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}
