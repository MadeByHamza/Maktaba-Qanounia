# المكتبة القانونية · Dostor

A free, offline reader for four Moroccan legal texts: **الدستور**, **مجموعة القانون الجنائي**,
**مدونة الشغل** and **مدونة الأسرة**. No accounts, no ads, no network. Everything ships inside
the app.

- Android (Flutter), package `ma.dostor.app`, app label **المكتبة القانونية**.
- The label and the package deliberately differ: the repo, the package and the application id stay
  `dostor` because they are invisible to a reader, while the name on the device is
  المكتبة القانونية, which describes four texts rather than the constitution alone. The home screen
  header and the navigation item keep the short form المكتبة.
- Arabic right to left throughout.
- Articles are read in Noto Naskh Arabic; the interface uses IBM Plex Sans Arabic. Both are
  bundled in `assets/fonts`, so the app needs no network and no system font.

## The texts

| Text | Instrument | Consolidated | Articles | Chapters |
| --- | --- | --- | --- | --- |
| الدستور | ظهير شريف رقم 1.11.91 صادر في 27 من شعبان 1432 (29 يوليو 2011) بتنفيذ نص الدستور | 2011-07-30 | 180 | 14 أبواب |
| مجموعة القانون الجنائي | ظهير شريف رقم 1.59.413 الصادر في 28 جمادى الثانية 1382 (26 نونبر 1962) | 2024-08-22 | 722 (612 + 110 sub-articles) | مبادئ عامة + 3 كتب |
| مدونة الشغل | ظهير شريف رقم 1.03.194 بتنفيذ القانون رقم 65.99 | 2026-07-16 | 589 | 8 كتب |
| مدونة الأسرة | ظهير شريف رقم 1.04.22 بتنفيذ القانون رقم 70.03 | 2021-07-29 | 400 | باب تمهيدي + 7 كتب |

Sources, as recorded in each JSON file's `document` block:

- الدستور — <https://adala.justice.gov.ma/api/uploads/2024/01/30/الدستور-1706626006826.pdf>.
  The ministry server was unreachable when the text was taken, so this is a Wayback capture of the
  ministry's own PDF
  (`web.archive.org/web/20111110073329/http://adala.justice.gov.ma/production/constitution/Ar/constitution.pdf`),
  the same legal text in a different file. Worth re-checking against the portal when it is back.
- مجموعة القانون الجنائي — <https://adala.justice.gov.ma/api/uploads/2024/09/18/مجموعة-القانون-الجنائي-صيغة-غشت-2024-1726666547280.pdf>,
  byte-identical Wayback capture (209 pages).
- مدونة الشغل — <https://adala.justice.gov.ma/api/uploads/2026/09/18/ظهير-شريف-رقم-1.03.194-بتنفيذ-القانون-رقم-65.99-المتعلق-بمدونة-الشغل(تحديث-1)-1789723578772.pdf>.
  That upload was never archived and the server was unreachable, so the text came from a mirror of
  the same ministry file (`cabinetlahfaia.com/lois/code-du-travail-65-99.ar.pdf`, 162 pages, header
  وزارة العدل والحريات / مديرية التشغيل, first page صيغة محينة بتاريخ 16 يوليو 2026). It was not
  byte-compared to the ministry copy.
- مدونة الأسرة — <https://adala.justice.gov.ma/api/uploads/2024/07/22/مدونة-الأسرة-1721646687560.pdf>,
  byte-identical Wayback capture (107 pages).

## How the text was prepared

The four JSON files in `assets/data/` were extracted from those PDFs. Their Arabic text layer is
broken in several ways (lam-alef split or swapped, letters lost, words split by a space, reversed
forms, the الله ligature), so the extraction repaired it and logged every repair: **8,955** in
total, with the per-class counts in each file's `diagnostics.repairs`.

- Article numbering is the ministry's: **الفصل** in the constitution and the criminal code,
  **المادة** in the labour and family codes. Numbers are shown exactly as stored, sub-articles
  included (`الفصل 35-1`).
- Repealed articles are kept as explicit placeholders (`status: "repealed"`, no text) and shown as
  repealed in the reader. Knowing that an article was repealed is itself information.
- 162 amendment notes are attached to their articles and shown under the article text. A note
  belongs to the article it amends, even when the PDF printed it at the foot of a different page.
- The chapter tree is the ministry's own: كتاب / جزء / قسم / باب / فرع, each node carrying a
  `keyword`, a `label` (`الباب الثاني`), a `name` (`الحريات والحقوق الأساسية`) and a `title`.
- Every article is filed under a chapter: no article is left without a breadcrumb in this commit.

**Typography is fixed at display time only** (`lib/arabic.dart`, `displayText`). The stored JSON is
never rewritten. Three fixes:

- the ministry PDFs put the Arabic comma after a space (`كلمة ،كلمة`); the app moves the space to
  after the comma;
- a digit is often glued to the next word (`28يوليوز`, `1951المتعلقة`); the app inserts the space,
  which is always a word boundary in these texts;
- every run of digits is wrapped in a left-to-right isolate (U+2066 … U+2069) so the bidi algorithm
  cannot pull a year or an article number into the middle of the Arabic around it.

`splitParagraphs` also splits an article where the ministry prints a numbered clause (`- 1`, `- 2`),
so the clauses read as separate paragraphs instead of one block. Article text is set flush right with
natural word spacing, not justified: justification stretches the gaps between Arabic words, so this
departs from the mock-up on purpose.

## Known defects

All of these are in the text as extracted. The app never hides an article, and a chapter heading
with nothing under it renders with a short notice rather than being dropped.

1. **One word is split by a space**: labour 247 prints `يجب ف ي هذه الحالة` for `يجب في هذه الحالة`.
2. **Sixteen places have two words run together**, the space between them lost by the PDF's text
   layer: constitution 10 (`نطاقأحكام`), constitution 115 (`ستةممثلين`), criminal 378
   (`بإحدىهاتين`), labour 14 (`المبرمةلمدة`), labour 31 (`رهنإشارة`), labour 39 (`عشرشهرا`),
   labour 53 (`الخامسةعشرة`), labour 142 (`المنصوصعليها`), labour 150 (`المشارإليهم`),
   labour 193 (`ساعاتشغل`), labour 203 (`أداءزيادة`), labour 216 (`الثامنةعشرة`),
   labour 268 (`التمتعبها`), labour 343 (`وقوعحوادث`), labour 462 (`بكيفيةصحيحة`),
   labour 501 (`الوطنيللضمان`).
3. **Two letters swapped**: criminal 607 prints `المالحين` for `الملاحين`.
4. **`الإسالم` for `الإسلام`** twice, in family 65 and family 400. No rule in the guard can see
   this one: it compares a rare token against a common one, and `الإسلام` is itself rare in this
   corpus, so the pair has no frequency evidence to stand on. It is listed in the guard as a
   read-only defect and printed on every run.
5. The constitution text comes from a Wayback capture because the ministry portal was unreachable,
   and مدونة الشغل from a mirror rather than the ministry's own upload.

Nothing else is claimed. Per book the counts are 18/22/19/27/8/12/22/6/12/4/3/18/4/5 for the
constitution, 12/116/53/541 for the criminal code, 12/122/261/79/55/19/37/4 for labour and
3/66/72/64/71/44/75/5 for the family code, and every article is filed under a chapter.

## Design

Direction 04 from the approved mock-ups: white cards on a light grey page, a warm tinted panel
carrying the article number in a deep orange-red, rounded chips for the chapter and section, a
floating pill bar at the foot, circular white buttons at the top.

| Token | Value |
| --- | --- |
| page | `#EFF0F3` |
| card | `#FFFFFF` |
| tint panel | `#FCEFE7` |
| search highlight | `#FBE7DC` |
| accent | `#BC4A20` |
| ink / secondary / muted | `#1B1D22` / `#6A7078` / `#A6ACB4` |

Card radius 24, inner panel 18, chips fully rounded. Five screens: the library home, a chapter, the
article reader, search, and saved articles with an empty state.

Two deliberate departures from the mock-ups:

- the reader's bottom bar puts التالي on the left and السابق on the right. The mock draws the
  reverse; in a right-to-left interface the eye enters at the right, so the mock reads backwards;
- the article text is flush right rather than justified, for the reason above.

The launcher icon is the designed set: scales over an open book, gold `#DAA932` on navy
`#0C1B38`. It ships as legacy mipmaps at five densities, adaptive layers at five densities with a
monochrome silhouette, and adaptive wrappers in `mipmap-anydpi-v26` and `-v33`. The monochrome layer
appears only in the v33 wrapper, because it is an API 33 element and a device on API 26 to 32 would
otherwise be handed a tag its framework does not know. `test/android_resources_test.dart` reads the
manifest and decodes the PNGs: it asserts the label on the device, the pixel size of each density,
that the corner of each icon is the navy ground rather than the Flutter default, and that the ink of
the adaptive foreground stays inside the 66dp safe circle.

## Search

Search runs over all four texts and folds the Arabic the way people type it (`lib/arabic.dart`):

- hamza forms أ إ آ ٱ → ا;
- alef maqsura ى → ي;
- diacritics, Quranic marks and tatweel removed;
- lam-alef folded, in both the ligature forms (ﻻ) and the decomposed ones (لأ لإ لآ);
- Arabic-Indic and Persian digits folded to ASCII;
- whitespace collapsed.

Matching keeps an index map back to the original string, so a hit is highlighted in the text exactly
as stored. A query that equals an article number puts that article first.

## Build and test

```bash
flutter pub get
flutter analyze
flutter test test/arabic_test.dart test/library_test.dart test/app_test.dart \
            test/text_integrity_test.dart
flutter build apk --debug
```

`test/text_integrity_test.dart` guards the shipped text in three sections:

1. every token is a word: a token used once that is one lam-alef edit away from a word the corpus
   uses eight times or more is a broken word, and a rare token that splits into two common words is
   two words the PDF glued together;
2. no word is split by a space;
3. the repaired text reaches the screen, not only the JSON, and the article panel keeps the term
   and the number on one centre line.

Known defects are listed in the file with where they sit, and every count is printed on every run,
so a regression shows up as a number even when nothing new fails. `test/known_words.txt` is the
extraction pipeline's reviewed list of tokens its dictionary cannot confirm, and the guard treats it
as known rather than failing on it. The two lists disagree in kind: the pipeline's test needs a
dictionary this repo does not carry, so what is folded in here is its list, not its code.

Screens are rendered from the real widget tree at phone size (390×844 @2x) with

```bash
flutter test test/golden_test.dart test/family_article_test.dart --update-goldens
```

which writes `test/goldens/*.png`. Those renders also assert that the article panel keeps the term
and the number on one centre line, and that a repaired word is on screen rather than only in the
JSON. They are renders of the widget tree, not screenshots from a device, and they are compared on a
developer machine rather than in CI.

`.github/workflows/android.yml` runs the analyzer and the tests, builds a debug APK and a release APK
per ABI, and uploads both. The release APK is signed with the debug key on purpose: it is for
sideloading, not for the Play Store.

**What was verified, and what was not.** The analyzer is clean, the unit, widget and render tests
pass, and the APKs are built by CI from a clean checkout. No APK has been installed or launched by
the people who wrote this: the machine it was built on has no KVM and one core, so no emulator could
run. The images in `test/goldens/` are renders of the real widget tree, which is evidence for
layout, type and colour, not for the app running on Android.
