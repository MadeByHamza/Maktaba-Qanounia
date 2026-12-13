import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../theme.dart';
import '../ui.dart';

/// Every text's edition in one place: the law, the dahir that enacted it, the
/// consolidation date of the version this app carries, and the official source.
///
/// The facts are the cover page's own words, copied into the data files. A
/// field a cover does not state is absent here rather than filled from
/// somewhere else, and no article count appears: the numbering includes
/// inserted articles, so a total in a provenance line invites an argument the
/// line does not need.
class ProvenanceScreen extends StatelessWidget {
  const ProvenanceScreen({super.key, required this.documents});

  final List<LibraryDocument> documents;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 40),
          children: <Widget>[
            PageBar(
              title: 'بيانات النشر',
              start: CircleButton(
                icon: Icons.chevron_left,
                tooltip: 'رجوع',
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
            const SizedBox(height: 18),
            for (final LibraryDocument doc in documents) ...<Widget>[
              _ProvenanceCard(doc: doc),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 6),
            Text(
              'البيانات أعلاه منقولة من الصفحة الأولى لكل ملف رسمي. '
              'وإذا لم تذكر الصفحة حقلًا، لم يُذكر هنا.',
              style: tMeta.copyWith(height: 1.7),
              textAlign: TextAlign.start,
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
    return CardBox(
      padding: const EdgeInsets.all(9),
      child: TintBox(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              doc.title,
              style: tDocTitle.copyWith(fontSize: 21),
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 12),
            if (p.law.isNotEmpty) _Row(label: 'النص', value: p.law),
            if (p.dahir.isNotEmpty) _Row(label: 'الظهير', value: p.dahir),
            if (p.consolidation.isNotEmpty)
              _Row(label: 'النسخة', value: p.consolidation),
            if (p.bulletin.isNotEmpty) _Row(label: 'النشر', value: p.bulletin),
            if (p.sourceName.isNotEmpty)
              _Row(label: 'المصدر', value: p.sourceName),
            if (p.sourceUrl.isNotEmpty)
              _Row(label: 'الرابط', value: p.sourceUrl, link: true),
            if (p.sourceCopy.isNotEmpty)
              _Row(label: 'ملاحظة', value: p.sourceCopy),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.link = false});

  final String label;
  final String value;
  final bool link;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: tMeta.copyWith(color: Tokens.ink3, fontSize: 12)),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.start,
            textDirection: TextDirection.rtl,
            style: link
                ? tMeta.copyWith(
                    color: Tokens.accent,
                    fontSize: 12.5,
                    height: 1.6,
                  )
                : tMeta.copyWith(
                    color: Tokens.ink,
                    fontSize: 13.5,
                    height: 1.7,
                  ),
          ),
        ],
      ),
    );
  }
}
