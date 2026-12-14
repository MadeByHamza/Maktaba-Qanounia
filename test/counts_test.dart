import 'package:dostor/counts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the six Arabic forms', () {
    expect(chaptersCount(0), 'لا فصول');
    expect(chaptersCount(1), 'فصل واحد');
    expect(chaptersCount(2), 'فصلان');
    expect(chaptersCount(3), '3 فصول');
    expect(chaptersCount(10), '10 فصول');
    expect(chaptersCount(11), '11 فصلاً');
    expect(chaptersCount(99), '99 فصلاً');
    expect(chaptersCount(100), '100 فصلاً');
    expect(chaptersCount(180), '180 فصلاً');
  });

  test('the counted noun changes with the text it belongs to', () {
    expect(articlesCount(589), '589 مادة');
    expect(articlesCount(1), 'مادة واحدة');
    expect(articlesCount(2), 'مادتان');
    expect(articlesCount(4), '4 مواد');
    expect(resultsCount(8), '8 نتائج');
    expect(resultsCount(0), 'لا نتائج');
    expect(savedCount(1), 'محفوظ واحد');
    expect(savedCount(3), '3 محفوظات');
    expect(savedCount(35), '35 محفوظاً');
  });
}
