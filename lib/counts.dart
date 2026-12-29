/// Arabic counts.
///
/// Arabic has six forms for a counted noun and the app has to pick the right
/// one every time: nothing, one, two, three to ten, eleven to ninety-nine, and
/// a hundred and up. Gluing a number to a word gets four of the six wrong,
/// which is the first thing an Arabic reader notices. Every count in the app
/// goes through here, so a new one cannot drift.
library;

/// The whole label for [n] of something, in the form the language wants. One
/// and two drop the numeral, because Arabic says فصل واحد rather than 1 فصل.
String arabicCount(
  int n, {
  required String zero,
  required String one,
  required String two,
  required String few,
  required String many,
  required String other,
}) {
  final int n100 = n.abs() % 100;
  if (n == 0) return zero;
  if (n == 1) return one;
  if (n == 2) return two;
  if (n100 >= 3 && n100 <= 10) return '$n $few';
  if (n100 >= 11) return '$n $many';
  return '$n $other';
}

/// فصول for a text that counts its articles as chapters.
String chaptersCount(int n) => arabicCount(
      n,
      zero: 'لا فصول',
      one: 'فصل واحد',
      two: 'فصلان',
      few: 'فصول',
      many: 'فصلاً',
      other: 'فصلاً',
    );

/// مواد for a text that counts its articles as articles.
String articlesCount(int n) => arabicCount(
      n,
      zero: 'لا مواد',
      one: 'مادة واحدة',
      two: 'مادتان',
      few: 'مواد',
      many: 'مادة',
      other: 'مادة',
    );

/// The texts in the library. Counted from the library itself, so a text that
/// ships later cannot leave the empty state claiming the old number.
String documentsCount(int n) => arabicCount(
      n,
      zero: 'لا نصوص',
      one: 'نص واحد',
      two: 'نصان',
      few: 'نصوص',
      many: 'نصاً',
      other: 'نص',
    );

/// Search hits.
String resultsCount(int n) => arabicCount(
      n,
      zero: 'لا نتائج',
      one: 'نتيجة واحدة',
      two: 'نتيجتان',
      few: 'نتائج',
      many: 'نتيجة',
      other: 'نتيجة',
    );

/// Saved articles.
String savedCount(int n) => arabicCount(
      n,
      zero: 'لا محفوظات',
      one: 'محفوظ واحد',
      two: 'محفوظان',
      few: 'محفوظات',
      many: 'محفوظاً',
      other: 'محفوظ',
    );

/// Notes the reader wrote.
String notesCount(int n) => arabicCount(
      n,
      zero: 'لا ملاحظات',
      one: 'ملاحظة واحدة',
      two: 'ملاحظتان',
      few: 'ملاحظات',
      many: 'ملاحظة',
      other: 'ملاحظة',
    );
