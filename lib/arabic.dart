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
    RegExp(r'[0-9\u0660-\u0669]+(?:[-–.][0-9\u0660-\u0669]+)*'),
    (Match m) => '\u2066${m[0]}\u2069',
  );
  return trim ? out.trimRight() : out;
}

/// An article number as it is painted. A plain number needs nothing; a number
/// with parts (`218-4-1`, `607-1`) is wrapped in a left-to-right isolate, or
/// bidi prints its parts back to front.
String displayNumber(String n) {
  if (n.isEmpty) return n;
  if (!n.contains(RegExp(r'[-\u2013.]'))) return n;
  return displayText(n);
}

/// Splits an article into the paragraphs the ministry prints it in. The
/// numbered clauses arrive inline (`على: - 1جميع … - 2اللاجئين …`); the dash
/// is only a clause marker when it follows a space and is followed by a digit,
/// so a range like `19-23` stays in one piece. A bullet the source prints
/// (`•`) is a break of its own, and the bullet stays at the head of the clause
/// it introduces, the way the page prints it.
List<String> splitParagraphs(String s) {
  if (s.isEmpty) return const <String>[];
  final List<String> out = <String>[];
  // A newline in the stored text is a paragraph break the source prints, so it
  // wins over every rule below.
  for (final String line in s.split('\n')) {
    if (line.trim().isEmpty) continue;
    for (final String bulleted in _bulletPieces(line)) {
      final bool bullet = bulleted.startsWith(_bulletMark);
      final String body = bullet ? bulleted.substring(_bulletMark.length) : bulleted;
      final List<String> parts = body.split(RegExp(r'\s+[-–—]\s*(?=[0-9\u0660-\u0669])'));
      for (int i = 0; i < parts.length; i++) {
        final String part = parts[i].trim();
        if (part.isEmpty) continue;
        // The separator belongs to the clause the dash introduced, so it goes
        // back only on the parts that came after one, never on the opening text.
        final String text = i == 0 ? part : _numberedWithSeparator(part);
        out.add(i == 0 && bullet ? '$_bulletMark $text' : text);
      }
    }
  }
  return out;
}

/// The bullet the ministry prints before a sub-clause, kept as a marker of its
/// own so a clause never runs on from the sentence above it.
const String _bulletMark = '\u2022';

/// One line of the stored text cut at each bullet, with the marker left at the
/// head of the piece it introduces.
List<String> _bulletPieces(String line) {
  if (!line.contains(_bulletMark)) return <String>[line];
  final List<String> pieces = <String>[];
  for (final String piece in line.split(_bulletMark)) {
    final String t = piece.trim();
    if (t.isEmpty) continue;
    pieces.add(pieces.isEmpty ? t : '$_bulletMark$t');
  }
  return pieces;
}

/// A clause the source printed as `– 1 الحبس` reads `1 - الحبس`: the dash is
/// kept, moved after the number, and the two dash characters the ministry uses
/// render the same way. Display only; the stored text is untouched.
final RegExp _clauseNumber = RegExp(r'^([0-9\u0660-\u0669]+)[ \t]+(.*)$', dotAll: true);

String _numberedWithSeparator(String part) {
  final RegExpMatch? m = _clauseNumber.firstMatch(part);
  if (m == null) return part;
  return '${m.group(1)} - ${m.group(2)}';
}
