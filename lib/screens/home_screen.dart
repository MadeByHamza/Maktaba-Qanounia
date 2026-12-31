import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../app_state.dart';
import '../models.dart';
import '../procedures.dart';
import '../shell_scope.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'chapter_screen.dart';
import 'procedures_screen.dart';
import 'provenance_screen.dart';

/// The library: the app header, search, continue reading, the five texts, and
/// the way in to the sources.
///
/// Emerald ground throughout, one ivory card holding the five texts as rows
/// with a book-cover tile each. The artboard's book row opens an article
/// directly; here it opens the chapter list, because the criminal code alone
/// runs to 722 entries and a reader has to be able to reach a chapter.
/// The library screen: the header, the two tabs, and whichever half is open.
///
/// The tabs sit at the top of the screen rather than in the bottom bar, which
/// already carries four items. «النصوص» is the library as it was; «المساطر» is
/// the procedures list, drawn from the official pages that publish them.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Map<String, Color> _spine = <String, Color>{
    'constitution': Tokens.spineConstitution,
    'family': Tokens.spineFamily,
    'labour': Tokens.spineLabour,
    'criminal': Tokens.spineCriminal,
    'obligations': Tokens.spineObligations,
  };

  static const Map<String, String> _letter = <String, String>{
    'constitution': 'د',
    'family': 'أ',
    'labour': 'ش',
    'criminal': 'ج',
    'obligations': 'و',
  };

  int _tab = 0;
  ProcedureBook? _book;

  @override
  void initState() {
    super.initState();
    _loadProcedures();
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
        title: Text(
          pending.title,
          textAlign: TextAlign.start,
          style: tDocTitle,
        ),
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

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final LibraryDocument doc = state.currentDoc;
    final Article? resume = state.continueReading(doc);
    final ProcedureBook? book = _book;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
        children: <Widget>[
          _Header(),
          const SizedBox(height: 16),
          _SearchPill(onTap: () => ShellScope.of(context).selectTab(1)),
          const SizedBox(height: 12),
          _SectionPicker(
            index: _tab,
            onSelect: (int index) => setState(() => _tab = index),
          ),
          const SizedBox(height: 16),
          if (_tab == 0) ...<Widget>[
            if (resume != null) ...<Widget>[
              const SizedBox(height: 16),
              _ContinueCard(
                doc: doc,
                article: resume,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext _) => ArticleScreen(
                      doc: doc,
                      index: doc.articles.indexWhere(
                        (Article a) => a.number == resume.number,
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            const SectionHeading(label: 'النصوص القانونية'),
            const SizedBox(height: 10),
            IvoryCard(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < state.library.documents.length; i++) ...<Widget>[
                    if (i > 0)
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Tokens.dividerIvory,
                      ),
                    _BookRow(
                      key: ValueKey<String>(
                        'book-${state.library.documents[i].id}',
                      ),
                      doc: state.library.documents[i],
                      letter: _letter[state.library.documents[i].id] ?? '•',
                      color: _spine[state.library.documents[i].id] ?? Tokens.card,
                      onTap: () {
                        state.setCurrentDoc(state.library.documents[i].id);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => ChapterScreen(
                              doc: state.library.documents[i],
                              node: state.library.documents[i].contentsRoot,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SourcesRow(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext _) =>
                      ProvenanceScreen(documents: state.library.documents),
                ),
              ),
            ),
          ] else if (book == null)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (_tab == 2)
            const _ComingSoon()
          else
            ProceduresSection(
              book: book,
              onOpen: (Procedure procedure) => _openProcedure(state, procedure),
              onExplainPending: _explainPending,
            ),
        ],
      ),
    );
  }
}

/// The library's one navigation control: a compact pill that shows the section
/// open and opens the list of sections when tapped. It sits under the search
/// field, which is global, and it is the only thing that switches sections -
/// no second bar, no extra row of tabs.
class _SectionPicker extends StatelessWidget {
  const _SectionPicker({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final String current = kLibraryTabs.firstWhere(( (int, String) t) => t.$1 == index).$2;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: PopupMenuButton<int>(
        key: const ValueKey<String>('library-section'),
        initialValue: index,
        onSelected: onSelect,
        position: PopupMenuPosition.under,
        color: Tokens.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
          for (final (int i, String label) in kLibraryTabs)
            PopupMenuItem<int>(
              key: ValueKey<String>('library-tab-$i'),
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
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('المملكة المغربية', style: tGoldOnDark),
              const SizedBox(height: 2),
              Text(
                'المكتبة القانونية',
                style: aDisplay,
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const StarOrnament(
                size: 46,
                color: null,
                strokeWidth: 1.2,
                withCircle: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Material(
        color: Tokens.card,
        shape: StadiumBorder(side: BorderSide(color: Tokens.hairOnDark)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: <Widget>[
                Icon(Icons.search, size: 20, color: Tokens.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ابحث بكلمة أو برقم الفصل',
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ui(14, color: Tokens.mutedOnDark),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.doc,
    required this.article,
    required this.onTap,
  });

  final LibraryDocument doc;
  final Article article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 132),
      child: Material(
        color: Tokens.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.cardRadius),
          side: BorderSide(color: Tokens.gold),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: <Widget>[
              const Positioned.fill(
                child: StarPattern(cell: 58, opacity: 0.12),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('تابع القراءة · ${doc.title}', style: tGoldOnDark),
                    const SizedBox(height: 4),
                    Text(
                      '${doc.articleTerm} ${displayNumber(article.number)}',
                      style: aContinueTitle,
                      textAlign: TextAlign.start,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      displayText(article.text),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: amiri(
                        17,
                        color: Tokens.excerptOnDark,
                        height: 1.8,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookRow extends StatelessWidget {
  const _BookRow({
    super.key,
    required this.doc,
    required this.letter,
    required this.color,
    required this.onTap,
  });

  final LibraryDocument doc;
  final String letter;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                BookTile(letter: letter, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        doc.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: tCardTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doc.libraryCountLabel,
                        style: tMetaDark.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_left,
                  size: 18,
                  color: Tokens.goldOnIvory,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourcesRow extends StatelessWidget {
  const _SourcesRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.rowRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.info_outline,
                size: 18,
                color: Tokens.idleOnDark,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'بيانات النشر والمصادر',
                  textAlign: TextAlign.start,
                  style: ui(13, color: Tokens.mutedOnDark),
                ),
              ),
              Icon(
                Icons.chevron_left,
                size: 20,
                color: Tokens.idleOnDark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The slot of a section that is not built yet. It holds the tab's place so the
/// bar does not change shape when the section lands.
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
