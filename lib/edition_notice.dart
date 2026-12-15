import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// A text whose shipped copy is not the current consolidation says so, where a
/// reader meets it: above the article, and on the contents of that text.
///
/// The two dates are the only two facts: the consolidation this app carries, and
/// the date of the newest consolidated text. No advice, no wording about what a
/// reader should do, and no date that is not in one of those two places. The
/// notice is a constant rather than a field in the data files so that the text
/// work can never silently drop it, and it names the text it belongs to.
const String kObligationsEditionNotice =
    'النسخة المعروضة من 22 غشت 2024. النص المحيَّن الأحدث بتاريخ 16 يوليوز 2026.';

/// The notice for a text, or null when its copy is the current one.
String? editionNoticeFor(String docId) {
  return docId == 'obligations' ? kObligationsEditionNotice : null;
}

/// The band itself. The colours come from the screen that shows it, because the
/// article page is drawn in the reading palette and the contents in the chrome's.
class EditionNotice extends StatelessWidget {
  const EditionNotice({
    super.key,
    required this.text,
    required this.ink,
    required this.background,
    required this.border,
  });

  final String text;
  final Color ink;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: ui(UiStep.meta, color: ink, height: 1.6),
      ),
    );
  }
}
