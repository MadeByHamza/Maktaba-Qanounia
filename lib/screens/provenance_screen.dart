import 'package:flutter/services.dart';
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
                icon: Icons.chevron_left,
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
              style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.6),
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
              // The gold that reads on the ground in every appearance: the pale
              // gold it had was 1.54:1 on the light ground, and this is the line
              // that tells a reader which printing is the reference.
              style: ui(UiStep.meta, color: Tokens.onGroundGold, height: 1.7),
            ),
            const SizedBox(height: 10),
            Text(
              'البيانات أعلاه منقولة من الصفحة الأولى لكل ملف رسمي. وإذا لم تذكر الصفحة حقلًا، لم يُذكر هنا.',
              textAlign: TextAlign.start,
              style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.7),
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
                style: ui(UiStep.meta, color: Tokens.idleOnDark, height: 1.6)),
          ],
          const SizedBox(height: 14),

          // The answer, in the largest type on the screen.
          if (leadValue.isNotEmpty)
            _Fact(label: leadLabel, value: leadValue, size: UiStep.page),
          if (secondIsBulletin) ...<Widget>[
            const SizedBox(height: 12),
            _Fact(label: 'النشر', value: p.bulletin, size: UiStep.row),
          ],
          // When the record states the day the law took effect, it sits with the
          // dates, not with the source: it answers the same question the card
          // leads with, and the two dates above it are not an in-force date.
          if (doc.inForceFrom.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _Fact(label: 'البدء بالتنفيذ', value: arabicDate(doc.inForceFrom), size: UiStep.row),
            if (doc.inForceBasis.isNotEmpty) ...<Widget>[
              const SizedBox(height: 3),
              Text(doc.inForceBasis,
                  textAlign: TextAlign.start,
                  style: ui(UiStep.meta, color: Tokens.mutedOnDark, height: 1.6)),
            ],
            if (doc.inForceNote.isNotEmpty) ...<Widget>[
              const SizedBox(height: 3),
              Text(doc.inForceNote,
                  textAlign: TextAlign.start,
                  style: ui(UiStep.meta, color: Tokens.mutedOnDark, height: 1.6)),
            ],
          ],

          if (doc.inForceTo.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            _Fact(label: 'ملغى من', value: arabicDate(doc.inForceTo), size: UiStep.row),
          ],

          // The instrument that enacted it.
          if (p.dahir.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            _Hairline(),
            const SizedBox(height: 12),
            _Fact(label: 'الظهير', value: p.dahir, size: UiStep.row, weight: FontWeight.w400),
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
                  style: ui(UiStep.meta, color: Tokens.mutedOnDark, height: 1.6)),
            if (p.sourceUrl.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text('رابط المصدر',
                  textAlign: TextAlign.start,
                  style: ui(UiStep.meta, weight: FontWeight.w600, color: Tokens.goldOnIvory, height: 1.2)),
              const SizedBox(height: 4),
              // The address as a reader can read it. A ministry URL keeps the
              // Arabic file name percent-encoded, which prints as a wall of
              // %D8%A7 that says nothing; the decoded form is the same address
              // in the form a human can check. Copy still yields the stored URL
              // exactly, which is the one that resolves.
              GestureDetector(
                onTap: () => copySourceUrl(context, p.sourceUrl),
                child: Text(
                  decodedSourceUrl(p.sourceUrl),
                  textAlign: TextAlign.start,
                  textDirection: TextDirection.ltr,
                  style: ui(UiStep.meta, color: Tokens.goldOnIvory, height: 1.6),
                ),
              ),
              const SizedBox(height: 8),
              _CopyLinkButton(url: p.sourceUrl),
            ],
            if (p.sourceCopy.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(p.sourceCopy,
                  textAlign: TextAlign.start,
                  style: ui(UiStep.meta, color: Tokens.mutedOnDark, height: 1.6)),
            ],
          ],
        ],
      ),
    );
  }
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
            style: ui(UiStep.meta, weight: FontWeight.w600, color: Tokens.goldOnIvory, height: 1.2)),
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

/// The address as a reader can read it: percent-decoded, and unchanged when it
/// cannot be decoded cleanly, so a stored address is never mangled on screen.
String decodedSourceUrl(String url) {
  if (!url.contains('%')) return url;
  try {
    return Uri.decodeComponent(url);
  } catch (_) {
    return url;
  }
}

/// Puts the stored address on the clipboard and says so. The same idiom the
/// article screen uses for copying an article.
Future<void> copySourceUrl(BuildContext context, String url) async {
  await Clipboard.setData(ClipboardData(text: url));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('نُسخ رابط المصدر'),
      duration: Duration(seconds: 2),
    ),
  );
}

/// «نسخ الرابط»: the address above it, on the clipboard.
class _CopyLinkButton extends StatelessWidget {
  const _CopyLinkButton({required this.url});

  final String url;

  Future<void> _copy(BuildContext context) => copySourceUrl(context, url);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _copy(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: Tokens.minTouch),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Tokens.controlBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.copy_rounded, size: 15, color: Tokens.goldOnIvory),
                const SizedBox(width: 6),
                Text('نسخ الرابط',
                    style: ui(UiStep.meta, weight: FontWeight.w600, color: Tokens.goldOnIvory)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
