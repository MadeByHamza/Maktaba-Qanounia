import 'package:material_ui/material_ui.dart';

/// Design tokens taken from the approved direction 04 mock-ups.
class Tokens {
  static const Color bg = Color(0xFFEFF0F3);
  static const Color card = Color(0xFFFFFFFF);
  static const Color tint = Color(0xFFFCEFE7);
  static const Color tintStrong = Color(0xFFFBE7DC);
  static const Color accent = Color(0xFFBC4A20);
  static const Color accentSoft = Color(0xFFC0603A);
  static const Color ink = Color(0xFF1B1D22);
  static const Color ink2 = Color(0xFF6A7078);
  static const Color ink3 = Color(0xFFA6ACB4);
  static const Color divider = Color(0xFFEDEEF1);
  static const Color navIdle = Color(0xFF8B8D90);

  static const double pagePad = 16;
  static const double cardRadius = 24;
  static const double panelRadius = 18;
  static const double chipRadius = 999;
  static const double badgeRadius = 13;

  static const List<BoxShadow> softShadow = <BoxShadow>[
    BoxShadow(color: Color(0x0A1B1D22), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const List<BoxShadow> navShadow = <BoxShadow>[
    BoxShadow(color: Color(0x141B1D22), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

const String kUiFont = 'PlexSans';
const String kTextFont = 'Naskh';

/// Interface type (IBM Plex Sans Arabic).
TextStyle ui(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Tokens.ink,
  double? height,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: kUiFont,
  fontFamilyFallback: const <String>[kTextFont],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

/// Article body type (Noto Naskh Arabic).
TextStyle naskh(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Tokens.ink,
  double height = 1.95,
}) => TextStyle(
  fontFamily: kTextFont,
  fontFamilyFallback: const <String>[kUiFont],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

/// Screen title, centred at the top of a page.
final TextStyle tPageTitle = ui(19, weight: FontWeight.w700, height: 1.2);
/// Section label above a card group.
final TextStyle tSection = ui(16, weight: FontWeight.w700, height: 1.2);
/// Large heading on the saved screen.
final TextStyle tHeading = ui(26, weight: FontWeight.w700, height: 1.25);
/// Document title inside the library card.
final TextStyle tDocTitle = ui(25, weight: FontWeight.w700, height: 1.2);
final TextStyle tCardTitle = ui(17, weight: FontWeight.w700, height: 1.3);
final TextStyle tRowTitle = ui(15.5, weight: FontWeight.w600, height: 1.3);
final TextStyle tMeta = ui(12.5, height: 1.35, color: Tokens.ink3);
final TextStyle tMetaDark = ui(12.5, height: 1.35, color: Tokens.ink2);
final TextStyle tChip = ui(12.5, weight: FontWeight.w500, height: 1.2);
final TextStyle tNumberBadge = ui(15, weight: FontWeight.w700, height: 1.1);
final TextStyle tBigNumber = ui(34, weight: FontWeight.w700, height: 1.05);
final TextStyle tLabel = ui(11.5, weight: FontWeight.w500, height: 1.2);

ThemeData buildTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: Tokens.accent,
    brightness: Brightness.light,
  ).copyWith(surface: Tokens.card, primary: Tokens.accent);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tokens.bg,
    fontFamily: kUiFont,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Tokens.accent,
      selectionColor: Tokens.tintStrong,
      selectionHandleColor: Tokens.accent,
    ),
  );
}
