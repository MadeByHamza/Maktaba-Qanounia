/// Guards the Android launcher resources the app ships.
///
/// The icon is a resource, not Dart, so nothing in `flutter test` looked at it
/// before: a stale Flutter default could ship, or an adaptive-icon wrapper
/// could point at a drawable that is not there, and the first sign would be an
/// install failure on someone's launcher. These tests read the files under
/// `android/app/src/main` and the pixels of the PNGs.
///
/// Decoding the PNGs is the part that matters: a file existing proves nothing
/// about which artwork it holds, and the point of the change is that the icon
/// is no longer the Flutter default.
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const String _main = 'android/app/src/main';
const String _res = '$_main/res';

/// Navy from the exported set: the ground of the shipped colourway.
const int _navy = 0x0C1B38;

/// Gold from the exported set: the mark on that ground.
const int _gold = 0xDAA932;

/// The legacy mipmap size each density must have, in pixels.
const Map<String, int> _sizes = <String, int>{
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

/// Decoded pixels of a PNG, as 0xRRGGBBAA per pixel.
Future<({int width, int height, List<int> pixels})> _decode(String path) async {
  final Uint8List bytes = File(path).readAsBytesSync();
  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  final ui.FrameInfo frame = await codec.getNextFrame();
  final ui.Image image = frame.image;
  final ByteData data =
      (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final Uint8List rgba = data.buffer.asUint8List();
  final List<int> pixels = <int>[];
  for (int i = 0; i < rgba.length; i += 4) {
    pixels.add((rgba[i] << 24) | (rgba[i + 1] << 16) | (rgba[i + 2] << 8) | rgba[i + 3]);
  }
  return (width: image.width, height: image.height, pixels: pixels);
}

void main() {
  test('the manifest keeps the Arabic label and points at the launcher icon', () {
    final String manifest = File('$_main/AndroidManifest.xml').readAsStringSync();
    // The label comes from a gradle placeholder so a test build can carry its
    // own name; the default the real build uses is asserted here.
    expect(manifest.contains(r'android:label="${appLabel}"'), isTrue);
    final String gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle.contains('"المكتبة القانونية"'), isTrue,
        reason: 'the label on the device is المكتبة القانونية');
    expect(gradle.contains('"ma.dostor.app.test"'), isTrue,
        reason: 'the test build installs beside the app, not over it');
    expect(manifest.contains('android:icon="@mipmap/ic_launcher"'), isTrue);
    expect(manifest.contains('android:roundIcon="@mipmap/ic_launcher_round"'), isTrue);
  });

  test('every density carries the navy icon at its own size', () async {
    for (final MapEntry<String, int> density in _sizes.entries) {
      for (final String name in <String>['ic_launcher', 'ic_launcher_round']) {
        final String path = '$_res/mipmap-${density.key}/$name.png';
        expect(File(path).existsSync(), isTrue, reason: '$path must exist');
        final ({int width, int height, List<int> pixels}) png = await _decode(path);
        expect(png.width, density.value, reason: '$path width');
        expect(png.height, density.value, reason: '$path height');

        // The Flutter default icon is the blue Flutter logo on transparent, so
        // its corner pixel is not opaque navy. This is the check that the
        // artwork actually changed rather than a file being overwritten with
        // the same old picture.
        final int corner = png.pixels.first;
        expect(corner >> 8 & 0xFFFFFF, _navy,
            reason: '$path corner should be the navy ground, not the Flutter default');
        expect(corner & 0xFF, 0xFF, reason: '$path corner should be opaque');

        // And the mark itself: at least one pixel is the gold of the set.
        expect(
          png.pixels.any((int p) => (p >> 8 & 0xFFFFFF) == _gold),
          isTrue,
          reason: '$path should carry the gold mark',
        );
      }
    }
  });

  test('the adaptive icon points at drawables that exist', () {
    for (final String dir in <String>['mipmap-anydpi-v26', 'mipmap-anydpi-v33']) {
      for (final String name in <String>['ic_launcher', 'ic_launcher_round']) {
        final String path = '$_res/$dir/$name.xml';
        final File file = File(path);
        expect(file.existsSync(), isTrue, reason: '$path must exist');
        final String xml = file.readAsStringSync();
        expect(xml.contains('<background android:drawable="@drawable/ic_launcher_background"'),
            isTrue,
            reason: '$path background');
        expect(xml.contains('<foreground android:drawable="@drawable/ic_launcher_foreground"'),
            isTrue,
            reason: '$path foreground');
        // The monochrome layer is an API 33 element. On the v26 wrapper a
        // device on API 26 to 32 would be handed a tag its framework does not
        // know, so it only appears in the v33 file.
        expect(xml.contains('<monochrome'), dir == 'mipmap-anydpi-v33',
            reason: '$path monochrome layer belongs in v33 only');

        for (final String drawable in <String>[
          'ic_launcher_background',
          'ic_launcher_foreground',
        ]) {
          final bool resolves = File('$_res/drawable/$drawable.xml').existsSync() ||
              _sizes.keys.any((String d) =>
                  File('$_res/drawable-$d/$drawable.png').existsSync());
          expect(resolves, isTrue, reason: '$path refers to a missing @drawable/$drawable');
        }
      }
    }
  });

  test('every adaptive layer is present at every density', () {
    for (final String density in _sizes.keys) {
      for (final String layer in <String>[
        'ic_launcher_background',
        'ic_launcher_foreground',
        'ic_launcher_monochrome',
      ]) {
        final String path = '$_res/drawable-$density/$layer.png';
        expect(File(path).existsSync(), isTrue, reason: '$path must exist');
      }
    }
  });

  test('the adaptive foreground keeps its ink inside the safe circle', () async {
    // 108dp canvas, 66dp safe circle: the ink must sit well inside, or a
    // launcher mask clips it.
    final ({int width, int height, List<int> pixels}) png =
        await _decode('$_res/drawable-xxxhdpi/ic_launcher_foreground.png');
    final double centre = png.width / 2;
    final double safeRadius = png.width * 66 / 108 / 2;
    double furthest = 0;
    for (int y = 0; y < png.height; y++) {
      for (int x = 0; x < png.width; x++) {
        if (png.pixels[y * png.width + x] & 0xFF == 0) continue;
        final double dx = x - centre;
        final double dy = y - centre;
        final double r = dx * dx + dy * dy;
        if (r > furthest) furthest = r;
      }
    }
    expect(furthest.isFinite, isTrue);
    final double radius = furthest <= 0 ? 0 : _sqrt(furthest);
    expect(radius, lessThan(safeRadius),
        reason: 'ink reaches ${radius.toStringAsFixed(1)}px, safe circle is '
            '${safeRadius.toStringAsFixed(1)}px');
  });
}

double _sqrt(double v) {
  double x = v;
  for (int i = 0; i < 40; i++) {
    x = (x + v / x) / 2;
  }
  return x;
}
