/// Guards the bundled text after it lands in the app.
///
/// The extraction pipeline checks the text on the way in. Nothing checks it
/// afterwards, and the app's own `assets/data` is what a reader actually sees,
/// so this file reads the assets the app ships. It is one check in three
/// sections:
///
/// 1. every token is a word: a rare token one edit away from a word the corpus
///    uses many times is a broken word (a lam-alef swap, a lost letter), and a
///    rare token that splits into two common words is two words the PDF glued
///    together;
/// 2. no word is split by a space;
/// 3. the repaired text reaches the screen, not only the JSON, and the article
///    panel keeps the term and the number on one centre line.
///
/// Sections 1 and 2 are the two halves of the same question, and they are kept
/// apart on purpose: the extraction pipeline's own guard (`test_text_integrity.py`,
/// which needs its dictionary) reports by token, this guard reports by corpus
/// evidence, and the split-word rule is the one shape neither of those catches
/// by token frequency alone. Its reviewed baseline of tokens the dictionary
/// cannot confirm lives in `test/known_words.txt` and is treated as known.
///
/// Every flagged token is reported on every run, so the counts are the signal
/// and a regression shows up as a number even when nothing new fails.
library;

import 'dart:io';

import 'package:dostor/app_state.dart';
import 'package:dostor/library.dart';
import 'package:dostor/models.dart';
import 'package:dostor/screens/article_screen.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Tokens that are wrong in the shipped text and that the extraction pipeline
/// has not fixed yet, with where they sit and what the fix is. Reported on
/// every run; delete an entry once the text is repaired.
///
/// Empty on 2026-12-12: the sixteen run-together words, the split word in
/// labour 247 and المالحين in criminal 607 were all repaired by hand in the
/// assets, from the sense of the article, and this list was cleared with them.
/// The mechanism stays because the next extraction run will need it.
const Map<String, String> knownDefects = <String, String>{
  // The four the corpus shift found on 2026-12-13 were repaired the same day
  // on his 18:15 ruling: labour 4 «التجار», labour 82 «أولا», labour 144
  // «مطابقا», family 393 «الانتهاء». The list is empty again.
};

/// Defects found by reading that no rule here can detect, because the wrong
/// form is a real word and the corpus has no frequency evidence against it.
/// Printed on every run with their location.
///
/// Empty on 2026-12-12: الإسالم in family 65 and 400 and الوالدة for الولادة in
/// family 65, 147, 397 and criminal 468 were repaired by hand. The list stays
/// so the next one has somewhere to go.
const Map<String, String> readOnlyDefects = <String, String>{};

/// True when the token contains at least one Arabic letter, so a detached
/// diacritic or a stray dash is not mistaken for a fragment of a word.
bool _hasLetter(String token) =>
    RegExp(r'[\u0621-\u063A\u0641-\u064A]').hasMatch(token);

/// A raw chunk that is nothing but Arabic letters, so the glue rule never sees
/// a chunk that lost a comma or a digit to the tokenizer.
final RegExp _pureWord = RegExp(r'^[\u0621-\u064A\u0671\u0640]+$');

/// Punctuation the PDF attaches to the end of a word. Only the ends are
/// trimmed: a comma or a digit inside the chunk still disqualifies it, because
/// that is what joins two words the page kept apart.
final RegExp _edgePunct =
    RegExp(r'^[\u060C\u061B\u061F.,:;!?()\[\]"«»\u2013\u2014-]+|[\u060C\u061B\u061F.,:;!?()\[\]"«»\u2013\u2014-]+$');

/// The chunk without its edge punctuation, or null when what is left is not a
/// run of Arabic letters.
String? _bareChunk(String chunk) {
  final String bare = chunk.replaceAll(_edgePunct, '');
  return _pureWord.hasMatch(bare) ? bare : null;
}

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
  'مجموعتهم', // their group: splits into مجموع + تهم and is neither
  'المستعمل', // the thing used: splits into المس + تعمل and is neither
  'المالحين', // المالحون, the crew of an aircraft in criminal 607-1, not المال + حين
  'خللا', // خلل with its accusative alef (criminal 607-5, a defect in a system):
  // the correct word, restored by the lam-alef pass, not a broken خلال
  'ثلاثمائة', // three hundred, the spelling the ministry prints, criminal 361
  'ثالث', // the third, labour 477 (شخص ثالث): ثالث and ثلاث are both real words
  'آجلا', // عاجلا أو آجلا, criminal 398: آجل with its accusative alef, not آجال
  'طلباتهم', // their requests, procedure_civile 6: splits into طلبا + تهم and is neither
  'المستودع', // the depositary, procedure_civile 164 (أمين المستودع): splits into المس + تودع
  'العلامات', // marks, immatriculation 105: a real word, not a broken العالمات
  'ولاسيما', // especially, constitution 113: one word, not ولا + سيما
};

/// Forms the ministry's own page prints, which this guard would otherwise call
/// a defect. Settled by rendering the page at 600 dpi and reading the glyphs,
/// not the text layer: the criminal PDF prints فعال in 218-4 and خالفا in
/// 218-1 as two separate letters, 126 and 27 times, so no extraction pass can
/// repair them without changing what the law says. They stay as printed until
/// the owner rules between the page and the Arabic the law means.
const Set<String> printedSpellings = <String>{
  'فعال', // 218-4: the page prints فعال, not فعلا
};

/// A printed spelling that is no longer in the text is a stale entry: either
/// the pipeline corrected the word, or the word moved. Reported, never fatal.
List<String> stalePrintedSpellings(Set<String> corpus) =>
    <String>[for (final String w in printedSpellings) if (!corpus.contains(w)) w];

/// A token must be used at least this often before it counts as the correct
/// spelling of a neighbour, or as a word that another token could be made of.
const int kCommonEnough = 8;

/// Shortest token worth checking; two-letter words are mostly particles.
const int kMinLength = 3;

/// Longest fragment the split rule treats as half of a word. The PDF split
/// words after one, two and three letters (ف ي, تحد يد, الانتخا بات); a longer
/// piece is a word of its own far too often.
const int kMaxFragment = 3;

/// A run-together token used more often than this is taken to be a word of its
/// own. Every defect the PDF produced is rare; one of them was used twice.
const int kGlueRareEnough = 2;

/// Shortest token the glue rule looks at. Two short words run together make
/// about seven letters, and anything shorter has too many spurious splits.
const int kGlueMinLength = 7;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Library library;
  late Map<String, int> freq;
  late Map<String, String> where;
  late Map<String, int> rawFreq;

  setUpAll(() async {
    library = await Library.load();
    freq = <String, int>{};
    rawFreq = <String, int>{};
    where = <String, String>{};
    for (final LibraryDocument doc in library.documents) {
      for (final Article a in doc.articles) {
        for (final String token in tokenize(a.text)) {
          freq[token] = (freq[token] ?? 0) + 1;
          where.putIfAbsent(token, () => '${doc.id} ${a.number}');
        }
        for (final String chunk in a.text.split(RegExp(r'\s+'))) {
          final String? bare = _bareChunk(chunk);
          if (bare == null) continue;
          rawFreq[bare] = (rawFreq[bare] ?? 0) + 1;
          where.putIfAbsent(bare, () => '${doc.id} ${a.number}');
        }
      }
      // The preamble is read by the same reader and comes from the same
      // extraction, so it is scanned by the same rules. It sits outside the
      // article list, which is how its defects stayed invisible until a render
      // put them on screen.
      for (final String paragraph in doc.preamble) {
        for (final String token in tokenize(paragraph)) {
          freq[token] = (freq[token] ?? 0) + 1;
          where.putIfAbsent(token, () => '${doc.id} preamble');
        }
        for (final String chunk in paragraph.split(RegExp(r'\s+'))) {
          final String? bare = _bareChunk(chunk);
          if (bare == null) continue;
          rawFreq[bare] = (rawFreq[bare] ?? 0) + 1;
          where.putIfAbsent(bare, () => '${doc.id} preamble');
        }
      }
    }
  });

  group('1. every token is a word', () {
    test('no broken and no glued token is outside the known lists', () {
      final Map<String, String> baseline = loadBaseline();
      final List<String> stillBroken = <String>[];
      final List<String> unknown = <String>[];

      // One pass per rule, because the two rules need different evidence: the
      // lam-alef rule reads the cleaned tokens and only looks at a token used
      // once, which is what it was measured on, while the glue rule reads the
      // raw chunks and tolerates a second use.
      final Map<String, String> candidates = <String, String>{};
      for (final MapEntry<String, int> entry in freq.entries) {
        if (entry.value > 1) continue;
        final String? report = _brokenWord(entry.key, freq);
        if (report != null) candidates[entry.key] = report;
      }
      for (final MapEntry<String, int> entry in rawFreq.entries) {
        if (entry.value > kGlueRareEnough) continue;
        final String? report = _gluedWords(entry.key, freq);
        if (report != null) candidates.putIfAbsent(entry.key, () => report);
      }

      for (final MapEntry<String, String> entry in candidates.entries) {
        final String token = entry.key;
        if (token.length < kMinLength) continue;
        if (benign.contains(token)) continue;
        if (printedSpellings.contains(token)) continue;
        final String report = entry.value;
        final String line = '"$token" (${where[token]}): $report';
        if (knownDefects.containsKey(token)) {
          stillBroken.add('"$token": ${knownDefects[token]}');
        } else if (baseline.containsKey(token)) {
          // The extraction pipeline's own guard reviewed this token by hand
          // and could not confirm it. Its list is evidence too, so it counts
          // as known here rather than as a new failure.
          continue;
        } else {
          unknown.add(line);
        }
      }

      // Printed on every run: the count is the signal, so a regression shows
      // up as a number even when every flagged token is already known.
      // ignore: avoid_print
      print('Text guard, tokens: ${freq.length} distinct, '
          '${stillBroken.length} known defects, '
          '${baseline.length} on the extraction baseline, '
          '${benign.length} benign shapes, '
          '${unknown.length} unknown');
      if (stillBroken.isNotEmpty) {
        // ignore: avoid_print
        print('Known token defects still in the text:\n  ${stillBroken.join('\n  ')}');
      }
      if (readOnlyDefects.isNotEmpty) {
        // ignore: avoid_print
        print('Defects no rule here can detect:\n  '
            '${readOnlyDefects.entries.map((MapEntry<String, String> e) => '${e.key} (${e.value})').join('\n  ')}');
      }

      expect(
        unknown,
        isEmpty,
        reason: 'These tokens are not words and are not on any known list:\n'
            '  ${unknown.join('\n  ')}',
      );
    });

    test('the known lists have no entries the text no longer has', () {
      final Map<String, String> baseline = loadBaseline();
      final List<String> stale = <String>[
        for (final String token in knownDefects.keys)
          if (!token.contains(' ') &&
              !freq.containsKey(token) &&
              !rawFreq.containsKey(token))
            token,
      ];
      final List<String> staleBaseline = <String>[
        for (final String token in baseline.keys)
          if (!freq.containsKey(token) && !rawFreq.containsKey(token)) token,
      ];
      if (stale.isNotEmpty) {
        // ignore: avoid_print
        print('Stale knownDefects entries, remove them: $stale');
      }
      if (staleBaseline.isNotEmpty) {
        // ignore: avoid_print
        print('Stale baseline entries (${staleBaseline.length}), the '
            'extraction pipeline may want them gone: $staleBaseline');
      }
      expect(stale, isEmpty, reason: 'knownDefects entries no longer in the text');
    });
  });

  group('2. no word is split by a space', () {
    test('every one-letter fragment joins a word the corpus uses', () {
      final List<String> stillBroken = <String>[];
      final List<String> unknown = <String>[];
      final Set<String> splitWords = <String>{};
      final Map<String, String> splitWhere = <String, String>{};

      for (final LibraryDocument doc in library.documents) {
        for (final Article a in doc.articles) {
          final List<String> tokens = tokenize(a.text);
          for (int i = 0; i < tokens.length; i++) {
            // A fragment is short, and it is not a word the text uses on its
            // own: this is what separates المش غل from في ما, where ما is a
            // word in its own right.
            if (tokens[i].length > kMaxFragment) continue;
            if (!_hasLetter(tokens[i])) continue;
            if ((freq[tokens[i]] ?? 0) > kCommonEnough) continue;
            for (final int other in <int>[i - 1, i + 1]) {
              if (other < 0 || other >= tokens.length) continue;
              final String joined = other < i
                  ? '${tokens[other]}${tokens[i]}'
                  : '${tokens[i]}${tokens[other]}';
              final int joinedCount = freq[joined] ?? 0;
              final int neighbourCount = freq[tokens[other]] ?? 0;
              // A single letter that is a word of its own (و، ب، ل …) next to a
              // common word is just two words. It is only a split when the
              // joined form is a word the corpus uses, which is what الامتثا ل
              // looks like and what و بغداد does not. Dropping the joined-form
              // requirement for the letters that can never stand alone was
              // measured: it raises the flag count from 16 to 160 on this
              // corpus, and the tail is page markers, enumerators and a
              // corrupted article, so the requirement stays.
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
        final String line =
            '"$pair" (${splitWhere[pair]}) is one word split by a space';
        if (knownDefects.containsKey(pair)) {
          stillBroken.add('"$pair": ${knownDefects[pair]}');
        } else {
          unknown.add(line);
        }
      }

      // ignore: avoid_print
      print('Text guard, split words: ${splitWords.length} found, '
          '${stillBroken.length} known, ${unknown.length} unknown');
      if (stillBroken.isNotEmpty) {
        // ignore: avoid_print
        print('Known split words still in the text:\n  ${stillBroken.join('\n  ')}');
      }
      final List<String> stale = <String>[
        for (final String token in knownDefects.keys)
          if (token.contains(' ') && !splitWords.contains(token)) token,
      ];
      if (stale.isNotEmpty) {
        // ignore: avoid_print
        print('Stale knownDefects split words, remove them: $stale');
      }
      expect(stale, isEmpty, reason: 'split words no longer in the text');
      expect(
        unknown,
        isEmpty,
        reason: 'These are one word split by a space and are not known:\n'
            '  ${unknown.join('\n  ')}',
      );
    });
  });

  group('3. the repaired text reaches the screen', () {
    setUpAll(loadAppFonts);

    testWidgets('labour article 542', (WidgetTester tester) async {
      usePhoneSize(tester);
      final AppState state = await bootStateIn(tester);
      final LibraryDocument doc = state.library.byId('labour');
      final int index = doc.articles.indexWhere((Article a) => a.number == '542');
      expect(index, isNot(-1), reason: 'labour 542 must exist');
      debugDisableShadows = false;
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            builder: (BuildContext context, Widget? child) => Directionality(
              textDirection: TextDirection.rtl,
              child: child ?? const SizedBox.shrink(),
            ),
            home: ArticleScreen(doc: doc, index: index),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));

      // The heading: the term and the number sit on one centred line.
      final Finder heading = find.textContaining('المادة 542');
      expect(heading, findsOneWidget, reason: 'the article heading must name the article');
      final double headingX = tester.getCenter(heading).dx;
      expect((headingX - 390 / 2).abs(), lessThan(2.0),
          reason: 'the article heading must sit on the centre line');

      // The pipeline and the renderer agree: repaired words reach the screen.
      // These three are the words this article lost and got back.
      for (final String word in <String>['وبالسلامة', 'إخلاله', 'الامتثال']) {
        expect(doc.articles[index].text.contains(word), isTrue,
            reason: 'the stored text should carry $word');
        expect(
          find.byWidgetPredicate(
            (Widget w) => w is Text && (w.data ?? '').contains(word),
          ),
          findsWidgets,
          reason: '$word must be on screen, not only in the file',
        );
      }
      expect(doc.articles[index].text.contains('إخلال ه'), isFalse);
      expect(doc.articles[index].text.contains('الامتثا ل'), isFalse);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/09_labour_article_542.png'),
      );
      debugDisableShadows = true;
    });
  });
}

/// The extraction pipeline's reviewed list of tokens its dictionary cannot
/// confirm: `token \t blind|open \t place \t count`. Blank and `#` lines are
/// comments. Missing file is not an error, so the guard still runs alone.
Map<String, String> loadBaseline([String path = 'test/known_words.txt']) {
  final Map<String, String> known = <String, String>{};
  final File file = File(path);
  if (!file.existsSync()) return known;
  for (final String raw in file.readAsLinesSync()) {
    final String line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final List<String> parts = line.split('\t');
    if (parts.isEmpty || parts.first.isEmpty) continue;
    known[parts.first] = parts.length > 2 ? parts[2] : 'known';
  }
  return known;
}

/// Why [token] looks like a broken word, or null when it does not.
String? _brokenWord(String token, Map<String, int> freq) {
  final String? fix = nearestCommonWord(token, freq);
  if (fix == null) return null;
  return 'looks like a broken "$fix"';
}

/// Why [token] looks like two words run together, or null when it does not.
///
/// A defect the lam-alef rules cannot see: the PDF drops the space between two
/// words (`أداءزيادة` for أداء زيادة). The evidence is the same as the split
/// rule's, read the other way: the token is rare, and both halves are words
/// the corpus uses many times.
///
/// [token] must be the raw whitespace-delimited chunk. Run on the cleaned
/// tokens it reports nine false positives, because stripping a comma or a digit
/// out of `بها،تعتبر` joins two words that the page kept apart.
///
/// Measured on the 2026-12-12 texts it flagged 18 chunks: 16 were two words run
/// together, one was a lam-alef defect it caught by accident, and one
/// (مجموعتهم) is a real word and is on [benign]. All seventeen were repaired,
/// so the rule should now flag nothing on the shipped assets.
String? _gluedWords(String token, Map<String, int> freq) {
  if (token.length < kGlueMinLength) return null;
  if (!_pureWord.hasMatch(token)) return null;
  String? best;
  int bestScore = 0;
  for (int i = 3; i <= token.length - 3; i++) {
    final String left = token.substring(0, i);
    final String right = token.substring(i);
    final int l = freq[left] ?? 0;
    final int r = freq[right] ?? 0;
    if (l < kCommonEnough || r < kCommonEnough) continue;
    if (l * r > bestScore) {
      bestScore = l * r;
      best = '"$left" + "$right"';
    }
  }
  if (best == null) return null;
  return 'looks like two words run together: $best';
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
