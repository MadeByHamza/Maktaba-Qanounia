import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../ornament_field.dart';
import '../theme.dart';

/// The opening screen: the khatam lattice on the emerald ground, the mark, the
/// name, a gold rule and the one line he wrote, with the start button anchored
/// at the foot.
///
/// It is laid out, not painted: every element is a widget that reflows, so the
/// same screen holds on a small phone and a large one. It always draws in the
/// dark palette, whatever appearance the reader saved, because it is the app's
/// own face and it shows once.
/// Decodes the mark from `assets/logo.svg` into a vector picture.
///
/// The opening screen calls this before `runApp`, so the very first frame of a
/// first launch already carries the mark: `SvgPicture` loads its asset through
/// a future, which would put the mark a frame or two behind the ground, the
/// name and the button on the one screen this matters on. Returns null if the
/// asset cannot be decoded, and the screen falls back to the widget.
Future<PictureInfo?> loadWelcomeMark() async {
  try {
    final ByteData data = await rootBundle.load('assets/logo.svg');
    return await vg.loadPicture(SvgBytesLoader(data.buffer.asUint8List()), null);
  } catch (_) {
    return null;
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart, this.mark});

  final VoidCallback onStart;

  /// The decoded mark, already in vector form. Null only when decoding failed.
  final PictureInfo? mark;

  static const Color ground = Color(0xFF0A1F19);
  static const Color gold = Color(0xFFC9A45C);
  static const Color ivory = Color(0xFFF7F3EA);
  static const Color onGold = Color(0xFF0A1F19);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ground,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: OrnamentField(color: ivory.withValues(alpha: 0.09)),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) {
                // The mock-up is 360 wide. Everything below it is that drawing
                // times one factor, so a narrow phone gets a smaller mark and a
                // large one gets a larger mark, and neither one overflows.
                final double s = (box.maxWidth / 360).clamp(0.82, 1.30);
                return Column(
                  children: <Widget>[
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(
                                width: 189 * s,
                                height: 189 * s * 193 / 214,
                                child: mark == null
                                    ? SvgPicture.asset('assets/logo.svg',
                                        fit: BoxFit.contain)
                                    : CustomPaint(painter: _MarkPainter(mark!)),
                              ),
                              SizedBox(height: 40 * s),
                              Text(
                                'المكتبة القانونية',
                                maxLines: 1,
                                style: amiri(42.7 * s, color: ivory, height: 1.2),
                              ),
                              SizedBox(height: 17.6 * s),
                              Container(
                                width: 40 * s,
                                height: 1.4 * s,
                                decoration: BoxDecoration(
                                  color: gold,
                                  borderRadius: BorderRadius.circular(0.7 * s),
                                ),
                              ),
                              SizedBox(height: 16.7 * s),
                              Text(
                                'القانون المغربي في مكان واحد',
                                maxLines: 1,
                                style: ui(UiStep.title * s,
                                    color: ivory.withValues(alpha: 0.85), height: 1.4),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(28 * s, 0, 28 * s, 38 * s),
                      child: SizedBox(
                        height: 52 * s,
                        width: double.infinity,
                        child: Material(
                          color: gold,
                          shape: const StadiumBorder(),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onStart,
                            child: Center(
                              child: Text(
                                'ابدأ التصفح',
                                style: ui(UiStep.title * s,
                                    weight: FontWeight.w600, color: onGold),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws the decoded mark into whatever box it is given, keeping its shape.
class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.info);

  final PictureInfo info;

  @override
  void paint(Canvas canvas, Size size) {
    final Size source = info.size;
    final double scale =
        math.min(size.width / source.width, size.height / source.height);
    canvas.save();
    canvas.translate((size.width - source.width * scale) / 2,
        (size.height - source.height * scale) / 2);
    canvas.scale(scale);
    canvas.drawPicture(info.picture);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.info != info;
}
