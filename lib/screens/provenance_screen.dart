import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../ui.dart';
import 'reading_sheet.dart';

/// Every text's edition in one place: the law, the dahir that enacted it, the
/// consolidation date of the version this app carries, and the official source.
///
/// The facts are the cover page's own words, copied into the data files. A
/// field a cover does not state is absent here rather than filled from
/// somewhere else, and no article count appears: the numbering includes
/// inserted articles, so a total in a provenance line invites an argument the
/// line does not need.
///
/// A reader opens this to answer one question, which edition am I holding, so
/// the date leads each card in the largest type on the screen, the instrument
/// that enacted the text follows it, and the source sits at the bottom in small
/// type. The words are the cover's, unchanged; only their order and their size
/// are the screen's.
class ProvenanceScreen extends StatelessWidget {
  const ProvenanceScreen({super.key, required this.documents});

  final List<LibraryDocument> documents;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
          children: <Widget>[
            PageBar(
              title: 'بيانات النشر',
              start: RoundButton(
                icon: Icons.chevron_right,
                tooltip: 'رجوع',
                color: Tokens.hairOnDark,
                foreground: Tokens.ivory,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'تاريخ النسخة في أول كل نص، ثم الظهير الذي أصدره.',
              textAlign: TextAlign.start,
              style: ui(12, color: Tokens.idleOnDark, height: 1.6),
            ),
            const SizedBox(height: 16),
            for (final LibraryDocument doc in documents) ...<Widget>[
              _ProvenanceCard(doc: doc),
              const SizedBox(height: 14),
            ],
            const SizedBox(height: 4),
            Text(
              kNotOfficialNote,
              textAlign: TextAlign.start,
              style: ui(12, color: Tokens.goldLight, height: 1.7),
            ),
            const SizedBox(height: 10),
            Text(
              'البيانات أعلاه منقولة من الصفحة الأولى لكل ملف رسمي. وإذا لم تذكر الصفحة حقلًا، لم يُذكر هنا.',
              textAlign: TextAlign.start,
              style: ui(12, color: Tokens.idleOnDark, height: 1.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProvenanceCard extends StatelessWidget {
  const _ProvenanceCard({required this.doc});

  final LibraryDocument doc;

  @override
  Widget build(BuildContext context) {
    final Provenance p = doc.provenance;
    // The date the card leads with: the consolidation when the cover states
    // one, otherwise the Bulletin issue. Never both at the same size, or the
    // card has two first lines again.
    final String leadLabel = p.consolidation.isNotEmpty ? 'النسخة' : 'النشر';
    final String leadValue = p.consolidation.isNotEmpty ? p.consolidation : p.bulletin;
    final bool secondIsBulletin = p.consolidation.isNotEmpty && p.bulletin.isNotEmpty;
    final bool lawAdds = p.law.isNotEmpty && p.law.trim() != doc.title.trim();

    return Container(
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(Tokens.cardRadius),
        border: Border.all(color: Tokens.gold),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(doc.title,
              textAlign: TextAlign.start,
              style: amiri(21, color: Tokens.ivory, height: 1.35)),
          if (lawAdds) ...<Widget>[
            const SizedBox(height: 3),
            Text(p.law,
                textAlign: TextAlign.start,
                style: ui(12.5, color: Tokens.idleOnDark, height: 1.6)),
          ],
          const SizedBox(height: 14),

          // The answer, in the largest type on the screen.
          if (leadValue.isNotEmpty)
            _Fact(label: leadLabel, value: leadValue, size: 20),
          if (secondIsBulletin) ...<Widget>[
            const SizedBox(height: 12),
            _Fact(label: 'النشر', value: p.bulletin, size: 15.5),
          ],

          // The instrument that enacted it.
          if (p.dahir.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            _Hairline(),
            const SizedBox(height: 12),
            _Fact(label: 'الظهير', value: p.dahir, size: 15.5, weight: FontWeight.w400),
          ],

          // The source, small: what a reader needs only to check the text
          // against the official file, never to find the edition.
          if (p.sourceName.isNotEmpty || p.sourceUrl.isNotEmpty || p.sourceCopy.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            _Hairline(),
            const SizedBox(height: 10),
            if (p.sourceName.isNotEmpty)
              Text(p.sourceName,
                  textAlign: TextAlign.start,
                  style: ui(11.5, color: Tokens.idleOnDark, height: 1.6)),
            if (p.sourceUrl.isNotEmpty) ...<Widget>[
              const SizedBox(height: 2),
              Tooltip(
                message: p.sourceUrl,
                triggerMode: TooltipTriggerMode.longPress,
                child: Text(
                  shortUrl(p.sourceUrl),
                  textAlign: TextAlign.start,
                  textDirection: TextDirection.ltr,
                  style: ui(11.5, color: Tokens.goldLight, height: 1.6),
                ),
              ),
            ],
            if (p.sourceCopy.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(p.sourceCopy,
                  textAlign: TextAlign.start,
                  style: ui(11, color: Tokens.idleOnDark, height: 1.6)),
            ],
          ],
        ],
      ),
    );
  }
}

/// The host and the end of the file name, which is what tells one file from
/// another. The full address stays in the tooltip and in the data: shortening
/// is a matter of what the eye is asked to read, not of what the app knows.
String shortUrl(String url) {
  final Uri? uri = Uri.tryParse(url);
  if (uri == null || uri.host.isEmpty) return url;
  final List<String> parts =
      uri.pathSegments.where((String s) => s.trim().isNotEmpty).toList();
  if (parts.isEmpty) return uri.host;
  final String last = parts.last;
  final String tail = last.length <= 34 ? last : '…${last.substring(last.length - 32)}';
  return '${uri.host}/…/$tail';
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    required this.size,
    this.weight = FontWeight.w700,
  });

  final String label;
  final String value;
  final double size;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label,
            textAlign: TextAlign.start,
            style: ui(11, weight: FontWeight.w600, color: Tokens.goldLight, height: 1.2)),
        const SizedBox(height: 4),
        Text(value,
            textAlign: TextAlign.start,
            style: amiri(size, weight: weight, color: Tokens.ivory, height: 1.45)),
      ],
    );
  }
}

class _Hairline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: Tokens.hairOnDarkSoft);
  }
}
