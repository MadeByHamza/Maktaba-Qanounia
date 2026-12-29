/// الإعدادات: the appearance, then the reading, then the app.
library;

import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../counts.dart';
import '../version.dart';
import 'tokens.dart';
import 'widgets.dart';

class WSettingsScreen extends StatelessWidget {
  const WSettingsScreen({super.key, required this.state, this.onOpenSaved});

  final AppState state;
  final VoidCallback? onOpenSaved;

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(state.appearance);
    final int saved = state.savedArticles.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(t: t, title: 'الإعدادات'),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                WSectionLabel(t: t, text: 'المظهر'),
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: <Widget>[
                      for (int i = 0; i < ReadingAppearance.values.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(
                          child: _Swatch(
                            t: t,
                            look: ReadingAppearance.values[i],
                            on: state.appearance == ReadingAppearance.values[i],
                            label: const <String>['نهاري', 'ورقي', 'ليلي'][i],
                            onTap: () => state.setAppearance(ReadingAppearance.values[i]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                WSectionLabel(t: t, text: 'القراءة', top: 30),
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: Row(
                    children: <Widget>[
                      Text('حجم الخط', style: wui(10.5, color: t.ink, height: 1.3)),
                      const Spacer(),
                      Text('${(state.textScale * 100).round()}٪', style: wui(10.5, color: t.muted, height: 1.3)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: _StepSlider(
                    t: t,
                    value: state.textStep / (AppState.textSteps.length - 1),
                    onChanged: (double v) => state.setTextStep((v * (AppState.textSteps.length - 1)).round()),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text('تباعد الأسطر', style: wui(10.5, color: t.ink, height: 1.3)),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: _Segment(t: t, value: state.lineStep, onChanged: state.setLineStep),
                ),
                WSectionLabel(t: t, text: 'مكتبي', top: 30),
                GestureDetector(
                  onTap: onOpenSaved,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 11),
                    child: Row(
                      children: <Widget>[
                        Text('المحفوظات', style: wui(10.5, color: t.ink, height: 1.3)),
                        const Spacer(),
                        Text(savedCount(saved), style: wui(9.5, color: t.muted, height: 1.4)),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 13),
                  child: Row(
                    children: <Widget>[
                      Text('الملاحظات', style: wui(10.5, color: t.ink, height: 1.3)),
                      const Spacer(),
                      Text(notesCount(0), style: wui(9.5, color: t.muted, height: 1.4)),
                    ],
                  ),
                ),
                WSectionLabel(t: t, text: 'عن التطبيق', top: 30),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text(
                    'قارئ للنصوص القانونية المغربية، يعمل دون اتصال، ولا حساب فيه، ولا يجمع شيئاً عن قارئه.',
                    textAlign: TextAlign.right,
                    style: wui(10.5, color: t.muted, height: 1.95),
                  ),
                ),
                const SizedBox(height: 26),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 6),
          child: Row(
            children: <Widget>[
              Text('الإصدار $kAppVersion', style: wui(9, color: t.muted, height: 1.4)),
              const Spacer(),
              Text('المرجع في كل حال هو الجريدة الرسمية', style: wui(9, color: t.muted, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.t, required this.look, required this.on, required this.label, required this.onTap});

  final WTokens t;
  final ReadingAppearance look;
  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final WTokens p = WTokens.of(look);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 42,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: on ? t.ink : t.ring, width: on ? 1.4 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(flex: 6, child: ColoredBox(color: p.ground)),
                Expanded(flex: 4, child: ColoredBox(color: p.step)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: wui(9, color: on ? t.ink : t.muted, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// The five stops of the type size on one hairline: a filled run from the
/// right, and a small knob where it ends.
class _StepSlider extends StatelessWidget {
  const _StepSlider({required this.t, required this.value, required this.onChanged});

  final WTokens t;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double w = c.maxWidth;
        void setFrom(double dx) => onChanged((1 - (dx / w)).clamp(0.0, 1.0));
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails d) => setFrom(d.localPosition.dx),
          onHorizontalDragUpdate: (DragUpdateDetails d) => setFrom(d.localPosition.dx),
          child: SizedBox(
            height: 18,
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Positioned(left: 0, right: 0, top: 8.5, child: Container(height: 1, color: t.hair)),
                Positioned(
                  right: 0,
                  top: 8.5,
                  child: Container(height: 1, width: w * value, color: t.ink),
                ),
                Positioned(
                  right: (w * value) - 4.5,
                  top: 4,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(color: t.ink, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.t, required this.value, required this.onChanged});

  final WTokens t;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.step, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < AppState.lineNames.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: i == value ? t.ground : null,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    AppState.lineNames[i],
                    textAlign: TextAlign.center,
                    style: wui(
                      10.5,
                      color: i == value ? t.ink : t.muted,
                      weight: i == value ? FontWeight.w700 : FontWeight.w400,
                      height: 1.3,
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
