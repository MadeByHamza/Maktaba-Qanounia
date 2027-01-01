import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import '../version.dart';

/// Who the app belongs to: the app's own name, not a person's. One constant, so
/// the line under the about card is a one-line change if the wording changes.
const String kAppOwner = 'المكتبة القانونية';

/// Settings: appearance, reading, about, rights. The button in every page bar
/// cycles the appearance; this screen is where a reader chooses instead.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          children: <Widget>[
            PageBar(
              title: 'الإعدادات',
              showAppearance: false,
              start: RoundButton(
                icon: Icons.chevron_left,
                tooltip: 'رجوع',
                color: Tokens.hairOnDark,
                foreground: Tokens.ivory,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 18),

            // 1. المظهر
            const SectionHeading(label: 'المظهر'),
            const SizedBox(height: 10),
            IvoryCard(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < ReadingAppearance.values.length; i++)
                    _AppearanceRow(
                      appearance: ReadingAppearance.values[i],
                      selected: state.appearance == ReadingAppearance.values[i],
                      onTap: () => state.setAppearance(ReadingAppearance.values[i]),
                      divider: i > 0,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 2. القراءة
            const SectionHeading(label: 'القراءة'),
            const SizedBox(height: 10),
            IvoryCard(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text('حجم الخط', style: ui(UiStep.label, color: Tokens.ink2)),
                      const Spacer(),
                      Text(
                        '${(state.textScale * 100).round()}٪',
                        style: ui(UiStep.label, weight: FontWeight.w600, color: Tokens.goldOnIvory),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < AppState.textSteps.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _StepButton(
                            key: ValueKey<String>('text-step-$i'),
                            label: '${(AppState.textSteps[i] * 100).round()}',
                            selected: i == state.textStep,
                            onTap: () => state.setTextStep(i),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: <Widget>[
                      Text('تباعد الأسطر', style: ui(UiStep.label, color: Tokens.ink2)),
                      const Spacer(),
                      Text(
                        AppState.lineNames[state.lineStep],
                        style: ui(UiStep.label, weight: FontWeight.w600, color: Tokens.goldOnIvory),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      for (int i = 0; i < AppState.lineSteps.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: _StepButton(
                            key: ValueKey<String>('line-step-$i'),
                            label: AppState.lineNames[i],
                            selected: i == state.lineStep,
                            onTap: () => state.setLineStep(i),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'يُطبَّق الحجم والتباعد على نص المادة وعلى عناوينها في صفحة القراءة.',
                    textAlign: TextAlign.start,
                    style: ui(UiStep.meta, color: Tokens.ink2, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 3. عن التطبيق
            const SectionHeading(label: 'عن التطبيق'),
            const SizedBox(height: 10),
            IvoryCard(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _AboutLine(
                    // Named from the library itself: the list used to be typed
                    // out and had fallen three texts behind.
                    text: 'قارئ للنصوص القانونية المغربية: '
                        '${AppScope.of(context).library.documents.map((LibraryDocument d) => d.shortTitle).join('، ')}.',
                  ),
                  const SizedBox(height: 12),
                  _AboutLine(
                    text: 'لطلبة الحقوق ولكل من يحتاج نص المادة نفسها، بلا بحث في ملفات ولا اتصال بالإنترنت.',
                  ),
                  const SizedBox(height: 12),
                  _AboutLine(
                    text: 'يعمل دون اتصال، ولا حساب فيه، ولا يجمع شيئا عن قارئه.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 4. النسخة الاحتياطية
            const SectionHeading(label: 'النسخة الاحتياطية'),
            const SizedBox(height: 10),
            IvoryCard(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 4),
              child: Column(
                children: <Widget>[
                  _BackupRow(
                    label: 'نسخ نسخة احتياطية',
                    hint: 'نص واحد يُحفظ خارج التطبيق: محفوظاتك وموضع قراءتك ومظهرك.',
                    onTap: () => _showExport(context),
                  ),
                  Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                  _BackupRow(
                    label: 'استعادة نسخة',
                    hint: 'الصق نسخة محفوظة ليعود محفوظك وموضع قراءتك.',
                    onTap: () => _showImport(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // 5. الحقوق
            const SectionHeading(label: 'الحقوق'),
            const SizedBox(height: 10),
            IvoryCard(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < state.library.documents.length; i++)
                    _RightsRow(
                      doc: state.library.documents[i],
                      divider: i > 0,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'التطبيق ملك $kAppOwner.',
              textAlign: TextAlign.start,
              style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.7),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'المكتبة القانونية · الإصدار $kAppVersion',
                textAlign: TextAlign.center,
                style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.6),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'نسخة للقراءة، والمرجع في كل حال هو الجريدة الرسمية.',
                textAlign: TextAlign.center,
                style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutLine extends StatelessWidget {
  const _AboutLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.start,
      style: ui(UiStep.label, color: Tokens.ink, height: 1.8),
    );
  }
}

/// One text's line in الحقوق: which text, where its official copy comes from,
/// and the date the copy was taken.
class _RightsRow extends StatelessWidget {
  const _RightsRow({required this.doc, required this.divider});

  final LibraryDocument doc;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final Provenance p = doc.provenance;
    final String source = p.bulletin.isNotEmpty
        ? p.bulletin
        : (p.sourceName.isNotEmpty ? p.sourceName : 'الجريدة الرسمية');
    final String taken = p.consolidation.isNotEmpty
        ? 'نسخة ${p.consolidation}'
        : 'نسخة محينة';
    return Column(
      children: <Widget>[
        if (divider)
          Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(doc.title, style: tRowTitle),
              const SizedBox(height: 3),
              Text(
                '$source · $taken',
                textAlign: TextAlign.start,
                style: tMetaDark.copyWith(fontSize: UiStep.meta, height: 1.6),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: Tokens.minTouch,
      child: Material(
        color: selected ? Tokens.gold : Tokens.hairOnIvorySofter,
        borderRadius: BorderRadius.circular(Tokens.buttonRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: ui(
                13,
                weight: FontWeight.w600,
                color: selected ? Tokens.onGold : Tokens.ink2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppearanceRow extends StatelessWidget {
  const _AppearanceRow({
    required this.appearance,
    required this.selected,
    required this.onTap,
    required this.divider,
  });

  final ReadingAppearance appearance;
  final bool selected;
  final VoidCallback onTap;
  final bool divider;

  String get _label => switch (appearance) {
    ReadingAppearance.light => 'نهاري',
    ReadingAppearance.sepia => 'ورقي',
    ReadingAppearance.dark => 'ليلي',
  };

  String get _note => switch (appearance) {
    ReadingAppearance.light => 'خلفية فاتحة ونص داكن',
    ReadingAppearance.sepia => 'ورق دافئ في كل الشاشات',
    ReadingAppearance.dark => 'أسود قريب ونص عاجي',
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        if (divider)
          Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: ValueKey<String>('appearance-${appearance.name}'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Icon(
                    selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                    size: 20,
                    color: selected ? Tokens.goldOnIvory : Tokens.ink2,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(_label, style: tRowTitle),
                        const SizedBox(height: 2),
                        Text(_note, style: tMetaDark.copyWith(fontSize: UiStep.meta)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}


/// One row of the backup card: a label, a line saying what it does, and a tap.
class _BackupRow extends StatelessWidget {
  const _BackupRow({required this.label, required this.hint, required this.onTap});

  final String label;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: tRowTitle),
            const SizedBox(height: 3),
            Text(hint, textAlign: TextAlign.start, style: tMetaDark.copyWith(fontSize: UiStep.meta, height: 1.6)),
          ],
        ),
      ),
    );
  }
}

/// The exported text, shown so it can be read and copied. Nothing is written
/// anywhere by the app itself: the reader keeps the text where he likes.
Future<void> _showExport(BuildContext context) async {
  final AppState state = AppScope.read(context);
  final String text = await state.exportBackup();
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      backgroundColor: Tokens.ivory,
      title: Text('نسخة احتياطية', style: tRowTitle),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: SelectableText(text, style: ui(UiStep.meta, color: Tokens.ink2, height: 1.5)),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('تم'),
        ),
        FilledButton(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (!dialogContext.mounted) return;
            Navigator.of(dialogContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('نُسخت النسخة. احفظها خارج التطبيق قبل أي إعادة تثبيت.')),
            );
          },
          child: const Text('نسخ'),
        ),
      ],
    ),
  );
}

/// The paste side: the reader pastes a text he kept, and the reading state
/// comes back. A text that is not one of ours is refused, not half-applied.
Future<void> _showImport(BuildContext context) async {
  final AppState state = AppScope.read(context);
  final TextEditingController controller = TextEditingController();
  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      backgroundColor: Tokens.ivory,
      title: Text('استعادة نسخة', style: tRowTitle),
      content: TextField(
        controller: controller,
        maxLines: 6,
        textDirection: TextDirection.ltr,
        decoration: const InputDecoration(hintText: 'الصق النسخة هنا'),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () async {
            final int? restored = await state.importBackup(controller.text);
            if (!dialogContext.mounted) return;
            Navigator.of(dialogContext).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(restored == null
                    ? 'هذا النص ليس نسخة من هذا التطبيق.'
                    : 'عُدّت $restored قيمة: محفوظاتك وموضع قراءتك ومظهرك.'),
              ),
            );
          },
          child: const Text('استعادة'),
        ),
      ],
    ),
  );
}
