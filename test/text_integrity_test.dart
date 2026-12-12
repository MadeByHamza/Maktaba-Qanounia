/// Guards the bundled text after it lands in the app.
///
/// The extraction pipeline checks the text on the way in. Nothing checks it
/// afterwards, and the app's own `assets/data` is what a reader actually sees,
/// so this test reads the assets the app ships and fails when a token looks
/// like a broken word: a token that occurs once in the whole corpus while a
/// one-character edit of it is a word the corpus uses many times. That is the
/// shape of every defect the PDF text layer produced (lam-alef swaps, a lam
/// dropped or doubled, a word split by a space).
///
/// A token that is genuinely rare legal Arabic has no common near-neighbour,
/// so it passes. When the pipeline fixes a word, delete its entry from
/// [knownDefects]; the test prints the stale entries so they do not rot.
library;

import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tokens that are wrong in the shipped text and that the extraction pipeline
/// has not fixed yet. Each one is reported on every run, so it cannot be
/// forgotten. Delete the entry once the text is repaired.
const Map<String, String> knownDefects = <String, String>{
  // Split words still in the shipped text, regenerated from the final
  // files of 2026-12-12. Reported on every run; delete an entry when the
  // extraction pipeline repairs the word.
  'أ ن': 'labour 227',
  'أن ه': 'labour 240',
  'ا لأشخاص': 'criminal 303',
  'ا لجريمة': 'criminal 125',
  'الأجي ر': 'labour 41',
  'الأدا ء': 'labour 230',
  'الأشغا ل': 'labour 57',
  'الأطرا ف': 'labour 583',
  'ت حمل': 'family 51',
  'ع ن': 'labour 174',
  'عن د': 'labour 238',
  'فإن ه': 'labour 81',
  'لأسبا ب': 'labour 67',
  'للأجرا ء': 'labour 23',
  'م ن': 'labour 376',
  'مدته ا': 'labour 493',
};

/// True when the token contains at least one Arabic letter, so a detached
/// diacritic or a stray dash is not mistaken for a fragment of a word.
bool _hasLetter(String token) =>
    RegExp(r'[\u0621-\u063A\u0641-\u064A]').hasMatch(token);

/// Letters that stand alone as words in Arabic text. Anything else alone is a
/// fragment, including a lone ا or ه, which are always pieces of a word.
const Set<String> _particles = <String>{'و', 'ف', 'ب', 'ل', 'ك', 'أ', 'ي'};

/// Genuine words whose shape looks like one of the defects. Kept apart from
/// [knownDefects] so the defect list stays honest.
const Set<String> benign = <String>{
  'ثلاث', // ثالث is commoner but this is the number
  'السم', // poison, not a broken اسم
  'السالفة', // the aforementioned
  'الت', // a fragment of a legal formula, in use as written
  'اللذين', // the dual relative pronoun, not a broken الذين
};

/// A token must be used at least this often before it counts as the correct
/// spelling of a neighbour.
const int kCommonEnough = 8;

/// Shortest token worth checking; two-letter words are mostly particles.
const int kMinLength = 3;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every token in the bundled texts is a word', () async {
    final Library library = await Library.load();

    final Map<String, int> freq = <String, int>{};
    final Map<String, String> where = <String, String>{};
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        for (final String token in tokenize(a.text)) {
          freq[token] = (freq[token] ?? 0) + 1;
          where.putIfAbsent(token, () => '${doc.id} ${a.number}');
        }
      }
    }

    final List<String> unknown = <String>[];
    final List<String> stillBroken = <String>[];

    // A word the PDF split with a space: a one-letter token that only makes a
    // word when it is joined to its neighbour.
    final Set<String> splitWords = <String>{};
    final Map<String, String> splitWhere = <String, String>{};
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        final List<String> tokens = tokenize(a.text);
        for (int i = 0; i < tokens.length; i++) {
          if (tokens[i].length != 1) continue;
          // A detached diacritic or a stray dash is a mark, not a fragment.
          if (!_hasLetter(tokens[i])) continue;
          for (final int other in <int>[i - 1, i + 1]) {
            if (other < 0 || other >= tokens.length) continue;
            final String joined =
                other < i ? '${tokens[other]}${tokens[i]}' : '${tokens[i]}${tokens[other]}';
            final int joinedCount = freq[joined] ?? 0;
            final int neighbourCount = freq[tokens[other]] ?? 0;
            // A single letter that is a word of its own (و، ب، ل …) next to a
            // common word is just two words. It is only a split when the joined
            // form is a word the corpus uses, which is what الامتثا ل looks like
            // and what و بغداد does not. Dropping the joined-form requirement
            // for the letters that can never stand alone was measured: it
            // raises the flag count from 16 to 160 on this corpus, and the tail
            // is page markers, enumerators and a corrupted article, so the
            // requirement stays.
            if (_particles.contains(tokens[i]) && neighbourCount > 2) continue;
            if (joinedCount < kCommonEnough) continue;
            final String pair = other < i
                ? '${tokens[other]} ${tokens[i]}'
                : '${tokens[i]} ${tokens[other]}';
            splitWords.add(pair);
            splitWhere.putIfAbsent(pair, () => '${doc.id} ${a.number}');
          }
        }
      }
    }
    for (final String pair in splitWords) {
      final String report = '"$pair" (${splitWhere[pair]}) is one word split by a space';
      if (knownDefects.containsKey(pair)) {
        stillBroken.add(report);
      } else {
        unknown.add(report);
      }
    }
    for (final MapEntry<String, int> entry in freq.entries) {
      if (entry.value > 1) continue;
      final String token = entry.key;
      if (token.length < kMinLength) continue;
      final String? fix = nearestCommonWord(token, freq);
      if (fix == null) continue;
      if (benign.contains(token)) continue;
      final String report =
          '"$token" (${where[token]}) looks like a broken "$fix"';
      if (knownDefects.containsKey(token)) {
        stillBroken.add(report);
      } else {
        unknown.add(report);
      }
    }

    final List<String> stale = <String>[
      for (final String token in knownDefects.keys)
        if (token.contains(' ')
            ? !splitWords.contains(token)
            : !freq.containsKey(token))
          token,
    ];

    // Printed on every run: the count is the signal, so a regression shows up
    // as a number even when every flagged token is already known.
    // ignore: avoid_print
    print('Text guard: ${freq.length} distinct tokens, '
        '${splitWords.length} split words, '
        '${stillBroken.length} known defects, '
        '${benign.length} benign shapes, '
        '${unknown.length} unknown');
    if (stillBroken.isNotEmpty) {
      // ignore: avoid_print
      print('Known defects still in the text:\n  ${stillBroken.join('\n  ')}');
    }
    if (stale.isNotEmpty) {
      // ignore: avoid_print
      print('Stale knownDefects entries, remove them: $stale');
    }

    expect(
      unknown,
      isEmpty,
      reason: 'These tokens are not words and are not on the known list:\n'
          '  ${unknown.join('\n  ')}',
    );
  });
}

/// Splits article text into bare Arabic tokens: no punctuation, no digits, no
/// directional marks.
List<String> tokenize(String text) {
  final List<String> out = <String>[];
  for (final String raw in text.split(RegExp(r'\s+'))) {
    final String token = raw
        .replaceAll(RegExp(r'[\u060C\u061B\u061F.,:;!?()\[\]"«»\u2013\u2014-]'), '')
        .replaceAll(RegExp(r'[0-9\u0660-\u0669\u2066-\u2069]'), '');
    if (token.isEmpty) continue;
    out.add(token);
  }
  return out;
}

/// The most common word reachable from [token] by one of the lam-alef repairs
/// the PDF text layer needs, or null when there is none.
///
/// Only these edits are tried, because they are the defects the corpus
/// actually has. A general edit-distance search flags every rare but genuine
/// word that sits one letter from a common one (بنات next to بنت), which is
/// useless.
String? nearestCommonWord(String token, Map<String, int> freq) {
  String? best;
  int bestCount = 0;
  void consider(String candidate) {
    if (candidate == token) return;
    final int count = freq[candidate] ?? 0;
    if (count >= kCommonEnough && count > bestCount) {
      best = candidate;
      bestCount = count;
    }
  }

  final List<String> chars = token.split('');
  // 1. ا and ل written the wrong way round: بالسالمة -> بالسلامة,
  //    إخالل -> إخلال, سالمة -> سلامة.
  for (int i = 0; i + 1 < chars.length; i++) {
    if ((chars[i] == 'ا' && chars[i + 1] == 'ل') ||
        (chars[i] == 'ل' && chars[i + 1] == 'ا')) {
      final List<String> copy = List<String>.from(chars);
      copy[i] = chars[i + 1];
      copy[i + 1] = chars[i];
      consider(copy.join());
    }
  }
  // 2. a ل lost after the article: الالجئين -> اللاجئين, and the same inside a
  //    word after a prefix (بالجئين -> باللاجئين).
  for (int i = 1; i < chars.length; i++) {
    if (chars[i] == 'ا' && chars[i - 1] == 'ل') {
      consider(<String>[...chars.sublist(0, i + 1), 'ل', ...chars.sublist(i + 1)].join());
    }
  }
  // 3. a ل the PDF inserted after the article: التفاقية -> لاتفاقية.
  if (chars.length > 2 && chars[0] == 'ا' && chars[1] == 'ل') {
    consider(<String>[...chars.sublist(0, 1), ...chars.sublist(2)].join());
  }
  return best;
}
