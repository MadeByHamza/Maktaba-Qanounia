import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../edition_notice.dart';
import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'reading_sheet.dart';
import 'share_card.dart';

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
  /// The share picture is built off the visible area and captured from here.
  final GlobalKey _shareKey = GlobalKey();
  late int _index = widget.index;
  final ScrollController _scroll = ScrollController();

  /// One recogniser per marked word, keyed by article and offset, so a rebuild
  /// for the appearance or the type size does not leak a recogniser per frame.
  final Map<String, TapGestureRecognizer> _marks =
      <String, TapGestureRecognizer>{};

  /// The paragraph each mark sits in, so the note can be placed beside it
  /// without moving the text.
  final Map<String, GlobalKey> _anchors = <String, GlobalKey>{};

  OverlayEntry? _note;

  LibraryDocument get doc => widget.doc;
  Article get article => doc.articles[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _remember());
  }

  @override
  void dispose() {
    _note?.remove();
    _note = null;
    for (final TapGestureRecognizer r in _marks.values) {
      r.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _openNote(PrintForm form, GlobalKey anchor) {
    _note?.remove();
    _note = null;
    final BuildContext? context = anchor.currentContext;
    if (context == null) return;
    final RenderBox box = context.findRenderObject() as RenderBox;
    final Size screen = MediaQuery.of(this.context).size;
    final Offset at = box.localToGlobal(Offset.zero);
    final double width = screen.width - 48 < 320 ? screen.width - 48 : 320;
    final double left = (at.dx + box.size.width / 2 - width / 2).clamp(
      16.0,
      screen.width - width - 16,
    );
    final double below = at.dy + box.size.height + 10;
    final bool roomBelow = below + 150 < screen.height;
    final OverlayEntry entry = OverlayEntry(
      builder: (BuildContext _) => _PrintFormNote(
        form: form,
        palette: ReadingPalette.of(AppScope.of(this.context).appearance),
        left: left,
        top: roomBelow ? below : null,
        bottom: roomBelow ? null : screen.height - at.dy + 10,
        width: width,
        onClose: _closeNote,
      ),
    );
    _note = entry;
    Overlay.of(this.context).insert(entry);
  }

  void _closeNote() {
    _note?.remove();
    _note = null;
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
        '${doc.articleTerm} ${displayNumber(article.number)}\n${displayText(article.text)}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('نُسخ نص المادة'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Sharing sends a picture of the article on the app's paper, with the law's
  /// name and the article's number on it. If the picture cannot be built the
  /// plain text goes instead, so sharing never fails silently.
  Future<void> _share() async {
    final String text =
        '${doc.title} · ${doc.articleTerm} ${displayNumber(article.number)}\n${displayText(article.text)}';
    Uint8List? png;
    try {
      png = await captureArticleImage(_shareKey);
    } catch (_) {
      png = null;
    }
    if (png == null) {
      await SharePlus.instance.share(ShareParams(text: text));
      return;
    }
    final Directory dir = Directory.systemTemp;
    final File file = File(
      '${dir.path}/maktaba-article-${article.number}-${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(png, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'image/png')],
        text: '${doc.title} · ${doc.articleTerm} ${displayNumber(article.number)}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final ReadingPalette p = ReadingPalette.of(state.appearance);
    final bool saved = state.isSaved(article);
    final double bodySize = 25 * state.textScale;

    return Scaffold(
      backgroundColor: p.page,
      body: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // The picture for the share sheet, laid out but kept off the screen.
          Positioned(
            left: -2000,
            top: 0,
            child: IgnorePointer(
              child: RepaintBoundary(
                key: _shareKey,
                child: ArticleShareCard(doc: doc, article: article, palette: p),
              ),
            ),
          ),
          SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
              child: PageBar(
                title: doc.title,
                subtitle: _chapterLine(),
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
            // A text repealed as a whole says so once, above the page, and then
            // reads normally: the reader is here to look the old text up.
            if (doc.repealed && doc.inForceTo.isNotEmpty) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                child: EditionNotice(
                  text: 'نُسخ هذا النص كله، ولم يبق معمولاً به من '
                      '${arabicDate(doc.inForceTo)}. ويُبقى هنا للرجوع إليه.',
                  ink: p.ink2,
                  background: p.panel,
                  border: Tokens.gold.withValues(alpha: 0.45),
                ),
              ),
            ],
            // A reader meets the edition before he reads a word of it.
            if (editionNoticeFor(doc.id) != null) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
                child: EditionNotice(
                  text: editionNoticeFor(doc.id)!,
                  ink: p.ink2,
                  background: p.panel,
                  border: p.hair,
                ),
              ),
            ],
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: GoldFrame(
                  child: FadingScrollSheet(
                    controller: _scroll,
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
                            '${doc.articleTerm} ${displayNumber(article.number)}',
                            textAlign: TextAlign.center,
                            style: aNumber.copyWith(color: p.number),
                          ),
                        ),
                        if (article.repealed) ...<Widget>[
                          const SizedBox(height: 10),
                          Center(
                            child: Container(
                              key: const ValueKey<String>('repealed-chip'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: p.panel,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Tokens.gold.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                'ملغى',
                                style: ui(
                                  12,
                                  weight: FontWeight.w600,
                                  color: p.gold,
                                ),
                              ),
                            ),
                          ),
                        ],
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
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
              // Explicit RTL so previous is on the right and next on the left
              // whatever direction the surrounding rows resolve to.
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Row(
                  children: <Widget>[
                    // Previous sits at the right edge, its own arrow on the
                    // outside pointing back the way the reader came.
                    Expanded(
                      child: _StepButton(
                        key: const ValueKey<String>('prev'),
                        label: '${doc.articleTerm} ${_numberAt(_index - 1)}',
                        arrow: Icons.arrow_back,
                        arrowFirst: true,
                        palette: p,
                        onTap: _index > 0 ? () => _go(-1) : null,
                      ),
                    ),
                    // The count stands alone in the middle with a wide gap on
                    // each side, so neither button can be hit by mistake.
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          '${_index + 1} من ${doc.articles.length}',
                          style: ui(UiStep.meta, color: p.ink2),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _StepButton(
                        key: const ValueKey<String>('next'),
                        label: '${doc.articleTerm} ${_numberAt(_index + 1)}',
                        arrow: Icons.arrow_forward,
                        palette: p,
                        onTap: _index + 1 < doc.articles.length
                            ? () => _go(1)
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          ),
          ),
        ],
      ),
    );
  }

  /// A neighbouring article's number, as painted: the isolate keeps a
  /// three-part number (218-4-1) in one piece instead of letting bidi reorder
  /// its parts.
  String _numberAt(int i) {
    if (i < 0 || i >= doc.articles.length) return '';
    return displayNumber(doc.articles[i].number, words: false);
  }

  String _chapterLine() {
    final ChapterNode? node = doc.nodeOf(article);
    if (node == null) return '';
    return node.hasName ? node.name : node.label;
  }

  List<Widget> _body(ReadingPalette p, double size) {
    final double lineHeight = AppScope.read(context).lineHeight;
    final String text = article.text;
    final List<ParagraphPiece> pieces = paragraphPieces(text);
    final List<Widget> out = <Widget>[];
    for (int i = 0; i < pieces.length; i++) {
      final ParagraphPiece piece = pieces[i];
      final List<PrintForm> here = <PrintForm>[
        for (final PrintForm f in article.printForms)
          if (f.start >= piece.bodyStart && f.end <= piece.end) f,
      ];
      final GlobalKey anchor = _anchors.putIfAbsent(
        '$_index:${piece.start}',
        () => GlobalKey(),
      );
      // A paragraph with no marked word stays a plain Text: the mark is the
      // exception, and the plain string is what the share sheet, the search
      // snippets and the reader's own copy all expect to find.
      final Widget line = here.isEmpty
          ? Text(
              displayText(
                piece.prefix + text.substring(piece.bodyStart, piece.end),
              ),
              textAlign: TextAlign.start,
              textDirection: TextDirection.rtl,
              style: aBody(size, color: p.ink, height: lineHeight),
              key: anchor,
            )
          : Text.rich(
              TextSpan(
                style: aBody(size, color: p.ink, height: lineHeight),
                children: <InlineSpan>[
                  if (piece.prefix.isNotEmpty) TextSpan(text: piece.prefix),
                  ..._spans(text, piece, here, p),
                ],
              ),
              textAlign: TextAlign.start,
              textDirection: TextDirection.rtl,
              key: anchor,
            );
      out.add(Padding(padding: const EdgeInsets.only(bottom: 14), child: line));
    }
    return out;
  }

  /// The body of one paragraph, cut where a printed word sits so the word can
  /// carry the mark and the tap.
  List<InlineSpan> _spans(
    String text,
    ParagraphPiece piece,
    List<PrintForm> marks,
    ReadingPalette p,
  ) {
    final List<InlineSpan> spans = <InlineSpan>[];
    int at = piece.bodyStart;
    for (final PrintForm form in marks) {
      if (form.start > at) {
        // trim: false keeps the space that belongs before the marked word;
        // trimming it would run the two words together on the page.
        spans.add(
          TextSpan(
            text: displayText(text.substring(at, form.start), trim: false),
          ),
        );
      }
      final String key = '$_index:${form.start}';
      final TapGestureRecognizer tap = _marks.putIfAbsent(key, () {
        final TapGestureRecognizer r = TapGestureRecognizer();
        r.onTap = () => _openNote(form, _anchors['$_index:${piece.start}']!);
        return r;
      });
      spans.add(
        TextSpan(
          text: displayText(text.substring(form.start, form.end)),
          recognizer: tap,
          style: TextStyle(
            backgroundColor: p.gold.withValues(alpha: 0.10),
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: p.gold,
            decorationThickness: 1.6,
          ),
        ),
      );
      at = form.end;
    }
    if (at < piece.end) {
      spans.add(TextSpan(text: displayText(text.substring(at, piece.end))));
    }
    return spans;
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.label,
    required this.arrow,
    required this.palette,
    this.onTap,
    this.arrowFirst = false,
  });

  final String label;
  final IconData arrow;
  final ReadingPalette palette;
  final VoidCallback? onTap;

  /// True when the arrow sits at the outer edge, before the chapter name.
  final bool arrowFirst;

  @override
  Widget build(BuildContext context) {
    final Color ink = onTap == null ? palette.hair : palette.gold;
    return SizedBox(
      height: 48,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Align(
            alignment: arrowFirst
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (arrowFirst) ...<Widget>[
                  Icon(arrow, size: 16, color: ink),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ui(UiStep.body, weight: FontWeight.w600, color: ink),
                  ),
                ),
                if (!arrowFirst) ...<Widget>[
                  const SizedBox(width: 6),
                  Icon(arrow, size: 16, color: ink),
                ],
              ],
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
            style: ui(UiStep.row, weight: FontWeight.w600, color: palette.gold),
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
            style: ui(UiStep.meta, color: palette.ink2, height: 1.6),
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
            style: ui(UiStep.meta, weight: FontWeight.w600, color: palette.gold),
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

/// The note a marked word opens: what the ministry's page prints, what the text
/// says instead, and how far the Bulletin has confirmed it. It is placed over
/// the page beside the paragraph, never in the flow, so the text under the
/// reader's thumb does not move.
class _PrintFormNote extends StatelessWidget {
  const _PrintFormNote({
    required this.form,
    required this.palette,
    required this.left,
    required this.width,
    required this.onClose,
    this.top,
    this.bottom,
  });

  final PrintForm form;
  final ReadingPalette palette;
  final double left;
  final double width;
  final VoidCallback onClose;
  final double? top;
  final double? bottom;

  /// The line under the two forms. Three states, and they say three different
  /// things: the Bulletin settled it, the Bulletin did not, or nobody has
  /// looked yet.
  String get _state {
    switch (form.bulletin) {
      case 'confirmed':
        return form.hasBulletin
            ? 'الجريدة الرسمية: ${form.bulletinRef}'
            : 'مثبتة في الجريدة الرسمية';
      case 'unconfirmed':
        return 'قوبلت في الجريدة الرسمية ولم تُحسم';
      default:
        return 'لم تُقابل بعد بالجريدة الرسمية';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: const SizedBox.shrink(),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          bottom: bottom,
          width: width,
          child: Material(
            color: Colors.transparent,
            child: Container(
              key: const ValueKey<String>('print-form-note'),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: palette.panel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Tokens.gold.withValues(alpha: 0.55)),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Tokens.shade,
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'كما وردت في المصدر',
                    textAlign: TextAlign.start,
                    style: ui(UiStep.meta, color: palette.gold, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    displayText(form.printed),
                    textAlign: TextAlign.start,
                    textDirection: TextDirection.rtl,
                    style: amiri(22, color: palette.ink, height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Container(height: 1, color: palette.hair),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      children: <InlineSpan>[
                        TextSpan(
                          text: 'المقصود: ',
                          style: ui(UiStep.meta, color: palette.ink2, height: 1.5),
                        ),
                        TextSpan(
                          text: displayText(form.corrected),
                          style: ui(
                            15,
                            weight: FontWeight.w600,
                            color: palette.ink,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.start,
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _state,
                    textAlign: TextAlign.start,
                    style: ui(UiStep.meta, color: palette.ink2, height: 1.6),
                  ),
                  if (form.page != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      'الصفحة ${form.page}',
                      textAlign: TextAlign.start,
                      style: ui(UiStep.meta, color: palette.ink2, height: 1.6),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
