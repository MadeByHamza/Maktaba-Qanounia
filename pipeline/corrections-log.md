# Corrections log

Every change made to the stored text after extraction, with what the page
prints, what the text now says, the class of the change, and who approved it.
A row here is a correction to the text; none of them changes the legislation.

## 2026-12-13, approved by the owner at 17:24

Two classes, and the class decides how a row is described:

- **خطأ استخراج** (extraction error): the page prints one thing and the
  extraction produced another. The text is put back to the page.
- **تصحيح لغوي في النص** (grammatical text correction): the page prints a
  form that is wrong Arabic, and the text carries the intended word. It rests
  on the owner's ruling on criminal 218-4, where the page prints «فعال» and
  the text says «فعلا»; that reading governs.

| Text | Article | Page | Before | After | Class |
| --- | --- | --- | --- | --- | --- |
| labour | 183 | 58 | تشغيل أح داث | تشغيل أحداث | خطأ استخراج |
| labour | 183 | 58 | للمادة، 180 | للمادة 180 | خطأ استخراج |
| labour | 359 | 101 | أنجزه فعال. | أنجزه فعلا. | تصحيح لغوي في النص |
| labour | 361 | 102 | أداه فعال. | أداه فعلا. | تصحيح لغوي في النص |
| labour | 533 | 146 | مطبقة فعال، | مطبقة فعلا، | تصحيح لغوي في النص |

The same ruling keeps the earlier corrections in criminal 308-5 and 608
(«للآداب»), family 171 («للأم», «للأب», «أم الأم»), labour 156, 157 and 161
(«للأم»), family 239 («للأم») and criminal 218-1 («خلافا لأحكام القانون»).

## How a row is checked

The page is the evidence, not the text layer: the ministry's PDFs set lam-alef
as one ligature whose character map returns it backwards, so a word can read
correctly in print and wrongly in the text layer. Every row above was settled
by rendering the page at 600 dpi and reading the glyphs.

The reader marks a word the page prints broken only where the data carries a
`print_forms` entry, and it says for each whether the Official Bulletin has
confirmed the correction. Nothing here is presented as the official text: the
app says it is a reading copy and the Bulletin is the reference.
