# Design reference, Stage 2 artboards

Extracted from the design export `Legal library app redesign-project` on 2026-12-13. Four artboards,
each 390 × 844: `Main.dc.html` (Home), `Article.dc.html`, `Search.dc.html`, `Reading.dc.html`
("Dark mode and text size").

**How to read this file.** The export has no stylesheet, no `:root` and no CSS variables. Every
value below is an inline `style` attribute on a `div` or `a`, so this is an extraction, not a
declaration the design makes once. Nothing in the export deduplicates them, and where the same
element carries two different numbers in two artboards both are listed and the difference is called
out under **Open questions**. Do not treat this file as a token set the designer approved; treat it
as the numbers as drawn.

Stage 2 has not started. Everything under **Open questions** is the user's call, held for him, not
a decision for whoever builds from this file.

## Colours

### Dark grounds

| Hex | Used for |
| --- | --- |
| `#0A1F19` | Home page, search header block, article action bar; also the text colour on gold |
| `#06140F` | Reading (dark) page; the داكن appearance swatch |
| `#10271F` | Reading sheet |
| `#12352A` | Continue-reading card on home |
| `#132E26` | Home search pill and search input fill |

### Dark hairlines and muted fills

| Hex | Used for |
| --- | --- |
| `#2A4034` | Home bottom-nav top border |
| `#3B4F3F` | Home search pill border |
| `#3B4F43` | Reading slider track |
| `#4A5D4C` | Search chip borders, reading-sheet control borders |

### Cream grounds

| Hex | Used for |
| --- | --- |
| `#F7F3EA` | Article page, search page; also the book-list card on the dark home |
| `#FCFAF4` | Article inner sheet, search result cards, فاتح swatch |
| `#EBDDBB` | ورقي swatch |
| `#EBD49A` | Search highlight behind the matched words |

### Gold

Four distinct golds, with no stated rule for choosing between them.

| Hex | Used for |
| --- | --- |
| `#C9A45C` | Borders, article frame, ornament rule, slider fill, selected chip and button fill, تم button |
| `#E3C582` | Gold text on dark: المملكة المغربية, section headings, active nav item, reading-sheet article number |
| `#7A5A17` | Text and chevrons on cream: prev/next, result numbers, link colour |
| `#9A7B33` | Ornament stroke on cream |
| `#F2DCA6` | Link hover on dark; the letter on a book spine |

### Text

| Hex | Used for |
| --- | --- |
| `#F4EEDF` | Primary on dark |
| `#D9E2DC` | Continue-card excerpt |
| `#B9C7BF` | Home search placeholder, reading-sheet labels |
| `#A7B6AE` | Idle nav item |
| `#14241E` | Primary on cream |
| `#5B665F` | Secondary on cream |
| `#2B2416` | Text on the ورقي swatch |
| `#5A410E` | Link hover on cream |

### Borders on cream

| Hex | Used for |
| --- | --- |
| `#D8CCAE` | Article round buttons |
| `#DDCB9C` | Article inner sheet |
| `#DDD0B0` | Search result card |
| `#E2DAC6` | Book-row divider |

### Book spines

`#0F4A38` constitution · `#6E2B2B` family · `#1F3D5C` labour · `#2C2A27` criminal. The same
`#0F4A38` is the article number colour on cream.

## Type

Two families, pulled from Google Fonts by the export: **IBM Plex Sans Arabic** at 400, 500 and 600,
and **Amiri** at 400 and 700. Amiri is the article face, the book-spine letters, the article number,
the section headings and the app title; Plex is the interface. Plex 700 never appears.

| px | Used for | Family |
| --- | --- | --- |
| 12 | Labels, counts, nav, meta | Plex |
| 13 | Action buttons, chips, sheet labels, result group label | Plex |
| 14 | Search placeholder, prev/next, article header title, appearance buttons | Plex |
| 16 | Search input, book name | Plex |
| 17 | Continue-card excerpt | Amiri |
| 19 | Search snippet | Amiri |
| 20 | Result number; the أ settings glyph | Amiri |
| 21 | Section heading | Amiri |
| 22 | Book-spine letter, sheet title | Amiri |
| 24 | Continue-card title | Amiri 700 |
| 25 | Article body (Article artboard) | Amiri |
| 26 | Reading body (Reading artboard) | Amiri |
| 32 | App title | Amiri |
| 38 | Article number | Amiri |

Weights in use: 600 for the article header title, book name, prev/next, active nav item and تم; 500
for chips and action buttons; 700 for the Amiri continue title and result numbers.

Line heights: 1.4 app title, 1.8 continue excerpt, 1.9 search snippet, 2.2 article and reading body.

## Radii

| Value | Used for |
| --- | --- |
| 2 | Slider track |
| 4 | Article outer frame |
| 6 | Book spine |
| 18 | Search result card |
| 22 | Article round buttons, book-list card, search chips |
| 23 | Action-bar buttons |
| 24 | Home cards, appearance swatches, slider ± buttons |
| 25 | تم button |
| 26 | Search pill and input |
| 28 | Search header block, article action bar |
| 30 30 0 0 | Reading sheet |

## Spacing and geometry

- **Home.** Page padding `28 22 0`, column gap 16. Header row `space-between`. Search pill 52 high,
  radius 26, padding `0 20`, gap 10. Continue card padding `20 22`, gap 6. Section heading margin
  `4 0 0`. Book list padding `4 18`, rows 68 high, gap 14, divider 1px, spine 40 × 48, chevron 18.
  Bottom nav 72 high, three equal columns, gap 4, 22px icons, 1px top border.
- **Article.** Page padding `24 22 22`, gap 18. Header 44 high. Frame border 1px, radius 4, padding
  6. Inner sheet padding `32 26`, gap 22. Action bar four-column grid, gap 4, padding 6, buttons 46.
  Footer row 44 high, with the 12px meta between the two buttons.
- **Search.** Header block padding `24 22 20`, gap 14, bottom corners 28. Back link 44 × 52. Input
  52 high. Chip row gap 8, wrapping. Chips 44 high, padding `0 14`. Results block padding `18 22`,
  gap 12. Result card padding `16 18`, gap 4.
- **Reading.** Page padding `40 30`, gap 18. Sheet padding 24, gap 18. Slider row gap 12.
  Appearance grid three columns, gap 10, buttons 48 high. تم 50 high.

## The two round header buttons

44 × 44, radius 22, 1px border `#D8CCAE`, no fill, 20px chevron in `#14241E`. The second one carries
the letter **أ** in Amiri at 20 instead of an icon. Article screen only: home has no round buttons,
the search back arrow is a bare 44 × 52 with no border, and the reading sheet has none.

## Article number treatment

Ornament, then number, then a rule, all centred with a 22px gap:

1. a 34 × 34 SVG diamond, drawn as two concentric 26 × 26 squares (one rotated 45°), in a 48
   viewBox, stroke `#9A7B33` at 1.6;
2. `الفصل 3` in Amiri 38, `#0F4A38`;
3. a 64 × 1 line in `#C9A45C`.

## Bottom action bar

Four-column grid, gap 4, background `#0A1F19`, radius 28, padding 6. Each button 46 high, radius 23,
13px at weight 500. Selected: fill `#C9A45C`, text `#0A1F19`. Idle: transparent, text `#F4EEDF`.
Labels حفظ، نسخ، مشاركة، ملاحظة, each toggled on tap by the artboard's script.

## Search chips and highlight

Chips 44 high, radius 22, padding `0 14`, 1px border `#4A5D4C`, 13px at 500. Selected fills
`#C9A45C` with `#0A1F19` text; idle is transparent with `#F4EEDF` text. Labels الكل، الدستور،
الأسرة، الشغل، الجنائي.

Input 52 high, radius 26, 1px border `#C9A45C`, fill `#132E26`, 16px `#F4EEDF`, padding `0 20`.
The highlight is a `mark` element: background `#EBD49A`, text `#14241E`.

## Reading sheet

Page in dark: `#06140F`, padding `40 30`, number in Amiri 38 `#E3C582`, the same 64 × 1 gold rule,
body in Amiri 26 at line-height 2.2, centred.

Sheet: `#10271F`, 1px top border `#C9A45C`, radius `30 30 0 0`, padding 24, gap 18, title
إعدادات القراءة in Amiri 22.

- **Size row.** أ− button 56 × 48, radius 24, border `#4A5D4C`, 14px. A 4px track, radius 2,
  `#3B4F43`, filled to 60% in `#C9A45C`. أ+ at 22px.
- **Appearances.** Three 48-high buttons, radius 24, 1px `#4A5D4C` borders: فاتح `#FCFAF4` on
  `#14241E`; ورقي `#EBDDBB` on `#2B2416`; داكن `#06140F` on `#F4EEDF` with a 2px `#C9A45C` border
  and weight 600 for the selected one.
- **تم.** 50 high, radius 25, `#C9A45C` fill, `#0A1F19` text, weight 600.

## Checked against the export

- The app name in the design is **المكتبة القانونية**, the home `h1` in Amiri 32; the nav item under
  it reads المكتبة. That matches the label the app already carries on the device.
- Home is dark (`#0A1F19`) and the article is cream (`#F7F3EA`).

## Open questions

Each of these is the user's call. None of them has been resolved in the code.

### Values that appear twice with two numbers

1. The same article body is **25px** in `Article.dc.html` and **26px** in `Reading.dc.html`. Both are
   single snapshots, so the size slider's range, steps, minimum and maximum are undefined: 25 and 26
   are two points with no scale between them.
2. Two page darks (`#0A1F19`, `#06140F`) and two creams (`#F7F3EA`, `#FCFAF4`), and `#F7F3EA` is
   both a page on the cream screens and a card on the dark home.
3. Four golds with no rule for choosing between them, plus `#F2DCA6` for hover.
4. Three dark hairlines: `#2A4034`, `#3B4F3F`, `#4A5D4C`.
5. Three different ornament constructions, so "the gold ornament" is not one asset: the article's
   diamond (34px, stroke 1.6, `#9A7B33`), the home header's version (46px, stroke 1.2, `#C9A45C`,
   with a circle added), and the continue card's watermark (150px, stroke 0.5, opacity 0.35, four
   squares, offset −40 −30).

### States no artboard shows

- No status bar and no safe area anywhere: all four artboards are 390 × 844 with content starting at
  24 to 40px. The safe-area treatment the app now has is not modelled. **Required on every screen
  regardless** (see below).
- No chapter or table-of-contents screen, although the app has one and the home book rows link
  straight to an article.
- No saved-articles screen, though المحفوظات is the third nav item.
- No empty state for saved, no empty or no-result state for search, no unfocused search field, no
  keyboard.
- No pressed, hover or disabled state, no ripple.
- No scrolling: the article shown is one sentence, so a centred 25px body at line-height 2.2 is
  untested against a long article.
- No bookmark affordance on the article header, which has رجوع and إعدادات only, though the app saves
  articles today.
- The reading sheet has no scrim, no dismissal other than تم, and nothing behind it.
- No long-title truncation, and no rule for mixed Arabic and law numbers.

### Would have to be invented to build it

- The slider's steps and limits, and the typography of the three appearances beyond the dark one.
- Which screens the appearance setting covers. The export shows the reading view in dark and home and
  search only in their own modes, so it does not answer it.
- How a long article lays out.
- The behaviour of نسخ، مشاركة، ملاحظة: clipboard, share sheet and a notes feature the app does not
  have.
- Amiri itself: the export pulls it from Google Fonts, and the app is offline. **Bundled in the app
  now** (`assets/fonts/Amiri-Regular.ttf`, `Amiri-Bold.ttf`, family `Amiri`, SIL Open Font License);
  nothing renders in it yet, because switching the article face to it is a design decision.

### Conflicts with what ships today

Held for the user; do not resolve any of these in code before he decides.

1. Counts are back on the home cards (`180 فصلاً`, `400 مادة`, `589 مادة`, `612 فصلاً وفروعها`) and
   in the article footer (`3 من 180`), after he had the home card count removed. `612` also disagrees
   with the **722** the app ships (612 base plus 110 sub-articles), and `فصلاً وفروعها` is a wording
   the app has never used.
2. Book order and names differ: the design lists الدستور، مدونة الأسرة، مدونة الشغل، القانون الجنائي;
   the app ships الدستور، مجموعة القانون الجنائي، مدونة الشغل، مدونة الأسرة.
3. بيانات النشر has no place in the new design, though it was approved and shipped hours before the
   export arrived.
4. The article body is centred in the design and flush right today.
5. The design uses Amiri where the app uses Noto Naskh.
6. The slider has no defined range.
7. The back button moves from the left of the header to the right.

## What is already settled without the user

- **Amiri is bundled** in the app, because the app is offline and the font is under the OFL.
- **The safe area is required on every screen**, whatever the artboards show: every screen sits inside
  a `SafeArea` and the header row clears the status bar. `test/article_fixes_test.dart` and
  `test/screens_test.dart` guard it.
