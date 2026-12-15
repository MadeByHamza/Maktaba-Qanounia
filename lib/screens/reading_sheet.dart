import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';

/// Said in one place so the reader's sheet and the sources screen cannot drift
/// apart, and worded so it does not claim authority for a corrected word: the
/// page of the Bulletin is the reference, not this app.
const String kNotOfficialNote =
    'هذا التطبيق نسخة للقراءة، وليس نسخة رسمية من النص القانوني. والمرجع في كل حال هو الجريدة الرسمية.';

/// The colours of the reading surface in each of the three appearances.
///
/// Only the reading surface changes with the setting. The home, search, chapter
/// and sources screens keep their emerald chrome; that is the reading of the
/// spec this build follows, and it is one of the two points still with the user.
class ReadingPalette {
  const ReadingPalette({
    required this.page,
    required this.sheet,
    required this.panel,
    required this.ink,
    required this.ink2,
    required this.hair,
    required this.gold,
    required this.ornament,
    required this.number,
  });

  final Color page;
  final Color sheet;
  final Color panel;
  final Color ink;
  final Color ink2;
  final Color hair;
  final Color gold;
  final Color ornament;
  final Color number;

  static ReadingPalette of(ReadingAppearance appearance) {
    switch (appearance) {
      case ReadingAppearance.light:
        // Fixed paper, not the chrome's: with the dark chrome on, the chrome's
        // surface is near-black, and a reading page that borrowed it drew the
        // preamble's title in dark green on near-black. The page is paper in
        // this appearance whatever the app's chrome is doing.
        return const ReadingPalette(
          page: Color(0xFFFFFFFF),
          sheet: Color(0xFFFFFFFF),
          panel: Color(0xFFFFFFFF),
          ink: Color(0xFF14241E),
          ink2: Color(0xFF5B665F),
          hair: Color(0xFFD9DED6),
          gold: Color(0xFF7A5A17),
          ornament: Color(0xFF9A7B33),
          number: Color(0xFF0F4A38),
        );
      case ReadingAppearance.sepia:
        return ReadingPalette(
          page: Tokens.sepia,
          sheet: Color(0xFFF2E7CC),
          panel: Color(0xFFF2E7CC),
          ink: Tokens.sepiaInk,
          ink2: Color(0xFF6B5B3A),
          hair: Color(0xFFCDBB92),
          gold: Tokens.goldOnIvory,
          ornament: Tokens.ornamentOnIvory,
          number: Tokens.spineConstitution,
        );
      case ReadingAppearance.dark:
        return ReadingPalette(
          page: Tokens.night,
          sheet: Tokens.night,
          panel: Tokens.sheet,
          ink: Tokens.ivory,
          ink2: Tokens.mutedOnDark,
          hair: Tokens.controlBorder,
          gold: Tokens.goldLight,
          ornament: Tokens.gold,
          number: Tokens.goldLight,
        );
    }
  }
}

/// The reading sheet: text size and the three appearances.
Future<void> showReadingSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    // The root navigator, not the tab's: the tab lives above the nav bar, so a
    // sheet shown on it stops at the bar and reads as a panel wedged into the
    // page. On the root the sheet covers the bar, the way a sheet should.
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x99000000),
    isScrollControlled: true,
    builder: (BuildContext context) => const _ReadingSheet(),
  );
}

class _ReadingSheet extends StatelessWidget {
  const _ReadingSheet();

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    final double bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      decoration: BoxDecoration(
        color: Tokens.sheet,
        borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.sheetRadius)),
        border: Border(top: BorderSide(color: Tokens.gold)),
      ),
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('إعدادات القراءة', textAlign: TextAlign.start, style: amiri(22, color: Tokens.ivory)),
          const SizedBox(height: 18),
          Text('حجم الخط', textAlign: TextAlign.start, style: ui(UiStep.label, color: Tokens.mutedOnDark)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _SheetButton(
                label: 'أ−',
                fontSize: UiStep.body,
                onTap: () => state.setTextStep(state.textStep - 1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StepSlider(
                  value: state.textStep,
                  count: AppState.textSteps.length,
                  onChanged: state.setTextStep,
                ),
              ),
              const SizedBox(width: 12),
              _SheetButton(
                label: 'أ+',
                fontSize: UiStep.heading,
                onTap: () => state.setTextStep(state.textStep + 1),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 16),
          // A reader meets this where he changes how he reads, once, quietly.
          // It must not read as though a checked word were the official text:
          // the reference is the Bulletin, always.
          Text(
            kNotOfficialNote,
            textAlign: TextAlign.start,
            style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.7),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 50,
            child: Material(
              color: Tokens.gold,
              borderRadius: BorderRadius.circular(25),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                child: Center(
                  child: Text(
                    'تم',
                    style: ui(UiStep.row, weight: FontWeight.w600, color: Tokens.onGold),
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

class _SheetButton extends StatelessWidget {
  const _SheetButton({required this.label, required this.fontSize, this.onTap});

  final String label;
  final double fontSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 48,
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(side: BorderSide(color: Tokens.controlBorder)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(child: Text(label, style: ui(fontSize, color: Tokens.ivory))),
        ),
      ),
    );
  }
}

/// The size slider: five stops on a 4px track, with the whole 44px height
/// tappable so the target clears the spec's minimum.
/// Which step a touch at [dx] picks. Right to left the low end is the right
/// edge, so the position is read from that edge.
int _stepAt(double dx, double width, int count, TextDirection direction) {
  double t = (dx / width).clamp(0.0, 1.0);
  if (direction == TextDirection.rtl) t = 1 - t;
  return (t * (count - 1)).round();
}

class _StepSlider extends StatelessWidget {
  const _StepSlider({required this.value, required this.count, required this.onChanged});

  final int value;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tokens.minTouch,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double width = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (TapDownDetails d) => onChanged(
                _stepAt(d.localPosition.dx, width, count, Directionality.of(context))),
            onHorizontalDragUpdate: (DragUpdateDetails d) => onChanged(
                _stepAt(d.localPosition.dx, width, count, Directionality.of(context))),
            child: Center(
              child: Stack(
                // Directional, so the track fills from the right when the app
                // reads right to left, which is the only way it reads.
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: Tokens.controlBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: count <= 1 ? 1 : value / (count - 1),
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: Tokens.gold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional(
                      -1 + 2 * (count <= 1 ? 1 : value / (count - 1)),
                      0,
                    ),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(color: Tokens.gold, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

