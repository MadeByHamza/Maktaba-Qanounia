import 'package:material_ui/material_ui.dart';

import '../lesson_text.dart';
import '../lessons.dart';
import '../theme.dart';
import '../ui.dart';
import 'lesson_reader_screen.dart';

/// الدروس in the app's own design: the emerald ground, one ivory card, gold
/// for the small things.
///
/// Three pages: the six semesters, one semester's seven modules, and one
/// module's files. Nothing here is a new design; every piece is the card, the
/// row and the page bar the rest of the app already uses.
class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: PageBar(
              title: 'الدروس',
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
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: <Widget>[
                const SectionHeading(label: 'الأسدس'),
                const SizedBox(height: 10),
                const SemesterListCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What the الدروس tab shows: the six semesters under a gold section heading,
/// with no page bar and no switch of its own.
///
/// This is the whole interface the tab bar needs. It is a self-contained
/// scrollable body with its own padding, so the slot should place it straight
/// into the page and must not wrap it in another scroll view.
class LessonsTabBody extends StatelessWidget {
  const LessonsTabBody({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
      children: const <Widget>[
        SectionHeading(label: 'الدروس'),
        SizedBox(height: 10),
        SemesterListCard(),
      ],
    );
  }
}

/// The six semesters as one ivory card. The الرئيسية tab shows this same card
/// under the switch, so the list is written once.
class SemesterListCard extends StatelessWidget {
  const SemesterListCard({super.key});

  @override
  Widget build(BuildContext context) {
    return IvoryCard(
      child: Column(
        children: <Widget>[
          for (int i = 0; i < kSemesters.length; i++) ...<Widget>[
            if (i > 0) Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
            _SemesterRow(semester: kSemesters[i]),
          ],
        ],
      ),
    );
  }
}

class _SemesterRow extends StatelessWidget {
  const _SemesterRow({required this.semester});

  final LessonSemester semester;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (BuildContext _) => LessonSemesterScreen(semester: semester)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(semester.title, style: amiri(20, color: Tokens.ink, height: 1.4)),
                  if (semester.ready) ...<Widget>[
                    const SizedBox(height: 3),
                    Text(lessonSemesterMeta(semester), style: ui(UiStep.meta, color: Tokens.ink2, height: 1.4)),
                  ],
                ],
              ),
            ),
            if (!semester.ready) const QuietTag(label: 'قيد الإنجاز'),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, size: 18, color: Tokens.goldOnIvory),
          ],
        ),
      ),
      ),
    );
  }
}

class LessonSemesterScreen extends StatelessWidget {
  const LessonSemesterScreen({super.key, required this.semester});

  final LessonSemester semester;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: PageBar(
              title: semester.title,
              subtitle: lessonSemesterMeta(semester),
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
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: <Widget>[
                const SectionHeading(label: 'المواد'),
                const SizedBox(height: 10),
                IvoryCard(
                  child: Column(
                    children: <Widget>[
                      for (int i = 0; i < semester.modules.length; i++) ...<Widget>[
                        if (i > 0) Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                        _ModuleRow(semester: semester, module: semester.modules[i]),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleRow extends StatelessWidget {
  const _ModuleRow({required this.semester, required this.module});

  final LessonSemester semester;
  final LessonModule module;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => LessonModuleScreen(semester: semester, module: module),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(module.name, style: amiri(18, color: Tokens.ink, height: 1.5)),
            ),
            if (module.ready)
              Text(
                '${lessonFileCount(module.count)} · ${lessonModuleSize(module.bytes)}',
                style: ui(UiStep.meta, color: Tokens.ink2, height: 1.4),
              )
            else
              const QuietTag(label: 'قيد الإنجاز'),
          ],
        ),
      ),
      ),
    );
  }
}

class LessonModuleScreen extends StatelessWidget {
  const LessonModuleScreen({super.key, required this.semester, required this.module});

  final LessonSemester semester;
  final LessonModule module;

  @override
  Widget build(BuildContext context) {
    final List<LessonFile> lectures = module.files.where((LessonFile f) => f.lecture != null).toList()
      ..sort((LessonFile a, LessonFile b) => (a.lecture ?? 0).compareTo(b.lecture ?? 0));
    final List<LessonFile> books = module.files.where((LessonFile f) => f.lecture == null).toList();
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: PageBar(
              title: module.name,
              subtitle: '${lessonFileCount(module.count)} · ${lessonModuleSize(module.bytes)}',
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
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              children: <Widget>[
                IvoryCard(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: <Widget>[
                        Text('تحميل المادة', style: ui(UiStep.row, weight: FontWeight.w600, color: Tokens.ink)),
                        const Spacer(),
                        Text(
                          'غير محمّل · ${lessonModuleSize(module.bytes)}',
                          style: ui(UiStep.meta, color: Tokens.ink2),
                        ),
                      ],
                    ),
                  ),
                ),
                _ReadLessons(moduleName: module.name),
                if (lectures.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  const SectionHeading(label: 'المحاضرات'),
                  const SizedBox(height: 10),
                  IvoryCard(
                    child: Column(
                      children: <Widget>[
                        for (int i = 0; i < lectures.length; i++) ...<Widget>[
                          if (i > 0) Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                          _FileRow(file: lectures[i]),
                        ],
                      ],
                    ),
                  ),
                ],
                if (books.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  const SectionHeading(label: 'الكتاب'),
                  const SizedBox(height: 10),
                  IvoryCard(child: Column(children: <Widget>[for (final LessonFile f in books) _FileRow(file: f, isBook: true)])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The lessons of this module whose text has been read into the app. They open
/// in the reading view; the files below stay as files.
class _ReadLessons extends StatelessWidget {
  const _ReadLessons({required this.moduleName});

  final String moduleName;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<LessonText>>(
      future: Future.wait<LessonText>(
        LessonText.assets.keys.map((String id) => LessonText.load(id)),
      ),
      builder: (BuildContext context, AsyncSnapshot<List<LessonText>> snap) {
        final List<LessonText> mine = <LessonText>[
          for (final LessonText l in snap.data ?? const <LessonText>[])
            if (l.module == moduleName) l,
        ];
        if (mine.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 20),
            const SectionHeading(label: 'محاضرات للقراءة'),
            const SizedBox(height: 10),
            IvoryCard(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < mine.length; i++) ...<Widget>[
                    if (i > 0) Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext _) => LessonReaderScreen(lesson: mine[i]),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.chevron_right, size: 18, color: Tokens.goldOnIvory),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(mine[i].title, style: amiri(20, color: Tokens.ink, height: 1.4)),
                                    const SizedBox(height: 3),
                                    Text(
                                      'نص مقروء · الصفحات ${mine[i].pagesRead} · غير مُقابَل بنسخة مطبوعة',
                                      style: ui(UiStep.meta, color: Tokens.ink2, height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, this.isBook = false});

  final LessonFile file;
  final bool isBook;

  @override
  Widget build(BuildContext context) {
    final String meta = <String>[
      if (file.scanned) 'ممسوح · بلا نص',
      file.sizeText,
      if (file.pages != null) '${file.pages} صفحة',
    ].join(' · ') +
        (isBook ? '' : ' ${file.kind}');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          if (file.lecture != null)
            SizedBox(
              width: 26,
              child: Text(
                file.lecture!.toString().padLeft(2, '0'),
                style: ui(UiStep.meta, color: Tokens.goldOnIvory),
              ),
            ),
          Expanded(
            child: Text(file.name, style: amiri(17, color: Tokens.ink, height: 1.5)),
          ),
          const SizedBox(width: 10),
          Text(meta, style: ui(UiStep.meta, color: Tokens.ink2, height: 1.4)),
        ],
      ),
    );
  }
}

/// «قيد الإنجاز»: a small word in a hairline box, no fill, no colour.
class QuietTag extends StatelessWidget {
  const QuietTag({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Tokens.hairOnIvory, width: 1),
        borderRadius: BorderRadius.circular(Tokens.pillRadius),
      ),
      child: Text(label, style: ui(UiStep.meta, color: Tokens.ink2, height: 1.2)),
    );
  }
}
