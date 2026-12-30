import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../app_state.dart';
import '../models.dart';
import '../shell_scope.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'chapter_screen.dart';
import 'lessons_screen.dart';
import 'provenance_screen.dart';

/// The library: the app header, search, continue reading, the texts it ships,
/// and the way in to the sources.
///
/// Emerald ground throughout, one ivory card holding the texts as rows
/// with a book-cover tile each. The artboard's book row opens an article
/// directly; here it opens the chapter list, because the criminal code alone
/// runs to 722 entries and a reader has to be able to reach a chapter.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Map<String, Color> _spine = <String, Color>{
    'constitution': Tokens.spineConstitution,
    'family': Tokens.spineFamily,
    'labour': Tokens.spineLabour,
    'criminal': Tokens.spineCriminal,
    'obligations': Tokens.spineObligations,
    'procedure_civile': Tokens.spineProcedure,
    'immatriculation': Tokens.spineImmatriculation,
    'arbitration': Tokens.spineObligations,
    'cybersecurity': Tokens.spineLabour,
    'eco_assessment': Tokens.spineConstitution,
    'motivation': Tokens.spineCriminal,
    'judicial_commissioners': Tokens.spineFamily,
    'consumer': Tokens.spineProcedure,
    'press': Tokens.spineImmatriculation,
  };

  static const Map<String, String> _letter = <String, String>{
    'constitution': 'د',
    'family': 'أ',
    'labour': 'ش',
    'criminal': 'ج',
    'obligations': 'و',
    'procedure_civile': 'م',
    'immatriculation': 'ح',
    'arbitration': 'أ',
    'cybersecurity': 'أ',
    'eco_assessment': 'ت',
    'motivation': 'ت',
    'judicial_commissioners': 'م',
    'consumer': 'ح',
    'press': 'ص',
  };

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final LibraryDocument doc = state.currentDoc;
    final Article? resume = state.continueReading(doc);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
        children: <Widget>[
          _Header(),
          const SizedBox(height: 18),
          _SearchPill(onTap: () => ShellScope.of(context).selectTab(1)),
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
                for (
                  int i = 0;
                  i < state.library.documents.length;
                  i++
                ) ...<Widget>[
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
          const SizedBox(height: 20),
          SectionHeading(
            label: 'الدروس',
            trailing: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (BuildContext _) => const LessonsScreen()),
              ),
              child: Text('الأسدس', style: ui(UiStep.meta, color: Tokens.onGroundGold)),
            ),
          ),
          const SizedBox(height: 10),
          IvoryCard(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (BuildContext _) => const LessonsScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('محاضرات الكلية', style: amiri(20, color: Tokens.ink, height: 1.4)),
                          const SizedBox(height: 3),
                          Text(
                            'الأسدس الأول: 7 مواد · 29 ملفاً · 87.4 م.ب',
                            style: ui(UiStep.meta, color: Tokens.ink2, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, size: 18, color: Tokens.goldOnIvory),
                  ],
                ),
              ),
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
        ],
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
                    // He asked for the bar to say one word, like the field on
                    // the search screen: «بحث» and nothing after it.
                    'بحث',
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ui(UiStep.body, color: Tokens.mutedOnDark),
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
                    Text('تابع القراءة · ${doc.shortTitle}', style: tGoldOnDark),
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
                        doc.shortTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: tCardTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doc.libraryCountLabel,
                        style: tMetaDark.copyWith(fontSize: UiStep.meta),
                      ),
                      if (doc.repealed && doc.inForceTo.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          'ملغى من ${arabicDate(doc.inForceTo)}',
                          style: ui(UiStep.meta, color: Tokens.goldOnIvory),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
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
                  style: ui(UiStep.label, color: Tokens.mutedOnDark),
                ),
              ),
              Icon(
                Icons.chevron_right,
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


