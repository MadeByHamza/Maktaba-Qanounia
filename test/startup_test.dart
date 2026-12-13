import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dostor/app_state.dart';
import 'package:dostor/main.dart';
import 'package:dostor/store.dart';
import 'package:dostor/chrome.dart';
import 'package:dostor/theme.dart';

/// The library loads after the first frame. The shell must paint its own
/// ground until then, not build a screen that reads the library.
void main() {
  testWidgets('shell paints the ground while the library loads', (WidgetTester tester) async {
    final AppState state = AppState(MemoryStore());
    expect(state.ready, isFalse);

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(theme: buildTheme(), home: const AppShell()),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey<String>('shell-loading')), findsOneWidget);
  });

  test('a stored appearance is in place before load runs', () {
    final AppState state = AppState(
      MemoryStore(),
      stored: <String, String>{'appearance': 'dark'},
    );

    expect(state.appearance, ReadingAppearance.dark);
    expect(AppChrome.current.ground, AppChrome.of('dark').ground);
    expect(state.ready, isFalse);
  });

  testWidgets('the loading frame is painted in the stored appearance', (WidgetTester tester) async {
    final AppState state = AppState(
      MemoryStore(),
      stored: <String, String>{'appearance': 'sepia'},
    );

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(theme: buildTheme(), home: const AppShell()),
      ),
    );

    expect(tester.takeException(), isNull);
    final ColoredBox box = tester.widget<ColoredBox>(
      find.byKey(const ValueKey<String>('shell-loading')),
    );
    expect(box.color, AppChrome.of('sepia').ground);
  });
}
