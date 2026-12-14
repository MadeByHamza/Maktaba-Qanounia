import 'package:flutter_svg/flutter_svg.dart' show PictureInfo;
import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'shell_scope.dart';
import 'store.dart';
import 'theme.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read the stored preferences before the first frame, so a saved dark or
  // sepia appearance is already the ground the app opens in.
  final PrefsStore store = PrefsStore();
  final Map<String, String> stored = await store.readAll();
  final AppState state = AppState(store, stored: stored);
  // A first launch opens on the welcome screen, and its mark is vector paths.
  // Decode them before the first frame so that frame carries the mark; with the
  // flag already set nothing is decoded and nothing is delayed.
  final PictureInfo? mark = state.showWelcome ? await loadWelcomeMark() : null;
  runApp(DostorApp(state: state, mark: mark));
}

class DostorApp extends StatefulWidget {
  const DostorApp({super.key, required this.state, this.initialTab = 0, this.mark});

  final AppState state;
  final int initialTab;
  final PictureInfo? mark;

  @override
  State<DostorApp> createState() => _DostorAppState();
}

class _DostorAppState extends State<DostorApp> {
  @override
  void initState() {
    super.initState();
    if (!widget.state.ready) {
      widget.state.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: MaterialApp(
        title: 'المكتبة القانونية',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        builder: (BuildContext context, Widget? child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: WelcomeGate(
          state: widget.state,
          initialTab: widget.initialTab,
          mark: widget.mark,
        ),
      ),
    );
  }
}

/// Decides what the first frame is. With no stored flag the app opens on the
/// welcome screen; once he has tapped ابدأ التصفح the shell is the home and the
/// welcome never builds again, so a second launch costs no frame at all.
class WelcomeGate extends StatelessWidget {
  const WelcomeGate({super.key, required this.state, this.initialTab = 0, this.mark});

  final AppState state;
  final int initialTab;
  final PictureInfo? mark;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (BuildContext context, Widget? _) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: state.showWelcome
            ? WelcomeScreen(
                key: const ValueKey<String>('welcome'),
                onStart: () => state.dismissWelcome(),
                mark: mark,
              )
            : AppShell(key: const ValueKey<String>('shell'), initialTab: initialTab),
      ),
    );
  }
}

/// Three tabs, each with its own navigator, under one floating navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index = widget.initialTab;
  final List<GlobalKey<NavigatorState>> _navigators = <GlobalKey<NavigatorState>>[
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  void _select(int index) {
    if (index == _index) {
      _navigators[index].currentState?.popUntil((Route<void> route) => route.isFirst);
      return;
    }
    setState(() => _index = index);
  }

  Widget _root(int index) {
    switch (index) {
      case 1:
        return const SearchScreen();
      case 2:
        return const SavedScreen();
      case 0:
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.of(context);
    if (!state.ready) {
      // The library loads asynchronously. Until it is there, paint the shell's
      // own ground instead of building screens that need it: the first frame
      // after the launcher must never be an error widget.
      return ColoredBox(key: const ValueKey<String>('shell-loading'), color: Tokens.emerald);
    }
    final double bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: Tokens.emerald,
      body: Column(
        children: <Widget>[
          Expanded(
            child: ShellScope(
              selectTab: _select,
              child: IndexedStack(
                index: _index,
                children: <Widget>[
                  for (int i = 0; i < 3; i++)
                    Navigator(
                      key: _navigators[i],
                      onGenerateRoute: (RouteSettings settings) => MaterialPageRoute<void>(
                        settings: settings,
                        builder: (BuildContext _) => _root(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
          // The nav bar is part of the column, not floating over the content,
          // so no screen has to reserve room for it and nothing draws under it.
          Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: DostorNavBar(
              index: _index,
              onSelect: _select,
              onSettings: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext _) => const SettingsScreen(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
