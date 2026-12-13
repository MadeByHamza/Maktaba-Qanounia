import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_state.dart';

import 'arabic.dart';
import 'models.dart';
import 'theme.dart';

/// The eight-point star used as a pattern behind the continue-reading card and
/// as the app's mark. Two squares, one turned 45 degrees, which is the same
/// construction the design uses for its ornament.
class StarOrnament extends StatelessWidget {
  const StarOrnament({
    super.key,
    this.size = 34,
    this.color,
    this.strokeWidth = 1.6,
    this.withCircle = false,
    this.innerSquare = true,
  });

  final double size;
  final Color? color;
  final double strokeWidth;
  final bool withCircle;
  final bool innerSquare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(
          color: color ?? Tokens.gold,
          strokeWidth: strokeWidth,
          withCircle: withCircle,
          innerSquare: innerSquare,
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter({
    required this.color,
    required this.strokeWidth,
    required this.withCircle,
    required this.innerSquare,
  });

  final Color color;
  final double strokeWidth;
  final bool withCircle;
  final bool innerSquare;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final double side = size.width * 0.54;
    final Rect rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: side,
      height: side,
    );
    canvas.drawRect(rect, paint);
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(math.pi / 4);
    canvas.translate(-size.width / 2, -size.height / 2);
    canvas.drawRect(rect, paint);
    canvas.restore();
    if (innerSquare) {
      final double inner = side * 0.46;
      final Rect r2 = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: inner,
        height: inner,
      );
      canvas.drawRect(r2, paint);
      canvas.save();
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(math.pi / 4);
      canvas.translate(-size.width / 2, -size.height / 2);
      canvas.drawRect(r2, paint);
      canvas.restore();
    }
    if (withCircle) {
      canvas.drawCircle(size.center(Offset.zero), size.width * 0.145, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.strokeWidth != strokeWidth || old.withCircle != withCircle;
}

/// The tiled star pattern behind the continue-reading card, at the low opacity
/// the artboard uses for it.
class StarPattern extends StatelessWidget {
  const StarPattern({super.key, this.cell = 54, this.opacity = 0.14});

  final double cell;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _PatternPainter(cell: cell, opacity: opacity),
        size: Size.infinite,
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  _PatternPainter({required this.cell, required this.opacity});

  final double cell;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Tokens.gold.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    for (double y = 0; y < size.height + cell; y += cell) {
      for (double x = 0; x < size.width + cell; x += cell) {
        final Offset c = Offset(x, y);
        final double r = cell * 0.2;
        final Rect rect = Rect.fromCenter(center: c, width: r, height: r);
        canvas.drawRect(rect, paint);
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(math.pi / 4);
        canvas.translate(-c.dx, -c.dy);
        canvas.drawRect(rect, paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.cell != cell || old.opacity != opacity;
}

/// A book-cover tile: the letter of the text on its own colour.
class BookTile extends StatelessWidget {
  const BookTile({super.key, required this.letter, required this.color, this.size = 48});

  final String letter;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 40 / 48,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(letter, style: aSpine.copyWith(fontSize: size * 22 / 48)),
    );
  }
}

/// A 44 x 44 round button with a hairline, for a header row.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    this.icon,
    this.child,
    this.onTap,
    this.tooltip,
    this.color,
    this.foreground,
  });

  final IconData? icon;
  final Widget? child;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? color;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final Widget body = child ??
        Icon(icon, size: 20, color: foreground ?? Tokens.ink);
    final Widget button = SizedBox(
      width: Tokens.minTouch,
      height: Tokens.minTouch,
      child: Material(
        color: Colors.transparent,
        shape: CircleBorder(side: BorderSide(color: color ?? Tokens.hairOnIvory)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(child: body),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// The header row: a title, and up to two leading or trailing slots.
class PageBar extends StatelessWidget {
  const PageBar({
    super.key,
    required this.title,
    this.start,
    this.end,
    this.titleStyle,
    this.subtitle,
    this.showAppearance = true,
  });

  final String title;
  final Widget? start;
  final Widget? end;
  final TextStyle? titleStyle;
  final String? subtitle;

  /// The appearance button sits at the end of every page bar: one tap cycles
  /// light, sepia and dark, and the choice is remembered.
  final bool showAppearance;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        if (start != null) start! else const SizedBox(width: Tokens.minTouch),
        Expanded(
          child: Column(
            children: <Widget>[
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle ?? tPageTitle,
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tMeta.copyWith(fontSize: 12, color: Tokens.mutedOnDark),
                ),
              ],
            ],
          ),
        ),
        if (end != null) end! else const SizedBox(width: Tokens.minTouch),
      ],
    );
  }
}

/// The one control that changes the appearance: a circle with the mark of the
/// appearance the tap will take the reader to, so the button says what it does
/// before it is pressed.
class AppearanceButton extends StatelessWidget {
  const AppearanceButton({super.key, this.onDark});

  /// True when the bar sits on a dark surface and the button must draw light.
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final bool dark = onDark ?? state.appearance != ReadingAppearance.light;
    final IconData icon = switch (state.nextAppearance) {
      ReadingAppearance.light => Icons.light_mode_outlined,
      ReadingAppearance.sepia => Icons.wb_twilight_outlined,
      ReadingAppearance.dark => Icons.dark_mode_outlined,
    };
    return RoundButton(
      icon: icon,
      tooltip: 'المظهر',
      color: dark ? Tokens.controlBorder : Tokens.hairOnIvory,
      foreground: dark ? Tokens.ivory : Tokens.ink,
      onTap: state.cycleAppearance,
    );
  }
}

/// A section heading on the emerald ground.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.label, this.trailing});

  final String label;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, textAlign: TextAlign.start, style: aSection)),
        ?trailing,
      ],
    );
  }
}

/// The ivory card that holds a list of rows.
class IvoryCard extends StatelessWidget {
  const IvoryCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
    this.radius = Tokens.rowRadius,
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color ?? Tokens.surface,
        borderRadius: BorderRadius.circular(radius),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// A chip: 44 high, fully rounded, gold when selected.
class FilterChipBox extends StatelessWidget {
  const FilterChipBox({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tokens.minTouch,
      child: Material(
        color: selected ? Tokens.gold : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? Tokens.gold : Tokens.controlBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            // widthFactor keeps the chip as wide as its label: a plain
            // Center fills the loose constraint it is given and every chip
            // would stretch to the full row.
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: tChip.copyWith(color: selected ? Tokens.onGold : Tokens.ivory),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The emerald action bar under an article: حفظ، نسخ، مشاركة، ملاحظة.
class ArticleActionBar extends StatelessWidget {
  const ArticleActionBar({super.key, required this.actions});

  final List<ActionButton> actions;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Tokens.accent,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(6),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < actions.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: SizedBox(
                height: 46,
                child: Material(
                  color: actions[i].selected ? Tokens.gold : Colors.transparent,
                  borderRadius: BorderRadius.circular(Tokens.buttonRadius),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: actions[i].onTap,
                    child: Center(
                      child: Text(
                        actions[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ui(
                          13,
                          weight: FontWeight.w500,
                          color: actions[i].selected ? Tokens.onGold : Tokens.onAccentMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ActionButton {
  const ActionButton({
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
}

/// The bottom navigation: three items on the emerald ground.
class DostorNavBar extends StatelessWidget {
  const DostorNavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  /// Right to left, as the bar reads: المحفوظات، البحث، المكتبة. The appearance
  /// cell sits at the far end of the bar, past the three, behind a hairline.
  static const List<(IconData, String, int)> _items = <(IconData, String, int)>[
    (Icons.bookmark_border, 'المحفوظات', 2),
    (Icons.search, 'البحث', 1),
    (Icons.menu_book_outlined, 'المكتبة', 0),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Tokens.accent,
        border: Border(top: BorderSide(color: Tokens.hairOnDarkSoft)),
      ),
      height: 72,
      child: Row(
        children: <Widget>[
          for (int i = 0; i < _items.length; i++)
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey<String>('nav-${_items[i].$3}'),
                  onTap: () => onSelect(_items[i].$3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        _items[i].$1,
                        size: 22,
                        color: _items[i].$3 == index
                            ? Tokens.onAccent
                            : Tokens.onAccentMuted,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _items[i].$2,
                        style: ui(
                          12,
                          weight: _items[i].$3 == index
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: _items[i].$3 == index
                              ? Tokens.onAccent
                              : Tokens.onAccentMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          // The appearance cell sits beside المحفوظات, cut off from the three
          // tabs by a hairline so the three stay one group and this reads as
          // the one control that is not a tab.
          Container(
            width: 1,
            height: 34,
            color: Tokens.hairOnDarkSoft,
          ),
          const AppearanceCell(),
        ],
      ),
    );
  }
}

/// The appearance control in the bottom bar: the same cycle as before, in the
/// place he asked for it, with the icon of what the next tap gives.
class AppearanceCell extends StatelessWidget {
  const AppearanceCell({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final IconData icon = switch (state.nextAppearance) {
      ReadingAppearance.light => Icons.light_mode_outlined,
      ReadingAppearance.sepia => Icons.wb_twilight_outlined,
      ReadingAppearance.dark => Icons.dark_mode_outlined,
    };
    return SizedBox(
      width: 84,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey<String>('appearance-cell'),
          onTap: state.cycleAppearance,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 22, color: Tokens.onAccentMuted),
              const SizedBox(height: 4),
              Text(
                'المظهر',
                style: ui(12, color: Tokens.onAccentMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The double gold frame around the article page.
class GoldFrame extends StatelessWidget {
  const GoldFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Tokens.gold),
        borderRadius: BorderRadius.circular(Tokens.frameRadius),
      ),
      padding: const EdgeInsets.all(6),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Tokens.hairOnIvorySoft),
          borderRadius: BorderRadius.circular(2),
        ),
        child: child,
      ),
    );
  }
}

/// A scrolling reading surface inside the gold frame.
///
/// The body dissolves into the sheet's own colour at its bottom edge while
/// there is text below it, so a continuing line never looks like the end of the
/// text. The fade clears at the end, so the last line is never dimmed. The top
/// edge is left plain: fading it ghosted the article number.
class FadingScrollSheet extends StatefulWidget {
  const FadingScrollSheet({
    super.key,
    required this.sheetColor,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.controller,
  });

  final Color sheetColor;
  final Widget child;
  final EdgeInsets padding;

  /// Optional outside controller, for a screen that scrolls the body itself.
  final ScrollController? controller;

  @override
  State<FadingScrollSheet> createState() => _FadingScrollSheetState();
}

class _FadingScrollSheetState extends State<FadingScrollSheet> {
  ScrollController? _own;
  bool _more = false;

  ScrollController get _controller => widget.controller ?? (_own ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _controller.removeListener(_onScroll);
    _own?.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final bool more = _controller.position.extentAfter > 4;
    if (more != _more) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: SingleChildScrollView(
            controller: _controller,
            padding: widget.padding,
            child: widget.child,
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
                      widget.sheetColor.withValues(alpha: 0),
                      widget.sheetColor,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The inline spans for a search hit: the match sits on the gold highlight.
List<InlineSpan> highlightSpans(
  String text,
  String query,
  TextStyle base,
) {
  final String q = normalizeQuery(query);
  if (q.isEmpty) return <InlineSpan>[TextSpan(text: displayText(text), style: base)];
  final Normalized norm = normalize(text);
  final List<InlineSpan> spans = <InlineSpan>[];
  int start = 0;
  while (true) {
    final int hit = norm.text.indexOf(q, start);
    if (hit < 0) break;
    final int end = hit + q.length;
    final int from = norm.map[hit];
    final int to = norm.map[end - 1] + 1;
    if (from > start) {
      // Not trimmed: the space before the hit belongs to this segment, and
      // trimming it welds two words together on the card.
      spans.add(TextSpan(
        text: displayText(text.substring(start, from), trim: false),
        style: base,
      ));
    }
    spans.add(TextSpan(
      text: displayText(text.substring(from, to)),
      style: base.copyWith(backgroundColor: Tokens.highlight, color: Tokens.ink),
    ));
    start = to;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: displayText(text.substring(start)), style: base));
  }
  return spans;
}

/// A snippet around the first hit, for a result card.
class Snippet {
  const Snippet(this.text, this.leading, this.trailing);
  final String text;
  final bool leading;
  final bool trailing;

  static Snippet around(String text, String query, {int radius = 70}) {
    final String q = normalizeQuery(query);
    final Normalized norm = normalize(text);
    final int hit = q.isEmpty ? -1 : norm.text.indexOf(q);
    if (hit < 0) {
      final String head = text.length <= radius * 2 ? text : '${text.substring(0, radius * 2)}…';
      return Snippet(head, false, text.length > radius * 2);
    }
    final int from = norm.map[hit];
    int start = from - radius < 0 ? 0 : from - radius;
    int end = from + q.length + radius > text.length ? text.length : from + q.length + radius;
    // Cut on word boundaries so the card never opens or closes on half a word.
    if (start > 0) {
      final int space = text.indexOf(' ', start);
      if (space != -1 && space < from) start = space + 1;
    }
    if (end < text.length) {
      final int space = text.lastIndexOf(' ', end);
      if (space > from + q.length) end = space;
    }
    return Snippet(text.substring(start, end), start > 0, end < text.length);
  }
}

/// `الفصل 19 إلى الفصل 40`
String rangeLabel(LibraryDocument doc, int firstIndex, int lastIndex) {
  if (firstIndex < 0 || lastIndex < firstIndex) return '';
  final String first = displayNumber(doc.articles[firstIndex].number);
  final String last = displayNumber(doc.articles[lastIndex].number);
  if (first == last) return '${doc.articleTerm} $first';
  return 'من ${doc.articleTerm} $first إلى ${doc.articleTerm} $last';
}

/// `22 فصلاً` for a section of a document.
String countLabelFor(LibraryDocument doc, int count) {
  final String unit = doc.articleTerm == 'المادة' ? 'مادة' : 'فصلاً';
  return '$count $unit';
}
