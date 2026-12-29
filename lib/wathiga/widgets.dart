/// The parts every الوثيقة screen is built from: the heading with its rule,
/// the red mark, the stamp, the search field and the bar at the foot.
library;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// A heading, an optional count on the far side, and the rule that closes it.
class WHeader extends StatelessWidget {
  const WHeader({
    super.key,
    required this.t,
    required this.title,
    this.meta,
    this.titleSize = 15,
  });

  final WTokens t;
  final String title;
  final String? meta;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: wui(titleSize, weight: FontWeight.w700, color: t.ink, height: 1.3),
                ),
              ),
              if (meta != null) ...<Widget>[
                const SizedBox(width: 12),
                Text(
                  meta!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.left,
                  style: wui(10.5, color: t.muted, height: 1.4),
                ),
              ],
            ],
          ),
          Container(height: 1, margin: const EdgeInsets.only(top: 9), color: t.rule),
        ],
      ),
    );
  }
}

/// A short red rule with a word under it. The only red on the screen.
class WRedMark extends StatelessWidget {
  const WRedMark({
    super.key,
    required this.t,
    required this.label,
    this.width = 30,
    this.labelColor,
  });

  final WTokens t;
  final String label;
  final double width;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(width: width, height: 1.6, color: t.red),
        const SizedBox(height: 7),
        Text(label, style: wui(11, weight: FontWeight.w700, color: labelColor ?? t.red)),
      ],
    );
  }
}

/// The article number in its box: the one place a corner is drawn round the
/// number, and the only box on any screen.
class WStamp extends StatelessWidget {
  const WStamp({super.key, required this.t, required this.number, this.size = 42, this.label = 'الفصل'});

  final WTokens t;
  final String number;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(label, textAlign: TextAlign.center, style: wui(8.5, color: t.muted, height: 1.2)),
          const SizedBox(height: 5),
          Container(
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(border: Border.all(color: t.ink, width: 1)),
            child: Text(number, style: wui(size * 0.44, weight: FontWeight.w700, color: t.ink, height: 1.1)),
          ),
        ],
      ),
    );
  }
}

/// A magnifier drawn to the design's weight: a 1.6px stroke, not the icon set's
/// heavier one.
class WGlass extends StatelessWidget {
  const WGlass({super.key, required this.color, this.size = 14});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _GlassPainter(color),
  );
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double k = size.width / 16;
    final Paint p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * k
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(7 * k, 7 * k), 4.6 * k, p);
    canvas.drawLine(Offset(10.6 * k, 10.6 * k), Offset(14 * k, 14 * k), p);
  }

  @override
  bool shouldRepaint(_GlassPainter old) => old.color != color;
}

/// The search field: a rounded band one neutral step above the ground. The
/// corner is round because a field is a control; every row below it is square.
class WSearchField extends StatelessWidget {
  const WSearchField({
    super.key,
    required this.t,
    this.hint,
    this.child,
    this.onTap,
    this.clear,
  });

  final WTokens t;
  final String? hint;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? clear;

  @override
  Widget build(BuildContext context) {
    final Widget body = child ??
        Text(
          hint ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: wui(11.5, color: t.muted, height: 1.3),
        );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: t.step, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: <Widget>[
            WGlass(color: t.muted),
            const SizedBox(width: 9),
            Expanded(child: body),
            if (clear != null)
              GestureDetector(
                onTap: clear,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text('×', style: wui(14, color: t.muted, height: 1.1)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The bar at the foot. Words, not glyphs: no icons, no pills.
class WNavBar extends StatelessWidget {
  const WNavBar({super.key, required this.t, required this.active, required this.onSelect});

  final WTokens t;
  final int active;
  final ValueChanged<int> onSelect;

  static const List<String> items = <String>['المكتبة', 'البحث', 'المحفوظات', 'الإعدادات'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            for (int i = 0; i < items.length; i++)
              GestureDetector(
                onTap: () => onSelect(i),
                behavior: HitTestBehavior.opaque,
                child: Text(
                  items[i],
                  style: wui(
                    11,
                    color: i == active ? t.ink : t.muted,
                    weight: i == active ? FontWeight.w700 : FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A hairline that closes a block. One pixel, no box, no label: the line does
/// the work the ground already sets up.
class WHair extends StatelessWidget {
  const WHair({super.key, required this.t, this.top = 13});
  final WTokens t;
  final double top;

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, margin: EdgeInsets.only(top: top), color: t.hair);
}

/// The small label above a group in الإعدادات: 9px, spaced, muted.
class WSectionLabel extends StatelessWidget {
  const WSectionLabel({super.key, required this.t, required this.text, this.top = 0});
  final WTokens t;
  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(text, style: wui(9, color: t.muted, height: 1.2, letterSpacing: 1)),
  );
}
