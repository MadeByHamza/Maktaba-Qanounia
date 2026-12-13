import 'dart:io';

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
  'Amiri': <String>[
    'assets/fonts/Amiri-Regular.ttf',
    'assets/fonts/Amiri-Bold.ttf',
  ],
  'Naskh': <String>[
    'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'assets/fonts/NotoNaskhArabic-Bold.ttf',
  ],
};

/// Registers the bundled fonts so renders and tests use the real typefaces.
Future<void> loadAppFonts() async {
  await _loadMaterialIcons();
  for (final MapEntry<String, List<String>> family in _families.entries) {
    final FontLoader loader = FontLoader(family.key);
    for (final String path in family.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}

/// The icon glyphs live in the Flutter SDK rather than the app, and widget
/// tests do not load them by default, so renders would show empty boxes.
Future<void> _loadMaterialIcons() async {
  final String? root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final File file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final FontLoader loader = FontLoader('MaterialIcons');
  loader.addFont(file.readAsBytes().then((Uint8List bytes) => ByteData.view(bytes.buffer)));
  await loader.load();
}

Future<AppState> bootState({Map<String, String> seed = const <String, String>{}}) async {
  final AppState state = AppState(MemoryStore(seed));
  await state.load();
  return state;
}

/// Loading the library reads real assets, which deadlocks inside the fake
/// async zone a widget test runs in. Run it through [WidgetTester.runAsync].
Future<AppState> bootStateIn(
  WidgetTester tester, {
  Map<String, String> seed = const <String, String>{},
}) async {
  late AppState state;
  await tester.runAsync(() async {
    state = await bootState(seed: seed);
  });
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
