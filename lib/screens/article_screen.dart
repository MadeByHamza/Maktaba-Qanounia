import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'reading_sheet.dart';

/// One article: the reading surface.
///
/// The page is ivory with the double gold frame, the article number sits centred
/// under the ornament and above a short gold rule, and the body is right-aligned
/// and scrolls inside the frame, which is what the spec asks for where the
/// artboard centres a one-sentence sample. The appearance and the text size come
/// from the reader's settings and are remembered.
class ArticleScreen extends StatefulWidget {
  const ArticleScreen({super.key, required this.doc, required this.index});

  final LibraryDocument doc;
  final int index;

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  late int _index = widget.index;
  final ScrollController _scroll = ScrollController();

  /// True while the body still has text below the frame. The fade only shows
  /// then, so the last line of a finished article is never dimmed.
  bool _more = false;

  /// True once the body has been scrolled, so the top edge dissolves too
  /// instead of slicing the heading flat.
  bool _above = false;

  LibraryDocument get doc => widget.doc;
  Article get article => doc.articles[_index];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _remember();
      _onScroll();
    });
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final bool more = _scroll.position.extentAfter > 4;
    final bool above = _scroll.position.pixels > 4;
    if (more != _more || above != _above) {
      setState(() {
        _more = more;
        _above = above;
      });
    }
  }

  void _remember() {
    if (!mounted) return;
    AppScope.read(context).markRead(doc, article);
  }

  void _go(int delta) {
    final int next = _index + delta;
    if (next < 0 || next >= doc.articles.length) return;
    setState(() => _index = next);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _remember();
  }

  Future<void> _copy() async {
    final String text =
        '${doc.articleTerm} ${article.number}\n${displayText(article.text)}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('نُسخ نص المادة'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _share() async {
    final String text =
        '${doc.title} · ${doc.articleTerm} ${article.number}\n${displayText(article.text)}';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final ReadingPalette p = ReadingPalette.of(state.appearance);
    final bool saved = state.isSaved(article);
    final double bodySize = 25 * state.textScale;

    return Scaffold(
      backgroundColor: p.page,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: PageBar(
                title: doc.title,
                subtitle: _chapterLine(),
                titleStyle: ui(14, weight: FontWeight.w600, color: p.ink),
                start: RoundButton(
                  icon: Icons.chevron_right,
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
                  child: Stack(
                    children: <Widget>[
                      Positioned.fill(
                        child: SingleChildScrollView(
                          controller: _scroll,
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
                                  '${doc.articleTerm} ${article.number}',
                                  textAlign: TextAlign.center,
                                  style: aNumber.copyWith(
                                    color: p.number,
                                    fontSize: 38,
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
                              if (article.repealed)
                                _RepealedNotice(
                                  doc: doc,
                                  article: article,
                                  palette: p,
                                )
                              else
                                ..._body(p, bodySize),
                              if (article.amendmentNote != null &&
                                  article.amendmentNote!.trim().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 22),
                                  child: _Note(
                                    text: article.amendmentNote!,
                                    palette: p,
                                    size: bodySize * 0.68,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      // The body dissolves into the sheet instead of being
                      // sliced flat by the frame: a cut line reads as a broken
                      // article, which a legal text must never look like.
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        height: 26,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            key: const ValueKey<String>('body-fade-top'),
                            opacity: _above ? 1 : 0,
                            duration: const Duration(milliseconds: 140),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: <Color>[
                                    p.sheet.withValues(alpha: 0),
                                    p.sheet,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 30,
                        child: IgnorePointer(
                          child: AnimatedOpacity(
                            key: const ValueKey<String>('body-fade'),
                            opacity: _more ? 1 : 0,
                            duration: const Duration(milliseconds: 140),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[
                                    p.sheet.withValues(alpha: 0),
                                    p.sheet,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: ArticleActionBar(
                actions: <ActionButton>[
                  ActionButton(
                    label: 'حفظ',
                    selected: saved,
                    onTap: () => state.toggleSaved(article),
                  ),
                  ActionButton(label: 'نسخ', onTap: _copy),
                  ActionButton(label: 'مشاركة', onTap: _share),
                  ActionButton(
                    label: 'ملاحظة',
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('الملاحظات تأتي في المرحلة الثالثة'),
                        duration: Duration(seconds: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 10),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _StepButton(
                      key: const ValueKey<String>('prev'),
                      label: '${doc.articleTerm} ${_numberAt(_index - 1)} →',
                      palette: p,
                      onTap: _index > 0 ? () => _go(-1) : null,
                    ),
                  ),
                  Text(
                    '${_index + 1} من ${doc.articles.length}',
                    style: ui(12, color: p.ink2),
                  ),
                  Expanded(
                    child: _StepButton(
                      key: const ValueKey<String>('next'),
                      label: '← ${doc.articleTerm} ${_numberAt(_index + 1)}',
                      palette: p,
                      align: TextAlign.start,
                      onTap: _index + 1 < doc.articles.length
                          ? () => _go(1)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _numberAt(int i) {
    if (i < 0 || i >= doc.articles.length) return '';
    return doc.articles[i].number;
  }

  String _chapterLine() {
    final ChapterNode? node = doc.nodeOf(article);
    if (node == null) return '';
    return node.hasName ? node.name : node.label;
  }

  List<Widget> _body(ReadingPalette p, double size) {
    final List<String> paragraphs = splitParagraphs(article.text);
    return <Widget>[
      for (final String paragraph in paragraphs)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            displayText(paragraph),
            textAlign: TextAlign.start,
            textDirection: TextDirection.rtl,
            style: aBody(size, color: p.ink),
          ),
        ),
    ];
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.label,
    required this.palette,
    this.onTap,
    this.align = TextAlign.end,
  });

  final String label;
  final ReadingPalette palette;
  final VoidCallback? onTap;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tokens.minTouch,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Align(
            alignment: align == TextAlign.end
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ui(
                14,
                weight: FontWeight.w600,
                color: onTap == null ? palette.hair : palette.gold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RepealedNotice extends StatelessWidget {
  const _RepealedNotice({
    required this.doc,
    required this.article,
    required this.palette,
  });

  final LibraryDocument doc;
  final Article article;
  final ReadingPalette palette;

  @override
  Widget build(BuildContext context) {
    final String? note = article.amendmentNote;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Tokens.gold.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'نُسخ هذا ${doc.articleTerm}',
            style: ui(15, weight: FontWeight.w600, color: palette.gold),
            textAlign: TextAlign.start,
          ),
          if (note != null && note.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              displayText(note),
              textAlign: TextAlign.start,
              style: amiri(16, color: palette.ink2, height: 1.8),
            ),
          ],
          const SizedBox(height: 10),
          Text(
            'لم يبق من هذا ${doc.articleTerm} نص في الصيغة المحينة، ورقمه مثبت هنا لأنه جزء من ترقيم النص.',
            textAlign: TextAlign.start,
            style: ui(12.5, color: palette.ink2, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text, required this.palette, required this.size});

  final String text;
  final ReadingPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Tokens.gold.withValues(alpha: 0.35)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'تعديل',
            style: ui(12, weight: FontWeight.w600, color: palette.gold),
          ),
          const SizedBox(height: 6),
          Text(
            displayText(text),
            textAlign: TextAlign.start,
            style: amiri(size, color: palette.ink2, height: 1.8),
          ),
        ],
      ),
    );
  }
}
