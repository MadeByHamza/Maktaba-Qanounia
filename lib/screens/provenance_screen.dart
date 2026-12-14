import 'package:material_ui/material_ui.dart';

import '../arabic.dart';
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
            const SizedBox(height: 18),
            for (final LibraryDocument doc in documents) ...<Widget>[
              _ProvenanceCard(doc: doc),
              const SizedBox(height: 12),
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
    return Container(
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(Tokens.cardRadius),
        border: Border.all(color: Tokens.gold),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(doc.title, textAlign: TextAlign.start, style: amiri(22, color: Tokens.ivory, height: 1.4)),
          const SizedBox(height: 12),
          if (p.law.isNotEmpty) _Row(label: 'النص', value: p.law),
          if (p.dahir.isNotEmpty) _Row(label: 'الظهير', value: p.dahir),
          if (p.consolidation.isNotEmpty) _Row(label: 'النسخة', value: p.consolidation),
          if (p.bulletin.isNotEmpty) _Row(label: 'النشر', value: p.bulletin),
          if (doc.inForceFrom.isNotEmpty)
            _Row(
              label: 'البدء بالتنفيذ',
              value: arabicDate(doc.inForceFrom),
              note: doc.inForceBasis,
              noteAfter: doc.inForceNote,
            ),
          if (p.sourceName.isNotEmpty) _Row(label: 'المصدر', value: p.sourceName),
          if (p.sourceUrl.isNotEmpty) _Row(label: 'الرابط', value: p.sourceUrl, link: true),
          if (p.sourceCopy.isNotEmpty) _Row(label: 'ملاحظة', value: p.sourceCopy),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.link = false,
    this.note = '',
    this.noteAfter = '',
  });

  final String label;
  final String value;
  final bool link;

  /// Small type under the value: what the value rests on.
  final String note;

  /// Small type under [note]: what else the same source states.
  final String noteAfter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, textAlign: TextAlign.start, style: ui(11.5, color: Tokens.idleOnDark)),
          const SizedBox(height: 3),
          Text(
            value,
            textAlign: TextAlign.start,
            textDirection: TextDirection.rtl,
            style: link
                ? ui(12, color: Tokens.goldLight, height: 1.6)
                : amiri(15, color: Tokens.ivory, height: 1.7),
          ),
          if (note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(note, textAlign: TextAlign.start, style: ui(11.5, color: Tokens.idleOnDark)),
          ],
          if (noteAfter.isNotEmpty) ...<Widget>[
            const SizedBox(height: 2),
            Text(noteAfter, textAlign: TextAlign.start, style: ui(11.5, color: Tokens.idleOnDark)),
          ],
        ],
      ),
    );
  }
}
