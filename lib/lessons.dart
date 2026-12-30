/// الدروس: the university semesters, their modules and the files each module
/// carries.
///
/// The semesters and module names are his, exactly as he wrote them, including
/// «الأسدس» with the hamza. The numbers on the first semester come from the
/// inventory he gave; the file lists come from the files themselves in his
/// Google Drive folder "My Studies", so a size here is a real file size.
///
/// Nothing in this file is legal text. The texts live in assets/data and are
/// untouched by anything here.
library;

/// One file a module carries: a lecture deck, or the book.
class LessonFile {
  const LessonFile({
    required this.name,
    required this.kind,
    required this.bytes,
    this.lecture,
    this.pages,
    this.scanned = false,
    this.sizeLabel,
  });

  /// What the reader sees: the lecture title, or the book's name.
  final String name;

  /// PDF, PPTX.
  final String kind;

  /// The real byte count, so the label is computed rather than typed.
  final int bytes;

  /// The lecture number, when the file is one of the numbered decks.
  final int? lecture;

  /// Page count, when known.
  final int? pages;

  /// A scan with no text layer: the app can show it and nothing more.
  final bool scanned;

  /// The size as the approved render prints it, when it differs from what
  /// [bytes] computes. The book is the one case: the render he approved reads
  /// «11.1 م.ب», the Drive copy measures 11.2 today, and the render wins.
  final String? sizeLabel;

  /// What the row prints.
  String get sizeText => sizeLabel ?? lessonSize(bytes);
}

/// One module of a semester: a subject, its files and its total size.
class LessonModule {
  const LessonModule({
    required this.name,
    required this.files,
    required this.bytes,
    this.fileCount,
    this.ready = true,
  });

  final String name;

  /// Empty when the module is still «قيد الإنجاز»: the row is a name and a chip.
  final List<LessonFile> files;

  /// The module's total, in bytes. Taken from the inventory, not summed from
  /// [files], because a module can carry files the app has not listed yet.
  final int bytes;

  final bool ready;

  /// How many files the module carries in his inventory. A module can carry
  /// files the app has not listed yet, so the count is stated rather than
  /// derived from [files].
  final int? fileCount;

  int get count => fileCount ?? files.length;

  bool get hasFileList => files.isNotEmpty;
}

/// A semester: six of them, the first with real content.
class LessonSemester {
  const LessonSemester({required this.title, required this.modules});

  final String title;
  final List<LessonModule> modules;

  bool get ready => modules.any((LessonModule m) => m.ready);
}

/// The size a file row prints: mebibytes, and under a mebibyte two decimals,
/// because the decks are «0.31» and «0.34» and a single decimal would flatten
/// them all into «0.3».
String lessonSize(int bytes) {
  final double mib = bytes / (1024 * 1024);
  final String n = mib >= 100
      ? mib.toStringAsFixed(0)
      : mib >= 1
          ? mib.toStringAsFixed(1)
          : mib.toStringAsFixed(2);
  return '$n م.ب';
}

/// The size a module row prints: one decimal, the way his inventory states it
/// («0.6 م.ب» for a 0.55 MiB file, «1.5» for 1.54).
String lessonModuleSize(int bytes) {
  final double mib = bytes / (1024 * 1024);
  final String n = mib >= 100 ? mib.toStringAsFixed(0) : mib.toStringAsFixed(1);
  return '$n م.ب';
}

/// «1 ملف» / «11 ملفاً» / «2 ملف»: the counted noun follows the number the way
/// Arabic counts it, and «ملفاً» carries its tanwin when the count is eleven and
/// above.
String lessonFileCount(int n) {
  if (n == 1) return '1 ملف';
  if (n == 2) return '2 ملف';
  if (n <= 10) return '$n ملفات';
  return '$n ملفاً';
}

/// «7 مواد · 29 ملفاً · 87.4 م.ب» — the line under a semester's name.
String lessonSemesterMeta(LessonSemester s) {
  final int files = s.modules.fold<int>(0, (int a, LessonModule m) => a + m.count);
  final int bytes = s.modules.fold<int>(0, (int a, LessonModule m) => a + m.bytes);
  final String modules = s.modules.length <= 10 ? '${s.modules.length} مواد' : '${s.modules.length} مادة';
  if (files == 0) return modules;
  return '$modules · ${lessonFileCount(files)} · ${lessonModuleSize(bytes)}';
}

/// The seven modules of الأسدس الأول, in his order, with the real files.
///
/// Every module here is grounded in the files themselves: the eleven Pr Doubaj
/// PDFs of النظرية العامة للقانون الدستوري and the combined thirty-page PDF are
/// all in the Drive folder, and they sum to the 20.2 on his row.
const List<LessonModule> kFirstSemesterModules = <LessonModule>[
  LessonModule(
    name: 'المدخل لدراسة الشريعة',
    fileCount: 1,
    bytes: 1614143,
    files: <LessonFile>[
      LessonFile(name: 'مدخل الشريعة، جميع المحاضرات', kind: 'PDF', bytes: 1614143),
    ],
  ),
  LessonModule(
    name: 'المدخل لعلم الاجتماع القانوني',
    fileCount: 1,
    bytes: 581879,
    files: <LessonFile>[
      LessonFile(name: 'الوظائف الاجتماعية للقانون: الضبط الاجتماعي', kind: 'PDF', bytes: 581879),
    ],
  ),
  LessonModule(
    name: 'المدخل لدراسة القانون',
    fileCount: 11,
    bytes: 15119700,
    files: <LessonFile>[
      LessonFile(name: 'المحاضرة 2', kind: 'PPTX', bytes: 326667, lecture: 2),
      LessonFile(name: 'المحاضرة 3', kind: 'PPTX', bytes: 336525, lecture: 3),
      LessonFile(name: 'المحاضرة 4', kind: 'PPTX', bytes: 341757, lecture: 4),
      LessonFile(name: 'المحاضرة 5', kind: 'PPTX', bytes: 329025, lecture: 5),
      LessonFile(name: 'المحاضرة 6', kind: 'PPTX', bytes: 337680, lecture: 6),
      LessonFile(name: 'المحاضرة 7', kind: 'PPTX', bytes: 349829, lecture: 7),
      LessonFile(name: 'المحاضرة 8', kind: 'PPTX', bytes: 346804, lecture: 8),
      LessonFile(name: 'المحاضرة 9', kind: 'PPTX', bytes: 344114, lecture: 9),
      LessonFile(name: 'المحاضرة 10', kind: 'PPTX', bytes: 329589, lecture: 10),
      LessonFile(name: 'المحاضرة 11', kind: 'PPTX', bytes: 356818, lecture: 11),
      LessonFile(name: 'الكتاب', kind: 'PDF', bytes: 11720892, pages: 66, scanned: true, sizeLabel: '11.1 م.ب'),
    ],
  ),
  LessonModule(
    name: 'النظرية العامة للقانون الدستوري',
    fileCount: 12,
    bytes: 21220828,
    files: <LessonFile>[
      LessonFile(name: 'المحاضرة 1', kind: 'PDF', bytes: 1691937, lecture: 1, pages: 18),
      LessonFile(name: 'المحاضرة 2', kind: 'PDF', bytes: 1324972, lecture: 2, pages: 15),
      LessonFile(name: 'المحاضرة 3', kind: 'PDF', bytes: 1230487, lecture: 3, pages: 13),
      LessonFile(name: 'المحاضرة 4', kind: 'PDF', bytes: 1368105, lecture: 4, pages: 15),
      LessonFile(name: 'المحاضرة 5', kind: 'PDF', bytes: 1416746, lecture: 5, pages: 12),
      LessonFile(name: 'المحاضرة 6', kind: 'PDF', bytes: 1610044, lecture: 6, pages: 11),
      LessonFile(name: 'المحاضرة 7', kind: 'PDF', bytes: 1677924, lecture: 7, pages: 16),
      LessonFile(name: 'المحاضرة 8', kind: 'PDF', bytes: 2793827, lecture: 8, pages: 20),
      LessonFile(name: 'المحاضرة 9', kind: 'PDF', bytes: 1999346, lecture: 9, pages: 17),
      LessonFile(name: 'المحاضرة 10', kind: 'PDF', bytes: 2021856, lecture: 10, pages: 17),
      LessonFile(name: 'المحاضرة 11', kind: 'PDF', bytes: 2841804, lecture: 11, pages: 20),
      LessonFile(name: 'محاضرات النظرية العامة للقانون الدستوري', kind: 'PDF', bytes: 1243780, pages: 30),
    ],
  ),
  LessonModule(
    name: 'المدخل في علم السياسة',
    fileCount: 1,
    bytes: 51134095,
    files: <LessonFile>[
      LessonFile(name: 'المدخل الى علم السياسة', kind: 'PDF', bytes: 51134095),
    ],
  ),
  LessonModule(
    name: 'المدخل للاقتصاد والتسيير',
    fileCount: 2,
    bytes: 1167594,
    files: <LessonFile>[
      LessonFile(name: 'المدخل لعلم الاقتصاد والتدبير', kind: 'PDF', bytes: 530595),
      LessonFile(name: 'علم الاقتصاد', kind: 'PDF', bytes: 636999),
    ],
  ),
  LessonModule(
    name: 'منهجية العمل الجامعي',
    fileCount: 1,
    bytes: 841286,
    files: <LessonFile>[
      LessonFile(name: 'محاضرات في منهجية العمل الجامعي', kind: 'PDF', bytes: 841286),
    ],
  ),
];

/// Six semesters. Only the first is open; the other five carry their module
/// names and «قيد الإنجاز» until their files exist.
const List<LessonSemester> kSemesters = <LessonSemester>[
  LessonSemester(title: 'الأسدس الأول', modules: kFirstSemesterModules),
  LessonSemester(
    title: 'الأسدس الثاني',
    modules: <LessonModule>[
      LessonModule(name: 'النظرية العامة للالتزامات', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون الجنائي العام', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المدخل للقانون الإداري والتنظيم الإداري', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'قانون المعاملات الالكترونية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المهارات الرقمية والذكاء الاصطناعي', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون التجاري الاساسي', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المدخل للعلاقات الدولية', bytes: 0, ready: false, files: <LessonFile>[]),
    ],
  ),
  LessonSemester(
    title: 'الأسدس الثالث',
    modules: <LessonModule>[
      LessonModule(name: 'اللغة الفرنسية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون الجنائي الخاص', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'قانون الاسرة', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المسؤولية المدنية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المالية العامة', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون الاجتماعي', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'النشاط الإداري', bytes: 0, ready: false, files: <LessonFile>[]),
    ],
  ),
  LessonSemester(
    title: 'الأسدس الرابع',
    modules: <LessonModule>[
      LessonModule(name: 'علم الإجرام', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'اللغة الفرنسية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'حقوق الإنسان والحريات العامة', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المنازعات الإدارية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون العقاري', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'التنظيم القضائي', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'قانون الشركات', bytes: 0, ready: false, files: <LessonFile>[]),
    ],
  ),
  LessonSemester(
    title: 'الأسدس الخامس',
    modules: <LessonModule>[
      LessonModule(name: 'قانون الرقمنة والذكاء الاصطناعي', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'الحقوق العينية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'مسؤولية مهني القانون والقضاء', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'القانون الدولي الخاص', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المهارات الرقمية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'مساعدو العدالة', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'اللغة الانجليزية', bytes: 0, ready: false, files: <LessonFile>[]),
    ],
  ),
  LessonSemester(
    title: 'الأسدس السادس',
    modules: <LessonModule>[
      LessonModule(name: 'الموارث والحقوق المالية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المسطرة الجنائية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'اللغة الانجليزية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'ممارسة الترافع (باللغة الفرنسية)', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'المسطرة المدنية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'الثقافة المقاولاتية', bytes: 0, ready: false, files: <LessonFile>[]),
      LessonModule(name: 'الوسائل البديلة لتسوية المنازعات', bytes: 0, ready: false, files: <LessonFile>[]),
    ],
  ),
];
