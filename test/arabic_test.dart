import 'package:dostor/arabic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalize', () {
    test('folds hamza forms to bare alef', () {
      expect(normalize('أحمد').text, 'احمد');
      expect(normalize('إسلام').text, 'اسلام');
      expect(normalize('آمن').text, 'امن');
      expect(normalize('ٱلله').text, 'الله');
    });

    test('strips diacritics and tatweel', () {
      expect(normalize('مُحَمَّد').text, 'محمد');
      expect(normalize('محـــمد').text, 'محمد');
      expect(normalize('كَتَبَ').text, 'كتب');
    });

    test('treats alef maqsura and ya the same', () {
      expect(normalize('هدى').text, 'هدي');
      expect(normalize('هدي').text, 'هدي');
    });

    test('folds lam-alef in both the ligature and the decomposed form', () {
      expect(normalize('لأ').text, 'لا');
      expect(normalize('لإ').text, 'لا');
      expect(normalize('لآ').text, 'لا');
      expect(normalize('\uFEFB').text, 'لا');
      expect(normalize('\uFEFC').text, 'لا');
    });

    test('folds Arabic-Indic digits', () {
      expect(normalize('١٩').text, '19');
      expect(normalize('الفصل ١٩').text, 'الفصل 19');
    });

    test('collapses repeated whitespace', () {
      expect(normalize('الحق   في\nالحياة').text, 'الحق في الحياة');
    });

    test('keeps a map back to the original indices', () {
      const String source = 'مُحَمَّد';
      final Normalized n = normalize(source);
      expect(n.text, 'محمد');
      for (int i = 0; i < n.text.length; i++) {
        expect(source[n.map[i]], n.text[i]);
      }
    });

    test('lam-alef expansion keeps a usable map', () {
      // Decomposed lam + alef: one source letter each.
      final Normalized decomposed = normalize('لأ');
      expect(decomposed.text, 'لا');
      expect(decomposed.map, <int>[0, 1]);
      // A single presentation-form ligature maps both letters back to it.
      final Normalized ligature = normalize('\uFEFB');
      expect(ligature.text, 'لا');
      expect(ligature.map, <int>[0, 0]);
    });
  });

  group('displayText', () {
    test('moves the space to after the comma', () {
      expect(displayText('كلمة ،كلمة'), 'كلمة، كلمة');
      expect(displayText('الحق في الحياة ،وحرية التعبير'), 'الحق في الحياة، وحرية التعبير');
    });

    test('leaves text without commas untouched', () {
      expect(displayText('لا يسوغ لأحد أن يعتذر'), 'لا يسوغ لأحد أن يعتذر');
    });
  });

  test('splitParagraphs keeps a separator after the clause number', () {
    const String text = 'العقوبات الجنحية الأصلية هي: – 1 الحبس؛ - 2 الغرامة التي تتجاوز 1200 درهم.';
    expect(splitParagraphs(text), <String>[
      'العقوبات الجنحية الأصلية هي:',
      '1 - الحبس؛',
      '2 - الغرامة التي تتجاوز 1200 درهم.',
    ]);
  });

  test('splitParagraphs keeps a paragraph break the source prints', () {
    const String text = 'هي: - 1 الحبس؛ - 2 الغرامة.\nوأقل مدة الحبس شهر وأقصاها خمس سنوات.';
    expect(splitParagraphs(text), <String>[
      'هي:',
      '1 - الحبس؛',
      '2 - الغرامة.',
      'وأقل مدة الحبس شهر وأقصاها خمس سنوات.',
    ]);
  });

  test('splitParagraphs leaves text without clause numbers alone', () {
    const String text = 'تنفذ عقوبة السجن داخل سجن مركزي مع الانفراد بالليل.';
    expect(splitParagraphs(text), <String>[text]);
  });

  test('displayText isolates a dotted law number as one unit', () {
    final String out = displayText('بمقتضى المادة 756 من القانون رقم 22.01 المتعلق بالمسطرة الجنائية');
    expect(out.contains('\u206622.01\u2069'), isTrue, reason: out);
    expect(out.contains('\u20661.03.194\u2069'), isFalse);
    expect(displayText('القانون رقم 1.03.194').contains('\u20661.03.194\u2069'), isTrue);
  });

  test('a bullet starts a clause of its own', () {
    const String text = 'تكون الأفعال تمويلا للإرهاب: • لارتكاب فعل إرهابي أو أفعال إرهابية. • توفير أموال.';
    final List<String> parts = splitParagraphs(text);
    expect(parts.length, 3);
    expect(parts[0].endsWith(':'), isTrue);
    expect(parts[1].startsWith('\u2022 لارتكاب'), isTrue);
    expect(parts[2].startsWith('\u2022 توفير'), isTrue);
  });

  test('a date is written the way the page writes it', () {
    expect(arabicDate('2026-08-24'), '24 غشت 2026');
    expect(arabicDate('2024-08-22'), '22 غشت 2024');
    expect(arabicDate('2026-02-23'), '23 فبراير 2026');
    expect(arabicDate('2026-07-16'), '16 يوليوز 2026');
    // Anything that is not a plain ISO date is shown as written.
    expect(arabicDate('غير محدد'), 'غير محدد');
    expect(arabicDate(''), '');
    expect(arabicDate('2026-13-01'), '2026-13-01');
  });

  test('a multi-part article number keeps its parts in order', () {
    // Bidi would print 218-4-1 as 1-4-218 without the isolate.
    final String shown = displayNumber('218-4-1');
    expect(shown.startsWith('\u2066'), isTrue);
    expect(shown.endsWith('\u2069'), isTrue);
    expect(shown.contains('218-4-1'), isTrue);
    // A plain number is isolated as well, so it cannot be reordered into the
    // Arabic beside it, and every dash form between its parts is a plain ASCII
    // hyphen whatever the source used.
    expect(displayNumber('19'), '\u206619\u2069');
    expect(displayNumber('218\u20134\u20131'), '\u2066218-4-1\u2069');
    expect(displayNumber('٧٨-٣'), '\u206678-3\u2069');
    // A number with a word in it keeps the word outside the isolate.
    expect(displayNumber('85 مكرر'), '\u206685\u2069 مكرر');

    // The page prints three criminal headings as words, and every other
    // hyphenated heading base first. Both are read off the printed page.
    String plain(String v) => v.replaceAll('\u2066', '').replaceAll('\u2069', '');
    expect(plain(displayNumber('303-1')), '303 المكرر');
    expect(plain(displayNumber('607-1')), '607 المكرر');
    expect(plain(displayNumber('607-2')), '607 المكرر مرتين');
    expect(plain(displayNumber('308-6')), '308-6');
    expect(plain(displayNumber('607-3')), '607-3');
    expect(plain(displayNumber('218-1-1')), '218-1-1');
    expect(plain(displayNumber('19-308')), '19-308');
  });

  test('a sentence mark that runs into the next word gets its space back', () {
    expect(displayText('الأفعال المذكورة.يعاقب عليها'), 'الأفعال المذكورة. يعاقب عليها');
    expect(displayText('شعار المملكة :الله، الوطن'), 'شعار المملكة: الله، الوطن');
    expect(displayText('الأولى؛والثانية'), 'الأولى؛ والثانية');
    // A law number keeps its dots: no letter follows them.
    expect(displayText('القانون رقم 22.01 المتعلق'), 'القانون رقم \u206622.01\u2069 المتعلق');
  });
}
