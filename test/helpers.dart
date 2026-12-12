import 'package:dostor/app_state.dart';
import 'package:dostor/main.dart';
import 'package:dostor/store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const Map<String, List<String>> _families = <String, List<String>>{
  'PlexSans': <String>[
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ],
  'Naskh': <String>[
    'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'assets/fonts/NotoNaskhArabic-Bold.ttf',
  ],
};

/// Registers the bundled fonts so renders and tests use the real typefaces.
Future<void> loadAppFonts() async {
  for (final MapEntry<String, List<String>> family in _families.entries) {
    final FontLoader loader = FontLoader(family.key);
    for (final String path in family.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

Future<AppState> bootState({Map<String, String> seed = const <String, String>{}}) async {
  final AppState state = AppState(MemoryStore(seed));
  await state.load();
  return state;
}

Future<void> pumpApp(WidgetTester tester, AppState state, {int tab = 0}) async {
  await tester.pumpWidget(DostorApp(state: state, initialTab: tab));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 32));
}

/// 390x844 logical points at 2x, the size the mock-ups were drawn at.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}
