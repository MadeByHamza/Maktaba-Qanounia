import 'package:flutter_test/flutter_test.dart';
import 'package:dostor/lessons.dart';

void main() {
  test('the first semester reads as he wrote it', () {
    final LessonSemester s1 = kSemesters.first;
    expect(s1.title, 'الأسدس الأول');
    expect(lessonSemesterMeta(s1), '7 مواد · 29 ملفاً · 87.4 م.ب');
    expect(s1.modules.map((LessonModule m) => m.name).toList(), <String>[
      'المدخل لدراسة الشريعة',
      'المدخل لعلم الاجتماع القانوني',
      'المدخل لدراسة القانون',
      'النظرية العامة للقانون الدستوري',
      'المدخل في علم السياسة',
      'المدخل للاقتصاد والتسيير',
      'منهجية العمل الجامعي',
    ]);
  });

  test('six semesters, spelled with the hamza, five still in progress', () {
    expect(kSemesters.length, 6);
    expect(kSemesters.map((LessonSemester s) => s.title).toList(), <String>[
      'الأسدس الأول', 'الأسدس الثاني', 'الأسدس الثالث',
      'الأسدس الرابع', 'الأسدس الخامس', 'الأسدس السادس',
    ]);
    expect(kSemesters.skip(1).every((LessonSemester s) => !s.ready), isTrue);
    for (final LessonSemester s in kSemesters.skip(1)) {
      expect(s.modules.length, 7);
    }
  });

  test('a module list is the lectures then the book', () {
    final LessonModule m = kFirstSemesterModules[2];
    expect(m.name, 'المدخل لدراسة القانون');
    expect(m.count, 11);
    final List<LessonFile> decks = m.files.where((LessonFile f) => f.lecture != null).toList();
    expect(decks.length, 10);
    expect(decks.first.lecture, 2);
    expect(decks.last.lecture, 11);
    final LessonFile book = m.files.last;
    expect(book.name, 'الكتاب');
    expect(book.scanned, isTrue);
  });

  test('the constitutional module carries its twelve real files', () {
    final LessonModule m = kFirstSemesterModules[3];
    expect(m.name, 'النظرية العامة للقانون الدستوري');
    expect(m.count, 12);
    expect(m.files.length, 12);
    expect(m.files.first.lecture, 1);
    expect(m.files.last.lecture, null);
    expect(lessonSize(m.files.fold<int>(0, (int a, LessonFile f) => a + f.bytes)), '20.2 م.ب');
  });

  test('the book prints the size the approved render prints', () {
    final LessonFile book = kFirstSemesterModules[2].files.last;
    expect(book.name, 'الكتاب');
    expect(book.sizeText, '11.1 م.ب');
    expect(kFirstSemesterModules[2].files[0].sizeText, '0.31 م.ب');
  });

  test('every module row prints the number he stated', () {
    expect(kFirstSemesterModules.map((LessonModule m) => lessonModuleSize(m.bytes)).toList(), <String>[
      '1.5 م.ب', '0.6 م.ب', '14.4 م.ب', '20.2 م.ب', '48.8 م.ب', '1.1 م.ب', '0.8 م.ب',
    ]);
  });

  test('sizes are printed in mebibytes', () {
    expect(lessonSize(51134095), '48.8 م.ب');
    expect(lessonSize(15119700), '14.4 م.ب');
    expect(lessonFileCount(1), '1 ملف');
    expect(lessonFileCount(2), '2 ملف');
    expect(lessonFileCount(11), '11 ملفاً');
  });
}
