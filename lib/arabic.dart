/// Arabic text handling for search: the app has to match the way people
/// actually type Arabic, not the way the ministry prints it.
///
/// Rules applied (all one-way, for matching only; the stored text is never
/// rewritten):
///  * hamza forms أ إ آ ٱ  ->  ا
///  * alef maqsura ى      ->  ي
///  * diacritics (harakat), Quranic marks and tatweel removed
///  * lam-alef: both the presentation forms (ﻻ ﻼ …) and the decomposed
///    forms (لأ لإ لآ) fold to لا
///  * Arabic-Indic and Persian digits fold to ASCII digits
///  * zero-width marks and repeated whitespace removed/collapsed
library;

class Normalized {
  const Normalized(this.text, this.map);

  /// The folded text used for matching.
  final String text;

  /// `map[i]` is the index in the original string of the character that
  /// produced `text[i]`. Lets a match be highlighted in the original.
  final List<int> map;
}

const int _kAlef = 0x0627;
const int _kYeh = 0x064A;
const int _kLam = 0x0644;

bool _isDiacritic(int c) =>
    (c >= 0x064B && c <= 0x065F) || // harakat + tanwin + shadda + sukun
    c == 0x0670 || // superscript alef
    (c >= 0x06D6 && c <= 0x06ED) || // Quranic annotation marks
    (c >= 0x08D3 && c <= 0x08FF) || // Arabic extended-A marks
    c == 0x0640 || // tatweel
    c == 0x200C ||
    c == 0x200D ||
    c == 0x200E ||
    c == 0x200F ||
    c == 0xFEFF ||
    c == 0x061C;

/// Presentation-form lam-alef ligatures and the "lam + alef with hamza"
/// forms all fold to plain lam + alef.
bool _isLamAlefLigature(int c) =>
    c == 0xFEF5 || c == 0xFEF6 || c == 0xFEF7 || c == 0xFEF8 ||
    c == 0xFEF9 || c == 0xFEFA || c == 0xFEFB || c == 0xFEFC;

int _foldChar(int c) {
  switch (c) {
    case 0x0623: // أ
    case 0x0625: // إ
    case 0x0622: // آ
    case 0x0671: // ٱ
    case 0x0672:
    case 0x0673:
      return _kAlef;
    case 0x0649: // ى
      return _kYeh;
    case 0x06CC: // Persian yeh
      return _kYeh;
    case 0x06A9: // Persian kaf
      return 0x0643;
    case 0x0660:
    case 0x0661:
    case 0x0662:
    case 0x0663:
    case 0x0664:
    case 0x0665:
    case 0x0666:
    case 0x0667:
    case 0x0668:
    case 0x0669:
      return 0x0030 + (c - 0x0660); // ٠-٩
    case 0x06F0:
    case 0x06F1:
    case 0x06F2:
    case 0x06F3:
    case 0x06F4:
    case 0x06F5:
    case 0x06F6:
    case 0x06F7:
    case 0x06F8:
    case 0x06F9:
      return 0x0030 + (c - 0x06F0); // ۰-۹
    default:
      return c;
  }
}

/// Folds [input] for matching and keeps the index mapping.
Normalized normalize(String input) {
  final StringBuffer out = StringBuffer();
  final List<int> map = <int>[];
  var lastWasSpace = false;
  var i = 0;
  while (i < input.length) {
    final int c = input.codeUnitAt(i);
    if (_isLamAlefLigature(c)) {
      out.writeCharCode(_kLam);
      map.add(i);
      out.writeCharCode(_kAlef);
      map.add(i);
      lastWasSpace = false;
      i++;
      continue;
    }
    if (_isDiacritic(c)) {
      i++;
      continue;
    }
    if (c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D || c == 0x00A0) {
      if (!lastWasSpace) {
        out.writeCharCode(0x20);
        map.add(i);
        lastWasSpace = true;
      }
      i++;
      continue;
    }
    out.writeCharCode(_foldChar(c));
    map.add(i);
    lastWasSpace = false;
    i++;
  }
  // Drop a trailing space that collapsing may have produced.
  var text = out.toString();
  if (text.endsWith(' ')) {
    text = text.substring(0, text.length - 1);
    map.removeLast();
  }
  return Normalized(text, map);
}

/// Normalizes a query the same way, for matching against [Normalized.text].
String normalizeQuery(String query) => normalize(query).text.trim();

/// Punctuation cleanup for display only. The ministry PDFs put the Arabic
/// comma after a space (`كلمة ،كلمة`); the stored text is left untouched and
/// this is applied when rendering, so nothing is lost from the source.
String displayText(String s) {
  if (!s.contains('،')) return s;
  final String fixed = s.replaceAll(RegExp(r'[ \t]*،[ \t]*'), '، ');
  return fixed.trimRight();
}
