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
  // Split words still in the shipped text. Reported on every run; delete
  // an entry when the extraction pipeline repairs the word.
  'أ جراء': 'كلمة مقسومة بفراغ (labour 190)',
  'أ ن': 'كلمة مقسومة بفراغ (labour 227)',
  'أ يضا': 'كلمة مقسومة بفراغ (labour 287)',
  'أج ل': 'كلمة مقسومة بفراغ (labour 569)',
  'أجرا ء': 'كلمة مقسومة بفراغ (labour 8)',
  'أجي ر': 'كلمة مقسومة بفراغ (labour 16)',
  'أدا ء': 'كلمة مقسومة بفراغ (labour 363)',
  'أعضا ء': 'كلمة مقسومة بفراغ (labour 525)',
  'إ جراء': 'كلمة مقسومة بفراغ (labour 387)',
  'إ عطاء': 'كلمة مقسومة بفراغ (labour 268)',
  'إ نهاء': 'كلمة مقسومة بفراغ (labour 118)',
  'إبرا م': 'كلمة مقسومة بفراغ (labour 16)',
  'إجرا ء': 'كلمة مقسومة بفراغ (labour 451)',
  'إنها ء': 'كلمة مقسومة بفراغ (labour 34)',
  'ا تفاقية': 'كلمة مقسومة بفراغ (labour 117)',
  'ا لأشخاص': 'كلمة مقسومة بفراغ (criminal 303)',
  'ا لتي': 'كلمة مقسومة بفراغ (criminal 457)',
  'ا لجاني': 'كلمة مقسومة بفراغ (criminal 250)',
  'ا لطرف': 'كلمة مقسومة بفراغ (labour 97)',
  'ا لمشغل': 'كلمة مقسومة بفراغ (labour 528)',
  'ا لنقابي': 'كلمة مقسومة بفراغ (labour 470)',
  'ابتدا ء': 'كلمة مقسومة بفراغ (labour 586)',
  'اتفاقي ة': 'كلمة مقسومة بفراغ (labour 120)',
  'احترا م': 'كلمة مقسومة بفراغ (labour 78)',
  'الأجي ر': 'كلمة مقسومة بفراغ (labour 41)',
  'الأدا ء': 'كلمة مقسومة بفراغ (labour 230)',
  'الأشغا ل': 'كلمة مقسومة بفراغ (labour 57)',
  'الأطرا ف': 'كلمة مقسومة بفراغ (labour 583)',
  'الباط ن': 'كلمة مقسومة بفراغ (labour 89)',
  'التحكيمي ة': 'كلمة مقسومة بفراغ (labour 575)',
  'التشغي ل': 'كلمة مقسومة بفراغ (labour 485)',
  'التعويضا ت': 'كلمة مقسومة بفراغ (labour 57)',
  'الثامن ة': 'كلمة مقسومة بفراغ (labour 179)',
  'الخصوصي ة': 'كلمة مقسومة بفراغ (labour 490)',
  'السج ن': 'كلمة مقسومة بفراغ (criminal 294)',
  'الطبي ة': 'كلمة مقسومة بفراغ (labour 308)',
  'العط ل': 'كلمة مقسومة بفراغ (labour 230)',
  'العقو د': 'كلمة مقسومة بفراغ (labour 261)',
  'العن ف': 'كلمة مقسومة بفراغ (criminal 220)',
  'المتجو ل': 'كلمة مقسومة بفراغ (labour 81)',
  'المحكم ة': 'كلمة مقسومة بفراغ (labour 543)',
  'المشغ ل': 'كلمة مقسومة بفراغ (labour 186)',
  'المقاو ل': 'كلمة مقسومة بفراغ (labour 89)',
  'ب اطال': 'كلمة مقسومة بفراغ (labour 242)',
  'باستثنا ء': 'كلمة مقسومة بفراغ (labour 224)',
  'بك ل': 'كلمة مقسومة بفراغ (labour 324)',
  'بنا ء': 'كلمة مقسومة بفراغ (labour 522)',
  'بي ن': 'كلمة مقسومة بفراغ (criminal 431-1)',
  'ت حمل': 'كلمة مقسومة بفراغ (family 51)',
  'ت شغيل': 'كلمة مقسومة بفراغ (labour 143)',
  'ت ضاعف': 'كلمة مقسومة بفراغ (labour 463)',
  'ت فوق': 'كلمة مقسومة بفراغ (criminal 248)',
  'ت قدير': 'كلمة مقسومة بفراغ (labour 57)',
  'ت قرير': 'كلمة مقسومة بفراغ (labour 522)',
  'تشغ ل': 'كلمة مقسومة بفراغ (labour 304)',
  'تع د': 'كلمة مقسومة بفراغ (labour 549)',
  'تعتب ر': 'كلمة مقسومة بفراغ (criminal 35-6)',
  'تق ل': 'كلمة مقسومة بفراغ (labour 300)',
  'توج ه': 'كلمة مقسومة بفراغ (labour 415)',
  'ح قه': 'كلمة مقسومة بفراغ (labour 12)',
  'حا ل': 'كلمة مقسومة بفراغ (labour 413)',
  'حال ة': 'كلمة مقسومة بفراغ (labour 264)',
  'خ الف': 'كلمة مقسومة بفراغ (labour 567)',
  'داخ ل': 'كلمة مقسومة بفراغ (labour 574)',
  'ذ لك': 'كلمة مقسومة بفراغ (labour 540)',
  'ذل ك': 'كلمة مقسومة بفراغ (labour 2)',
  'س اعة': 'كلمة مقسومة بفراغ (labour 161)',
  'ضم ن': 'كلمة مقسومة بفراغ (labour 530)',
  'ط بيب': 'كلمة مقسومة بفراغ (labour 320)',
  'طري ق': 'كلمة مقسومة بفراغ (criminal 609)',
  'ع امة': 'كلمة مقسومة بفراغ (labour 24)',
  'ع قد': 'كلمة مقسومة بفراغ (labour 18)',
  'ع ليها': 'كلمة مقسومة بفراغ (criminal 111)',
  'ع ن': 'كلمة مقسومة بفراغ (labour 174)',
  'ع ند': 'كلمة مقسومة بفراغ (labour 438)',
  'عطلت ه': 'كلمة مقسومة بفراغ (labour 262)',
  'عل ى': 'كلمة مقسومة بفراغ (labour 301)',
  'ف ورا': 'كلمة مقسومة بفراغ (labour 192)',
  'ق ام': 'كلمة مقسومة بفراغ (criminal 503-2)',
  'ق صد': 'كلمة مقسومة بفراغ (labour 245)',
  'قب ل': 'كلمة مقسومة بفراغ (labour 501)',
  'ل دى': 'كلمة مقسومة بفراغ (labour 332)',
  'لأسبا ب': 'كلمة مقسومة بفراغ (labour 67)',
  'لألجرا ء': 'كلمة مقسومة بفراغ (labour 23)',
  'لألجي ر': 'كلمة مقسومة بفراغ (labour 41)',
  'لجن ة': 'كلمة مقسومة بفراغ (labour 467)',
  'لك ل': 'كلمة مقسومة بفراغ (labour 410)',
  'م قاولة': 'كلمة مقسومة بفراغ (labour 251)',
  'م ن': 'كلمة مقسومة بفراغ (labour 376)',
  'مخالف ة': 'كلمة مقسومة بفراغ (labour 12)',
  'مد ة': 'كلمة مقسومة بفراغ (labour 203)',
  'مشغ ل': 'كلمة مقسومة بفراغ (labour 548)',
  'ن فقات': 'كلمة مقسومة بفراغ (labour 353)',
  'نسخ ة': 'كلمة مقسومة بفراغ (labour 64)',
  'هذ ه': 'كلمة مقسومة بفراغ (labour 533)',
  'هنا ك': 'كلمة مقسومة بفراغ (labour 345)',
  'و فق': 'كلمة مقسومة بفراغ (labour 135)',
  'واح د': 'كلمة مقسومة بفراغ (labour 276)',
  'والت ي': 'كلمة مقسومة بفراغ (labour 3)',
  'والمؤسسا ت': 'كلمة مقسومة بفراغ (labour 1)',
  'والمنظما ت': 'كلمة مقسومة بفراغ (labour 96)',
  'وقو ع': 'كلمة مقسومة بفراغ (criminal 430)',
  'ي ضع': 'كلمة مقسومة بفراغ (criminal 503-2)',
  'ي عاقب': 'كلمة مقسومة بفراغ (criminal 238)',
  'ي قل': 'كلمة مقسومة بفراغ (labour 347)',
  'يحص ل': 'كلمة مقسومة بفراغ (labour 565)',
  'يشتغ ل': 'كلمة مقسومة بفراغ (labour 162)',
  'يعاق ب': 'كلمة مقسومة بفراغ (criminal 524)',
  'يكو ن': 'كلمة مقسومة بفراغ (labour 368)',
  'يمك ن': 'كلمة مقسومة بفراغ (labour 356)',
};

/// Letters that stand alone as words in Arabic text.
const Set<String> _particles = <String>{'و', 'ف', 'ب', 'ل', 'ك', 'أ', 'ي', 'د', 'ه', 'ا'};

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
          for (final int other in <int>[i - 1, i + 1]) {
            if (other < 0 || other >= tokens.length) continue;
            // A single letter that is a word of its own (و، ب، ل …) next to a
            // common word is just two words, unless its neighbour is itself
            // rare, which is what a split looks like.
            final bool fragmentIsWord = _particles.contains(tokens[i]);
            if (fragmentIsWord && (freq[tokens[other]] ?? 0) > 2) continue;
            final String joined =
                other < i ? '${tokens[other]}${tokens[i]}' : '${tokens[i]}${tokens[other]}';
            if ((freq[joined] ?? 0) < kCommonEnough) continue;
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
