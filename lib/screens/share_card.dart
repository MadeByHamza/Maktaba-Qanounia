import 'dart:typed_data';
import 'dart:ui' as dart_ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;

import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'reading_sheet.dart';

/// The picture the share sheet sends: one article on the app's own paper, with
/// the law's name and the article's number on it, and none of the app's chrome.
///
/// He asked for this instead of a wall of text: «If someone wants to share a
/// code or a Ness 9anouni it should be in an image.»
class ArticleShareCard extends StatelessWidget {
  const ArticleShareCard({
    super.key,
    required this.doc,
    required this.article,
    required this.palette,
  });

  final LibraryDocument doc;
  final Article article;
  final ReadingPalette palette;

  /// The card's width in logical pixels. Captured at 3× it is 1260 px wide,
  /// which stays sharp on a phone and readable when forwarded.
  static const double width = 420;

  @override
  Widget build(BuildContext context) {
    final ReadingPalette p = palette;
    // The card is captured off-screen, where the app's own Directionality is
    // not guaranteed to reach it. It carries its own right-to-left direction
    // and its own Arabic base style, so the paragraph can never lay out
    // left-to-right in the picture.
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTextStyle(
        style: amiri(21, color: p.ink, height: 1.95),
        textAlign: TextAlign.right,
        child: _card(p),
      ),
    );
  }

  Widget _card(ReadingPalette p) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: p.page,
        border: Border.all(color: p.hair),
      ),
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: StarOrnament(
              size: 30,
              color: p.ornament,
              strokeWidth: 1.5,
              innerSquare: false,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            doc.title,
            textAlign: TextAlign.center,
            style: amiri(22, color: p.ink, height: 1.4),
          ),
          const SizedBox(height: 8),
          Text(
            '${doc.articleTerm} ${displayNumber(article.number)}',
            textAlign: TextAlign.center,
            style: aNumber.copyWith(color: p.number, fontSize: 30),
          ),
          const SizedBox(height: 12),
          Center(
            child: Container(width: 56, height: 1, color: p.gold),
          ),
          const SizedBox(height: 18),
          Text(
            displayText(article.text),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: aBody(21, color: p.ink, height: 1.95),
          ),
          if (article.repealed) ...<Widget>[
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.gold.withValues(alpha: 0.5)),
                ),
                child: Text(
                  'ملغى',
                  style: ui(12, weight: FontWeight.w600, color: p.gold),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Divider(height: 1, thickness: 1, color: p.hair),
          const SizedBox(height: 10),
          Text(
            'المكتبة القانونية',
            textAlign: TextAlign.center,
            style: ruqaa(15, color: p.ink2, height: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Renders the card behind the given key into PNG bytes, at [pixelRatio].
/// Returns null when the card is not laid out yet, and the caller then falls
/// back to sharing the plain text.
Future<Uint8List?> captureArticleImage(
  GlobalKey key, {
  double pixelRatio = 3,
}) async {
  final RenderObject? object = key.currentContext?.findRenderObject();
  if (object is! RenderRepaintBoundary) return null;
  final dart_ui.Image image = await object.toImage(pixelRatio: pixelRatio);
  final ByteData? data = await image.toByteData(format: dart_ui.ImageByteFormat.png);
  image.dispose();
  return data?.buffer.asUint8List();
}
