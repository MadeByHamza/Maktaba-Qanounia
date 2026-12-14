# المكتبة القانونية · Dostor

A free, offline reader for four Moroccan legal texts: **الدستور**, **مجموعة القانون الجنائي**,
**مدونة الشغل** and **مدونة الأسرة**. No accounts, no ads, no network. Everything ships inside
the app.

- Android (Flutter), package `ma.dostor.app`, app label **المكتبة القانونية**.
- The label and the package deliberately differ: the repo, the package and the application id stay
  `dostor` because they are invisible to a reader, while the name on the device is
  المكتبة القانونية, which describes four texts rather than the constitution alone. The home header
  carries that full name; the navigation item keeps the short form المكتبة.
- Arabic right to left throughout.
- Law text and headings are set in Amiri, the interface in IBM Plex Sans Arabic. Both are bundled in
  `assets/fonts`, so the app needs no network and no system font.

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
total, with the per-class counts in each file's `diagnostics.repairs`. The repairs in the section
below were made after that, by hand, and are not counted in those diagnostics.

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

## Repairs after extraction

The extraction pipeline left three classes of defect that the app shipped with on 2026-12-12. All
three are repaired in `assets/data` now, by hand, each one checked against the sense of the article
it sits in rather than against a dictionary:

- **18 places** the guard had listed: the sixteen where the PDF ran two words together
  (`نطاقأحكام`, `ستةممثلين`, `بإحدىهاتين`, `المبرمةلمدة`, `رهنإشارة`, `عشرشهرا`, `الخامسةعشرة`,
  `المنصوصعليها`, `المشارإليهم`, `ساعاتشغل`, `أداءزيادة`, `الثامنةعشرة`, `التمتعبها`,
  `وقوعحوادث`, `بكيفيةصحيحة`, `الوطنيللضمان`), labour 247's `ف ي` for `في`, and criminal 607's
  `المالحين` for `الملاحين`;
- **70 more split words** the rule found once it stopped requiring a one-letter fragment: `تحد يد`,
  `الع قد`, `ساع ات`, `الانتخا بات`, `ات فاقية`, `بش أنها`, `معلوم ات` and the rest. The PDF split
  words after one, two and three letters, and the first round only looked at one;
- **six wrong-form words** where the wrong form is itself a real word, so no frequency rule can see
  them: `الإسالم` for `الإسلام` in family 65 and 400, and `الوالدة` for `الولادة` in family 65, 147,
  397 and criminal 468. The eight occurrences of `الوالدة` in مدونة الشغل were left alone, because
  there the word means the mother and is correct.

`test/text_integrity_test.dart` reports zero defects and zero split words on the shipped assets.
Nothing was rewritten anywhere the sense did not settle it, and no article lost or gained a clause.

A fourth shape was swept for and closed: **`لا` fused into the word after it**, which the PDF wrote
as `ال` plus the verb (`اليطابق` for `لا يطابق`). The corpus has exactly two, both in مدونة الشغل
(142 and 375), and both are repaired. The sweep looked for every rare token that starts with `ال`
whose remainder is a verb the corpus also uses after `لا`, and for every rare token starting with
`لا` or with a bare `ل` fused to a verb. The four other candidates it turned up were real nouns
(`التطابق`, `التوارث`, `التمكن`, `الأسماء`) and the four `ل` forms were the purpose particle before
a verb (`ليعرض`, `ليثبت`), so all eight were left alone.

The text itself is still the ministry's. Where a word was repaired, the repair restores the word the
sentence needs and nothing else: no wording, punctuation or structure was changed.

### The three defects found on a device

A first install surfaced three, all fixed:

1. **Criminal article 18 had lost its list.** The ministry PDF prints `العقوبات الضبطية الأصلية
   هي:` followed by `- 1 الاعتقال لمدة تقل عن شهر؛` and `- 2 الغرامة من 30 درهم إلى 1200 درهم.`, and
   the page break between the heading and the list sent both items into the footnote pass, where
   they landed on article 26's note. Both are back on article 18, in the same form articles 16 and
   17 use, and 26's note no longer carries them. Article 18 was the only article in the four texts
   whose text ended on a colon.
2. **Numbered clauses lost their separator.** The source prints `– 1 الحبس`, the list parser split
   on the dash and re-rendered the number without it. The renderer now keeps it, after the number
   and in one form for both dash characters the source uses (`1 - الحبس`). The stored text is
   untouched. A paragraph break the source prints can also be carried in the text as a newline, and
   article 17's closing rule now renders outside the list for that reason.
3. **The header sat too tight to the status bar**, and four screens (home, chapter, saved,
   بيانات النشر) drew under the system bar with no inset at all. All five now sit inside a
   `SafeArea`, and the header row has 10 more points of top padding.

Articles 19 to 23 are genuinely repealed: the consolidated text prints `الفصول 19 – 23` and
`نسخت.`, and its footnote names the instrument, so the app now shows that line instead of an
internal explanation: repealed by article 756 of law 22.01 (the Code of Criminal Procedure), with
the provisions moved to articles 601 to 607 of the same law.

## Design

Stage 2 follows the approved artboards: an emerald page, ivory lists and gold rules, with the
article set on a framed cream sheet. The palette is the one Hamza wrote out himself; where an
artboard used a second value for the same role, his list wins.

| Token | Value |
| --- | --- |
| emerald page, search header, action bar | `#0A1F19` |
| card on emerald | `#132E26` |
| gold | `#C9A45C` |
| light gold | `#E3C582` |
| ivory list | `#F7F3EA` |
| text on ivory | `#14241E` |
| gold text on ivory | `#7A5A17` |

Values the list has no word for are taken from the artboards: hairlines, secondary text, the search
highlight `#EBD49A`, the three reading surfaces and the four book-spine tiles. They are marked as
such in `lib/theme.dart`. Card radius 24, article frame radius 4, every touch target at least 44
points.

Six screens: the library home (header, search pill, a continue-reading card, the four texts as an
ivory list, and a row to بيانات النشر), a chapter, the article reader, search, saved articles with
its empty state, and the publication-data screen. `tools/` holds nothing at runtime; the renders are
in `test/goldens/`.

### The opening screen

The app opens on one screen before the library: the khatam lattice on the emerald ground, the mark,
المكتبة القانونية, a short gold rule, القانون المغربي في مكان واحد, and ابدأ التصفح anchored at the
foot inside the safe area. It is laid out as widgets, not drawn as a picture, so it reflows from a
320 point phone to a 430 point one, and it always draws in the dark palette whatever appearance the
reader saved.

- The mark is `assets/logo.svg`: path data traced from the designed artwork, not a bitmap, so the
  mark stays sharp at any density. `lib/ornament_field.dart` holds the lattice as line segments, one
  90 point period, painted in ivory at 9%.
- The button appears on the first launch only. Tapping it writes `welcome=1` through the same store
  as every other setting, so after that the shell is the first frame and the welcome is never built:
  a second launch costs no frame. A reinstall or cleared app data clears the flag with the store.
- `test/welcome_test.dart` covers the three states (fresh install, the tap, a second launch) and
  holds a 360x800 golden.

The reader's sheet (the أ button) sets type size in five steps and the reading appearance in three
(فاتح، ورقي، داكن). The appearance covers the article surface only: home and search keep their
emerald chrome, which is the reading Hamza's own list supports and the one this build ships.

Deliberate departures from the artboards, each one a correction rather than a slip:

- the article's body is flush right, not centred and not justified. Centring a paragraph of law
  makes the eye hunt for the start of every line, and justification stretches the gaps between
  Arabic words;
- the body fades at its bottom edge, in the sheet's own colour, and only while there is text below
  it. The artboards let the frame cut a line in half, which on a legal text reads as a broken
  article. The last line of an article is never dimmed: the fade clears at the end. The top edge is
  left alone, because a fade there ghosted the article number, which is the first thing anyone
  reads on the page;
- the reader's bottom bar puts التالي on the left and السابق on the right. The artboard draws the
  reverse; in a right-to-left interface the eye enters at the right, so the artboard reads
  backwards;
- the home rows carry the base article count of each text (180 فصلاً، 400 مادة، 589 مادة,
  612 فصلاً وفروعها), not the stored entry count. The criminal code ships 722 entries because 110 of
  them are sub-articles of a numbered article; the base count is the number a reader recognises.

The launcher icon is the designed set: scales over an open book, gold `#DAA932` on navy
`#0C1B38`. It ships as legacy mipmaps at five densities, adaptive layers at five densities with a
monochrome silhouette, and adaptive wrappers in `mipmap-anydpi-v26` and `-v33`. The monochrome layer
appears only in the v33 wrapper, because it is an API 33 element and a device on API 26 to 32 would
otherwise be handed a tag its framework does not know. `test/android_resources_test.dart` reads the
manifest and decodes the PNGs: it asserts the label on the device, the pixel size of each density,
that the corner of each icon is the navy ground rather than the Flutter default, and that the ink of
the adaptive foreground stays inside the 66dp safe circle.

## Provenance

Each text says which edition it is. The facts are copied from the cover page of the official file
the text was extracted from, in that cover's own words, and they live in each data file's
`document.provenance` block:

| Text | Instrument | Dahir | Edition we ship |
| --- | --- | --- | --- |
| الدستور | الدستور | ظهير شريف رقم 1.11.91 صادر في 27 من شعبان 1432 (29 يوليو 2011) بتنفيذ نص الدستور | الجريدة الرسمية عدد 5964 مكرر بتاريخ 30 يوليو 2011 |
| مجموعة القانون الجنائي | مجموعة القانون الجنائي | ظهير شريف رقم 1.59.413 صادر في 28 جمادى الثانية 1382 (26 نونبر 1962) بالمصادقة على مجموعة القانون الجنائي | صيغة محينة بتاريخ 22 غشت 2024 |
| مدونة الشغل | القانون رقم 65.99 المتعلق بمدونة الشغل | ظهير شريف رقم 1.03.194 بتاريخ 14 من رجب 1424 (11 سبتمبر 2003) | صيغة محينة بتاريخ 16 يوليو 2026 |
| مدونة الأسرة | القانون رقم 70.03 بمثابة مدونة الأسرة | ظهير شريف رقم 1.04.22 صادر في 12 من ذي الحجة 1424 (3 فبراير 2004) بتنفيذ القانون رقم 70.03 بمثابة مدونة الأسرة | صيغة محينة بتاريخ 29 يوليو 2021 |

The constitution's cover states no consolidation date, because the file is the Bulletin Officiel
publication itself, so that field is absent for it rather than invented. Each block also carries the
official URL and, where the shipped copy is not the file the official source serves today, one line
saying so: the constitution came from an archived copy of the ministry file, and مدونة الشغل from a
ministry file published outside the ministry's portal.

In the app: a discreet edition line under each text's own header, a home card line that carries the
edition year and no article count, and one screen, بيانات النشر,
listing all four with the full detail and the link, reached from a row under the four texts on the
home screen. No article count appears in either place: the numbering includes inserted articles, so a
total there would invite an argument the line cannot settle. `test/provenance_test.dart` fails if a
block is missing, empty, or has no date or bulletin issue, and checks that the screen renders each
dahir and link.

## التصدير

The constitution's extract carries the preamble in a top-level `preamble` object,
`{"title": "...", "paragraphs": [...]}`, one string per paragraph. The app shows it as the first
entry of the constitution's own table of contents, above الباب الأول, and opens it on the article
page: the gold frame, the heading where an article number sits, the gold rule, then the paragraphs
right-aligned at the current type step and in the current reading appearance, with the same bottom
fade.

The heading is the `title` the extract carries, so the file decides the word rather than the app.
That word is تصدير, as the ministry PDF prints it on page 2 of the Bulletin Officiel file (عدد 5964
مكرر), not a tidied form; the app falls back to it only when a file carries no title. If the extract
also repeats the heading as its own paragraph the page drops that line rather than printing it
twice. A plain list of paragraphs is still read, so an older extract loads unchanged.

It is not an article: no number, no `19 من 180` counter, and no place in the prev/next chain. The
foot carries one button, ابدأ بالفصل 1, which opens the first article. Reading the preamble does not
move تابع القراءة, which stays on the last numbered article, and search stays article-only.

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

Known defects are listed in the file with where they sit; that list is empty as of this commit,
after the repairs above. Every count is printed on every run, so a regression shows up as a number
even when nothing new fails. `test/known_words.txt` is the
extraction pipeline's reviewed list of tokens its dictionary cannot confirm, and the guard treats it
as known rather than failing on it. The two lists disagree in kind: the pipeline's test needs a
dictionary this repo does not carry, so what is folded in here is its list, not its code.

Screens are rendered from the real widget tree at phone size (390×844 @2x) with

```bash
flutter test test/golden_test.dart test/text_integrity_test.dart --update-goldens
```

which writes `test/goldens/*.png`: every screen at 390 wide, the three reading appearances, and two
renders at 320 wide with the type at its largest step and the system text scale at 1.45, which is
where the layout has the least room. Those renders also assert that the article heading keeps the
term and the number on one centre line, and that a repaired word is on screen rather than only in
the JSON. They are renders of the widget tree, not screenshots from a device, and they are compared
on a developer machine rather than in CI.

`.github/workflows/android.yml` runs the analyzer and the tests, builds a debug APK and a release APK
per ABI, and uploads both. The release APK is signed with the debug key on purpose: it is for
sideloading, not for the Play Store.

**What was verified, and what was not.** The analyzer is clean, the unit, widget and render tests
pass, and the APKs are built by CI from a clean checkout. No APK has been installed or launched by
the people who wrote this: the machine it was built on has no KVM and one core, so no emulator could
run. The images in `test/goldens/` are renders of the real widget tree, which is evidence for
layout, type and colour, not for the app running on Android.

## Building

`docs/building.md` carries what the APK build needs: the toolchain versions, the
command, where the APK lands, and the memory the build takes. It is written for
whoever builds next, so the discovery does not have to be repeated.
