import 'dart:io';

import 'package:dostor/version.dart';
import 'package:flutter_test/flutter_test.dart';

/// The number the reader sees in الإعدادات and the number the build carries
/// are one fact in two files. This fails the suite when they part.
void main() {
  test('kAppVersion matches the pubspec version', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final RegExpMatch? m = RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)',
            multiLine: true)
        .firstMatch(pubspec);
    expect(m, isNotNull, reason: 'pubspec has no version line');
    expect(m!.group(1), kAppVersion);
    final int build = int.parse(m.group(2)!);
    // Flutter turns the build number into a per-ABI versionCode: +1000 for
    // armeabi-v7a and +2000 for arm64-v8a. He has 1002 and 2002 installed, so
    // the build number has to be at least 3 or Android refuses the update.
    expect(build, greaterThanOrEqualTo(3),
        reason: 'per-ABI versionCodes must exceed 1002 (v7a) and 2002 (arm64)');
  });
}
