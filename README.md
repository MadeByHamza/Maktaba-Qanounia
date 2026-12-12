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

| Text | Instrument | Consolidated | Articles |
| --- | --- | --- | --- |
| الدستور | ظهير شريف رقم 1.11.91 صادر في 27 من شعبان 1432 (29 يوليو 2011) بتنفيذ نص الدستور | 2011-07-30 | 180 |
| مجموعة القانون الجنائي | ظهير شريف رقم 1.59.413 الصادر في 28 جمادى الثانية 1382 (26 نونبر 1962) | 2024-08-22 | 720 (612 + 108 sub-articles) |
| مدونة الشغل | ظهير شريف رقم 1.03.194 بتنفيذ القانون رقم 65.99 | 2026-07-16 | 589 |
| مدونة الأسرة | ظهير شريف رقم 1.04.22 بتنفيذ القانون رقم 70.03 | 2021-07-29 | 400 |

Sources, as recorded in each JSON file's `document` block:

- الدستور — <https://adala.justice.gov.ma/api/uploads/2024/01/30/الدستور-1706626006826.pdf>.
  The ministry server was unreachable when the text was taken, so this is a Wayback capture of the
  ministry's own PDF (`web.archive.org/web/20111110073329/http://adala.justice.gov.ma/production/constitution/Ar/constitution.pdf`),
  same legal text, different file. Worth re-checking against the portal when it is back.
- مجموعة القانون الجنائي — <https://adala.justice.gov.ma/api/uploads/2024/09/18/مجموعة-القانون-الجنائي-صيغة-غشت-2024-1726666547280.pdf>,
  byte-identical Wayback capture (209 pages).
- مدونة الشغل — <https://adala.justice.gov.ma/api/uploads/2026/09/18/ظهير-شريف-رقم-1.03.194-بتنفيذ-القانون-رقم-65.99-المتعلق-بمدونة-الشغل(تحديث-1)-1789723578772.pdf>.
  The upload was never archived and the server was unreachable, so the text came from a mirror of
  the same ministry file (`cabinetlahfaia.com/lois/code-du-travail-65-99.ar.pdf`, 162 pages, header
  وزارة العدل والحريات / مديرية التشغيل, first page صيغة محينة بتاريخ 16 يوليو 2026). It was not
  byte-compared to the ministry copy.
- مدونة الأسرة — <https://adala.justice.gov.ma/api/uploads/2024/07/22/مدونة-الأسرة-1721646687560.pdf>,
  byte-identical Wayback capture (107 pages).

## How the text was prepared

The four JSON files in `assets/data/` were extracted from those PDFs. The Arabic text layer of the
ministry files is broken in several ways (lam-alef split, reversed forms, the الله ligature), so the
extraction repaired it and logged every repair: 7,043 in total. Article counts are checked against
the expected number in each document block.

- Article numbering is the ministry's: **الفصل** in the constitution and the criminal code,
  **المادة** in the labour and family codes. Numbers are shown exactly as stored, sub-articles
  included (`الفصل 35-1`).
- Repealed articles are kept as explicit placeholders (`status: "repealed"`, no text) and shown as
  repealed in the reader. Knowing that an article was repealed is itself information.
- 168 amendment footnotes are attached to their articles and shown under the article text.
- The chapter tree is the ministry's own: كتاب / جزء / قسم / باب / فرع, each node carrying a
  `keyword`, a `label` (`الباب الثاني`), a `name` (`الحريات والحقوق الأساسية`) and a `title`.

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
natural word spacing, not justified: justification stretches the gaps between Arabic words and
readers complained, so this departs from the mock-up on purpose.

## Known data defects

These are in the delivered JSON, not in the app. The app never hides an article, but it does drop
chapter nodes that end up with no articles, so no row leads to an empty screen.

1. **مدونة الشغل**: الكتاب الرابع (الوساطة في الاستخدام), الخامس (أجهزة المراقبة), السادس
   (تسوية نزاعات الشغل الجماعية) and السابع (مقتضيات ختامية) carry no articles. All 589 articles
   are attributed to the first four books, and the numbers run 434-589 inside الكتاب الثالث, so
   roughly the last four books' articles are filed under the wrong book.
2. **مدونة الأسرة**: الكتاب الخامس (الوصية), السادس (الميراث) and السابع (أحكام انتقالية) carry no
   articles. Numbers 212-400 all sit under الكتاب الرابع (الأهلية والنيابة الشرعية).
3. **مجموعة القانون الجنائي**: 23 articles have no chapter path. They are not only the ones before
   the first book heading; some repealed placeholders in the middle of the code have none either, so
   the reader meets articles with no breadcrumb inside a book.
4. The constitution text comes from a Wayback capture because the ministry portal was unreachable;
   it is the same legal text in a different file.

Every article count is still 180 / 720 / 589 / 400, and no text was lost: what is wrong is which
book some articles are filed under.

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

**One deliberate correction to the mock-ups:** the reader's bottom bar draws التالي on the right and
السابق on the left. In a right-to-left interface the eye enters at the right, so that order reads
backwards; the app puts التالي on the left and السابق on the right, in the same pill with the same
centre chip. Everything else follows the mock-ups.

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
flutter test test/arabic_test.dart test/library_test.dart test/app_test.dart
flutter build apk --debug
```

Screens are rendered from the real widget tree at phone size (390×844 @2x) with

```bash
flutter test test/golden_test.dart --update-goldens
```

which writes `test/goldens/*.png`: seven renders, the five mock-up screens plus the home scrolled to
its contents and the saved empty state. Those are renders of the real widget tree, not screenshots
from a device, and they are compared on a developer machine rather than in CI.

`.github/workflows/android.yml` runs the analyzer, the tests and a debug APK build on every push to
`main`, and uploads `app-debug.apk` as a downloadable artifact.

**What was verified, and what was not.** The analyzer is clean, the unit, widget and render tests
pass, and the APK is built by CI from a clean checkout. The APK has never been installed or launched
on a phone or emulator: the machine this was built on has no KVM and one core, so no emulator could
run. The images in `test/goldens/` are renders of the real widget tree at phone size, which is
evidence for layout, type and colour, not for the app running on Android. First run on a device is
still to be done.
