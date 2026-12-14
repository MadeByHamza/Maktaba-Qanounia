import 'package:dostor/app_state.dart';
import 'package:dostor/screens/welcome_screen.dart';
import 'package:dostor/store.dart';
import 'package:dostor/theme.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadAppFonts();
  });

  testWidgets('a fresh install opens on the welcome screen', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester);
    expect(state.showWelcome, isTrue);

    await pumpApp(tester, state, welcome: true);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('المكتبة القانونية'), findsOneWidget);
    expect(find.text('القانون المغربي في مكان واحد'), findsOneWidget);
    expect(find.text('ابدأ التصفح'), findsOneWidget);
  });

  testWidgets('starting writes the flag and shows the library', (WidgetTester tester) async {
    usePhoneSize(tester);
    final MemoryStore store = MemoryStore();
    final AppState state = AppState(store);
    await tester.runAsync(state.load);
    expect(state.showWelcome, isTrue);

    await pumpApp(tester, state, welcome: true);
    await tester.tap(find.text('ابدأ التصفح'));
    await tester.pumpAndSettle();

    expect(state.showWelcome, isFalse);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('المكتبة'), findsWidgets);
    final Map<String, String> saved = await store.readAll();
    expect(saved['welcome'], '1');
  });

  testWidgets('a second launch goes straight to the library', (WidgetTester tester) async {
    usePhoneSize(tester);
    final AppState state = await bootStateIn(tester, seed: <String, String>{'welcome': '1'});
    expect(state.showWelcome, isFalse);

    await pumpApp(tester, state);

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text('المكتبة'), findsWidgets);
  });

  testWidgets('the first frame carries the mark', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // The mark is decoded before the frame, the way main() does it.
    PictureInfo? mark;
    await tester.runAsync(() async {
      mark = await loadWelcomeMark();
    });
    expect(mark, isNotNull, reason: 'assets/logo.svg has to decode');

    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: WelcomeScreen(onStart: () {}, mark: mark),
    ));
    // No further pump: this is the first frame of a first launch.
    expect(find.byType(SvgPicture), findsNothing,
        reason: 'the widget path must not be the one that draws the mark');
    await expectLater(
        find.byType(MaterialApp), matchesGoldenFile('goldens/welcome_first_frame_360.png'));
  });
}
