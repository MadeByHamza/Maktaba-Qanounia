import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../procedures.dart';
import '../theme.dart';
import '../ui.dart';

/// The procedures half of the library screen: the list of procedures under the
/// «المساطر» tab, and the screen one procedure opens.
///
/// The look is the library's own: the emerald ground, ivory cards, the gold
/// section heading, Amiri for the procedure's title and IBM Plex Sans Arabic
/// for everything that is interface.

/// The list. It is a column rather than a list view because it is drawn inside
/// the library screen's own scrolling list.
class ProceduresSection extends StatelessWidget {
  const ProceduresSection({
    super.key,
    required this.book,
    required this.onOpen,
    required this.onExplainPending,
  });

  final ProcedureBook book;
  final ValueChanged<Procedure> onOpen;
  final ValueChanged<PendingProcedure> onExplainPending;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'المساطر الإدارية',
                textAlign: TextAlign.start,
                style: aSection,
              ),
            ),
            Text(
              '${book.procedures.length} مساطر',
              style: tMeta.copyWith(fontSize: 11.5),
            ),
          ],
        ),
        const SizedBox(height: 10),
        IvoryCard(
          child: Column(
            children: <Widget>[
              for (int i = 0; i < book.procedures.length; i++) ...<Widget>[
                if (i > 0)
                  Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                _ProcedureRow(
                  key: ValueKey<String>('procedure-${book.procedures[i].id}'),
                  procedure: book.procedures[i],
                  onTap: () => onOpen(book.procedures[i]),
                ),
              ],
            ],
          ),
        ),
        if (book.pending.isNotEmpty) ...<Widget>[
          const SizedBox(height: 14),
          Text('قيد الإعداد', textAlign: TextAlign.start, style: aSection.copyWith(fontSize: 17)),
          const SizedBox(height: 8),
          IvoryCard(
            child: Column(
              children: <Widget>[
                for (int i = 0; i < book.pending.length; i++) ...<Widget>[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                  _PendingRow(
                    key: ValueKey<String>('pending-$i'),
                    pending: book.pending[i],
                    onTap: () => onExplainPending(book.pending[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'المصادر الرسمية: إدارتي (القانون 55.19) ووزارة العدل. آخر قراءة: ${book.readDate}.',
          textAlign: TextAlign.start,
          style: tMeta.copyWith(fontSize: 11.5, height: 1.5),
        ),
      ],
    );
  }
}

class _ProcedureRow extends StatelessWidget {
  const _ProcedureRow({super.key, required this.procedure, required this.onTap});

  final Procedure procedure;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                _LetterTile(letter: procedure.letter, muted: false),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        procedure.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: tRowTitle,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${procedure.documentCount} وثائق · ${procedure.delayShort}',
                        style: tMetaDark.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_left, size: 18, color: Tokens.goldOnIvory),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({super.key, required this.pending, required this.onTap});

  final PendingProcedure pending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: <Widget>[
                const _LetterTile(letter: '·', muted: true),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        pending.title,
                        textAlign: TextAlign.start,
                        style: tRowTitle.copyWith(color: Tokens.ink2),
                      ),
                      const SizedBox(height: 2),
                      Text('قيد الإعداد', style: tMetaDark.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
                Icon(Icons.info_outline, size: 16, color: Tokens.idleOnDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile({required this.letter, required this.muted});

  final String letter;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: muted ? Tokens.hairOnIvorySofter : Tokens.highlight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        letter,
        style: amiri(
          20,
          color: muted ? Tokens.idleOnDark : Tokens.accent,
          height: 1.1,
        ),
      ),
    );
  }
}

/// One procedure: what it needs, where it is done, what it costs, how long it
/// takes, the texts it rests on and where it was read.
class ProcedureScreen extends StatelessWidget {
  const ProcedureScreen({
    super.key,
    required this.procedure,
    required this.libraryDocs,
    required this.readDate,
  });

  final Procedure procedure;

  /// The day the official pages behind this section were read.
  final String readDate;

  /// The texts the library already carries, so the legal block can say which
  /// of the procedure's texts is in the app and which is not loaded yet.
  final List<LibraryDocument> libraryDocs;

  bool _inLibrary(String legalText) {
    for (final LibraryDocument doc in libraryDocs) {
      if (legalText.contains(doc.title)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
              child: Row(
                children: <Widget>[
                  IconButton(
                    key: const ValueKey<String>('procedure-back'),
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.chevron_right, color: Tokens.ivory),
                  ),
                  Expanded(
                    child: Text(
                      'المساطر',
                      textAlign: TextAlign.center,
                      style: ui(14, weight: FontWeight.w600, color: Tokens.ivory),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
                children: <Widget>[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Tokens.card,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        procedure.category,
                        style: ui(12, weight: FontWeight.w500, color: Tokens.accent),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    procedure.fullTitle,
                    textAlign: TextAlign.start,
                    style: amiri(24, weight: FontWeight.w700, color: Tokens.ivory, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      _Stat(label: 'المدة', value: procedure.duration),
                      const SizedBox(width: 8),
                      _Stat(label: 'الوثائق', value: '${procedure.documentCount}'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Block(
                    title: 'الوثائق المطلوبة',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final String doc in procedure.documents)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.only(top: 9, left: 9),
                                  decoration: BoxDecoration(
                                    color: Tokens.gold,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    doc,
                                    textAlign: TextAlign.start,
                                    style: ui(14, color: Tokens.ink, height: 1.75),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (procedure.hasSteps)
                    _Block(
                      title: 'الخطوات',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (int i = 0; i < procedure.steps.length; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    width: 24,
                                    height: 24,
                                    margin: const EdgeInsets.only(left: 10, top: 1),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Tokens.accent,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${i + 1}',
                                      style: amiri(13, color: Tokens.onAccent, height: 1.1),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        children: <InlineSpan>[
                                          TextSpan(
                                            text: '${procedure.steps[i].title} — ',
                                            style: ui(13.5, weight: FontWeight.w600, color: Tokens.ink, height: 1.7),
                                          ),
                                          TextSpan(
                                            text: procedure.steps[i].body,
                                            style: ui(13.5, color: Tokens.ink, height: 1.7),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.start,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  _Block(
                    title: 'أين تُنجز',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final String line in procedure.where)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              line,
                              textAlign: TextAlign.start,
                              style: ui(14, color: Tokens.ink, height: 1.75),
                            ),
                          ),
                        if (procedure.whereNote.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              procedure.whereNote,
                              textAlign: TextAlign.start,
                              style: tMetaDark.copyWith(fontSize: 12.5, height: 1.6),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (procedure.delivery.isNotEmpty)
                    _Block(
                      title: 'طرق تسلم الوثيقة',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final String line in procedure.delivery)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                line,
                                textAlign: TextAlign.start,
                                style: ui(14, color: Tokens.ink, height: 1.75),
                              ),
                            ),
                        ],
                      ),
                    ),
                  _Block(
                    title: 'المدة',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          procedure.duration,
                          textAlign: TextAlign.start,
                          style: ui(14, color: Tokens.ink, height: 1.75),
                        ),
                        if (procedure.durationNote.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              procedure.durationNote,
                              textAlign: TextAlign.start,
                              style: tMetaDark.copyWith(fontSize: 12.5, height: 1.6),
                            ),
                          ),
                      ],
                    ),
                  ),
                  _Block(
                    title: 'الثمن',
                    child: Text(
                      procedure.fee,
                      textAlign: TextAlign.start,
                      style: ui(14, color: Tokens.ink, height: 1.75),
                    ),
                  ),
                  _Block(
                    title: 'النصوص القانونية',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (int i = 0; i < procedure.legal.length; i++) ...<Widget>[
                          if (i > 0)
                            Divider(height: 1, thickness: 1, color: Tokens.dividerIvory),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    procedure.legal[i],
                                    textAlign: TextAlign.start,
                                    style: ui(13.5, color: Tokens.ink, height: 1.7),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Tokens.hairOnIvorySofter,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _inLibrary(procedure.legal[i])
                                        ? 'في المكتبة'
                                        : 'غير متوفر في المكتبة',
                                    style: ui(11, color: Tokens.ink2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _Block(
                    title: 'المصادر',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        for (final ProcedureSource source in procedure.sources)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  source.name,
                                  textAlign: TextAlign.start,
                                  style: ui(12.5, weight: FontWeight.w500, color: Tokens.ink),
                                ),
                                const SizedBox(height: 2),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    source.url,
                                    textAlign: TextAlign.left,
                                    style: ui(11.5, color: Tokens.accent, height: 1.4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 2),
                        Text(
                          'آخر قراءة: $readDate',
                          textAlign: TextAlign.start,
                          style: tMetaDark.copyWith(fontSize: 11.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Tokens.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: tMetaDark.copyWith(fontSize: 11)),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.start,
              style: ui(13.5, weight: FontWeight.w600, color: Tokens.ink, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Tokens.surface,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(width: 16, height: 2, color: Tokens.gold),
              const SizedBox(width: 8),
              Text(
                title,
                style: amiri(18, weight: FontWeight.w700, color: Tokens.goldOnIvory, height: 1.4),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
