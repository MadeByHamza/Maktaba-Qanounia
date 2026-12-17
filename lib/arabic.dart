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
    (c >= 0x2066 && c <= 0x2069) || // directional isolates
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

/// Typography applied when rendering, never written back to the JSON.
///
/// Three fixes, all of them spacing or direction only, no word changed:
///  * the ministry PDFs put the Arabic comma after a space (`كلمة ،كلمة`);
///  * a digit is glued to the neighbouring Arabic word (`28يوليوز`,
///    `1951المتعلقة`), which is always a word boundary in these texts;
///  * a run of digits is wrapped in a left-to-right isolate (U+2066 … U+2069)
///    so the bidi algorithm cannot reorder a year or an article number into
///    the middle of the Arabic around it.
String displayText(String s, {bool trim = true}) {
  if (s.isEmpty) return s;
  String out = s;
  if (out.contains('،')) {
    out = out.replaceAll(RegExp(r'[ \t]*،[ \t]*'), '، ');
  }
  // The same loss at a line break, for the full stop, the semicolon and the
  // colon: `الأفعال المذكورة.يعاقب` prints as one run. A sentence mark that
  // runs straight into an Arabic letter is always a word boundary, and the
  // space the page had goes back in. A mark between digits (22.01) is never
  // touched, because a letter must follow it.
  out = out.replaceAllMapped(
    RegExp(r'[ \t]*([.\u061B:])(?=[\u0621-\u064A])'),
    (Match m) => '${m[1]} ',
  );
  out = out.replaceAllMapped(
    RegExp(r'([0-9\u0660-\u0669])([\u0621-\u064A])'),
    (Match m) => '${m[1]} ${m[2]}',
  );
  out = out.replaceAllMapped(
    RegExp(r'([\u0621-\u064A])([0-9\u0660-\u0669])'),
    (Match m) => '${m[1]} ${m[2]}',
  );
  out = out.replaceAllMapped(
    // A law number is one unit: 22.01 and 1.03.194 must not be split at the
    // dot, or bidi puts the parts back in the wrong order (22.01 renders 01.22).
    // Every dash form between digits becomes a plain ASCII hyphen, because the
    // page's en dash and the reader's hyphen must not look like two numbers.
    RegExp(r'[0-9\u0660-\u0669]+(?:[-\u2010-\u2015.][0-9\u0660-\u0669]+)*'),
    (Match m) => ltrIsolate('${m[0]}'.replaceAll(_dashInNumber, '-')),
  );
  return trim ? out.trimRight() : out;
}

/// A left-to-right isolate (U+2066 … U+2069). What is inside is laid out left
/// to right and cannot be reordered into the surrounding Arabic by the bidi
/// algorithm, which is what turns «78-3» into «3-78» on a right-to-left line.
String ltrIsolate(String s) => '\u2066$s\u2069';

/// Every dash that can sit between the parts of a number.
final RegExp _dashInNumber = RegExp('[\u2010\u2011\u2012\u2013\u2014\u2015\u2212]');

/// Arabic-Indic and Persian digits folded to ASCII, for a number the app paints
/// itself. The article text is never rewritten: this is for headings, the pager
/// and result rows only.
String asciiDigits(String s) {
  final StringBuffer out = StringBuffer();
  for (final int c in s.runes) {
    if (c >= 0x0660 && c <= 0x0669) {
      out.writeCharCode(0x30 + c - 0x0660);
    } else if (c >= 0x06F0 && c <= 0x06F9) {
      out.writeCharCode(0x30 + c - 0x06F0);
    } else {
      out.writeCharCode(c);
    }
  }
  return out.toString();
}

/// A number as it must paint: ASCII digits, ASCII hyphens, nothing else.
String numberCore(String n) => asciiDigits(n).replaceAll(_dashInNumber, '-');

/// True when the whole string is a number and its parts, with no word in it.
bool isPureNumber(String n) => RegExp(
      r'^[0-9\u0660-\u0669]+(?:[-\u2010-\u2015.][0-9\u0660-\u0669]+)*$',
    ).hasMatch(n.trim());

/// The Moroccan month names as the ministry's pages spell them.
const List<String> _months = <String>[
  'يناير', 'فبراير', 'مارس', 'أبريل', 'ماي', 'يونيو',
  'يوليوز', 'غشت', 'شتنبر', 'أكتوبر', 'نونبر', 'دجنبر',
];

/// A date as the page writes it: `2026-08-24` becomes `24 غشت 2026`. Anything
/// that is not a plain ISO date comes back unchanged, so a record carrying prose
/// in the field is shown as written rather than mangled.
String arabicDate(String iso) {
  final List<String> parts = iso.trim().split('-');
  if (parts.length != 3) return iso;
  final int? y = int.tryParse(parts[0]);
  final int? m = int.tryParse(parts[1]);
  final int? d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null || m < 1 || m > 12 || d < 1 || d > 31) return iso;
  return '$d ${_months[m - 1]} $y';
}

/// An article number as it is painted. A plain number needs nothing; a number
/// with parts (`218-4-1`, `607-1`) is wrapped in a left-to-right isolate, or
/// bidi prints its parts back to front.
String displayNumber(String n, {bool words = true}) {
  if (n.isEmpty) return n;
  // The footer that steps to the next article has one line for the label, so it
  // takes the digits only: «607 المكرر مرتين» does not fit beside the chevron.
  if (!words) {
    if (!isPureNumber(n)) return displayText(n);
    return ltrIsolate(numberCore(n));
  }
  // Three articles in the criminal volume are printed as words on the page, not
  // as a hyphenated number: 303 and 607 are each printed twice, and the second
  // 607 is printed مرتين. The heading has to read as the page does.
  final String? printed = _printedAsWords[n];
  if (printed != null) return displayText(printed);
  // Every other hyphenated number prints as stored, base first: the page prints
  // 308-6 and 218-1-1 that way in 105 of the 126 hyphenated headings. The
  // twenty-one it prints sub-first stay as stored until the page-order audit.
  // A plain number is isolated too: it must not be reordered into the Arabic
  // around it, and a number with a word in it («85 مكرر») keeps the word
  // outside the isolate.
  if (!isPureNumber(n)) return displayText(n);
  return ltrIsolate(numberCore(n));
}

/// The article numbers the ministry prints as words. Keyed by the stored
/// number, which is what the extractor reads off the heading's digits.
const Map<String, String> _printedAsWords = <String, String>{
  '303-1': '303 المكرر',
  '607-1': '607 المكرر',
  '607-2': '607 المكرر مرتين',
};

/// One paragraph of an article, with where it sits in the stored text.
///
/// The reader paints the body paragraph by paragraph and has to place the marks
/// that point at a printed word, so a paragraph is not just its text: it is a
/// range in the article, the words the reader sees before the body (a bullet,
/// a clause number) and where the body itself starts.
class ParagraphPiece {
  const ParagraphPiece({
    required this.start,
    required this.end,
    required this.bodyStart,
    this.prefix = '',
  });

  /// The range this paragraph occupies in the stored text.
  final int start;
  final int end;

  /// Where the body begins: after the bullet, or after the clause number.
  final int bodyStart;

  /// What the reader sees before the body: `• `, `3 - `, or nothing.
  final String prefix;
}

/// Splits an article into the paragraphs the ministry prints it in, keeping
/// the range each one occupies in the stored text. The numbered clauses arrive
/// inline (`على: - 1جميع … - 2اللاجئين …`); the dash is only a clause marker
/// when it follows a space and is followed by a digit, so a range like `19-23`
/// stays in one piece. A bullet the source prints (`•`) is a break of its own,
/// and the bullet stays at the head of the clause it introduces.
List<ParagraphPiece> paragraphPieces(String s) {
  if (s.isEmpty) return const <ParagraphPiece>[];
  final List<ParagraphPiece> out = <ParagraphPiece>[];
  int lineStart = 0;
  for (final String line in s.split('\n')) {
    if (line.trim().isNotEmpty) {
      out.addAll(_piecesOfLine(s, line, lineStart));
    }
    lineStart += line.length + 1; // the newline the split removed
  }
  return out;
}

Iterable<ParagraphPiece> _piecesOfLine(String s, String line, int lineStart) sync* {
  for (final List<int> segment in _bulletSegments(line)) {
    final int segStart = lineStart + segment[0];
    final int segEnd = lineStart + segment[1];
    final bool bullet = line[segment[0]] == _bulletMark;
    // Cut the segment at each clause dash, keeping the dash's own position.
    final String body = s.substring(segStart, segEnd);
    final List<RegExpMatch> dashes = RegExp(r'\s+[-–—]\s*(?=[0-9\u0660-\u0669])')
        .allMatches(body)
        .toList();
    int from = 0;
    for (int i = 0; i <= dashes.length; i++) {
      final int to = i < dashes.length ? dashes[i].start : body.length;
      final int pieceStart = _skipSpace(s, segStart + from, segStart + to);
      final int pieceEnd = _trimEnd(s, pieceStart, segStart + to);
      if (pieceEnd > pieceStart) {
        final String raw = s.substring(pieceStart, pieceEnd);
        final bool numbered = i > 0 || (bullet && i == 0 && dashes.isNotEmpty);
        final RegExpMatch? number = _clauseNumber.firstMatch(raw);
        if (numbered && number != null) {
          final int numberEnd = pieceStart + number.group(1)!.length;
          yield ParagraphPiece(
            start: pieceStart,
            end: pieceEnd,
            bodyStart: _skipSpace(s, numberEnd, pieceEnd),
            prefix: '${number.group(1)} - ',
          );
        } else {
          yield ParagraphPiece(
            start: pieceStart,
            end: pieceEnd,
            bodyStart: bullet ? _skipSpace(s, pieceStart + 1, pieceEnd) : pieceStart,
            prefix: bullet ? '$_bulletMark ' : '',
          );
        }
      }
      if (i < dashes.length) from = dashes[i].end;
    }
  }
}

/// The line cut at each bullet, as `[start, end)` pairs in line coordinates,
/// with the bullet left at the head of the piece it introduces.
List<List<int>> _bulletSegments(String line) {
  final List<List<int>> out = <List<int>>[];
  int from = 0;
  for (int i = 0; i < line.length; i++) {
    if (line[i] != _bulletMark) continue;
    if (i > from) out.add(<int>[from, i]);
    from = i;
  }
  if (from < line.length) out.add(<int>[from, line.length]);
  return out;
}

int _skipSpace(String s, int at, int limit) {
  int i = at;
  while (i < limit && (s[i] == ' ' || s[i] == '\t')) {
    i++;
  }
  return i;
}

int _trimEnd(String s, int from, int to) {
  int i = to;
  while (i > from && (s[i - 1] == ' ' || s[i - 1] == '\t')) {
    i--;
  }
  return i;
}

/// The reader's paragraphs, as the strings it paints.
List<String> splitParagraphs(String s) => <String>[
  for (final ParagraphPiece p in paragraphPieces(s))
    p.prefix + s.substring(p.bodyStart, p.end),
];

/// The bullet the ministry prints before a sub-clause, kept as a marker of its
/// own so a clause never runs on from the sentence above it.
const String _bulletMark = '\u2022';

/// A clause the source printed as `– 1 الحبس` reads `1 - الحبس`: the dash is
/// kept, moved after the number, and the two dash characters the ministry uses
/// render the same way. Display only; the stored text is untouched.
final RegExp _clauseNumber = RegExp(r'^([0-9\u0660-\u0669]+)[ \t]+(.*)$', dotAll: true);

