/// المادة: the law, the stamp, then the commentary when there is one.
library;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../app_state.dart';
import '../arabic.dart';
import '../models.dart';
import 'home_screen.dart' show firstSentence;
import 'tokens.dart';
import 'widgets.dart';

class WArticleScreen extends StatefulWidget {
  const WArticleScreen({super.key, required this.state, required this.doc, required this.article});

  final AppState state;
  final LibraryDocument doc;
  final Article article;

  @override
  State<WArticleScreen> createState() => _WArticleScreenState();
}

class _WArticleScreenState extends State<WArticleScreen> {
  @override
  void initState() {
    super.initState();
    // Opening a page is reading it: the continue-reading block on الرئيسية
    // points here from now on.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.state.markRead(widget.doc, widget.article);
    });
  }

  @override
  Widget build(BuildContext context) {
    final WTokens t = WTokens.of(widget.state.appearance);
    final Article a = widget.article;
    final String first = firstSentence(a.text);
    final String rest = a.text.trim().substring(first.length).trim();
    final bool saved = widget.state.isSaved(a);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        WHeader(
          t: t,
          title: widget.doc.title,
          meta: a.chapterPath.isEmpty ? null : a.chapterPath.last,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // RTL: the first child sits at the right, which is where the
                    // reading starts and where the approved render puts the box.
                    WStamp(t: t, number: displayNumber(a.number), size: 44, label: widget.doc.articleTerm),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(first, textAlign: TextAlign.right, style: wlaw(19.5, color: t.ink, height: 1.88)),
                    ),
                  ],
                ),
                if (rest.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 20),
                  Text(rest, textAlign: TextAlign.right, style: wlaw(19.5, color: t.ink, height: 1.88)),
                ],
                const SizedBox(height: 26),
                Align(alignment: AlignmentDirectional.centerStart, child: WRedMark(t: t, label: 'الشرح')),
                const SizedBox(height: 12),
                Text(
                  'لم يُضف شرح لهذه المادة بعد.',
                  textAlign: TextAlign.right,
                  style: wlaw(16.5, color: t.muted, height: 1.95),
                ),
                if (a.page != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text('صفحة ${a.page}', textAlign: TextAlign.right, style: wui(9, color: t.muted, height: 1.4)),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 22),
                  child: Row(
                    children: <Widget>[
                      _Action(
                        t: t,
                        label: saved ? 'محفوظ' : 'حفظ',
                        onTap: () {
                          widget.state.toggleSaved(a);
                          setState(() {});
                        },
                      ),
                      _Dot(t: t),
                      _Action(
                        t: t,
                        label: 'نسخ',
                        onTap: () async {
                          await Clipboard.setData(ClipboardData(text: a.text.trim()));
                        },
                      ),
                      _Dot(t: t),
                      _Action(t: t, label: 'مشاركة'),
                      _Dot(t: t),
                      _Action(t: t, label: 'ملاحظة'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.t});
  final WTokens t;

  @override
  Widget build(BuildContext context) => Text(' · ', style: wui(9, color: t.muted, height: 1.4));
}

class _Action extends StatelessWidget {
  const _Action({required this.t, required this.label, this.onTap});
  final WTokens t;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Text(
      label,
      style: wui(9, color: t.muted, height: 1.4).copyWith(
        // A word that does nothing yet is drawn a shade lighter than one that
        // does, so a tap that lands on nothing is not a surprise.
        color: onTap == null ? t.muted.withValues(alpha: 0.55) : t.muted,
      ),
    ),
  );
}
