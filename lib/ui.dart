/// Shared UI pieces: cards, pills, chips, the floating navigation bar and the
/// Arabic search highlighting.
library;

import 'package:material_ui/material_ui.dart';

import 'arabic.dart';
import 'models.dart';
import 'theme.dart';

class CardBox extends StatelessWidget {
  const CardBox({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color = Tokens.card,
    this.radius = Tokens.cardRadius,
    this.shadow = true,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final bool shadow;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: shadow ? Tokens.softShadow : null,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// The warm tinted panel that carries the article or chapter number.
class TintBox extends StatelessWidget {
  const TintBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.radius = Tokens.panelRadius,
    this.color = Tokens.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius)),
      child: child,
    );
  }
}

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 42,
    this.color = Tokens.card,
    this.iconColor = Tokens.ink,
    this.iconSize = 20,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color color;
  final Color iconColor;
  final double iconSize;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: Tokens.softShadow,
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: button,
        ),
      ),
    );
  }
}

/// Centred page title with optional side buttons (RTL: [start] sits right).
class PageBar extends StatelessWidget {
  const PageBar({super.key, required this.title, this.start, this.end});

  final String title;
  final Widget? start;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Text(title, style: tPageTitle, textAlign: TextAlign.center),
          PositionedDirectional(
            start: 0,
            child: start ?? const SizedBox.shrink(),
          ),
          PositionedDirectional(
            end: 0,
            child: end ?? const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.label, this.trailing});

  final String label;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: <Widget>[
          Expanded(child: Text(label, style: tSection, textAlign: TextAlign.start)),
          if (trailing != null) Text(trailing!, style: tMeta),
        ],
      ),
    );
  }
}

class ChipLabel extends StatelessWidget {
  const ChipLabel({
    super.key,
    required this.text,
    this.bg = Tokens.card,
    this.fg = Tokens.ink2,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  });

  final String text;
  final Color bg;
  final Color fg;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Tokens.chipRadius)),
      child: Text(text, style: tChip.copyWith(color: fg), maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Rounded square carrying an article number.
class NumberBadge extends StatelessWidget {
  const NumberBadge({super.key, required this.number, this.size = 44, this.fontSize = 15});

  final String number;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Tokens.tint,
        borderRadius: BorderRadius.circular(Tokens.badgeRadius),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(number, style: tNumberBadge.copyWith(fontSize: fontSize, color: Tokens.accent)),
      ),
    );
  }
}

/// Home search field: a pill that opens the search tab.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.hint, this.onTap});

  final String hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Tokens.card,
          borderRadius: BorderRadius.circular(26),
          boxShadow: Tokens.softShadow,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                hint,
                style: ui(14.5, color: Tokens.ink3),
                textAlign: TextAlign.start,
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.search, size: 21, color: Tokens.ink2),
          ],
        ),
      ),
    );
  }
}

/// The floating pill navigation at the foot of the library screens.
class DostorNavBar extends StatelessWidget {
  const DostorNavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  static const List<(IconData, String)> _items = <(IconData, String)>[
    (Icons.menu_book_outlined, 'المكتبة'),
    (Icons.search, 'البحث'),
    (Icons.bookmark_border, 'المحفوظات'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(32),
        boxShadow: Tokens.navShadow,
      ),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _items.length; i++)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: _items[i].$2,
                child: GestureDetector(
                  key: ValueKey<String>('nav-$i'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: i == index ? Tokens.tint : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          _items[i].$1,
                          size: 21,
                          color: i == index ? Tokens.accent : Tokens.navIdle,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _items[i].$2,
                          style: ui(
                            11,
                            weight: FontWeight.w600,
                            color: i == index ? Tokens.accent : Tokens.navIdle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Search highlighting: splits [text] into spans, tinting every occurrence of
/// [query] after the same Arabic folding used for matching.
List<InlineSpan> highlightSpans(
  String text,
  String query,
  TextStyle base, {
  Color highlightBg = Tokens.tintStrong,
  Color highlightFg = Tokens.accent,
}) {
  final String q = normalizeQuery(query);
  if (q.isEmpty) return <InlineSpan>[TextSpan(text: text, style: base)];

  final Normalized norm = normalize(text);
  final List<InlineSpan> spans = <InlineSpan>[];
  int cursor = 0;
  int from = 0;
  while (true) {
    final int hit = norm.text.indexOf(q, from);
    if (hit < 0) break;
    final int origStart = norm.map[hit];
    final int origEnd = norm.map[hit + q.length - 1] + 1;
    if (origStart > cursor) {
      spans.add(TextSpan(text: text.substring(cursor, origStart), style: base));
    }
    spans.add(TextSpan(
      text: text.substring(origStart, origEnd),
      style: base.copyWith(
        color: highlightFg,
        backgroundColor: highlightBg,
        fontWeight: FontWeight.w600,
      ),
    ));
    cursor = origEnd;
    from = hit + q.length;
  }
  if (cursor < text.length) {
    spans.add(TextSpan(text: text.substring(cursor), style: base));
  }
  return spans;
}

/// A window of article text around the first match, cut on word boundaries.
class Snippet {
  const Snippet(this.text, this.leading, this.trailing);
  final String text;
  final bool leading;
  final bool trailing;
}

Snippet snippetAround(String text, String query, {int before = 55, int after = 150}) {
  final String q = normalizeQuery(query);
  final Normalized norm = normalize(text);
  final int hit = q.isEmpty ? -1 : norm.text.indexOf(q);
  if (hit < 0) {
    final String cut = text.length > before + after ? text.substring(0, before + after) : text;
    return Snippet(cut.trim(), false, text.length > cut.length);
  }
  int start = norm.map[hit] - before;
  if (start < 0) start = 0;
  if (start > 0) {
    final int space = text.indexOf(' ', start);
    if (space >= 0 && space < norm.map[hit]) start = space + 1;
  }
  int end = norm.map[hit] + after;
  if (end > text.length) end = text.length;
  if (end < text.length) {
    final int space = text.lastIndexOf(' ', end);
    if (space > norm.map[hit]) end = space;
  }
  return Snippet(text.substring(start, end).trim(), start > 0, end < text.length);
}

/// `من الفصل 19 إلى الفصل 40`
String rangeLabel(LibraryDocument doc, int firstIndex, int lastIndex) {
  if (firstIndex > lastIndex) return '';
  final String first = doc.articles[firstIndex].number;
  final String last = doc.articles[lastIndex].number;
  if (first == last) return '${doc.articleTerm} $first';
  return 'من ${doc.articleTerm} $first إلى ${doc.articleTerm} $last';
}

/// Plural label for a chapter group heading, e.g. `22 فصلاً`.
String countLabelFor(LibraryDocument doc, int count) {
  if (count == 1) return '1 ${doc.articleTerm}';
  if (count == 2) return '${doc.articleTerm}ان';
  if (count >= 3 && count <= 10) return '$count ${doc.articleTerm}';
  return '$count ${doc.articleTerm == 'المادة' ? 'مادة' : 'فصلاً'}';
}
