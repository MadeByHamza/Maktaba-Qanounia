import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'article_screen.dart';
import 'reading_sheet.dart';

/// The constitution's preamble, التصدير.
///
/// The ministry PDF prints the heading `تصدير` after the word الدستور and before
/// the first الفصل, and its closing line says the preamble is part of the
/// constitution. It is not a numbered article: no number, no `19 من 180`, and
/// no place in the prev/next chain. The foot carries one explicit way forward,
/// to الفصل 1.
class PreambleScreen extends StatefulWidget {
  const PreambleScreen({super.key, required this.doc});

  final LibraryDocument doc;

  /// The word the ministry PDF prints, used when the extract carries no title.
  /// The heading itself comes from the document, so the file decides it.
  static const String heading = LibraryDocument.defaultPreambleHeading;

  @override
  State<PreambleScreen> createState() => _PreambleScreenState();
}

class _PreambleScreenState extends State<PreambleScreen> {
  LibraryDocument get doc => widget.doc;

  String get _heading => doc.preambleHeading;

  /// The paragraphs to set, with a leading heading line dropped if the extract
  /// kept it, so the page never prints تصدير twice.
  List<String> get _paragraphs {
    final List<String> out = List<String>.of(doc.preamble);
    if (out.isNotEmpty) {
      final String first = out.first.trim();
      if (first == _heading || first == 'ال$_heading') {
        out.removeAt(0);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final ReadingPalette p = ReadingPalette.of(state.appearance);
    final double bodySize = 25 * state.textScale;
    final List<String> paragraphs = _paragraphs;

    return Scaffold(
      backgroundColor: p.page,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: PageBar(
                title: doc.title,
                subtitle: _heading,
                titleStyle: ui(UiStep.body, weight: FontWeight.w600, color: p.ink),
                start: RoundButton(
                  icon: Icons.chevron_left,
                  tooltip: 'رجوع',
                  color: p.hair,
                  foreground: p.ink,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                end: RoundButton(
                  tooltip: 'إعدادات القراءة',
                  color: p.hair,
                  foreground: p.ink,
                  onTap: () => showReadingSheet(context),
                  child: Text('أ', style: amiri(20, color: p.ink)),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: GoldFrame(
                  child: FadingScrollSheet(
                    sheetColor: p.sheet,
                    padding: const EdgeInsets.fromLTRB(26, 30, 26, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Center(
                          child: StarOrnament(
                            size: 34,
                            color: p.ornament,
                            strokeWidth: 1.6,
                            innerSquare: false,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            _heading,
                            textAlign: TextAlign.center,
                            style: aNumber.copyWith(
                              color: p.number,
                              fontSize: UiStep.number,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Container(
                            width: 64,
                            height: 1,
                            color: Tokens.gold,
                          ),
                        ),
                        const SizedBox(height: 22),
                        for (final String paragraph in paragraphs)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Text(
                              displayText(paragraph),
                              textAlign: TextAlign.start,
                              textDirection: TextDirection.rtl,
                              style: aBody(bodySize, color: p.ink),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 10),
              child: SizedBox(
                height: 50,
                child: Material(
                  color: Tokens.gold,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const ValueKey<String>('preamble-first-article'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext _) =>
                            ArticleScreen(doc: doc, index: 0),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'ابدأ بالفصل 1',
                        style: ui(
                          15,
                          weight: FontWeight.w600,
                          color: Tokens.onGold,
                        ),
                      ),
                    ),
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
