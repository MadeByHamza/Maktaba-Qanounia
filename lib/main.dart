import 'package:material_ui/material_ui.dart';

import 'app_state.dart';
import 'screens/home_screen.dart';
import 'screens/saved_screen.dart';
import 'screens/search_screen.dart';
import 'screens/settings_screen.dart';
import 'shell_scope.dart';
import 'store.dart';
import 'theme.dart';
import 'ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(DostorApp(state: AppState(PrefsStore())));
}

class DostorApp extends StatefulWidget {
  const DostorApp({super.key, required this.state, this.initialTab = 0});

  final AppState state;
  final int initialTab;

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
        home: AppShell(initialTab: widget.initialTab),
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
