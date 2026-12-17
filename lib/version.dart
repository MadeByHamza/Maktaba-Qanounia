/// The version the app shows in الإعدادات › عن التطبيق.
///
/// Kept beside the pubspec rather than read from it at runtime, because a
/// bundle cannot read its own pubspec. `test/version_test.dart` fails the suite
/// the moment the two disagree, so the number a reader sees is the number the
/// build carries.
const String kAppVersion = '2.0.1';
