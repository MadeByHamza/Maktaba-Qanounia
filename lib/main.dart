import 'package:flutter_svg/flutter_svg.dart' show PictureInfo;
import 'package:flutter/services.dart' show SystemNavigator;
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
      // The Material theme is rebuilt when the appearance changes, so a dialog
      // or a snack bar opened after the switch is already in the new look.
      child: AnimatedBuilder(
        animation: widget.state,
        builder: (BuildContext context, Widget? _) => MaterialApp(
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

  /// True while the exit question is on screen, so a second press cannot stack
  /// a second dialog on top of the first.
  bool _askingToLeave = false;
  final List<GlobalKey<NavigatorState>> _navigators = <GlobalKey<NavigatorState>>[
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  /// The system back button, walked by hand because each tab has its own
  /// navigator: the platform pops the root, which would leave the app from an
  /// article. Back closes what is open, then returns to the library tab, and at
  /// the library root it asks before closing the app.
  Future<void> _onBackPressed() async {
    final NavigatorState? nav = _navigators[_index].currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
      return;
    }
    if (_index != 0) {
      setState(() => _index = 0);
      return;
    }
    if (_askingToLeave) return;
    _askingToLeave = true;
    final bool? leave = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        // The dialog is built from the same tokens as the screen behind it, so
        // it follows the appearance instead of staying white in the dark.
        backgroundColor: Tokens.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.cardRadius),
          side: BorderSide(color: Tokens.gold),
        ),
        title: Text(
          'هل تريد الخروج من المكتبة؟',
          textAlign: TextAlign.start,
          style: amiri(19, color: Tokens.ivory, height: 1.5),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('إلغاء', style: ui(UiStep.body, color: Tokens.gold)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('خروج', style: ui(UiStep.body, color: Tokens.ivory)),
          ),
        ],
      ),
    );
    _askingToLeave = false;
    if (leave == true) SystemNavigator.pop();
  }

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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (didPop) return;
        _onBackPressed();
      },
      child: _shellScaffold(bottomInset),
    );
  }

  Widget _shellScaffold(double bottomInset) {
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
