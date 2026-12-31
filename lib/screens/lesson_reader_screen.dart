import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
import '../lesson_text.dart';
import '../theme.dart';
import '../ui.dart';

/// A lesson read in the app's own reading view.
///
/// The text is what the pages show, page by page, and the page number stays
/// visible so a reader can go back to the page. Under the title sits the one
/// line he asked for: what this text is, and that it has not been checked
/// against a printed copy. The source file is reachable from the foot of the
/// page at any time.
class LessonReaderScreen extends StatelessWidget {
  const LessonReaderScreen({super.key, required this.lesson});

  final LessonText lesson;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: PageBar(
                title: lesson.title,
                subtitle: lesson.module,
                start: RoundButton(
                  icon: Icons.chevron_left,
                  tooltip: 'رجوع',
                  color: Tokens.hairOnDark,
                  foreground: Tokens.ivory,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
                children: <Widget>[
                  _Provenance(lesson: lesson),
                  const SizedBox(height: 14),
                  IvoryCard(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Center(
                            child: StarOrnament(
                              size: 30,
                              color: Tokens.goldOnIvory,
                              strokeWidth: 1.4,
                              innerSquare: false,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            lesson.module,
                            textAlign: TextAlign.center,
                            style: amiri(21, color: Tokens.ink, height: 1.4),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lesson.title,
                            textAlign: TextAlign.center,
                            style: amiri(19, color: Tokens.goldOnIvory, height: 1.4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lesson.teacher,
                            textAlign: TextAlign.center,
                            style: ui(UiStep.meta, color: Tokens.ink2),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lesson.subtitle,
                            textAlign: TextAlign.center,
                            style: ui(UiStep.meta, color: Tokens.ink2),
                          ),
                          Text(
                            ltrIsolate(lesson.year),
                            textAlign: TextAlign.center,
                            style: ui(UiStep.meta, color: Tokens.ink2),
                          ),
                          const SizedBox(height: 18),
                          for (final LessonPage page in lesson.pages)
                            if (page.number > 1) _PageBody(page: page),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SourceRow(lesson: lesson),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The line that says what this text is. It is deliberately plain and quiet,
/// but it is always there.
class _Provenance extends StatelessWidget {
  const _Provenance({required this.lesson});

  final LessonText lesson;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Tokens.hairOnDark),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline, size: 16, color: Tokens.onGroundGold),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'نص مقروء من صفحات الملف، الصفحات ${lesson.pagesRead}، غير مُقابَل بنسخة مطبوعة',
              style: ui(UiStep.meta, color: Tokens.mutedOnDark, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final LessonPage page;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final LessonBlock b in page.blocks) ...<Widget>[
          if (b.kind == 'title')
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(b.text, textAlign: TextAlign.right, style: amiri(24, color: Tokens.ink, height: 1.5)),
            )
          else if (b.kind == 'meta')
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(b.text, textAlign: TextAlign.right, style: ui(UiStep.meta, color: Tokens.ink2)),
            )
          else if (b.kind == 'head')
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: Text(b.text, textAlign: TextAlign.right, style: amiri(22, color: Tokens.spineConstitution, height: 1.6)),
              ),
            )
          else if (b.kind == 'sub')
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 6),
              child: Text(b.text, textAlign: TextAlign.right, style: amiri(20, color: Tokens.goldOnIvory, height: 1.6)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                width: double.infinity,
                child: Text(b.text, textAlign: TextAlign.right, style: amiri(21, color: Tokens.ink, height: 2.0)),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 6, bottom: 4),
          child: Row(
            children: <Widget>[
              Text('صفحة ${page.number}', style: ui(UiStep.meta, color: Tokens.ink2)),
              const SizedBox(width: 10),
              Expanded(child: Divider(height: 1, thickness: 1, color: Tokens.dividerIvory)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The source file, one tap away, at the foot of the lesson.
class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.lesson});

  final LessonText lesson;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: lesson.sourceUrl));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('نُسخ رابط الملف الأصلي'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(Icons.chevron_left, size: 18, color: Tokens.onGroundGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'الملف الأصلي: ${lesson.sourceName}',
                  style: ui(UiStep.meta, color: Tokens.onGroundGold, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
