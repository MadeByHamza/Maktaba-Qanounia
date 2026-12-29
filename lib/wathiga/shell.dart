/// The frame the five screens live in: one ground, one bar at the foot.
library;

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../models.dart';
import 'article_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'tokens.dart';
import 'widgets.dart';

class WathigaShell extends StatefulWidget {
  const WathigaShell({super.key, required this.state, this.initialTab = 0, this.initialQuery});

  final AppState state;
  final int initialTab;
  final String? initialQuery;

  @override
  State<WathigaShell> createState() => _WathigaShellState();
}

class _WathigaShellState extends State<WathigaShell> {
  late int _tab = widget.initialTab;
  final GlobalKey<NavigatorState> _libraryNav = GlobalKey<NavigatorState>();

  void _openArticle(LibraryDocument doc, Article article) {
    widget.state.setCurrentDoc(doc.id);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => ColoredBox(
          color: WTokens.of(widget.state.appearance).ground,
          child: SafeArea(
            bottom: false,
            child: WArticleScreen(state: widget.state, doc: doc, article: article),
          ),
        ),
      ),
    );
  }

  void _openDoc(LibraryDocument doc) {
    widget.state.setCurrentDoc(doc.id);
    if (doc.articles.isEmpty) return;
    _openArticle(doc, doc.articles.first);
  }

  void _selectTab(int i) {
    // المكتبة is the first tab: pressing it while already there opens the full
    // list over الرئيسية, which is where the heading in the bar points.
    if (i == 0 && _tab == 0) {
      _libraryNav.currentState?.push(
        MaterialPageRoute<void>(
          builder: (BuildContext _) => SafeArea(
            bottom: false,
            child: WLibraryScreen(
              state: widget.state,
              onOpenDoc: _openDoc,
              onOpenSearch: () => _selectTab(1),
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _tab = i);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (BuildContext context, Widget? _) {
        final WTokens t = WTokens.of(widget.state.appearance);
        if (!widget.state.ready) {
          return ColoredBox(
            color: t.ground,
            child: Center(
              child: widget.state.loadError == null
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.4))
                  : GestureDetector(
                      onTap: widget.state.retryLoad,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'تعذر فتح المكتبة. اضغط للمحاولة مرة أخرى.',
                          textAlign: TextAlign.center,
                          style: wui(11, color: t.muted, height: 1.6),
                        ),
                      ),
                    ),
            ),
          );
        }
        return Material(
          color: t.ground,
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: IndexedStack(
                    index: _tab,
                    children: <Widget>[
                      Navigator(
                        key: _libraryNav,
                        onGenerateRoute: (RouteSettings s) => PageRouteBuilder<void>(
                          settings: s,
                          transitionDuration: Duration.zero,
                          pageBuilder: (BuildContext context, Animation<double> a, Animation<double> b) => SafeArea(
                            bottom: false,
                            child: WHomeScreen(
                              state: widget.state,
                              onOpenSearch: () => _selectTab(1),
                              onOpenDoc: _openDoc,
                              onOpenReading: (Article a) => _openArticle(widget.state.currentDoc, a),
                            ),
                          ),
                        ),
                      ),
                      WSearchScreen(
                        state: widget.state,
                        initialQuery: widget.initialQuery,
                        onOpenHit: _openArticle,
                      ),
                      WSavedScreen(state: widget.state, onOpenHit: _openArticle),
                      WSettingsScreen(state: widget.state, onOpenSaved: () => _selectTab(2)),
                    ],
                  ),
                ),
                WNavBar(t: t, active: _tab, onSelect: _selectTab),
              ],
            ),
          ),
        );
      },
    );
  }
}
