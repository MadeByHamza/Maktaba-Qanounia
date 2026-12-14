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
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onStart});

  final VoidCallback onStart;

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
                              SvgPicture.asset(
                                'assets/logo.svg',
                                width: 189 * s,
                                height: 189 * s * 193 / 214,
                                fit: BoxFit.contain,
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
                                style: ui(16.6 * s,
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
                                style: ui(16 * s,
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
